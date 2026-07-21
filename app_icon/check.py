#!/usr/bin/env python3
"""可选：生成小尺寸可读性预览图（模拟桌面/抽屉背景），用于检查 48px 等小图标是否清晰。
用法: python3 check.py   -> 在同目录生成 montage_grey.png / montage_wall.png
"""
import os
import numpy as np
from PIL import Image
from gen_icon import build_master, down

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
master = build_master()
sizes = [48, 72, 96, 192]
pad = 28


def backdrop(w, h, kind):
    if kind == "grey":
        return Image.new("RGBA", (w, h), (228, 228, 232, 255))
    arr = np.zeros((h, w, 4), np.uint8)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = xx / w * 0.6 + yy / h * 0.4
    c0 = np.array([40, 44, 62])
    c1 = np.array([90, 70, 110])
    rgb = c0 * (1 - t[..., None]) + c1 * t[..., None]
    arr[..., :3] = rgb.astype(np.uint8)
    arr[..., 3] = 255
    return Image.fromarray(arr, "RGBA")


for kind in ["grey", "wall"]:
    cells = [down(master, s) for s in sizes]
    W = sum(sizes) + pad * (len(sizes) + 1)
    H = max(sizes) + pad * 2
    bg = backdrop(W, H, kind)
    x = pad
    for s, c in zip(sizes, cells):
        bg.alpha_composite(c, (x, (H - s) // 2))
        x += s + pad
    bg.convert("RGB").save(os.path.join(SCRIPT_DIR, f"montage_{kind}.png"))
print("montages saved in", SCRIPT_DIR)
