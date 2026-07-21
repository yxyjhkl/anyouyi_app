# 安有医权益查询 App

平安 E 生保系列产品权益、费率、对比与智能问答工具，面向保险销售人员与客户服务人员。

## 功能模块

- **首页**：产品版本列表、快捷入口、我的收藏
- **智能问答**：自然语言查询各版本权益与服务频次
- **版本对比**：多版本横向对比，支持截图分享
- **销售助手**：分客群策略、话术速查、DRG 解读、异议处理、服务对比、产品彩页
- **推荐 & 费率**：问卷推荐、费率查询、条款原文
- **产品建议书**：按家庭成员年龄生成保费建议书
- **设置**：主题模式、主题色、字体大小

## 环境要求

- Flutter SDK 3.x
- Dart SDK 3.x

## 构建运行

```bash
cd anyouyi_app
flutter pub get
flutter run                    # 调试运行
flutter build apk --release    # Android 发布 APK
flutter build ios --release    # iOS（仅 macOS）
```

## 项目结构

```
lib/
├── main.dart                  # 入口 + 启动加载壳
├── app.dart                   # App Shell + 底部导航
├── theme/                     # 主题与主题设置
├── models/                    # 数据模型
├── data/                      # 数据仓库、费率引擎、建议书计算
├── engine/                    # 查询引擎、知识库引擎
├── pages/                     # 各页面
└── widgets/                   # 通用组件

assets/
├── data/                      # JSON 数据（权益、费率、话术等）
├── images/product_brochures/  # 产品彩页
└── pdfs/                      # 条款 PDF
```

## 测试

```bash
flutter test
```

## 近期重点改进

- 统一 JSON 反序列化防御式解析，降低业务数据变更导致的崩溃风险
- `DataRepository` 并行加载 + 异常隔离，单个资源失败不再阻断启动
- 费率查询引擎去除静默兜底，年龄未命中时返回明确错误
- 清理 Flutter 3.x 废弃 API 与 const lint 告警
- 优化首页收藏区域重建范围，仅收藏变化时局部刷新
