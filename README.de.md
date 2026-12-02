<div align="center">

[**简体中文**](README.zh-CN.md) | [**English**](README.md) | [**繁體中文**](README.zh-TW.md) | [**日本語**](README.ja.md) | [**한국어**](README.ko.md) | [**Русский**](README.ru.md) | [**Español**](README.es.md) | [**Deutsch**](README.de.md) | [**العربية**](README.ar.md) | [**فارسی**](README.fa.md)

</div>

---

<div align="center">
  <img src="assets/images/app_icon_256.png" width="96" height="96" alt="Wmimo Logo" />
  <h1>Wmimo</h1>
  <p><strong>Plattformübergreifender Clash- / Mihomo-GUI-Proxy-Client der nächsten Generation</strong></p>
  <p>Entwickelt mit Flutter & Mihomo-Kern (v1.19.34). Konzipiert für null Telemetrie, Multi-Hop-Proxy-Ketten, Echtzeit-Diagnose und tiefe Systemintegration auf Desktop und Mobilgeräten.</p>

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
    <a href="https://github.com/aimy1/Wmimo/releases"><b>Download</b></a> ·
    <a href="#sec-platforms"><b>Plattformen</b></a> ·
    <a href="#sec-features"><b>Funktionen</b></a> ·
    <a href="#sec-quickstart"><b>Schnellstart</b></a> ·
    <a href="#sec-build"><b>Selbst bauen</b></a> ·
    <a href="#sec-security"><b>Sicherheit & Lizenz</b></a> ·
    <a href="#sec-community"><b>Community</b></a>
  </p>
</div>

| Heller Modus | Dunkler Modus |
| :---: | :---: |
| <img src="docs/preview_light.png" alt="Wmimo Light Theme" width="360" /> | <img src="docs/preview_dark.png" alt="Wmimo Dark Theme" width="360" /> |

<p align="center"><sub><em>Modernes 18px-Mikrokarten-Dashboard, Live-Bézier-Durchsatzkurve, duale TUN- / Systemproxy-Engines und anpassbare Startseiten-Karten</em></sub></p>

---

<a id="sec-platforms"></a>

## Unterstützte Plattformen & Release-Pakete

| Plattform | Architektur | Release-Pakete | Plattform-Highlights |
| :--- | :--- | :--- | :--- |
| **Windows** | `x64`, `arm64` | Installer (`.exe`), Portabel (`.zip`) | Systemproxy ohne Adminrechte, WHQL-signiertes Wintun TUN (Admin), UWP-Loopback-Helfer, Hell/Dunkel-Tray & Live-Tempo, Globale Tastenkürzel |
| **macOS** | `Universal` (`arm64` + `x64`) | `.dmg` Installer, Portabel (`.zip`) | Privilegierte Dienstautorisierung (`osascript`), Systemproxy & TUN, adaptives Menüleisten-Symbol, iCloud-Drive-Sync, Globale Tastenkürzel |
| **Linux** | `x64`, `arm64` | `.deb`, `.rpm`, `.AppImage`, Arch `PKGBUILD` (`wmimo-bin`), `.tar.gz` | `setcap` / privilegierter Dienst für TUN, Systemproxy, GTK3-Desktop-Shell, Globale Tastenkürzel |
| **Android** | `arm64-v8a`, `armeabi-v7a`, `x86_64` | Split-ABI & Universal `.apk` (`standard` GitHub Release & `fdroid` F-Droid / IzzyOnDroid reiner Quellcode-FOSS-Build) | Live-Hot-Swap App-Proxy (Positiv-/Negativliste + Vorlagen), Akkuoptimierungs-Schutz, Schnelleinstellungs-Kachel, Startbildschirm-Widgets |
| **iOS** | `arm64` | Unsignierte `.ipa` (TrollStore / Sideload) | Network-Extension-VPN-Tunnel, Startbildschirm-Widgets, Kontrollzentrum-Schnellschalter & iCloud-Drive-Backup (siehe [Apple Dev Guide](dev-docs/APPLE_DEVELOPMENT.md)) |

> Laden Sie offizielle Binärdateien von [GitHub Releases](https://github.com/aimy1/Wmimo/releases) herunter und prüfen Sie die Android-APK-SHA-256-Fingerabdrücke sowie Wintun-Hinweise anhand von [SECURITY.md](SECURITY.md).

---

<a id="sec-features"></a>

## Kernfunktionen & Highlights

| Modul | Zentrale Fähigkeiten |
| :--- | :--- |
| **Mihomo-Routing-Kern** | `v1.19.34` • Shadowsocks, VMess, VLESS (Reality), Trojan, Hysteria 1/2, TUIC v5, WireGuard, SSH, Direct • Isolate-YAML-Parser (`5.000` Knoten in `~163 ms`) |
| **Multi-Hop-Ketten-Proxy `[Beta]`** | Auf **`dialer-proxy`** basierende Verkettung (`Eingang ➔ Transit... ➔ Ausgang`), Drag-&-Swap-Reihenfolge, Duplikatprüfung, atomare `chain_proxies.json` bleibt bei Abo-Updates erhalten |
| **Mobiler App-Proxy** | Android-Positiv-/Negativliste mit Schutz vor leerer Whitelist, Live-Hot-Swap der VPN-Schnittstelle ohne Mihomo-Neustart, deduplizierte App-Erkennung & Vorlagen ohne Berechtigung |
| **Netzwerkdiagnose (`NetCheck`)** | 2-phasige parallele 5-Stufen-Diagnose (NIC/Gateway ohne virtuelle TUN-Adapter, DNS & Fake-IP `198.18.0.0/15`, Kern/Ports, Proxy/TUN, Aktiver-Knoten-204-Test) + Domain-Abfrage + 1-Klick-Reparatur |
| **Geschwindigkeitstest (`SpeedTest`)** | Multi-Stream-HTTP-Download/-Upload, stabiler Ping & Jitter, Echtzeit-Zweikanal-Wellenform, Szenario-Bewertungen (`Gaming / 8K / Konferenzen`), parallele CDN-Latenzanzeige, Proxy-Vorabprüfung |
| **Backup & Synchronisation** | WebDAV, iCloud Drive (iOS/macOS), lokaler & URL-`.zip`-Export/-Wiederherstellung; umfasst `chain_proxies.json`, fehlertolerante optionale Dateien, atomare Wiederherstellung & Zip-Slip-Schutz |
| **Mikrokarten-UI & Live-Statistik** | Heller & OLED-dunkler Modus, anpassbarer Karten-Manager, permanenter Desktop-Seitenleisten-Datenverkehr (`SidebarTrafficCard`), neuer 2-Schritt-Erststart-Onboarding-Flow, moderne minimalistische Spendenseite, Multi-Span-Bézier-Kurve (`1m–60m`), Ausgangs-IP/Geo/ISP mit Datenschutz-Maskierung |
| **Datenschutz & Lokalisierung** | Null Telemetrie-/Analyse-SDKs, rein lokale Ausführung, **10 Sprachen × 998 Schlüssel (100 % Abdeckung)** (inkl. `Deutsch`) sowie 10-sprachige Datenschutzrichtlinie & Nutzungsbedingungen (`assets/txts/`) |

---

<a id="sec-quickstart"></a>

## Schnellstart

1. **Herunterladen & Installieren**: Laden Sie das passende Paket für Ihr Betriebssystem von [GitHub Releases](https://github.com/aimy1/Wmimo/releases).
2. **Profil importieren**: Öffnen Sie `Abonnements` und fügen Sie eine Clash-/Mihomo-URL ein oder importieren Sie eine lokale YAML-Datei.
3. **Verbinden**: Aktivieren Sie den Hauptschalter auf der `Übersicht`, um sofort mit dem Routing zu beginnen.

<details>
<summary><b>Plattformspezifische Einrichtungshinweise (Windows / Android / macOS & Linux / iOS)</b></summary>

- **Windows**: Nutzen Sie den **Systemproxy-Modus** ohne erhöhte Rechte oder wählen Sie per Rechtsklick **Als Administrator ausführen** für den WHQL-Wintun-**TUN-Modus**. Erstellen Sie einen Ordner `portable` neben `wmimo.exe` (oder aktivieren Sie den portablen Modus in den Einstellungen) für eigenständige Datenspeicherung.
- **Android**: Erteilen Sie beim ersten Verbinden die VPN-Berechtigung. Nehmen Sie Wmimo in den Einstellungen von der **Akkuoptimierung** aus, um den Hintergrundbetrieb zu sichern, und richten Sie bei Bedarf den **App-spezifischen Proxy** ein.
- **macOS & Linux**: Der TUN-Modus fordert einmalig eine Dienstautorisierung per sicherem `stdin` (`sudo -S`) oder Systemdialog (`osascript` / `pkexec`) an.
- **iOS**: Wird als unsignierte `.ipa` für TrollStore oder persönliches Sideloading bereitgestellt; Details zu App Group & Signierung finden Sie unter [dev-docs/APPLE_DEVELOPMENT.md](dev-docs/APPLE_DEVELOPMENT.md).

</details>

---

<a id="sec-build"></a>

## Aus dem Quellcode bauen

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (`>= 3.35.0`) & [Dart SDK](https://dart.dev/get-dart) (`>= 3.12.2`)
- Plattform-Toolchains: Visual Studio 2022 C++ (Windows), Xcode (macOS/iOS), GTK3/Clang/CMake/Ninja (Linux), Android SDK & NDK (Android)

```bash
git clone https://github.com/aimy1/Wmimo.git && cd Wmimo
flutter pub get && dart run slang
dart run tool/download_all_cores.dart
flutter run
# Release (Desktop): flutter build {windows|macos|linux} --release
# Release (Android): flutter build apk --flavor standard --release
# F-Droid (FOSS):    flutter build apk --flavor fdroid --dart-define=FDROID=true --release
```

- **Entwickler-Dokumentationszentrum**: [dev-docs/DEVELOPMENT.md](dev-docs/DEVELOPMENT.md) (8 Schritt-für-Schritt-Tutorials von Grund auf & 26 tiefgehende Modul-Implementierungsleitfäden)
- **F-Droid-Build- & Einreichungsleitfaden**: [dev-docs/FDROID_SUBMISSION.md](dev-docs/FDROID_SUBMISSION.md)

---

## Leistung & automatisierte Verifikation

- **Abonnement-Parsing**: `~30.670 Knoten/s` — `5.000` Multi-Protokoll-Knoten werden in `~163 ms` in einem Hintergrund-Isolate geparst und gruppiert.
- **Format-Schnellpfad**: `SubscriptionConverter.isClashYaml` erkennt `1.000` Knoten in `~1,4 ms`.
- **i18n-Vollständigkeit**: **10/10 Sprachen × 998 Schlüssel = 100,0 % Abdeckung** (`0` fehlende Schlüssel, `0` leere Werte) + 10 lokalisierte Datenschutzrichtlinien (`assets/txts/`).
- **Lokal reproduzieren**: Führen Sie `flutter analyze lib test third_party/libclash_vpn_service`, `flutter test test/benchmark_profile_scale_test.dart` und `flutter test` aus.

Vollständige Benchmark-Methodik & Hardware-Details: [dev-docs/BENCHMARKS.md](dev-docs/BENCHMARKS.md).

---

## Star-Verlauf

[![Star History Chart](https://api.star-history.com/svg?repos=aimy1/Wmimo&type=Date)](https://star-history.com/#aimy1/Wmimo&Date)

---

<a id="sec-security"></a>

## Sicherheit, Datenschutz & Lizenz

- **Keine Datenerhebung**: Strikt lokale Ausführung; keinerlei Analyse-, Absturztelemetrie- oder Werbe-SDKs. Vollständige Bedingungen unter [assets/txts/privacy_policy_de.txt](assets/txts/privacy_policy_de.txt).
- **Authentizität der Artefakte**: Überprüfen Sie offizielle Android-APK-SHA-256-Zertifikatsfingerabdrücke und Wintun-Hinweise in [SECURITY.md](SECURITY.md).
- Lizenziert unter der **GNU General Public License v3.0 (GPL-3.0-or-later)**. Siehe [LICENSE](LICENSE).
- **Rust-Workspace-Crates**: Eigenständig doppelt lizenziert unter [MIT](rust/LICENSE-MIT) ODER [Apache-2.0](rust/LICENSE-APACHE), bei Verteilung als Teil von Wmimo unter GPL-3.0.
- **Drittanbieter- & Kernkomponenten**: Siehe [THIRDPARTY_LICENSES.md](THIRDPARTY_LICENSES.md) und [dev-docs/LICENSES_AND_COMPONENTS.md](dev-docs/LICENSES_AND_COMPONENTS.md).

---

<a id="sec-community"></a>

## Community & Feedback

- **Offizielle Webseite**: [wmimo.buzz](https://wmimo.buzz) · **Telegram-Kanal**: [t.me/wmimoapp](https://t.me/wmimoapp) · **E-Mail des Autors**: [aisaniya@proton.me](mailto:aisaniya@proton.me) · **Issue-Tracker**: [GitHub Issues](https://github.com/aimy1/Wmimo/issues)

**Danksagungen**: **[GooRingX (vowe)](https://github.com/GooRingX)** — architektonische Impulse und Open-Source-Inspiration. · **[Mihomo (MetaCubeX)](https://github.com/MetaCubeX/mihomo)** — leistungsstarke Routing- & Protokoll-Engine. · **[Flutter](https://flutter.dev/)** — plattformübergreifendes UI-Framework.
