# 安有医权益查询 App - 构建指南

## 环境要求
- Flutter SDK 3.x
- Dart SDK 3.x

## 构建步骤

```bash
cd anyouyi_app
flutter pub get
flutter run                    # 调试运行
flutter build apk --debug     # Android APK
flutter build ios --debug     # iOS（仅 macOS）
```

## 项目结构

```
lib/
├── main.dart                  入口
├── app.dart                   App Shell + 底部导航
├── theme/app_theme.dart       主题
├── models/                    数据模型
├── data/data_repository.dart  数据仓库
├── engine/query_engine.dart   自然语言查询引擎
└── pages/
    ├── home/                  首页 + 版本详情
    ├── compare/               版本对比
    ├── query/                 智能问答
    ├── recommend/             推荐 + 费率查询
    ├── upgrade_paths/         升级路径
    └── notes/                 注意事项
assets/
├── data/                      JSON 数据文件（权益对比等）
├── data/rates/rates.json      费率表数据（从 PDF 提取）
└── images/product_brochures/  产品彩页图片（18张）
```

## 数据来源
| 数据 | 来源 | 状态 |
|------|------|------|
| 版本权益对比 | 安有医各版本权益对比表6.26.xlsx | ✅ 已导入 |
| 费率表 | E生保费率表/*.pdf | ✅ 已提取 |
| 产品彩页 | E生保产品彩页/*.jpg | ✅ 已导入 |
| 产品资料 | 产品资料库/*.pdf/*.pptx | 📌 待后续纳入 |
