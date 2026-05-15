# 收光单 / ShotLedger

本地优先的摄影工作室接单台账，帮助独立摄影师和小型影像工作室管理档期、报价、定金和尾款。

## Product

- 产品名称：`收光单`
- 英文名称：`ShotLedger`
- 产品定位：摄影工作室本地接单台账
- 平台策略：首发仅上架 iPhone
- 收费策略：`付费下载` 优先，建议首发 `¥68`

## Core Scope

- 客户记录
- 订单管理
- 档期安排
- 定金与尾款跟踪

## Non-goals

- 团队协作
- 在线选片
- 营销裂变
- 小程序商城
- 通用 CRM / ERP

## Docs

- [产品策略](docs/product_strategy.md)
- [信息架构与 MVP](docs/information_architecture.md)
- [App Store 文案与关键词](docs/app_store_listing.md)
- [品牌与 Icon 规范](docs/icon_brief.md)

## Local Development

```bash
cd /Users/cc/StudioProjects/shot_ledger
flutter pub get
flutter run
```

## iOS Release

```bash
bundle install
bundle exec fastlane ios validate_release
bundle exec fastlane ios release
```

`fastlane` 默认读取以下环境变量：

- `APP_STORE_CONNECT_API_KEY_KEY_ID`
- `APP_STORE_CONNECT_API_KEY_ISSUER_ID`
- `APP_STORE_CONNECT_API_KEY_KEY_FILEPATH` 或 `APP_STORE_CONNECT_API_KEY_KEY`
- `BUILD_NUMBER`（可选）
- `SUBMIT_FOR_REVIEW=true`（可选）
- `AUTOMATIC_RELEASE=true`（可选）

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
