#!/usr/bin/env python3
"""安有医 App 图标生成器。

从 heart.svg / plus.svg（矢量爱心 + 医疗十字）合成一张高质量母图，
再降采样输出 Android 各分辨率的 mipmap 启动图标。

依赖: Python3 + numpy + Pillow + rsvg-convert (librsvg)
用法:
    python3 gen_icon.py preview   # 仅生成 preview.png (512) 用于预览
    python3 gen_icon.py all       # 生成并写入 android 各 mipmap 目录 + master_1024.png
    python3 gen_icon.py master    # 仅生成 master_1024.png
"""
import os
import sys
import subprocess

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(SCRIPT_DIR)
M = 2048  # 母图渲染尺寸（大尺寸渲染 + 降采样以获得平滑抗锯齿边缘）

# 设计参数（可按需微调）
CORNER_RATIO = 0.225      # 圆角半径 / 边长
HEART_TOP_LEFT = (86, 196, 110)    # 渐变左上：亮绿（贴近品牌绿 #4CAF50）
HEART_BOT_RIGHT = (0, 138, 126)    # 渐变右下：深青绿


def _render_mask(svg_name, out_png):
    svg = os.path.join(SCRIPT_DIR, svg_name)
    subprocess.run(
        ["rsvg-convert", "-w", str(M), "-h", str(M), svg, "-o", out_png],
        check=True,
    )


def _load_alpha(path):
    im = Image.open(path).convert("RGBA")
    return np.asarray(im)[:, :, 3].astype(np.float32) / 255.0


def build_master():
    heart_png = os.path.join(SCRIPT_DIR, "_heart.png")
    plus_png = os.path.join(SCRIPT_DIR, "_plus.png")
    _render_mask("heart.svg", heart_png)
    _render_mask("plus.svg", plus_png)
    Ha = _load_alpha(heart_png)   # 爱心蒙版
    Pa = _load_alpha(plus_png)    # 十字蒙版（镂空用）

    y, x = np.mgrid[0:M, 0:M].astype(np.float32)
    t = (x + y) / (2 * (M - 1))  # 对角线 0..1
    c0 = np.array(HEART_TOP_LEFT, np.float32)
    c1 = np.array(HEART_BOT_RIGHT, np.float32)
    base = c0[None, None, :] * (1 - t)[..., None] + c1[None, None, :] * t[..., None]

    # 左上柔和高光
    cx, cy = 0.32 * M, 0.30 * M
    d2 = (x - cx) ** 2 + (y - cy) ** 2
    hl = np.exp(-d2 / (2 * (0.50 * M) ** 2))
    base += 255.0 * hl[..., None] * 0.16

    # 底部轻微压暗，增加层次
    vy = y / (M - 1)
    base *= 1 - 0.12 * vy[..., None]
    base = np.clip(base, 0, 255)

    # 圆角方形蒙版
    rm_im = Image.new("L", (M, M), 0)
    ImageDraw.Draw(rm_im).rounded_rectangle(
        [0, 0, M, M], radius=int(CORNER_RATIO * M), fill=255
    )
    Rm = np.asarray(rm_im).astype(np.float32) / 255.0

    # 爱心投影
    sh = Image.fromarray((Ha * 255).astype(np.uint8), "L")
    canvas_sh = Image.new("L", (M, M), 0)
    canvas_sh.paste(sh, (0, int(0.022 * M)))
    sh = canvas_sh.filter(ImageFilter.GaussianBlur(int(0.014 * M)))
    shadow_a = (np.asarray(sh).astype(np.float32) / 255.0) * 0.32 * Rm
    shadow_col = np.array([0, 52, 44], np.float32) / 255.0

    base01 = base / 255.0
    rgb = base01.copy()
    rgb = rgb * (1 - shadow_a[..., None]) + shadow_col[None, None, :] * shadow_a[..., None]

    ha = Ha[..., None]
    rgb = rgb * (1 - ha) + 1.0 * ha          # 白色爱心
    a = np.maximum(Rm, Ha)

    pa = Pa[..., None]
    rgb = rgb * (1 - pa) + base01 * pa       # 十字镂空，露出渐变

    a = a * Rm
    rgb = np.where(a[..., None] > 0, rgb, 0.0)

    rgba = np.empty((M, M, 4), np.uint8)
    rgba[..., :3] = np.clip(rgb * 255, 0, 255).astype(np.uint8)
    rgba[..., 3] = np.clip(a * 255, 0, 255).astype(np.uint8)

    # 清理临时蒙版
    for p in (heart_png, plus_png):
        try:
            os.remove(p)
        except OSError:
            pass
    return Image.fromarray(rgba, "RGBA")


def down(img, size):
    return img.resize((size, size), Image.LANCZOS)


def write_android(master):
    sizes = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    res = os.path.join(REPO_ROOT, "android", "app", "src", "main", "res")
    for d, s in sizes.items():
        p = os.path.join(res, f"mipmap-{d}", "ic_launcher.png")
        os.makedirs(os.path.dirname(p), exist_ok=True)
        down(master, s).save(p)
        print("wrote", p, f"{s}x{s}")


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "preview"
    master = build_master()
    if mode == "preview":
        down(master, 512).save(os.path.join(SCRIPT_DIR, "preview.png"))
        print("preview saved ->", os.path.join(SCRIPT_DIR, "preview.png"))
    elif mode == "master":
        down(master, 1024).save(os.path.join(SCRIPT_DIR, "master_1024.png"))
        print("master saved")
    elif mode == "all":
        write_android(master)
        down(master, 1024).save(os.path.join(SCRIPT_DIR, "master_1024.png"))
        print("done")
    else:
        print("unknown mode:", mode)
        sys.exit(1)


if __name__ == "__main__":
    main()
