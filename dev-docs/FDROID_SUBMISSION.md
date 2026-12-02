# F-Droid Main Repository Submission Guide (上架 F-Droid 官方主仓指南)

本文档说明如何将 **Wmimo** 提交至 **F-Droid 官方主仓**（[`fdroid/fdroiddata`](https://gitlab.com/fdroid/fdroiddata)），包括本地合规验证与提交流程。

---

## 1. 仓库已完成的合规改造

为了满足 F-Droid **100% 源码可复现构建**与**无自更新/无闭源依赖**要求，本仓库已完成以下配置：

1. **独立 `fdroid` 构建风味（[build.gradle.kts](../android/app/build.gradle.kts) & [fdroid AndroidManifest.xml](../android/app/src/fdroid/AndroidManifest.xml)）**：
   - 新增 `standard` / `fdroid` 产品风味；`fdroid` 风味默认产出未签名 APK（由 F-Droid 服务器统一签名），并禁用 Google 加密依赖元数据块（`dependenciesInfo`）。
   - 自动移除 `REQUEST_INSTALL_PACKAGES` 权限（包括主清单与第三方插件声明的 `<uses-permission-sdk-23>`）。
2. **Dart 层发行渠道隔离（[app_distribution.dart](../lib/app/utils/app_distribution.dart)）**：
   - 构建时传入 `--dart-define=FDROID=true` 会关闭应用内自更新检查、APK 安装调起以及后台远程配置轮询（[auto_update_manager.dart](../lib/app/modules/auto_update_manager.dart)、[remote_config_manager.dart](../lib/app/modules/remote_config_manager.dart)、[version_update_screen.dart](../lib/screens/version_update_screen.dart)）。
3. **纯 Dart FOSS 桩模块替代非纯源码依赖（`third_party/`）**：
   - [flutter_js_fdroid_stub](../third_party/flutter_js_fdroid_stub/pubspec.yaml)：替换依赖 JitPack 预编译 QuickJS `.so` 的 `flutter_js`，保留纯 YAML 覆写能力。
   - [app_installer_fdroid_stub](../third_party/app_installer_fdroid_stub/pubspec.yaml)：替换调用 `REQUEST_INSTALL_PACKAGES` 的 `app_installer`。
4. **源码清理与 Mihomo 从源码编译脚本（`tool/`）**：
   - [prepare_fdroid_source.sh](../tool/prepare_fdroid_source.sh)：注入 FOSS 桩依赖，清理 Git 跟踪的 keystore 与非 Android 预编译文件；支持可选 `--strip-asn` 参数剔除内置 `ASN.mmdb` 以缩小 APK 体积。
   - [build_mihomo_android.sh](../tool/build_mihomo_android.sh)：使用 Android NDK Clang 与 Go 工具链（`CGO_ENABLED=1 GOOS=android -tags with_gvisor`）从上游 `MetaCubeX/mihomo` 源码交叉编译 `libwmimoService.so`。
5. **Fastlane 商店元数据与 F-Droid 构建配方**：
   - 商店元数据：`fastlane/metadata/android/`（含 `en-US`、`zh-CN` 文本、更新日志、图标与 `featureGraphic.png`）。
   - 构建配方模板：[com.wmimo.app.yml](../fdroid/com.wmimo.app.yml)。

---

## 2. 提交前检查清单

1. **补充实机截图（强烈建议）**：
   - 将 2~4 张 Android 真机或模拟器截图放入 `fastlane/metadata/android/en-US/images/phoneScreenshots/`（例如 `1.png`、`2.png`、`3.png`）。
2. **打新版本 Tag**：
   - 在提交所有 F-Droid 改造后发布新的 Git Tag（例如 `v1.4.4.1531`），并同步更新 [com.wmimo.app.yml](../fdroid/com.wmimo.app.yml) 中的 `versionName`、`versionCode`、`commit` 与对应的 `fastlane/metadata/android/*/changelogs/<versionCode>.txt`。
3. **准备内置 Geo 资源说明（供 F-Droid 审核查验）**：
   - `assets/datas/geosite.zip` 与 `assets/datas/geoip.zip` 打包自开源规则集 [`MetaCubeX/meta-rules-dat`](https://github.com/MetaCubeX/meta-rules-dat)；`ASN.mmdb` 为 MaxMind GeoLite2 ASN 免费数据（CC BY-SA 4.0）。如审核对内置数据库二进制有疑问，可在 `prebuild` 阶段启用 `bash tool/prepare_fdroid_source.sh --strip-asn` 或提供在线生成说明。

---

## 3. 使用 F-Droid Server 本地自测（推荐）

在具备 Docker / F-Droid Buildserver、Go 与 Android NDK 的 Linux 环境中验证：

```bash
# 1. Fork 并克隆 fdroiddata
git clone https://gitlab.com/fdroid/fdroiddata.git
cd fdroiddata

# 2. 复制配方模板并对齐最新 release tag
cp /path/to/Wmimo/fdroid/com.wmimo.app.yml metadata/com.wmimo.app.yml

# 3. 格式检查、扫描与本地构建测试
fdroid lint com.wmimo.app
fdroid readmeta
fdroid build -v -l com.wmimo.app
fdroid scanner com.wmimo.app
```

> 确保 `fdroiddata` 的 `srclibs` 仓库已包含配方中指定的 `flutter`、`go` 与 `mihomo` tag/版本；若官方 `fdroiddata` 使用全局固定的 Go/Flutter tag 名称，请按官方 `srclibs/` 目录中最新可用版本微调 `fdroid/com.wmimo.app.yml`。

---

## 4. 向官方提交 Merge Request

1. 将本地验证通过的 `metadata/com.wmimo.app.yml` 推送到自己 Fork 的 `fdroid/fdroiddata` 分支。
2. 在 GitLab 向 `fdroid/fdroiddata` `master` 分支发起 Merge Request，确保 GitLab CI 中的 `lint`、`scanner` 与构建检查全部通过。
3. 在 MR 描述中附上：
   - 本仓库构建架构说明：`Flutter UI` + `MetaCubeX/mihomo`（`libwmimoService.so`，从源码交叉编译，使用 Android NDK Clang）。
   - 解释 `third_party/*_fdroid_stub` 仅用于 F-Droid 纯源码风味剔除 QuickJS JitPack 二进制依赖与自更新安装器。
