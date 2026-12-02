<div align="center">

[**简体中文**](README.zh-CN.md) | [**English**](README.md) | [**繁體中文**](README.zh-TW.md) | [**日本語**](README.ja.md) | [**한국어**](README.ko.md) | [**Русский**](README.ru.md) | [**Español**](README.es.md) | [**Deutsch**](README.de.md) | [**العربية**](README.ar.md) | [**فارسی**](README.fa.md)

</div>

---

<div align="center">
  <img src="assets/images/app_icon_256.png" width="96" height="96" alt="Wmimo Logo" />
  <h1>Wmimo</h1>
  <p><strong>次世代クロスプラットフォーム Clash / Mihomo GUI プロキシクライアント</strong></p>
  <p>Flutter と Mihomo コア (v1.19.34) により構築。テレメトリゼロの完全ローカル動作に加え、マルチホップチェーン、並列ネットワーク診断、リアルタイム波形速度測定を搭載。</p>

  <p>
    <a href="https://github.com/aimy1/Wmimo/stargazers"><img src="https://img.shields.io/github/stars/aimy1/Wmimo?color=F59E0B&label=Stars&logo=github&style=flat-square" alt="Stars" /></a>
    <a href="https://github.com/aimy1/Wmimo/releases"><img src="https://img.shields.io/github/v/release/aimy1/Wmimo?color=00BCDF&label=Release&logo=github&style=flat-square" alt="Release" /></a>
    <a href="https://github.com/aimy1/Wmimo/actions/workflows/release.yml"><img src="https://img.shields.io/github/actions/workflow/status/aimy1/Wmimo/release.yml?style=flat-square&logo=githubactions&label=Build&color=2ea44f" alt="CI Build" /></a>
    <a href="https://github.com/aimy1/Wmimo/releases"><img src="https://img.shields.io/github/downloads/aimy1/Wmimo/total?color=7952d2&style=flat-square&label=Downloads" alt="Downloads" /></a>
    <a href="https://github.com/MetaCubeX/mihomo"><img src="https://img.shields.io/badge/Mihomo-v1.19.34-FF6B6B?style=flat-square" alt="Mihomo" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-green?style=flat-square" alt="License" /></a>
    <a href="https://t.me/wmimoapp"><img src="https://img.shields.io/badge/Telegram-%40wmimoapp-2CA5E0?style=flat-square&logo=telegram&logoColor=white" alt="Telegram" /></a>
  </p>

  <p>
    <a href="https://github.com/aimy1/Wmimo/releases"><b>ダウンロード</b></a> ·
    <a href="#sec-platforms"><b>対応OS</b></a> ·
    <a href="#sec-features"><b>主要機能</b></a> ·
    <a href="#sec-quickstart"><b>クイックスタート</b></a> ·
    <a href="#sec-build"><b>ビルド</b></a> ·
    <a href="#sec-security"><b>セキュリティ</b></a> ·
    <a href="#sec-community"><b>コミュニティ</b></a>
  </p>
</div>

| ライトモード | ダークモード |
| :---: | :---: |
| <img src="docs/preview_light.png" alt="Wmimo Light Theme" width="360" /> | <img src="docs/preview_dark.png" alt="Wmimo Dark Theme" width="360" /> |

<p align="center"><sub><em>18px マイクロカードUI · ベジェ曲線トラフィックモニター · TUN / システムプロキシ両対応 · ホームカードカスタマイズ</em></sub></p>

---

<a id="sec-platforms"></a>

## 対応プラットフォームと配布パッケージ

| OS | アーキテクチャ | 配布形式 | 主なプラットフォーム機能 |
| :--- | :--- | :--- | :--- |
| **Windows** | `x64`, `arm64` | インストーラー (`.exe`)、ポータブル (`.zip`) | 権限不要のシステムプロキシ、WHQL 署名 Wintun TUN、UWP ループバック免除、トレイ速度表示、グローバルホットキー |
| **macOS** | `Universal` (`arm64` + `x64`) | `.dmg`、ポータブル (`.zip`) | 安全な特権ヘルパー/TUN、メニューバー適応アイコン、iCloud Drive 同期、グローバルホットキー |
| **Linux** | `x64`, `arm64` | `.deb`, `.rpm`, `.AppImage`, Arch `PKGBUILD` (`wmimo-bin`), `.tar.gz` | `setcap` / サービス権限 TUN、システムプロキシ、GTK3 デスクトップ統合、グローバルホットキー |
| **Android** | `arm64-v8a`, `armeabi-v7a`, `x86_64` | ABI 分割 APK・ユニバーサル `.apk`（`standard` GitHub Release / `fdroid` F-Droid・IzzyOnDroid 純ソース FOSS フレーバー対応） | 無停止アプリ別プロキシホットスワップ、バッテリー最適化除外チェック、クイック設定タイル、フォアグラウンド通知、ネイティブホーム画面ウィジェット |
| **iOS** | `arm64` | 未署名 `.ipa`（TrollStore / サイドロード） | Network Extension VPN トンネル、コントロールセンター クイックトグル、ホーム画面ウィジェット、iCloud 同期（[Apple 開発ガイド](dev-docs/APPLE_DEVELOPMENT.md)参照） |

> 公式バイナリは [GitHub Releases](https://github.com/aimy1/Wmimo/releases) から入手し、[SECURITY.md](SECURITY.md) の APK SHA-256 フィンガープリントで検証できます。

---

<a id="sec-features"></a>

## 主要機能一覧

| モジュール | 概要 |
| :--- | :--- |
| **Mihomo コア (`v1.19.34`)** | SS / VMess / VLESS Reality / Trojan / Hysteria 1/2 / TUIC v5 / WireGuard / SSH • Isolate 並列 YAML 解析（5,000 ノード ~163 ms） |
| **マルチホップチェーン `[Beta]`** | **`dialer-proxy`** ベースで任意の中継ホップを構成可能（ドラッグ並替・重複検証・`chain_proxies.json` 永続化） |
| **アプリ別プロキシ (Android)** | 空ホワイトリストの通信漏れ防止、コア再起動なしのホットスワップ、Launcher 連携＆プリセット |
| **ネットワーク診断 (`NetCheck`)** | 2段階5ステップ並列診断（仮想 TUN 除外、DNS/Fake-IP 判定、ポート・プロキシ整合、出口 204 テスト）+ ドメイン調査 + ワンクリック修復 |
| **速度測定 (`SpeedTest`)** | マルチストリーム計測、安定 Ping/Jitter、リアルタイム送受信波形グラフ、用途別評価（ゲーム/8K/通話）、CDN 遅延一括測定 |
| **バックアップと同期** | WebDAV / iCloud Drive / ZIP インポート・エクスポート（`chain_proxies.json` 含む一時展開検証 & Zip-Slip 防御） |
| **UI・テレメトリ監視** | ライト/ダーク両テーマ、ホームカード管理、デスクトップ左サイドバー常駐リアルタイム通信量カード（`SidebarTrafficCard`）、新 2 ステップ初回オンボーディング、モダンでミニマルな寄付ページ、画面自動回転デフォルト有効、IP・ISP プライバシーマスク表示 |
| **プライバシー＆10言語対応** | 広告・追跡 SDK ゼロ、**10言語 × 998 キー（100%一致）**（`Deutsch` 含む）、10言語プライバシーポリシー＆利用規約（`assets/txts/`）搭載 |

---

<a id="sec-quickstart"></a>

## クイックスタート

1. **ダウンロード**: [GitHub Releases](https://github.com/aimy1/Wmimo/releases) から OS 用パッケージを入手。
2. **プロファイル追加**: 「サブスクリプション」で URL またはローカル YAML をインポート。
3. **接続**: ホーム画面のスイッチをオンにして通信を開始します。

<details>
<summary><b>プラットフォーム別のヒント (Windows / Android / macOS・Linux / iOS)</b></summary>

- **Windows**: 通常は権限不要のシステムプロキシ、TUN モードは管理者として実行してください。`portable` フォルダでポータブル動作に対応。
- **Android**: バッテリー最適化の除外設定を推奨。アプリ別プロキシは接続中も即時反映されます。
- **iOS**: 未署名 `.ipa` で配布（詳細は [dev-docs/APPLE_DEVELOPMENT.md](dev-docs/APPLE_DEVELOPMENT.md)）。

</details>

---

<a id="sec-build"></a>

## ソースからビルド

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (`>= 3.35.0`) & [Dart SDK](https://dart.dev/get-dart) (`>= 3.12.2`)
- 各 OS ビルドツール (VS 2022 C++ / Xcode / GTK3 & CMake / Android SDK)

```bash
git clone https://github.com/aimy1/Wmimo.git && cd Wmimo
flutter pub get && dart run slang
dart run tool/download_all_cores.dart
flutter run
# Release (Desktop): flutter build {windows|macos|linux} --release
# Release (Android): flutter build apk --flavor standard --release
# F-Droid (FOSS):    flutter build apk --flavor fdroid --dart-define=FDROID=true --release
```

- **開発者ドキュメントハブ**: [dev-docs/DEVELOPMENT.md](dev-docs/DEVELOPMENT.md)（ゼロからの構築チュートリアル 8 編 ＋ 全モジュール詳細実装ガイド 26 編）
- **F-Droid ビルド＆提出ガイド**: [dev-docs/FDROID_SUBMISSION.md](dev-docs/FDROID_SUBMISSION.md)

---

## ベンチマークと品質検証

- **サブスクリプション解析**: `~30,670 ノード/秒`（5,000 ノードを ~163 ms でバックグラウンド解析）。
- **多言語カバレッジ**: **10/10 言語 × 998 キー = 100.0% カバレッジ** ＋ 10言語プライバシーポリシー（`assets/txts/`）（[dev-docs/BENCHMARKS.md](dev-docs/BENCHMARKS.md)）。
- **静的解析・ローカル検証**: `flutter analyze lib test third_party/libclash_vpn_service`、`flutter test` を実行。

詳細手順: [dev-docs/BENCHMARKS.md](dev-docs/BENCHMARKS.md)

---

## Star 推移グラフ

[![Star History Chart](https://api.star-history.com/svg?repos=aimy1/Wmimo&type=Date)](https://star-history.com/#aimy1/Wmimo&Date)

---

<a id="sec-security"></a>

## セキュリティ・プライバシー・ライセンス

- **データ収集ゼロ**: [assets/txts/privacy_policy_ja.txt](assets/txts/privacy_policy_ja.txt)
- **署名・証明書検証**: [SECURITY.md](SECURITY.md)
- **GNU General Public License v3.0 (GPL-3.0-or-later)** に基づき公開（[LICENSE](LICENSE)）。
- Rust クレート: 単体では [MIT](rust/LICENSE-MIT) / [Apache-2.0](rust/LICENSE-APACHE)、同梱配布時は GPL-3.0。
- サードパーティ表記: [THIRDPARTY_LICENSES.md](THIRDPARTY_LICENSES.md) / [dev-docs/LICENSES_AND_COMPONENTS.md](dev-docs/LICENSES_AND_COMPONENTS.md)

---

<a id="sec-community"></a>

## コミュニティ

- **公式サイト**: [wmimo.buzz](https://wmimo.buzz) · **Telegram チャンネル**: [t.me/wmimoapp](https://t.me/wmimoapp) · **メール**: [aisaniya@proton.me](mailto:aisaniya@proton.me) · **Issue トラッカー**: [GitHub Issues](https://github.com/aimy1/Wmimo/issues)

**謝辞**: **[GooRingX (vowe)](https://github.com/GooRingX)** · **[Mihomo (MetaCubeX)](https://github.com/MetaCubeX/mihomo)** · **[Flutter](https://flutter.dev/)**
