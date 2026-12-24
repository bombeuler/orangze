# Contributing to Orangze

感谢你对 Orangze 的关注！本文件说明代码结构、数据兼容性红线以及提交改动前的验证流程。

## Core Structure

- `lib/app.dart`: 应用依赖注入（`MultiRepositoryProvider` / `MultiBlocProvider`）、主题、本地化和路由。
- `lib/data/models/`: Hive 持久化模型。**已有 Hive `typeId` 和 `@HiveField` 编号不可重排或复用**，新增字段必须追加新编号并在旧数据缺失时提供安全默认值。
- `lib/data/repositories/`: Hive 读写层。
- `lib/data/services/`: 跨仓库业务协调，例如批量物品操作、`.orangze` 备份与恢复、身份迁移、搜索索引。
- `lib/bloc/`: 状态管理和业务事件。
- `lib/ui/`: 页面与共享组件。
- `lib/l10n/l10n.dart`: 当前应用使用的中英文文案表。

## Data & Domain Rules

- 物品的空间归属由 `item.locationId -> location.spaceId` 推导。跨空间移动只更新 `locationId`；所有移动选择器必须显示完整的 `空间 > 地点` 路径。
- 修改任何持久化模型时，同步检查 `lib/data/services/backup_service.dart` 与 `test/backup_service_test.dart`，确保旧版 `.orangze` 备份可向后兼容导入。

## Testing & Verification

运行环境要求：Flutter（Dart `3.11.1+`）与 Java 17（用于 Android 构建）。

### Fast Checks

```sh
flutter pub get
flutter analyze
flutter test --concurrency=1
```

> 使用 `--concurrency=1` 可避免多个 Hive 测试并行读写时发生箱锁竞争。

### Required Android Verification

涉及 UI 或交互流程的改动，提交前除通过单元测试外，还需要在 Android 真机或模拟器上实际启动验证：

```sh
flutter devices
flutter run -t lib/demo_seed.dart -d emulator-5554
```

如改动影响核心用户流程或备份链路，请运行对应集成测试：

```sh
# 核心端到端回归测试（会向模拟器应用写入带时间戳的测试数据）
flutter test integration_test/app_test.dart -d emulator-5554

# 备份导出/导入闭环测试（临时替换数据并在 finally 中还原基线备份，请勿中断）
flutter test integration_test/backup_round_trip_test.dart -d emulator-5554
```

### Android Launcher Icon Rule

`dist/orangze_icon.png` 为唯一授权启动图标源文件（本地维护，不入库）。重新生成 `android/app/src/main/res/mipmap-*/ic_launcher.png` 时，仅裁剪完全透明外边距并按比例居中缩放至画布 100%，不额外添加底色或自适应图标裁剪。

## Release Build

版本号统一维护在 `pubspec.yaml`（并同步到 `lib/ui/profile/screens/about_screen.dart`）。本地签名配置参考 `android/key.properties.example` 复制为 `android/key.properties`（已被 `.gitignore` 忽略，**切勿提交**）：

```sh
# 通用 Release APK
flutter build apk --release

# 按 ABI 瘦身打包（仅构建现代手机常用的 arm64-v8a）
flutter build apk --release --split-per-abi --target-platform android-arm64

# Linux 桌面端构建
flutter build linux --release
```
