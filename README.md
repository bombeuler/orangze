# Orangze

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Linux%20%7C%20Windows-3DDC84)](#下载与安装)

**Orangze** 是一款纯本地、离线的个人物品收纳与定位助手，基于 **Flutter + Hive + flutter_bloc + go_router** 构建。帮助你按「空间 → 位置 → 物品」清晰记录每件东西放在哪、还剩多少、什么时候过期，以及每天出门要带什么。

## 核心特性

- **聚焦式首页仪表盘**：顶部直达全局搜索、自动折叠的「今日聚焦」（今日携带装包进度 + 临期/过期预警）、常用物品横滑条、空间卡片与一键 `+ 添加物品`。
- **空间双视图浏览**：进入任意空间后支持在 **按分类** 与 **按位置** 之间一键切换，可视化网格卡片直接钻取到具体抽屉/收纳箱，且在该位置下新增物品自动预填当前位置。
- **高效录入与库存管理**：
  - 支持 **保存并继续** 连续录入同一位置/分类的多件物品，照片草稿自动隔离不串图；
  - 支持将消耗品数量降至 `0`（自动进入「缺货」态），详情页内置 `- / +` 步进器、一键移动位置、快速设提醒、复制物品与加入今日携带。
- **每日出门打包清单**：从套装库或物品库组合每日背包，提供实时装包进度条、逐项勾选打卡、一键 **复制昨日清单** 与 **重置勾选**，并以左滑 / 菜单移除防误删。
- **高效检索与快捷筛选**：物品页内置「常用 / 临期 / 已过期 / 缺货 / 无图」快捷筛选，所有列表清晰展示完整 `空间 > 位置` 路径，无图物品自动生成柔和色块首字卡片。
- **多身份与个性化**：支持多个独立身份（如个人 / 家人 / 办公）隔离物品与套装，每个身份可单独配置头像、8 套 Material 3 配色主题与列表/网格视图，支持中英文切换。
- **纯本地离线 & 跨端备份互通**：全部数据与照片保存在本地 Hive 数据库（桌面端独立存放于 `Documents/orangze/` 子目录），不依赖云端账号；支持一键导出/导入包含数据与全部图片的 `.orangze` 完整备份包（Android / Linux / Windows 互通）。

## 界面预览

| 首页仪表盘 | 空间 · 按位置视图 | 物品详情与快捷操作 | 每日出门打包清单 | 物品搜索与快捷筛选 |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/home_dashboard.png" width="180" alt="首页仪表盘" /> | <img src="docs/screenshots/space_locations.png" width="180" alt="空间按位置视图" /> | <img src="docs/screenshots/item_detail.png" width="180" alt="物品详情" /> | <img src="docs/screenshots/daily_packing.png" width="180" alt="每日打包清单" /> | <img src="docs/screenshots/items_search.png" width="180" alt="物品快捷筛选" /> |

## 下载与安装

前往 GitHub **Releases** 下载对应平台的安装包（桌面端数据默认保存在 `Documents/orangze/`）：

- **Android**：
  - 现代 64 位手机推荐下载 `Orangze-<version>-android-arm64-v8a.apk`（约 21 MB）；
  - 兼容全部架构请下载 `Orangze-<version>-android-universal.apk`。
- **Linux（x86_64）**：
  - **Arch Linux / Manjaro / EndeavourOS**：下载 `.pkg.tar.zst` 后执行 `sudo pacman -U Orangze-<version>-linux-x86_64.pkg.tar.zst`（仓库也提供 [packaging/linux/arch/PKGBUILD](packaging/linux/arch/PKGBUILD)）；
  - **Debian / Ubuntu / Mint**：`sudo apt install ./Orangze-<version>-linux-x86_64.deb`；
  - **Fedora / RHEL / openSUSE**：`sudo dnf install ./Orangze-<version>-linux-x86_64.rpm`；
  - **通用免安装**：下载 `.AppImage` 赋予执行权限 `chmod +x Orangze-<version>-linux-x86_64.AppImage` 后直接运行（或下载 `.tar.gz` 解压运行）。
- **Windows（x64）**：
  - 安装版：下载 `Orangze-<version>-windows-x64.msi` 双击安装（自动创建开始菜单快捷方式并支持覆盖升级）；
  - 便携版：下载 `Orangze-<version>-windows-x64.zip` 解压后运行 `orangze.exe`。

## 技术栈

- **框架**：Flutter（Material 3，Dart `>= 3.11.1`）
- **状态管理**：`flutter_bloc` / `bloc`
- **本地存储**：`hive` / `hive_flutter`
- **路由**：`go_router`
- **文件与打包**：`file_picker`、`image_picker`、`archive`、`saver_gallery`

## 本地运行与构建

### 环境要求

- Flutter SDK（Dart `3.11.1` 及以上）
- Android 构建需要 JDK 17 与 Android SDK；Linux 构建需要 `clang`、`cmake`、`ninja`、`gtk3`

### 开发运行与测试

```sh
flutter pub get

# 正常启动（或指定 -d linux / -d windows）
flutter run

# 使用内置演示数据启动（便于预览界面）
flutter run -t lib/demo_seed.dart

# 静态分析与单元测试
flutter analyze
flutter test --concurrency=1
```

### Android Release 打包

1. 将 [android/key.properties.example](android/key.properties.example) 复制为 `android/key.properties` 并填入本地签名 keystore 信息（该文件已被 `.gitignore` 忽略，请勿提交）。
2. 执行打包命令：

```sh
# 仅打现代 Android 手机常用的 arm64-v8a 瘦身包（约 21 MB）
flutter build apk --release --split-per-abi --target-platform android-arm64

# 通用包（包含全部 ABI）
flutter build apk --release
```

### 自动多端发版（GitHub Actions）

仓库内置了仅在推送 `v*` tag（或手动触发）时运行的 [.github/workflows/release.yml](.github/workflows/release.yml)，会自动跑完单元测试并打包发布 Linux（Arch `.pkg.tar.zst` / `.deb` / `.rpm` / `.AppImage` / `.tar.gz`）和 Windows（`.msi` 安装包 + `.zip` 便携包）到 GitHub Releases。

如需同时在 CI 中自动签名构建 Android APK，请在 GitHub 仓库 `Settings -> Secrets and variables -> Actions` 中配置以下 4 个可选 Secret（未配置时自动跳过 Android 构建，不影响桌面端发版）：

- `ANDROID_KEYSTORE_BASE64`：本机 `.jks` 文件的 Base64 编码（`base64 -w0 your.jks`）
- `ANDROID_KEYSTORE_PASSWORD`：Keystore 密码
- `ANDROID_KEY_PASSWORD`：Key 密码
- `ANDROID_KEY_ALIAS`：Key Alias

## 更多文档

- [CHANGELOG.md](CHANGELOG.md) — 版本更新记录
- [CONTRIBUTING.md](CONTRIBUTING.md) — 代码结构、Hive 兼容规范与测试要求

## 开源协议

本项目采用 [GNU General Public License v3.0 (GPL-3.0)](LICENSE) 协议开源。你可以自由使用、学习和修改本软件，但任何修改或衍生版本在分发时也必须以 GPL-3.0 协议开源并保留原作者版权声明。
