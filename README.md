# Orangze

个人物品收纳与定位应用。Flutter / Hive / flutter_bloc / go_router。

## Core Structure

- `lib/app.dart`: 应用依赖注入、主题、本地化和路由。
- `lib/data/models/`: Hive 持久化模型；已有 Hive field/type ID 不可重排或复用。
- `lib/data/repositories/`: Hive 读写。
- `lib/data/services/`: 跨仓库业务协调，例如批量物品操作、备份、身份迁移。
- `lib/bloc/`: 状态管理和业务事件。
- `lib/ui/`: 页面与共享组件。
- `lib/l10n/l10n.dart`: 当前应用实际使用的中英文文案表。

## Home Flow

`/spaces` 列出空间；`/spaces/:spaceId` 显示当前身份在该空间内的所有物品。分类是主筛选，地点通过筛选弹窗选择。地点管理位于 `/spaces/:spaceId/locations`。

物品的空间归属由 `item.locationId -> location.spaceId` 推导。跨空间移动只更新 `locationId`；移动选择器必须显示完整的 `空间 > 地点路径`。

## Testing

Run these commands from the repository root. The project requires Flutter with
Dart `3.11.1` or newer and Java 17 for Android builds.

### Required completion check

Every code change must be verified on an Android device or emulator before it
is considered complete. Run the focused automated tests for the changed area,
then launch the app with Flutter on the target device. Run the relevant
integration test when the change affects a user flow.

```sh
flutter devices
flutter run -d emulator-5554
```

Use the device ID printed by `flutter devices` when it is not `emulator-5554`.
Do not report an Android UI change as verified from analysis or an APK build
alone; the app must be launched through Flutter on the target device.

### Fast checks

These checks do not need an emulator and do not modify app data:

```sh
flutter pub get
flutter analyze
flutter test test/category_repository_test.dart test/item_bloc_test.dart test/location_bloc_test.dart
flutter build apk --debug
```

Run the complete unit and widget suite when changing shared code:

```sh
flutter test --concurrency=1
```

### Android UI flow

Start an Android emulator, then confirm its device ID. The commands below use
the project's usual emulator ID, `emulator-5554`; substitute the ID printed by
`flutter devices` when necessary.

```sh
flutter devices
flutter test integration_test/app_test.dart -d emulator-5554
```

`app_test.dart` is the primary end-to-end regression test. It creates a space,
two flat locations, an item, an inline tag, and an inline category; it then
checks item validation and the suite/profile entry points. Test names include a
timestamp suffix, so repeated runs do not collide with earlier records.

The test writes records to the emulator's Orangze app data. Test names include
a timestamp suffix so repeated UI-flow runs do not collide with earlier
records. Use a dedicated test emulator when a clean state is required.

### Other Android integration tests

```sh
# Adds reusable demonstration data without removing existing records.
flutter test integration_test/seed_demo_data_test.dart -d emulator-5554

# Temporarily replaces app data to test backup import/export, then restores a
# baseline backup in a finally block. Do not interrupt this test.
flutter test integration_test/backup_round_trip_test.dart -d emulator-5554
```

### Failure diagnosis

Run one test at a time so its Flutter output remains readable. For an Android
crash or platform failure, rerun the application with verbose Flutter logs:

```sh
flutter run -d emulator-5554 --verbose
```

If Gradle cannot resolve Android dependencies, retry after confirming network
access and then run the same single test again. Build an APK only when an
artifact is explicitly required:

```sh
flutter build apk --debug
```

## Release

版本来自 `pubspec.yaml`。正式 Android 签名配置仅保存在本机 `android/key.properties`，不要提交。

```sh
flutter build apk --release
flutter build linux --release
```

发布产物放在被 Git 忽略的 `dist/orangze-<version+build>/`，目录和文件名必须包含 `pubspec.yaml` 的完整版本号（例如 `1.1.1+3`）：

```text
android/Orangze-<version+build>-android.apk
linux/Orangze-<version+build>-linux-x64.tar.gz
SHA256SUMS
```

## Android Icon

`dist/orangze_icon.png` is the only approved launcher-icon source. Do not use images from `Downloads`, generated files, or another temporary path. Android launcher resources must remain transparent legacy PNGs. When regenerating `android/app/src/main/res/mipmap-*/ic_launcher.png`, trim only fully transparent outer padding, then scale the visible artwork proportionally to 100% of each target canvas and center it. Do not distort, recolor, add a background, or use an adaptive icon.
