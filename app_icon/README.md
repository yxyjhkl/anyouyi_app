# App 启动图标（android `mipmap/ic_launcher`）

医疗主题图标：圆角方形 + 品牌绿→青绿渐变背景，中间白色爱心，爱心中间镂空一个医疗十字「＋」。
配色取自 `lib/theme/app_theme.dart` 的品牌绿 `#4CAF50`，与 App 内部风格统一。

## 文件
- `heart.svg` / `plus.svg` — 矢量源（爱心与医疗十字的形状定义）
- `gen_icon.py` — 合成 + 输出脚本（numpy + Pillow + rsvg-convert）
- `master_1024.png` — 1024×1024 母图（可用于应用商店 / iOS 图标等）
- `check.py` — 可选，生成 48/72/96/192 在桌面/抽屉背景下的可读性预览

## 依赖
```
Python 3 + numpy + Pillow
rsvg-convert   # Debian/Ubuntu: apt install librsvg2-bin
```

## 用法
```bash
cd app_icon
python3 gen_icon.py preview   # 生成 preview.png 预览效果
python3 gen_icon.py all       # 写入 android 各 mipmap 分辨率 + 更新 master_1024.png
python3 check.py              # 生成小尺寸预览图，确认 48px 仍清晰
```

> 修改图形：编辑 `heart.svg` / `plus.svg`；修改配色/圆角/投影：改 `gen_icon.py` 顶部常量。
> 改完运行 `python3 gen_icon.py all`，再 `flutter clean && flutter build apk` 让新图标进包。

## 设计说明
- 爱心 = 健康/守护；镂空十字 = 医疗。组合语义明确，温暖且专业。
- 十字采用「镂空露出渐变」做法，在白色爱心上呈现品牌绿十字，小尺寸下依然清晰。
- 图形控制在中心安全区内，即使被启动器裁成圆形/方圆形也不会切到主体。
- 圆角做透明处理，在桌面/抽屉上呈现为标准圆角磁贴。

## 当前覆盖
仅 Android（项目通过 `build_apk.sh` 出 APK）。`AndroidManifest.xml` 只引用
`@mipmap/ic_launcher`，无 `roundIcon` / 自适应图标 XML，故替换 5 个 `ic_launcher.png` 即可。
iOS 暂未配置图标资源；如需上架 iOS，可用 `master_1024.png` 生成全套尺寸或接入
`flutter_launcher_icons`。
