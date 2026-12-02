# Linux 原生实现深度解析

## 1. 模块定位与边界

Linux 原生层覆盖 GTK3 C++ 宿主壳、X11/Wayland 桌面集成、Linux Capabilities / PolicyKit（`pkexec`）无密码 TUN 提权、多桌面环境系统代理配置、XDG 自启动以及面向主流发行版的全格式打包流水线：

- **GTK3 原生壳与单实例协调（`linux/`）**：`MyApplication`（继承 `GtkApplication`）刻意使用 `G_APPLICATION_NON_UNIQUE` 标志位以允许 `xdg-open` 启动新进程传递 Deep Link，再交由 Dart 侧 `FlutterSingleInstance`（基于稳定锁标识 `com.wmimo.app`）合并参数并退出副本进程。
- **Capabilities + PolicyKit 提权模型**：与 macOS 的 SUID 不同，Linux 优先采用更细粒度的 POSIX Capabilities（`cap_net_admin,cap_net_bind_service=+ep`），配合自定义 PolicyKit 策略文件 `com.wmimo.policy` 通过 `pkexec` 弹出原生图形化认证框授权。
- **跨桌面系统代理编排**：同时支持 GNOME（`gsettings`）、KDE Plasma 5/6（`kwriteconfig5`/`kwriteconfig6` + `qdbus` 重载 `kioslaverc`）以及 `systemd --user` 会话环境变量注入（`http_proxy` / `https_proxy` / `all_proxy`）。
- **5 种发行版格式打包**：通过 `tool/package_linux.sh` 与 GitHub Actions（`x64` + `arm64` 双架构 Runner）统一构建 `.tar.gz`（便携 + `install.sh`）、`.deb`、`.rpm`、`.pkg.tar.zst`（Arch/Manjaro）及 `.AppImage`，并配套独立 AUR `PKGBUILD`。

> **边界说明**：Linux 桌面环境碎片化严重（X11 / Wayland、GNOME / KDE / XFCE / Sway 等），托盘组件（`libayatana-appindicator3`）在不同桌面上的行为差异需要在 Dart 层做平台特化规避；若使用 AppImage 打包运行，由于只读 FUSE 挂载特性，Capabilities 授权需配合固定路径或系统安装包方式处理。

---

## 2. 架构与核心交互流程

```mermaid
flowchart TD
    Dart["Flutter Dart 层 (main.dart / DesktopAutoStartManager / VPNService)"]
    Gtk["linux/my_application.cc (GtkApplication, G_APPLICATION_NON_UNIQUE)"]
    SingleInst["FlutterSingleInstance (Dart 侧锁文件 + focus 转发)"]
    Core["wmimoService (与主程序同级或 APPDIR/usr/bin)"]
    Polkit["pkexec + com.wmimo.policy (setcap cap_net_admin,cap_net_bind_service=+ep)"]
    SysProxy["系统代理: gsettings / kwriteconfig(5|6) / systemctl --user"]
    XDG["$XDG_CONFIG_HOME/autostart/com.wmimo.app.desktop"]
    PkgUpd["VersionUpdateScreen (pkexec pacman/rpm/dpkg 升级)"]

    Gtk -->|"传递 argv 至 Dart"| Dart
    Dart <--> SingleInst
    Dart -->|"getcap / stat 校验权限"| Core
    Dart -->|"未授权时调起"| Polkit --> Core
    Dart -->|"设置/清除代理"| SysProxy
    Dart -->|"管理自启 (含 APPIMAGE 路径解析)"| XDG
    Dart -->|"包管理器静默升级"| PkgUpd
```

### Linux TUN 模式 Capabilities 授权与包安装生命周期

```mermaid
sequenceDiagram
    participant User as 用户 / 包管理器
    participant Pkg as deb / rpm / pacman postinst
    participant UI as HomeScreenWidgets (Dart)
    participant Svc as FlutterVpnService
    participant Polkit as pkexec (com.wmimo.policy)
    participant Core as wmimoService

    alt 通过系统包安装 (deb / rpm / pacman)
        Pkg->>Core: chmod 755 & setcap cap_net_admin,cap_net_bind_service=+ep
    else 便携版 / 未预置 Capabilities 首次开启 TUN
        User->>UI: 点击连接 (TUN 已开启)
        UI->>Svc: isServiceAuthorized(servicePath)
        Svc->>Core: getcap 检查 cap_net_admin (回退 stat 检查 4755)
        alt 未授权
            UI->>Svc: authorizeService(servicePath, "")
            Svc->>Polkit: pkexec setcap cap_net_admin,cap_net_bind_service=+ep <path>
            Polkit-->>User: 弹出系统 PolicyKit 图形认证窗口
            User-->>Polkit: 输入密码确认
            alt pkexec 不可用或取消
                UI-->>User: 弹出应用内密码框 -> sudo -S -k setcap / chown+chmod +sx
            end
        end
    end
    UI->>Svc: Process.start(wmimoService)
    Core->>Core: 无需完整 root UID，凭 CAP_NET_ADMIN 创建 TUN 接口
```

---

## 3. 核心源码文件映射表

| 文件路径 | 职责与模块说明 |
| :--- | :--- |
| [linux/CMakeLists.txt](../../../linux/CMakeLists.txt) | Linux CMake 构建：`BINARY_NAME="wmimo"`、`APPLICATION_ID="com.wmimo.app"`、`RPATH="$ORIGIN/lib"`、安装 `wmimo.desktop` 与嵌入 `wmimoService` |
| [linux/main.cc](../../../linux/main.cc) | GTK 程序入口：`my_application_new()` + `g_application_run` |
| [linux/my_application.cc](../../../linux/my_application.cc) | `MyApplication` 实现：初始化 `400x740` 窗口、设置 `wmimo` 图标名与 `G_APPLICATION_NON_UNIQUE` |
| [linux/my_application.h](../../../linux/my_application.h) | `MyApplication` GObject 类型声明 |
| [linux/packaging/com.wmimo.policy](../../../linux/packaging/com.wmimo.policy) | PolicyKit 规则（Action ID: `com.wmimo.setcap`），允许 `pkexec` 以图形界面方式执行 `/usr/sbin/setcap` |
| [linux/packaging/wmimo.desktop](../../../linux/packaging/wmimo.desktop) | 标准 Desktop Entry，注册 `x-scheme-handler/wmimo` 与 `x-scheme-handler/clash` 协议关联 |
| [linux/packaging/arch/PKGBUILD](../../../linux/packaging/arch/PKGBUILD) | Arch Linux AUR 打包配方（`wmimo-bin`）：安装至 `/opt/wmimo`、链接 `/usr/bin/wmimo` 与桌面快捷方式 |
| [linux/packaging/arch/wmimo.install](../../../linux/packaging/arch/wmimo.install) | Arch Pacman 安装/升级钩子（`post_install` / `post_upgrade`）：赋予 `wmimoService` `cap_net_admin,cap_net_bind_service=+ep` |
| [linux/packaging/deb/make_config.yaml](../../../linux/packaging/deb/make_config.yaml) | Deb 打包元数据配置（声明 `libgtk-3-0`、`libayatana-appindicator3-1`、`libkeybinder-3.0-0`、`libsecret-1-0`） |
| [linux/packaging/rpm/make_config.yaml](../../../linux/packaging/rpm/make_config.yaml) | RPM 打包元数据配置 |
| [linux/packaging/appimage/make_config.yaml](../../../linux/packaging/appimage/make_config.yaml) | AppImage 打包元数据配置 |
| [tool/package_linux.sh](../../../tool/package_linux.sh) | Linux 全格式打包脚本：生成 `.tar.gz`、`.deb`、`.rpm`、`.pkg.tar.zst` 与 `.AppImage` |
| [.github/workflows/release.yml](../../../.github/workflows/release.yml) | CI/CD 流水线：`build-linux`（`ubuntu-latest`）与 `build-linux-arm64`（`ubuntu-24.04-arm`）自动化构建发布 |
| [desktop_autostart_manager.dart](../../../lib/app/utils/desktop_autostart_manager.dart) | `DesktopAutoStartManager`：XDG `.desktop` 自启动管理、`APPIMAGE` 路径识别与 FreeDesktop `Exec` 引号转义 |
| [vpn_service.dart](../../../third_party/libclash_vpn_service/lib/vpn_service.dart) | `FlutterVpnService`：`getcap`/`pkexec`/`sudo` 提权、GNOME/KDE/systemd 系统代理设置与 `APPDIR` 核心查找 |
| [version_update_screen.dart](../../../lib/screens/version_update_screen.dart) | Linux 应用内安装包更新：通过 `pkexec`（回退 `sudo -S`）调用 `pacman -U`、`rpm -Uvh` 或 `dpkg -i` |
| [main.dart](../../../lib/main.dart) | `WMIMO_ROTATE_180` 兼容、`FlutterSingleInstance` 5 次重试、Linux 托盘重建与提示规避 |

---

## 4. 关键实现细节解析

### 4.1 GTK3 宿主、单实例锁与托盘适配

1. **`G_APPLICATION_NON_UNIQUE` 与单实例协作（`my_application.cc` & `main.dart`）**：
   - `my_application_new()` 在创建 `GtkApplication` 时传入 `"flags", G_APPLICATION_NON_UNIQUE`。这样当用户在浏览器点击 `wmimo://` 或 `clash://` 触发 `xdg-open` 时，系统能正常派生新进程把 URL 参数送入 Dart `main(args)`。
   - 随后 Dart 侧 `_ensureSingleInstanceOrExit()` 以稳定的 `FlutterSingleInstance.processName = AppUtils.getId()`（即 `com.wmimo.app`）检测是否已有主实例运行。之所以在 Linux 上设定 `maxRetries: 5`（间隔 `250ms`），是因为不同启动方式（如 `xdg-open` 或 AppImage）可能导致进程名或锁文件握手存在短暂竞态；若检测到已有实例，则通过 `singleInstance.focus({"args": processArgs})` 把 URI 转发给主实例后 `exit(0)`。
2. **CMake 构建与编译器兼容（`linux/CMakeLists.txt`）**：
   - 全局配置 `add_compile_options(-Wno-error -Wno-deprecated-declarations)` 与 `CMAKE_INSTALL_RPATH "$ORIGIN/lib"`，既兼容 Ubuntu 24.04 新版 Clang/GCC 对部分老旧 GTK 插件的废弃 API 警告，也保证打包后的 `wmimo` 可直接定位同级 `lib/` 下的 `libflutter_linux_gtk.so` 与插件动态库。
   - 若仓库存在 `bind/linux/core/wmimoService`，CMake 安装阶段会自动将其拷贝至 `bundle/` 根目录。
3. **Linux 托盘行为特化（`lib/main.dart`）**：
   - `libayatana-appindicator3` 在 Linux 下直接更新菜单或图标有时无法立即刷新状态，因此 `_setTray()` 在 `Platform.isLinux` 时会先执行 `trayManager.destroy()` 再重建图标与菜单。
   - 由于 AppIndicator 协议不支持原生 `setToolTip` 与客户端主动 `popUpContextMenu`，`lib/main.dart` 在 Linux 上显式跳过这两个调用，避免插件抛出异常或阻塞主线程。
   - 额外保留了 `WMIMO_ROTATE_180=1` 环境变量开关（`linuxRotate180Fix`），用于兼容部分嵌入式/掌机或特殊显卡驱动的画面倒置问题。

### 4.2 `pkexec` + PolicyKit 与 `setcap` 权限体系

1. **Capabilities 检测（`FlutterVpnService.isServiceAuthorized`）**：
   - 优先调用 `getcap <path>`，检测输出是否包含 `cap_net_admin`；
   - 回退执行 `stat -c '%u %a' <path>`，兼容以 SUID root（`uid == 0` 且权限以 `4` 开头如 `4755`）授权的场景。
2. **多级提权链路（`FlutterVpnService.authorizeService`）**：
   - **第一优先级（图形化 PolicyKit）**：执行 `pkexec setcap cap_net_admin,cap_net_bind_service=+ep <path>`。打包安装时，`linux/packaging/com.wmimo.policy` 会被部署到 `/usr/share/polkit-1/actions/com.wmimo.policy`，声明 `<action id="com.wmimo.setcap">`、`<annotate key="org.freedesktop.policykit.exec.path">/usr/sbin/setcap</annotate>` 与 `allow_gui=true`，从而在桌面环境弹出美观的原生授权对话框并支持 `auth_admin_keep` 短时缓存。
   - **第二优先级（`sudo -S` 管道提权）**：若环境未安装 `pkexec` 或调用失败，UI 弹出密码框后通过 `_runWithSudo` 执行 `sudo -S -k setcap ...`；若目标文件系统不支持 Capabilities，则兜底执行 `chown root:root` + `chmod +sx`。
3. **系统包内置安装钩子**：
   - `.deb`（`DEBIAN/postinst`）、`.rpm`/`.pkg.tar.zst`（`--after-install`）及 AUR `wmimo.install`（`post_install` / `post_upgrade`）都会在包安装完成后自动对 `/opt/wmimo/wmimoService` 执行 `chmod 755` 与 `setcap cap_net_admin,cap_net_bind_service=+ep`。

### 4.3 XDG Autostart 实现与 AppImage 路径解析

`DesktopAutoStartManager`（[desktop_autostart_manager.dart](../../../lib/app/utils/desktop_autostart_manager.dart)）严格遵循 FreeDesktop Desktop Entry 与 XDG Autostart 规范：

1. **目录与真实可执行路径解析**：
   - 遵循 `$XDG_CONFIG_HOME/autostart`（仅当其为绝对路径时），否则回退到 `~/.config/autostart`，规范文件名为 `com.wmimo.app.desktop`（同时清理 `wmimo.desktop`、`Wmimo.desktop` 等旧版文件）。
   - **AppImage 关键处理**：AppImage 运行时 `Platform.resolvedExecutable` 指向的是每次启动随机挂载的 `/tmp/.mount_WmimoXXXXXX/usr/bin/wmimo`，写入自启文件会在重启后失效。因此 `resolveLinuxExecutablePath()` 优先检查环境变量 `Platform.environment['APPIMAGE']`，若存在则写入宿主机上真实的 `.AppImage` 文件绝对路径。
2. **FreeDesktop `Exec` 转义与校验**：
   - `quoteDesktopExecArg()` 按规范将 `%` 转义为 `%%`，对包含空格、引号、`$`、`\` 等特殊字符的路径进行双引号包裹与反斜杠转义；仅当路径无空白且不含 `%` 时输出 `TryExec=` 字段。
   - 生成文件包含 `StartupWMClass=wmimo`、`X-GNOME-Autostart-enabled=true`、`X-GNOME-Autostart-Delay=3` 与 `X-KDE-autostart-after=panel`（确保托盘宿主面板就绪后再拉起应用）。
   - `isLinuxDesktopContentEnabled()` 完整解析 `[Desktop Entry]` 段落，校验 `Hidden != true`、`X-GNOME-Autostart-enabled != false` 且 `Exec` 指向的可执行文件在磁盘上真实存在。

### 4.4 跨桌面环境系统代理与全格式打包

1. **三合一系统代理设置（`vpn_service.dart`）**：
   - **GNOME / GTK 系**：`gsettings set org.gnome.system.proxy`（`mode='manual'`，配置 `http`/`https`/`socks` 主机端口及 `ignore-hosts`）。
   - **KDE Plasma 5 / 6**：自动探测 `kwriteconfig6` / `kwriteconfig5` 修改 `kioslaverc` 的 `[Proxy Settings]`，并通过 `qdbus6` / `qdbus` 调用 `org.kde.kded6` / `org.kde.kded5` 的 `reparseConfiguration` 实时生效。
   - **systemd 用户会话**：调用 `systemctl --user import-environment`（关闭时 `unset-environment`）同步 `http_proxy`、`https_proxy`、`all_proxy`、`no_proxy` 及大写变体，确保新打开的终端及 CLI 工具可自动继承代理。
2. **打包矩阵（`tool/package_linux.sh` & `.github/workflows/release.yml`）**：
   - 支持 `x64`（`amd64`/`x86_64`）与 `arm64`（`aarch64`）双架构构建，单次脚本产出 5 种制品：
     1. **`.tar.gz` 便携包**：内含 `install.sh`（创建 `~/.local/bin/wmimo` 软链、`~/.local/share/applications/wmimo.desktop` 并尝试 `pkexec setcap`）。
     2. **`.deb`**：通过 `dpkg-deb --build` 打包，安装于 `/opt/wmimo`，声明 `libgtk-3-0`、`libayatana-appindicator3-1`、`libkeybinder-3.0-0`、`libsecret-1-0`、`libcap2-bin` 依赖并附带 `postinst` 自动授权脚本。
     3. **`.rpm`**：通过 `fpm -s dir -t rpm` 生成。
     4. **`.pkg.tar.zst`**：通过 `fpm -s dir -t pacman` + `bsdtar` 生成（仓库另在 `linux/packaging/arch/` 维护供 AUR 使用的 `PKGBUILD` 与 `wmimo.install`）。
     5. **`.AppImage`**：组装 `AppDir` 与 `AppRun`（设置 `LD_LIBRARY_PATH`、`PATH`），调用 `appimagetool` 打包（`--no-appstream`）；运行阶段 `FlutterVpnService._resolveCorePath()` 会自动优先探测 `${APPDIR}/usr/bin/wmimoService`。

---

## 5. 跨平台注意点、常见坑点与调试命令

### 常见坑点
1. **AppImage 内嵌 `wmimoService` 无法持久化 `setcap`**：
   - AppImage 是只读 SquashFS 映像，挂载在 `/tmp/.mount_*` 下，因此 `setcap` 无法直接写入映像内部二进制。若用户使用 AppImage 并需要开启 TUN 模式，建议将核心提取至可写目录或改用 `.deb` / `.rpm` / AUR 包安装（或直接从应用支持目录 `ApplicationSupport/core/wmimoService` 运行并授权）。
2. **Wayland 下部分插件与托盘兼容性**：
   - 在纯 Wayland 会话（如 GNOME 45+ / KDE 6）下，需系统安装 `libayatana-appindicator3-1` 及对应 GNOME Shell 托盘扩展（AppIndicator），否则系统托盘图标不会显示；全局快捷键依赖 `libkeybinder3`（主要面向 X11 / XWayland）。
3. **Ubuntu 24.04+ 构建 `libfuse2` 差异**：
   - `.github/workflows/release.yml` 同时兼容 `libfuse2` 与 Ubuntu 24.04 更名后的 `libfuse2t64`（`sudo apt-get install -y libfuse2 || sudo apt-get install -y libfuse2t64`），本地跑 `appimagetool` 时如遇 FUSE 缺失可设置 `APPIMAGE_EXTRACT_AND_RUN=1`。
4. **应用内自更新格式识别（`version_update_screen.dart`）**：
   - 应用内升级依据扩展名或系统包管理器自动选择 `pacman -U --noconfirm`、`rpm -Uvh --replacepkgs` 或 `dpkg -i`，并通过 `pkexec` 提权执行。在无 `pkexec` 的极简桌面环境中会回退至密码弹窗 + `sudo -S`。

### 调试与验证命令

```bash
# 1. 下载 Linux x64/ARM64 Mihomo 核心
dart run tool/download_all_cores.dart

# 2. 编译 Linux Release 并执行 5 格式全量打包
flutter build linux --release
bash tool/package_linux.sh

# 3. 检查 wmimoService 的 Linux Capabilities 授权状态
getcap /opt/wmimo/wmimoService
# 预期输出: /opt/wmimo/wmimoService cap_net_bind_service,cap_net_admin=ep

# 4. 手动测试 PolicyKit + pkexec 授权流程
pkexec setcap cap_net_admin,cap_net_bind_service=+ep /opt/wmimo/wmimoService

# 5. 检查 XDG 自启动文件与 GNOME/systemd 代理状态
cat "${XDG_CONFIG_HOME:-$HOME/.config}/autostart/com.wmimo.app.desktop"
gsettings get org.gnome.system.proxy mode
systemctl --user show-environment | grep -i proxy
```
