///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsDe with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsDe({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.de,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <de>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key);

	late final TranslationsDe _root = this; // ignore: unused_field

	@override 
	TranslationsDe $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsDe(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$WelcomeLanguageScreen$de WelcomeLanguageScreen = _Translations$WelcomeLanguageScreen$de._(_root);
	@override late final _Translations$BackupAndSyncWebdavScreen$de BackupAndSyncWebdavScreen = _Translations$BackupAndSyncWebdavScreen$de._(_root);
	@override late final _Translations$LaunchFailedScreen$de LaunchFailedScreen = _Translations$LaunchFailedScreen$de._(_root);
	@override late final _Translations$PerAppAndroidScreen$de PerAppAndroidScreen = _Translations$PerAppAndroidScreen$de._(_root);
	@override late final _Translations$UserAgreementScreen$de UserAgreementScreen = _Translations$UserAgreementScreen$de._(_root);
	@override late final _Translations$VersionUpdateScreen$de VersionUpdateScreen = _Translations$VersionUpdateScreen$de._(_root);
	@override late final _Translations$NetCheckScreen$de NetCheckScreen = _Translations$NetCheckScreen$de._(_root);
	@override late final _Translations$SpeedTestScreen$de SpeedTestScreen = _Translations$SpeedTestScreen$de._(_root);
	@override late final _Translations$loginScreen$de loginScreen = _Translations$loginScreen$de._(_root);
	@override late final _Translations$main$de main = _Translations$main$de._(_root);
	@override late final _Translations$meta$de meta = _Translations$meta$de._(_root);
	@override late final _Translations$permission$de permission = _Translations$permission$de._(_root);
	@override late final _Translations$tls$de tls = _Translations$tls$de._(_root);
	@override late final _Translations$tun$de tun = _Translations$tun$de._(_root);
	@override late final _Translations$dns$de dns = _Translations$dns$de._(_root);
	@override late final _Translations$sniffer$de sniffer = _Translations$sniffer$de._(_root);
	@override late final _Translations$profilePatchMode$de profilePatchMode = _Translations$profilePatchMode$de._(_root);
	@override String get protocolSniff => 'Protokoll-Sniffing';
	@override String get protocolSniffOverrideDestination => 'Erkannten Domainnamen als Zieladresse der Verbindung übernehmen';
	@override String get edgeRuntimeNotInstalled => 'Auf diesem Gerät ist die Edge WebView2 Runtime nicht installiert, sodass die Seite nicht angezeigt werden kann. Bitte laden und installieren Sie die Edge WebView2 Runtime (x64), starten Sie die App neu und versuchen Sie es erneut.';
	@override Map<String, String> get locales => {
		'en': 'English',
		'zh-CN': '简体中文',
		'zh-TW': '繁體中文',
		'ja': '日本語',
		'ko': '한국어',
		'ar': 'العربية',
		'ru': 'Русский',
		'fa': 'فارسی',
		'es': 'Español',
		'de': 'Deutsch',
	};
	@override late final _Translations$hotkeys$de hotkeys = _Translations$hotkeys$de._(_root);
	@override late final _Translations$chain_proxy$de chain_proxy = _Translations$chain_proxy$de._(_root);
	@override late final _Translations$widget$de widget = _Translations$widget$de._(_root);
}

// Path: WelcomeLanguageScreen
class _Translations$WelcomeLanguageScreen$de implements Translations$WelcomeLanguageScreen$en {
	_Translations$WelcomeLanguageScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get welcomeTitle => 'Willkommen bei Wmimo';
	@override String get selectLanguage => 'Sprache wählen';
	@override String get subtitle => 'Bitte wählen Sie Ihre bevorzugte Sprache. Sie können sie jederzeit in den Einstellungen ändern.';
	@override String get start => 'Loslegen';
}

// Path: BackupAndSyncWebdavScreen
class _Translations$BackupAndSyncWebdavScreen$de implements Translations$BackupAndSyncWebdavScreen$en {
	_Translations$BackupAndSyncWebdavScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get webdavServerUrl => 'Server-URL';
	@override String get webdavRequired => 'Darf nicht leer sein';
	@override String get webdavLoginFailed => 'Anmeldung fehlgeschlagen:';
	@override String get webdavListFailed => 'Dateiliste konnte nicht abgerufen werden:';
	@override String get noBackupsYet => 'Noch keine Cloud-Backups vorhanden. Tippen Sie oben auf Hochladen, um eines zu erstellen.';
	@override String deleteConfirm({required Object name}) => 'Cloud-Backup [${name}] dauerhaft löschen?';
	@override String get backupSuccess => 'Backup erfolgreich hochgeladen';
}

// Path: LaunchFailedScreen
class _Translations$LaunchFailedScreen$de implements Translations$LaunchFailedScreen$en {
	_Translations$LaunchFailedScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get invalidProcess => 'App-Start fehlgeschlagen [Ungültiger Prozessname], bitte installieren Sie die App in ein separates Verzeichnis neu';
	@override String get invalidProfile => 'App-Start fehlgeschlagen [Zugriff auf Profil fehlgeschlagen], bitte installieren Sie die App neu';
	@override String get invalidVersion => 'App-Start fehlgeschlagen [Ungültige Version], bitte installieren Sie die App neu';
	@override String get systemVersionLow => 'App-Start fehlgeschlagen [Systemversion zu alt]';
	@override String get invalidInstallPath => 'Der Installationspfad ist ungültig, bitte installieren Sie die App in einem gültigen Pfad neu';
}

// Path: PerAppAndroidScreen
class _Translations$PerAppAndroidScreen$de implements Translations$PerAppAndroidScreen$en {
	_Translations$PerAppAndroidScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'App-spezifischer Proxy';
	@override String get whiteListMode => 'Whitelist-Modus';
	@override String get whiteListModeTip => 'Wenn aktiviert: Nur ausgewählte Apps werden über den Proxy geleitet; wenn deaktiviert: Alle nicht ausgewählten Apps werden über den Proxy geleitet';
	@override String get manualAddPackage => 'Paketnamen manuell hinzufügen';
	@override String get manualAddPackageHint => 'Geben Sie Paketnamen für den Proxy ein (mehrere möglich, getrennt durch Leerzeichen, Kommas oder Zeilenumbrüche, z. B.: org.telegram.messenger, com.google.android.youtube):';
	@override String get quickAddPresets => 'Häufige Proxy-Apps schnell hinzufügen';
	@override String get saveSelected => 'Auswahl speichern';
	@override String get permissionRestrictedTip => 'Das System schränkt das Lesen der App-Liste ein. Tippen Sie unten auf [Systemberechtigungen öffnen], um „Installierte Apps abrufen“ zu aktivieren, oder nutzen Sie die Vorlagen ohne Berechtigung.';
	@override String get openSystemPermission => 'Systemberechtigungen öffnen';
	@override String get presetApps => 'Häufige Apps schnell hinzufügen (Vorlage)';
	@override String get requestPermissionPopup => 'Berechtigung anfordern (Systemdialog)';
	@override String get rulesAppliedLive => 'App-Proxy-Regeln nahtlos angewendet';
	@override String get rulesChangedBanner => 'Routing-Regeln geändert. Jetzt anwenden, um sie sofort zu aktivieren';
	@override String get applyNow => 'Jetzt anwenden';
	@override String get partialPermissionBanner => 'Zugriff auf die App-Liste eingeschränkt; es werden nur teilweise sichtbare Apps angezeigt';
	@override String get grantPermission => 'Freigeben';
	@override String get searchHint => 'App-Name / Paket-ID';
	@override String get emptyWhitelistWarning => 'Eine leere Whitelist leitet keine App über den Proxy. Bitte wählen Sie mindestens 1 App aus';
	@override String cleanupInvalidItems({required Object p}) => '${p} ungültige bereinigen';
	@override String get uninstalledBadge => 'Deinstalliert';
	@override String get systemGuideTitle => 'Anleitung für Systemberechtigungen';
	@override String get systemGuideBody => '• Xiaomi / HyperOS / MIUI: Tippen Sie unten auf [Systemberechtigungen öffnen] und aktivieren Sie „Installierte Apps abrufen“.\n• Huawei / Honor: Einstellungen -> Apps -> Wmimo -> Berechtigungen -> „Installierte App-Liste lesen“ aktivieren.\n• OPPO / vivo: „App-Liste lesen“ in den App-Berechtigungen aktivieren.\n• Kehren Sie danach zu Wmimo zurück, um die Liste automatisch neu zu laden.';
	@override String configuredAppsCount({required Object p}) => '${p} Apps konfiguriert';
}

// Path: UserAgreementScreen
class _Translations$UserAgreementScreen$de implements Translations$UserAgreementScreen$en {
	_Translations$UserAgreementScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get privacyFirst => 'Nutzungsbedingungen & Datenschutz';
	@override String get subtitle => 'Bitte lesen und akzeptieren Sie die folgenden Bedingungen, um fortzufahren';
	@override String get agreeAndContinue => 'Zustimmen & Weiter';
	@override String get disagreeAndExit => 'Ablehnen & Beenden';
	@override String get zeroData => 'Keine Datenerhebung';
	@override String get localExecution => 'Rein lokale Ausführung';
	@override String get zeroTelemetry => 'Keine kommerzielle Telemetrie';
	@override String get loading => 'Vereinbarung wird geladen...';
	@override String get privacySubtitle => 'Datenschutzrichtlinie ohne Datenerhebung & mit rein lokaler Ausführung';
	@override String get copied => 'In die Zwischenablage kopiert';
}

// Path: VersionUpdateScreen
class _Translations$VersionUpdateScreen$de implements Translations$VersionUpdateScreen$en {
	_Translations$VersionUpdateScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String versionReady({required Object p}) => 'Die neue Version [${p}] ist bereit';
	@override String get update => 'Zum Aktualisieren neu starten';
	@override String get cancel => 'Später';
	@override String get dpkgNotFoundError => 'dpkg wurde auf diesem System nicht gefunden, daher können .deb-Pakete nicht installiert werden.\nInkompatible Cache-Dateien wurden gelöscht. Bitte suchen Sie erneut nach Updates, um ein kompatibles Paket (z. B. pacman / AppImage) abzurufen.';
}

// Path: NetCheckScreen
class _Translations$NetCheckScreen$de implements Translations$NetCheckScreen$en {
	_Translations$NetCheckScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Netzwerkdiagnose';
	@override String get fullDiagnosticsTab => 'Vollständige Diagnose';
	@override String get advancedCheckTab => 'Erweiterte Domain-Abfrage';
	@override String get startDiagnostics => 'Diagnose starten';
	@override String get reDiagnostics => 'Erneut testen';
	@override String get diagnosing => 'Netzwerkpfad wird diagnostiziert...';
	@override String get healthScore => 'Zustandswert';
	@override String get scorePerfect => 'Ausgezeichnet';
	@override String get scoreGood => 'Gut';
	@override String get scoreWarning => 'Warnung';
	@override String get scoreCritical => 'Blockiert';
	@override String get oneClickRepair => '1-Klick-Reparatur';
	@override String get repairSuccess => 'Automatische Reparatur erfolgreich, Netzwerk wiederhergestellt';
	@override String get repairFailed => 'Reparatur angewendet, manuelle Prüfung eventuell erforderlich';
	@override String get repairing => 'Automatische Reparatur läuft...';
	@override String issueFound({required Object count}) => '${count} Problem(e) gefunden';
	@override String get noIssue => 'Alle Prüfungen bestanden';
	@override String get details => 'Technische Details';
	@override String get copyDetails => 'Details kopieren';
	@override String get detailsCopied => 'Diagnoseprotokoll in die Zwischenablage kopiert';
	@override String get stepPhysical => 'Physisches Netzwerk & Gateway';
	@override String get stepDns => 'DNS & Fake-IP-Engine';
	@override String get stepCore => 'Kernprozess & Ports';
	@override String get stepProxy => 'Systemproxy-Konfiguration';
	@override String get stepHandshake => 'Ende-zu-Ende-Internet-Handshake';
	@override String get suggestedAction => 'Empfehlung';
	@override String get autoRepairAction => 'Jetzt reparieren';
	@override String get enterDomain => 'Bitte eine Domain eingeben';
	@override String get checking => 'Wird geprüft...';
	@override String aQueryFailed({required Object p}) => 'A-Abfrage fehlgeschlagen: ${p}';
	@override String aaaaQueryFailed({required Object p}) => 'AAAA-Abfrage fehlgeschlagen: ${p}';
	@override String get success => 'Erfolgreich';
	@override String get failed => 'Fehlgeschlagen';
	@override String get suspectedPollution => 'Verdacht auf DNS-Verfälschung';
	@override String get domainLabel => 'Domain';
	@override String get checkButton => 'Prüfen';
	@override String get dnsSection => '1. DNS-Abfrage';
	@override String get directHttpSection => '2. HTTP (über TUN, zuerst TUN aktivieren)';
	@override String proxyHttpSection({required Object p}) => '3. HTTP (über Proxy, Port: ${p})';
	@override String get tunNotEnabled => 'TUN ist nicht aktiviert';
	@override String get routeTableSection => '4. Routing-Tabelle';
	@override String get stepPhysicalDesc => 'Prüft Netzwerkadapter, lokale IP und Gateway-Erreichbarkeit';
	@override String get stepDnsDesc => 'Prüft lokale DNS-Auflösungslatenz und Status der Kern-DNS-Engine';
	@override String get stepCoreDesc => 'Prüft Mihomo-Prozessstatus sowie Mixed-Port- und API-Ports';
	@override String get stepProxyDesc => 'Prüft Systemproxy-Einstellungen und sucht nach verwaisten Proxy-Resten';
	@override String get stepHandshakeDesc => 'Testet Ende-zu-Ende-Latenz und Erreichbarkeit globaler CDNs über den aktiven Knoten';
	@override String get shortStepPhysical => 'NIC';
	@override String get shortStepDns => 'DNS';
	@override String get shortStepCore => 'Kern';
	@override String get shortStepProxy => 'Proxy';
	@override String get shortStepHandshake => 'WAN';
	@override String valNicNormal({required Object p}) => 'Netzwerk verbunden (${p})';
	@override String get valNicNone => 'Keine verfügbaren Netzwerkschnittstellen gefunden';
	@override String get valNicGatewayTimeout => 'Lokale IP erhalten, aber Zeitüberschreitung am externen Gateway';
	@override String get valNicError => 'Fehler bei der Prüfung der Netzwerkschnittstelle';
	@override String valDnsNormal({required Object p}) => 'DNS-Antwort normal (${p})';
	@override String get valDnsEmpty => 'DNS-Abfrage lieferte eine leere Liste';
	@override String get valDnsTimeout => 'DNS-Abfrage fehlgeschlagen oder Zeitüberschreitung';
	@override String valCoreNormal({required Object port, required Object mode}) => 'Kern aktiv (Mixed-Port: ${port}, Modus: ${mode})';
	@override String get valCoreNotRunning => 'Kerndienst läuft nicht';
	@override String valCorePortConflict({required Object p}) => 'Port ${p} wird von einem anderen Programm belegt';
	@override String get valCoreApiFailed => 'Kern reagiert nicht (API-Kommunikation fehlgeschlagen)';
	@override String get valCoreError => 'Fehler bei der Kernprüfung';
	@override String valProxyActive({required Object port}) => 'Systemproxy aktiv (127.0.0.1:${port})';
	@override String get valProxyDisabled => 'Systemproxy deaktiviert (Direkt / TUN / Manuell)';
	@override String get valProxyZombie => 'Verwaister Systemproxy erkannt (blockiert Internetzugang)';
	@override String get valProxyFailed => 'Systemproxy konnte nicht aktiviert werden';
	@override String get valProxyWarning => 'Warnung beim Systemproxy-Status';
	@override String valHandshakeNormal({required Object node, required Object delay}) => 'Internet-Handshake normal (${node} • ${delay} ms)';
	@override String valHandshakeFailed({required Object node, required Object err}) => 'Handshake für Knoten [${node}] fehlgeschlagen (${err})';
	@override String get valHandshakeSkipped => 'Kern nicht gestartet, Internet-Handshake übersprungen';
	@override String get valHandshakeError => 'Fehler beim Internet-Handshake';
	@override String get issueNicDisconnected => 'Netzwerkkarte mit keinem Netzwerk verbunden (Kabel getrennt, WLAN aus oder Flugmodus)';
	@override String get suggestNicCheck => 'Bitte prüfen Sie Ethernet-Kabel, WLAN-Verbindung oder Adapterstatus';
	@override String get suggestNicReset => 'Deaktivieren und aktivieren Sie den Netzwerkadapter in den Systemeinstellungen neu';
	@override String get issueNicGatewayUnreachable => 'Mit LAN verbunden, aber externes Gateway nicht erreichbar (Captive Portal, Anmeldung erforderlich oder Router offline)';
	@override String get suggestNicGateway => 'Routerstatus prüfen oder Browser öffnen, um die Web-Anmeldung abzuschließen';
	@override String get issueDnsPollution => 'Lokaler DNS-Dienst antwortet nicht; mögliche DNS-Verfälschung oder Gateway-Hijacking';
	@override String get suggestDnsReset => 'System-DNS zurücksetzen oder verschlüsseltes DNS (DoH/DoT) in Wmimo aktivieren';
	@override String get actionFlushDns => 'System-DNS-Cache leeren';
	@override String get suggestDnsSlow => 'DNS-Latenz ist hoch; erwägen Sie verschlüsseltes DNS';
	@override String get issueDnsFailed => 'Lokale DNS-Auflösung fehlgeschlagen; Domains können nicht in IP-Adressen aufgelöst werden';
	@override String get suggestDnsFlush => 'Klicken Sie zum Leeren des DNS-Cache oder aktivieren Sie verschlüsseltes DNS in den Einstellungen';
	@override String get issueCorePortConflict => 'Portkonflikt erkannt! Eine andere Proxy-App oder ein Dienst belegt den Port';
	@override String get suggestCoreChangePort => 'Beenden Sie andere Proxy-Clients vollständig oder ändern Sie den Port in Wmimo';
	@override String get actionRestartCore => 'Kern neu starten';
	@override String get issueCoreStopped => 'Der Wmimo-Kernprozess ist derzeit gestoppt';
	@override String get suggestCoreStart => 'Aktivieren Sie den Verbindungsschalter auf der Startseite oder starten Sie den Kern unten';
	@override String get actionStartCore => 'Kernprozess starten';
	@override String get issueCoreFrozen => 'Kernprozess reagiert nicht oder API-Authentifizierung stimmt nicht überein';
	@override String get suggestCoreRestart => 'Starten Sie den Kern neu, um den Dienst wiederherzustellen';
	@override String get suggestCoreReinstall => 'Starten Sie den Kern neu oder installieren Sie die Diensttreiber erneut';
	@override String get issueProxyZombie => 'Verwaister Systemproxy leitet Datenverkehr an einen inaktiven Port weiter und unterbricht das Internet';
	@override String get suggestProxyReset => 'Klicken Sie unten auf „Systemproxy bereinigen & zurücksetzen“, um den Internetzugang sofort wiederherzustellen';
	@override String get actionResetProxy => 'Systemproxy bereinigen & zurücksetzen';
	@override String get issueProxyBlocked => 'Systemproxy wurde nicht übernommen, möglicherweise durch Antivirenprogramm oder Rechte blockiert';
	@override String get suggestProxyReapply => 'Klicken Sie unten, um den Systemproxy erneut zu registrieren und anzuwenden';
	@override String get actionReapplyProxy => 'Systemproxy erneut anwenden';
	@override String get issueProxyRead => 'Nicht-kritischer Fehler beim Lesen der Systemproxy-Einstellungen';
	@override String get issueHandshakeBlocked => 'Aktueller Proxy-Knoten kann keine Internetverbindung herstellen; Handshake fehlgeschlagen oder blockiert';
	@override String get suggestHandshakeSwitch => 'Der Knoten ist möglicherweise offline oder nicht erreichbar; bitte wechseln Sie zu einem anderen Knoten';
	@override String suggestHandshakeSlow({required Object delay}) => 'Hohe Knotenlatenz (${delay} ms); testen und wählen Sie einen näheren Knoten';
	@override String get suggestHandshakeCheck => 'Knotenkonfiguration prüfen oder Ziel für den Latenztest ändern';
	@override String get conclusionPerfect => 'Alles optimal! Alle Netzwerkknoten und Proxy-Konfigurationen arbeiten einwandfrei.';
	@override String get conclusionGood => 'Verbindung weitgehend normal, nur geringfügige Latenz oder unkritische Hinweise erkannt.';
	@override String get conclusionWarning => 'Probleme im Netzwerk- oder Proxy-Pfad erkannt; nutzen Sie unten die 1-Klick-Reparatur.';
	@override String get conclusionCritical => 'Schwere Netzwerkblockade! Lokales Netzwerk getrennt oder Proxy-Kern blockiert.';
	@override String valProxyTunActive({required Object mode}) => 'Virtueller TUN-Adapter aktiv (${mode})';
	@override String fakeIpActive({required Object ip}) => 'Fake-IP aktiv (${ip})';
}

// Path: SpeedTestScreen
class _Translations$SpeedTestScreen$de implements Translations$SpeedTestScreen$en {
	_Translations$SpeedTestScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Geschwindigkeitstest';
	@override String get startTest => 'Test starten';
	@override String get stopTest => 'Test stoppen';
	@override String get reTest => 'Erneut testen';
	@override String get ready => 'Bereit';
	@override String get testingPing => 'Ping & Jitter werden getestet...';
	@override String get testingDownload => 'Download-Geschwindigkeit wird getestet...';
	@override String get testingUpload => 'Upload-Geschwindigkeit wird getestet...';
	@override String get completed => 'Test abgeschlossen';
	@override String get stopped => 'Gestoppt';
	@override String get ping => 'Ping';
	@override String get jitter => 'Jitter';
	@override String get download => 'Download';
	@override String get upload => 'Upload';
	@override String get currentProxy => 'Aktueller Proxy';
	@override String get directConnection => 'Direktmodus';
	@override String get server => 'Testserver';
	@override String get serverLocation => 'Serverstandort';
	@override String get realtimeSpeed => 'Echtzeit-Geschwindigkeitskurve';
	@override String get peakSpeed => 'Spitzenwert';
	@override String get avgSpeed => 'Durchschnitt';
	@override String get testHistory => 'Verlauf';
	@override String get clearHistory => 'Verlauf leeren';
	@override String get proxyNotRunningTip => 'Proxy-Kern läuft nicht. Verbinden Sie sich zuerst oder wechseln Sie in den Direktmodus.';
	@override String get switchToDirect => 'Direkt nutzen';
	@override String get testFailedNoData => 'Geschwindigkeitstest fehlgeschlagen: Server nicht erreichbar. Netzwerk prüfen oder Server wechseln.';
	@override String get activeNode => 'Aktiver Ausgangsknoten';
	@override String get serverRegionCloudflare => 'Globales Anycast-CDN';
	@override String get serverRegionFast => 'Streaming-Backbone';
	@override String get serverRegionApple => 'Apple / Akamai Edge-CDN';
	@override String get serverRegionCachefly => 'Globales Backbone-CDN';
	@override String get gradeS => 'Stufe S';
	@override String get gradeSDesc => 'Pro-eSports-Niveau / extrem flüssig';
	@override String get gradeA => 'Stufe A';
	@override String get gradeADesc => 'Stabil & flüssig / problemlos';
	@override String get gradeB => 'Stufe B';
	@override String get gradeBDesc => 'Leichte Latenz / Gelegenheitsspiele';
	@override String get gradeC => 'Stufe C';
	@override String get gradeCDesc => 'Hohe Latenz / besserer Knoten empfohlen';
	@override String get stream8k => '8K Ultra HD';
	@override String get stream8kDesc => 'Sofortiger Start / verlustfreie Qualität';
	@override String get stream4k => '4K UHD';
	@override String get stream4kDesc => 'Flüssige Wiedergabe / Dolby Vision';
	@override String get stream1080pDesc => 'Full HD / nahtlose Wiedergabe';
	@override String get streamSd => 'SD';
	@override String get streamSdDesc => 'Leichtes Puffern / einfaches Surfen';
	@override String get meetingExcellent => 'Ausgezeichnet';
	@override String get meetingExcellentDesc => 'HD-Videokonferenzen / verzögerungsfrei';
	@override String get meetingGood => 'Gut';
	@override String get meetingGoodDesc => 'Klare & stabile Sprach-/Videoanrufe';
	@override String get meetingFair => 'Mittel';
	@override String get meetingFairDesc => 'Langsamer Upload / Audio empfohlen';
	@override String get reportTitle => 'Wmimo Geschwindigkeitstest-Bericht';
	@override String get reportTestNode => 'Testknoten';
	@override String get reportModeProxy => 'Proxy';
	@override String get reportModeDirect => 'Direkt';
	@override String get reportGaming => 'Gaming';
	@override String get reportStreaming => 'Streaming';
	@override String get reportMeeting => 'Videokonferenz';
	@override String get reportTestTime => 'Testzeitpunkt';
}

// Path: loginScreen
class _Translations$loginScreen$de implements Translations$loginScreen$en {
	_Translations$loginScreen$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get login => 'Anmelden';
	@override String get register => 'Konto registrieren';
	@override String get forgotPassword => 'Passwort vergessen';
	@override String get provider => 'Anbieter';
	@override String get providerName => '${_root.loginScreen.provider} Code/Alias/URL';
	@override String get providerNameRequired => 'Bitte geben Sie Code/Alias/URL für ${_root.loginScreen.provider} ein';
	@override String get account => 'Konto';
	@override String get accountRequired => 'Bitte Konto eingeben';
	@override String get email => 'E-Mail';
	@override String get emailRequired => 'Bitte E-Mail-Adresse eingeben';
	@override String get password => 'Passwort';
	@override String get passwordRequired => 'Bitte Passwort eingeben';
	@override String get validEmailRequired => 'Bitte eine gültige E-Mail-Adresse eingeben';
	@override String passwordMinLength({required Object minLength}) => 'Passwort muss mindestens ${minLength} Zeichen lang sein';
	@override String get unsupportedProvider => 'Nicht unterstützter ${_root.loginScreen.provider}';
	@override String get unsupportedProviderType => 'Nicht unterstützter ${_root.loginScreen.provider}-Typ';
	@override String get unActivedProvider => 'Anmeldefunktion ist nicht aktiviert';
	@override String providerLoginSupportRequired({required Object p}) => 'Bitte fordern Sie den Anbieter-Code/Alias bei Ihrem ${_root.loginScreen.provider} an.\nInformationen zur ${_root.loginScreen.provider}-Integration finden Sie unter: ${p}';
	@override String get providerDisclaimer => 'Hinweis: ${_root.loginScreen.provider} ist ein Drittanbieterdienst und steht in keiner Verbindung zu dieser App';
	@override String get createSessionFailed => 'Sitzung konnte nicht erstellt werden, bitte Anbieter oder Konto prüfen';
}

// Path: main
class _Translations$main$de implements Translations$main$en {
	_Translations$main$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override late final _Translations$main$tray$de tray = _Translations$main$tray$de._(_root);
}

// Path: meta
class _Translations$meta$de implements Translations$meta$en {
	_Translations$meta$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get enable => 'Aktivieren';
	@override String get disable => 'Deaktivieren';
	@override String get open => 'Öffnen';
	@override String get close => 'Schließen';
	@override String get quit => 'Beenden';
	@override String get add => 'Hinzufügen';
	@override String get addSuccess => 'Erfolgreich hinzugefügt';
	@override String addFailed({required Object p}) => 'Hinzufügen fehlgeschlagen: ${p}';
	@override String get remove => 'Entfernen';
	@override String get removeConfirm => 'Möchten Sie dies wirklich löschen?';
	@override String get edit => 'Bearbeiten';
	@override String get view => 'Ansehen';
	@override String get remark => 'Bemerkung';
	@override String get byDefault => 'Standard';
	@override String get editRemark => 'Bemerkung bearbeiten';
	@override String get more => 'Mehr';
	@override String get tips => 'Hinweis';
	@override String get selectAll => 'Alle auswählen';
	@override String get copy => 'Kopieren';
	@override String get paste => 'Einfügen';
	@override String get cut => 'Ausschneiden';
	@override String get save => 'Speichern';
	@override String get ok => 'OK';
	@override String get cancel => 'Abbrechen';
	@override String get faq => 'FAQ';
	@override String get doc => 'Dokumentation';
	@override String get htmlTools => 'HTML-Werkzeuge';
	@override String get download => 'Download';
	@override String get loading => 'Wird geladen...';
	@override String get days => 'Tage';
	@override String get hours => 'Stunden';
	@override String get minutes => 'Minuten';
	@override String get seconds => 'Sekunden';
	@override String get milliseconds => 'Millisekunden';
	@override String get protocol => 'Protokoll';
	@override String get search => 'Suchen';
	@override String get custom => 'Benutzerdefiniert';
	@override String get connect => 'Verbinden';
	@override String get disconnect => 'Trennen';
	@override String get connected => 'Verbunden';
	@override String get disconnected => 'Getrennt';
	@override String get connecting => 'Verbinde...';
	@override String get connectTimeout => 'Verbindungs-Zeitüberschreitung';
	@override String get timeout => 'Zeitüberschreitung';
	@override String get timeoutDuration => 'Zeitüberschreitungsdauer';
	@override String get latency => 'Latenz';
	@override String get latencyTest => 'Latenztest';
	@override String get networkCheck => 'Netzwerkdiagnose';
	@override String get speedTest => 'Geschwindigkeitstest';
	@override String get language => 'Sprache';
	@override String get next => 'Weiter';
	@override String get done => 'Fertig';
	@override String get apply => 'Anwenden';
	@override String get refresh => 'Aktualisieren';
	@override String get retry => 'Erneut versuchen?';
	@override String get update => 'Aktualisieren';
	@override String get updateInterval => 'Aktualisierungsintervall';
	@override String updateFailed({required Object p}) => 'Aktualisierung fehlgeschlagen: ${p}';
	@override String get updateInterval5mTips => 'Minimum: 5 Min.';
	@override String get updateIntervalPreferByProfile => 'Anbietereinstellungen bevorzugen';
	@override String get none => 'Keine';
	@override String get reset => 'Zurücksetzen';
	@override String get resetConfirm => 'Möchten Sie wirklich alle App-Einstellungen zurücksetzen?';
	@override String get resetSuccess => 'App-Einstellungen wurden auf Standardwerte zurückgesetzt';
	@override String get resetCoreConfirm => 'Möchten Sie wirklich alle Kerneinstellungen und Überschreibungen zurücksetzen?';
	@override String get resetCoreSuccess => 'Kerneinstellungen wurden auf Standardwerte zurückgesetzt';
	@override String get authentication => 'Authentifizierung';
	@override String get submit => 'Absenden';
	@override String get user => 'Benutzer';
	@override String get account => 'Konto';
	@override String get password => 'Passwort';
	@override String get decryptPassword => 'Entschlüsselungspasswort';
	@override String get required => 'Erforderlich';
	@override String get go => 'Fortfahren';
	@override String get sudoPassword => 'sudo-Passwort (für TUN-Modus erforderlich)';
	@override String get other => 'Sonstiges';
	@override String get dns => 'DNS';
	@override String get url => 'URL';
	@override String get urlInvalid => 'Ungültige URL';
	@override String get urlCannotEmpty => 'Link darf nicht leer sein';
	@override String get urlTooLong => 'URL ist zu lang (>8182)';
	@override String get copyUrl => 'Link kopieren';
	@override String get openUrl => 'Link öffnen';
	@override String get shareUrl => 'Link teilen';
	@override String get coreSettingTips => 'Hinweis: Nach Änderungen an der Konfiguration ist eine Neuverbindung erforderlich';
	@override String get overwrite => 'Überschreiben';
	@override String get overwriteCustom => 'Benutzerdefinierte Überschreibung';
	@override String get overwriteAppend => 'Anhängen';
	@override String get overwriteTips => 'Originalprofil <- Benutzerdefiniert <- App-Überschreibung';
	@override String get noOverwrite => 'Nicht überschreiben';
	@override String get overwriteSettings => 'Überschreibungseinstellungen';
	@override String get diversionTemplates => 'Routing-Vorlagen';
	@override String get ruleProviders => 'Regelsätze (RuleSet)';
	@override String get ruleTemplates => 'Regelvorlagen';
	@override String get proxyGroupsTemplates => 'Gruppenvorlagen';
	@override String get proxyGroups => 'Proxy-Gruppen';
	@override String get proxyNodeList => 'Proxy-Knotenliste';
	@override String proxyNodeFailure({required Object p}) => 'Folgende Proxy-Knoten sind abgelaufen und wurden automatisch entfernt: ${p}';
	@override String get externalController => 'Externer Controller';
	@override String get secret => 'Geheimschlüssel';
	@override String get tcpConcurrent => 'Paralleler TCP-Handshake';
	@override String get globalClientFingerprint => 'Globaler TLS-Fingerabdruck';
	@override String get allowLanAccess => 'Zugriff aus dem LAN erlauben';
	@override String get mixedPort => 'Gemischter Proxy-Port';
	@override String get logLevel => 'Protokollstufe';
	@override String get findProcessMode => 'Prozesserkennungsmodus';
	@override String get tcpkeepAliveInterval => 'TCP-Keep-Alive-Intervall';
	@override String get delayTestUrl => 'Latenztest-URL';
	@override String get delayTestTimeout => 'Latenztest-Timeout (ms)';
	@override String get tun => 'TUN';
	@override String get ntp => 'NTP';
	@override String get tls => 'TLS';
	@override String get geo => 'GEO';
	@override String get geoDownloadByProxy => 'Geo-Regelsätze über Proxy laden';
	@override String get geoRulesetTips => 'Geosite/Geoip werden in entsprechende RuleSets umgewandelt';
	@override String get asnNotSupportInIosTips => 'Aufgrund von iOS-Speicherbeschränkungen werden IP-ASN- und SRC-IP-ASN-Regeln unter iOS ignoriert.';
	@override String get sniffer => 'Sniffer';
	@override String get userAgent => 'UserAgent';
	@override String get launchAtStartup => 'Beim Systemstart starten';
	@override String get launchAtStartupRunAsAdmin => 'Bitte starten Sie Wmimo als Administrator neu';
	@override String get launchAtStartupMacTips => 'Registriert einen Benutzer-LaunchAgent (~/Library/LaunchAgents). Falls Wmimo unter macOS 13+ nicht automatisch startet, erlauben Sie es unter Systemeinstellungen → Allgemein → Anmeldeobjekte.';
	@override String get launchAtStartupLinuxTips => 'Erstellt einen XDG-Autostart-Eintrag (~/.config/autostart). Bei Verwendung eines AppImage bewahren Sie die Datei an einem festen Ort auf.';
	@override String get launchAtStartupOpenSystemSettings => 'Autostart-Eintrag verwalten';
	@override String get launchAtStartupMacTranslocationError => 'Wmimo läuft aus einem temporären macOS App-Translocation-Pfad. Bitte verschieben Sie Wmimo.app in den Ordner „Programme“, bevor Sie den Autostart aktivieren.';
	@override String get tunModeRunAsAdmin => 'Der TUN-Modus erfordert Administratorrechte. Bitte starten Sie die App als Administrator neu';
	@override String get tunSwitchToSystemProxy => 'Möchten Sie vorübergehend in den [Systemproxy-Modus] wechseln, um die Verbindung fortzusetzen?';
	@override String get tunCreateAdapterFailedAdmin => 'Virtueller TUN-Adapter konnte nicht erstellt werden: Zugriff verweigert.\nDer TUN-Modus erfordert Administratorrechte. Bitte mit Rechtsklick [Als Administrator ausführen] wählen oder den TUN-Modus deaktivieren und den Systemproxy verwenden.';
	@override String get portableMode => 'Portabler Modus';
	@override String get portableModeDisableTips => 'Um den portablen Modus zu beenden, schließen Sie [Wmimo] und löschen Sie manuell den Ordner [portable] im selben Verzeichnis wie [wmimo.exe]';
	@override String get systemProxy => 'Systemproxy';
	@override String get autoConnectAfterLaunch => 'Nach dem Start automatisch verbinden';
	@override String get autoConnectAtBoot => 'Nach dem Systemstart automatisch verbinden';
	@override String get autoConnectAtBootTips => 'Systemunterstützung erforderlich; auf einigen Systemen muss zusätzlich [Autostart] aktiviert sein.';
	@override String get hideAfterLaunch => 'Fenster nach dem Start ausblenden';
	@override String get autoSetSystemProxy => 'Systemproxy bei Verbindung automatisch setzen';
	@override String get bypassSystemProxy => 'Domains, die den Systemproxy umgehen dürfen';
	@override String get excludeFromRecent => 'In [Letzte Apps] ausblenden';
	@override String get wakeLock => 'Wachhalte-Sperre';
	@override String get hideVpn => 'VPN-Symbol ausblenden';
	@override String get hideVpnTips => 'Das Aktivieren von IPv6 führt dazu, dass diese Funktion nicht wirkt';
	@override String get hideDockIcon => 'Dock-Symbol ausblenden';
	@override String get showTrayTraffic => 'Datenverkehr im Tray anzeigen';
	@override String get website => 'Webseite';
	@override String get homePage => 'Startseite';
	@override String get rule => 'Regel';
	@override String get global => 'Global';
	@override String get direct => 'Direkt';
	@override String get block => 'Blockieren';
	@override String get qrcode => 'QR-Code';
	@override String get qrcodeTooLong => 'Der Text ist zu lang für die Anzeige';
	@override String get qrcodeShare => 'QR-Code teilen';
	@override String get textToQrcode => 'Text zu QR-Code';
	@override String get qrcodeScan => 'QR-Code scannen';
	@override String get qrcodeScanResult => 'Scan-Ergebnis';
	@override String get qrcodeScanFromImage => 'Aus Bild scannen';
	@override String get qrcodeScanFromClipboard => 'Aus Zwischenablage';
	@override String get qrcodeRecognized => 'QR-Code erkannt';
	@override String get qrcodeDropHint => 'Nutzen Sie die Schaltflächen oben für Screenshot oder Bildauswahl';
	@override String get confirmImport => 'Import bestätigen';
	@override String get reScan => 'Erneut scannen';
	@override String get qrcodeScanResultFailed => 'Bild konnte nicht gelesen werden, bitte stellen Sie sicher, dass es ein gültiger QR-Code ist';
	@override String get qrcodeScanResultEmpty => 'Scan-Ergebnis ist leer';
	@override String get screenshot => 'Screenshot';
	@override String get backupAndSync => 'Backup & Synchronisation';
	@override String get importSuccess => 'Import erfolgreich';
	@override String get rewriteConfirm => 'Diese Datei überschreibt die vorhandene lokale Konfiguration. Fortfahren?';
	@override String get importAndExport => 'Import & Export';
	@override String get import => 'Importieren';
	@override String get importFromUrl => 'Von URL importieren';
	@override String get export => 'Exportieren';
	@override String get send => 'Senden';
	@override String get receive => 'Empfangen';
	@override String get sendConfirm => 'Senden bestätigen?';
	@override String get continueConnectConfirm => 'Verbindung fortsetzen?';
	@override String get termOfUse => 'Nutzungsbedingungen';
	@override String get privacyPolicy => 'Datenschutz';
	@override String get log => 'Protokoll';
	@override String get coreLog => 'Kernprotokolle';
	@override String get core => 'Kern';
	@override String get help => 'Hilfe';
	@override String get tutorial => 'Anleitung';
	@override String get board => 'Dashboard';
	@override String get boardOnline => 'Online-Dashboard verwenden';
	@override String get boardOnlineUrl => 'Online-Dashboard-URL';
	@override String get boardLocalPort => 'Lokaler Dashboard-Port';
	@override String get connections => 'Verbindungen';
	@override String get closeAllConnections => 'Alle Verbindungen schließen';
	@override String get searchConnections => 'Verbindungen suchen (Domain/IP/Regel/Prozess)';
	@override String get noFilterResults => 'Keine passenden Verbindungen';
	@override String get searchRules => 'Regeln suchen (Typ/Ziel/Proxy)';
	@override String get searchProfiles => 'Profile suchen (Name/URL/Bemerkung)';
	@override String get searchProxies => 'Proxys suchen (Name/Region/Regex)';
	@override String get noMatchingProfiles => 'Keine passenden Profile gefunden';
	@override String get rules => 'Routing-Regeln';
	@override String get clear => 'Leeren';
	@override String get copySuccess => 'In die Zwischenablage kopiert';
	@override String get alwayOnVPN => 'Dauerhafte Verbindung';
	@override String get disableFontScaler => 'Schriftskalierung deaktivieren (Neustart erforderlich)';
	@override String get autoOrientation => 'Mit dem Bildschirm drehen';
	@override String get restartTakesEffect => 'Wird nach Neustart wirksam';
	@override String get reconnectTakesEffect => 'Wird nach Neuverbindung wirksam';
	@override String get runtimeProfile => 'Laufzeitprofil';
	@override String get willCompleteAfterRebootInstall => 'Bitte starten Sie Ihr Gerät neu, um die Installation der Systemerweiterung abzuschließen';
	@override String get willCompleteAfterRebootUninstall => 'Bitte starten Sie Ihr Gerät neu, um die Deinstallation der Systemerweiterung abzuschließen';
	@override String get requestNeedsUserApproval => '1. Bitte [Erlauben] Sie Wmimo in [Systemeinstellungen]-[Datenschutz & Sicherheit], Systemerweiterungen zu installieren\n2. Aktivieren Sie unter [Systemeinstellungen]-[Allgemein]-[Anmeldeobjekte & Erweiterungen]-[Netzwerkerweiterungen] [wmimoServiceSE]\nDanach erneut verbinden';
	@override String get FullDiskAccessPermissionRequired => 'Bitte aktivieren Sie die Berechtigung für wmimoServiceSE unter [Systemeinstellungen]-[Datenschutz & Sicherheit]-[Festplattenvollzugriff] und verbinden Sie sich erneut.';
	@override String get proxy => 'Proxy';
	@override String get theme => 'Design';
	@override String get tvMode => 'TV-Modus';
	@override String get autoUpdate => 'Automatische Updates';
	@override String get updateChannel => 'Update-Kanal';
	@override String get onlineCustomerService => 'Online-Support';
	@override String get subscriptionChannel => 'Abonnement-Kanal';
	@override String hasNewVersion({required Object p}) => 'Neue Version ${p} verfügbar';
	@override String get autoDownloadPkg => 'Update-Pakete automatisch laden';
	@override String get devOptions => 'Entwickleroptionen';
	@override String get joinUs => 'Community';
	@override String get about => 'Über';
	@override String get name => 'Name';
	@override String get version => 'Version';
	@override String get notice => 'Hinweis';
	@override String get sort => 'Sortieren';
	@override String get recommended => 'Empfohlen';
	@override String innerError({required Object p}) => 'Interner Fehler: ${p}';
	@override String get share => 'Teilen';
	@override String get importFromClipboard => 'Aus Zwischenablage importieren';
	@override String get exportToClipboard => 'In Zwischenablage exportieren';
	@override String get server => 'Server';
	@override String get port => 'Port';
	@override String get donate => 'Spenden';
	@override String get setting => 'Einstellungen';
	@override String get settingCore => 'Kerneinstellungen';
	@override String get settingApp => 'App-Einstellungen';
	@override String get coreOverwrite => 'Kern-Überschreibung';
	@override String get iCloud => 'iCloud';
	@override String get webdav => 'WebDAV';
	@override String get lanSync => 'LAN-Sync';
	@override String get lanSyncNotQuitTips => 'Verlassen Sie diese Ansicht nicht, bevor die Synchronisation abgeschlossen ist';
	@override String get deviceNoSpace => 'Nicht genügend Speicherplatz';
	@override String get hideSystemApp => 'System-Apps ausblenden';
	@override String get hideAppIcon => 'App-Symbole ausblenden';
	@override String get openDir => 'Dateiverzeichnis öffnen';
	@override String get type => 'Typ';
	@override String get fileChoose => 'Datei auswählen';
	@override String get filePathCannotEmpty => 'Dateipfad darf nicht leer sein';
	@override String fileNotExist({required Object p}) => 'Datei existiert nicht: ${p}';
	@override String fileTypeInvalid({required Object p}) => 'Ungültiger Dateityp: ${p}';
	@override String get uwpExemption => 'UWP-Netzwerkisolation-Ausnahmen';
	@override String get getProfile => 'Abonnement abrufen';
	@override String get buyProfile => 'Abonnement kaufen';
	@override String get addProfile => 'Abonnement hinzufügen';
	@override String get myProfiles => 'Abonnements';
	@override String get profileEdit => 'Profil bearbeiten';
	@override String get profileNeedActive => 'Bitte wählen Sie dieses Profil zuerst als aktives Profil aus und starten/verbinden Sie dann neu';
	@override String get profileDownloadBackupChannel => 'Backup-Downloadkanal aktivieren';
	@override String get profileDownloadBackupChannelTips => 'Von Wmimo bereitgestellter Proxy-Downloadkanal (es werden keine Daten gespeichert)';
	@override String get profileEditReloadAfterProfileUpdate => 'Nach Profilaktualisierung neu laden';
	@override String get profileRulesAppendApplePush => 'Apple-Push-Benachrichtigungsregeln anhängen';
	@override String get profileRulesAppendProxyTips => 'Regeln werden automatisch auf den ersten Proxy vom Typ [url-test] oder [select] in [proxy-groups] gesetzt';
	@override String get profileImport => 'Profil importieren';
	@override String get profileAddUrlOrContent => 'Abonnement-URL hinzufügen';
	@override String get profileUrlOrContent => 'Abonnement-URL / Inhalt';
	@override String get profileUrlOrContentHit => 'Abonnement-URL oder Inhalt [Erforderlich]';
	@override String get profileUrlOrContentCannotEmpty => 'Abonnement-URL oder Inhalt darf nicht leer sein';
	@override String get overview => 'Übersicht';
	@override String get trafficStats => 'Datenverkehr';
	@override String get realtimeMonitor => 'Echtzeit-Monitor';
	@override String get realtimeUpload => 'Echtzeit-Upload';
	@override String get realtimeDownload => 'Echtzeit-Download';
	@override String get sessionUpload => 'Sitzungs-Upload';
	@override String get sessionDownload => 'Sitzungs-Download';
	@override String get planUsage => 'Tarifverbrauch';
	@override String get memoryUsage => 'Speicher';
	@override String get remaining => 'Verbleibend';
	@override String get expireTime => 'Ablaufdatum';
	@override String get tunMode => 'TUN-Modus';
	@override String daysAgo({required Object p}) => 'vor ${p} Tagen';
	@override String hoursAgo({required Object p}) => 'vor ${p} Stunden';
	@override String get lessThanOneHourAgo => '< vor 1 Stunde';
	@override String get inUse => 'Aktiv';
	@override String get remoteSubscription => 'Online-Abonnement';
	@override String get noTrafficData => 'Keine Verbrauchsdaten verfügbar';
	@override String get localProfile => 'Lokale Datei';
	@override String get viewYamlConfig => 'YAML-Konfiguration ansehen';
	@override String get editYamlConfig => 'YAML-Konfiguration bearbeiten';
	@override String get copySubscriptionUrl => 'Abonnement-URL kopieren';
	@override String get qrCode => 'QR-Code';
	@override String get deleteProfile => 'Profil löschen';
	@override String get noProfilesYet => 'Noch keine Abonnements';
	@override String get addProfilePrompt => 'Tippen Sie oben rechts auf +, um eine URL hinzuzufügen oder eine Datei zu importieren';
	@override String get subscriptionUrlCopied => 'Abonnement-URL in die Zwischenablage kopiert';
	@override String autoGroupTip({required Object group, required Object type}) => '[${group}] ist eine automatische Gruppe (${type}), die Knoten nach Latenz/Verfügbarkeit wählt. Für manuelle Auswahl wechseln Sie bitte zu einer manuellen Gruppe.';
	@override String switchNodeFailed({required Object p}) => 'Knotenwechsel fehlgeschlagen: ${p}';
	@override String nodeSelected({required Object p}) => 'Knoten ausgewählt: ${p}';
	@override String get startingCoreAndTesting => 'Kern wird gestartet und Latenz getestet...';
	@override String chartMinutes({required Object p}) => '${p} Min.';
	@override String get chartUpload => 'Upload';
	@override String get chartDownload => 'Download';
	@override String get author => 'Autor';
	@override String get githubRepo => 'Open-Source-Repository';
	@override String get openSourceLicense => 'Lizenz';
	@override String get submitFeedback => 'Feedback & Fehler melden';
	@override String get copiedToClipboard => 'In die Zwischenablage kopiert';
	@override String get autoScrollEnabled => 'Automatisches Scrollen aktiviert';
	@override String get autoScrollDisabled => 'Automatisches Scrollen deaktiviert';
	@override String get pauseLogs => 'Live-Protokolle pausieren';
	@override String get resumeLogs => 'Live-Protokolle fortsetzen';
	@override String get scrollToLatest => 'Zum neuesten Eintrag';
	@override String get scrollToBottom => 'Nach unten scrollen';
	@override String newLogsCount({required Object p}) => '(${p} neue Einträge)';
	@override String get copiedLogContent => 'Protokollinhalt kopiert';
	@override String get copyLog => 'Protokoll kopieren';
	@override String get noLogsPrompt => 'Noch keine Protokolle. Kernprotokolle erscheinen nach dem Start des Proxys.';
	@override String get searchLogsHint => ' (IP, Domain, Regel, Fehler...)';
	@override String get offlinePreviewPrompt => 'Offline-Vorschaumodus. Starten Sie den Proxy für Routing und Latenztests.';
	@override String get manualSelect => 'Manuell';
	@override String get autoSelect => 'Automatisch';
	@override String get speedTestGroup => 'Gruppenlatenz testen';
	@override String get pause => 'Pause';
	@override String get resume => 'Fortsetzen';
	@override String get ipInfo => 'IP-Informationen';
	@override String get ipFetching => 'IP-Daten werden abgerufen...';
	@override String get ipCopied => 'IP-Adresse in die Zwischenablage kopiert';
	@override String get ipLocation => 'Standort';
	@override String get ipIsp => 'Anbieter';
	@override String get ipTapToFetch => 'Tippen zum Abrufen der IP-Daten';
	@override String get ipProxy => 'Proxy-Ausgang';
	@override String get ipDirect => 'Lokal direkt';
	@override String get ipAsn => 'ASN';
	@override String get ipOrg => 'Organisation';
	@override String get ipTimezone => 'Zeitzone';
	@override String get ipCoordinates => 'Koordinaten';
	@override String get ipMoreDetails => 'Mehr Details';
	@override String get ipLessDetails => 'Einklappen';
	@override String get collapseAll => 'Alle Gruppen einklappen';
	@override String get expandAll => 'Alle Gruppen ausklappen';
	@override String get donateTitle => 'Wmimo unterstützen';
	@override String get donateThankYou => 'Wmimo ist kostenlos und Open Source. Wenn es Ihr Netzwerkerlebnis verbessert, hilft Ihre Unterstützung bei der kontinuierlichen Weiterentwicklung und Pflege.';
	@override String get tokenCurrency => 'Token';
	@override String get networkChain => 'Netzwerk';
	@override String get depositAddress => 'APTOS-Einzahlungsadresse';
	@override String get clickToCopy => 'Zum Kopieren tippen';
	@override String get copyAddressBtn => 'Adresse kopieren';
	@override String get donateAddressCopied => 'Adresse kopiert. Vielen Dank für Ihre Unterstützung.';
	@override String get donateTip => 'Bitte stellen Sie vor der Überweisung sicher, dass das Netzwerk APTOS gewählt ist. Kompatibel mit Bybit und jeder Aptos-Wallet.';
	@override String get qrcodeParsing => 'QR-Code wird ausgewertet...';
	@override String get qrcodeNotFound => 'Kein QR-Code erkannt';
	@override String get qrcodeSupportHint => 'Unterstützt Abonnement-, Knoten- und Konfigurations-QR-Codes';
	@override String get qrcodeCameraHint => 'QR-Code im Rahmen ausrichten zum automatischen Scannen';
	@override String get flashlight => 'Taschenlampe';
	@override String get screenshotDesc => 'Bildschirm erfassen';
	@override String get fromImageDesc => 'Lokales Bild';
	@override String get fromClipboardDesc => 'Zwischenablage lesen';
	@override String get errorPrompt => 'Fehler';
	@override String get copied => 'Kopiert';
	@override String get sortAndFilterNodes => 'Knoten sortieren & filtern';
	@override String get sortOptions => 'Sortieroptionen';
	@override String get sortDefault => 'Standard';
	@override String get sortLatency => 'Nach Latenz';
	@override String get sortName => 'Name A–Z';
	@override String get sortRegion => 'Region';
	@override String get filterOptions => 'Filteroptionen';
	@override String portableUpdateTip({required Object version}) => 'Portabler Modus erkannt:\nAutomatische Updates innerhalb der App werden im portablen Modus nicht unterstützt. Bitte laden Sie das neueste portable ZIP aus dem Repository herunter und entpacken Sie es zum Überschreiben.\n\nNeueste Version: v${version}';
	@override String get portableModeTipTitle => 'Hinweis zum portablen Modus';
	@override String get noNodesToSpeedTest => 'Keine verfügbaren Knoten zum Testen';
	@override String alreadyLatestVersion({required Object version}) => 'Bereits auf der neuesten Version (v${version})';
	@override String get checkUpdateFailed => 'Update-Prüfung fehlgeschlagen, bitte Netzwerkverbindung prüfen';
	@override String get hideTimeoutNodes => 'Zeitüberschrittene & Offline-Knoten ausblenden';
	@override String get hideTimeoutNodesDesc => 'Nicht erreichbare Knoten automatisch ausblenden';
	@override String get speedtestScenario => 'Testziel-Szenario';
	@override String get speedtestScenarioSwitch => 'Testziel-Szenario';
	@override String get speedtestScenarioDesc => 'Ziele wählen, um reale Erreichbarkeit und Latenz zu testen';
	@override String get speedtestAllNodes => 'Alle Knoten testen';
	@override String get retestTimeoutNodes => 'Zeitüberschrittene Knoten erneut testen';
	@override String switchedTargetScenario({required Object target}) => 'Testziel gewechselt: ${target}';
	@override String get notTested => 'Nicht getestet';
	@override String get timeoutOrFailed => 'Timeout / Nicht erreichbar';
	@override String get identifiedRegion => 'Region';
	@override String get nodeProtocol => 'Protokoll';
	@override String get currentLatency => 'Latenz';
	@override String get testScenario => 'Testszenario';
	@override String get belongsToGroup => 'Gruppe';
	@override String get copyNodeName => 'Namen kopieren';
	@override String get nodeNameCopied => 'Knotenname kopiert';
	@override String get testSingleNode => 'Knoten testen';
	@override String get selectThisNode => 'Knoten wählen';
	@override String get allNodesNormal => 'Alle Knoten sind erreichbar, kein erneuter Test nötig';
	@override String get customUrlPrompt => 'Benutzerdefinierte URL (z. B. http://...)';
	@override String get customTarget => 'Benutzerdefiniertes Ziel';
	@override String get downloadFailedTip => 'Download des Update-Pakets fehlgeschlagen. Bitte Netzwerk prüfen oder von der Webseite laden.';
	@override String discoveredNewVersion({required Object version}) => 'Neue Version gefunden: v${version}';
	@override String get preparingUpdate => 'Update wird vorbereitet...';
	@override String get downloadingPackage => 'Update-Paket wird heruntergeladen, bitte warten...';
	@override String get downloadUpdateNow => 'Update jetzt laden';
	@override String get downloadFromWeb => 'Von Webseite laden';
	@override String get switchSource => 'Wechseln';
	@override String get serverSwitch => 'Testserver';
	@override String get autoDetectBest => 'Besten automatisch wählen';
	@override String get serverSwitchDesc => 'CDN oder benutzerdefiniertes Ziel zur Verbindungsprüfung wählen';
	@override String autoSelectedBest({required Object server, required Object ping}) => 'Bester Server automatisch gewählt: ${server} (${ping} ms)';
	@override String get networkGradeTitle => 'Netzwerkqualitäts-Bewertung';
	@override String get copyReport => 'Bericht kopieren';
	@override String get reportCopied => 'Bericht in die Zwischenablage kopiert, bereit zum Teilen';
	@override String get gamingExperience => 'Gaming';
	@override String get streamingExperience => 'Streaming';
	@override String get meetingExperience => 'Konferenzen';
	@override String get customSpeedtestUrl => 'Benutzerdefinierte Download-URL (https://...)';
	@override String get customSpeedtestSource => 'Eigener Server';
	@override String get userSpecifiedUrl => 'Benutzerdefinierte URL';
	@override String cannotBeEmpty({required Object item}) => '${item} darf nicht leer sein';
	@override String alreadyExists({required Object item}) => '${item} existiert bereits';
	@override String installFailedWithCode({required Object installer, required Object code}) => 'Installation von ${installer} fehlgeschlagen, Exit-Code: ${code}';
	@override String get resetSystemProxy => 'Netzwerk reparieren / Systemproxy zurücksetzen';
	@override String get resetSystemProxyDesc => 'Entfernt verwaiste Systemproxy-Einstellungen und aktualisiert das Netzwerk nach unerwarteten Abstürzen';
	@override String get resetSystemProxySuccess => 'Systemproxy bereinigt und zurückgesetzt, Netzwerk wiederhergestellt';
	@override String get networkDiagnostics => 'Netzwerkdiagnose & Auto-Reparatur';
	@override String get networkDiagnosticsDesc => 'Prüft Netzwerkschnittstelle, DNS, Kernports und Proxy-Status mit 1-Klick-Reparatur';
	@override String get sortLatencyDesc => 'Höchste Latenz';
	@override String get sortNameDesc => 'Name Z–A';
	@override String get sortMultiplier => 'Niedrigster Multiplikator';
	@override String get uwpLoopback => 'UWP-Loopback-Ausnahmewerkzeug';
	@override String get uwpLoopbackDesc => 'Erlaubt Microsoft Store, Xbox, Minecraft und UWP-Apps die Nutzung des lokalen Proxys';
	@override String get uwpExemptAllCommon => 'Empfohlene ausnehmen';
	@override String get uwpApplySuccess => 'UWP-Loopback-Ausnahmen erfolgreich angewendet';
	@override String get common => 'Häufig';
	@override String get exempted => 'Ausgenommen';
	@override String get notExempted => 'Nicht ausgenommen';
	@override String get deselectAll => 'Auswahl aufheben';
	@override String get userApps => 'Benutzer-Apps';
	@override String get systemApps => 'System-Apps';
	@override String get selectedOnly => 'Ausgewählt';
	@override String get proxySelectedMode => 'Nur ausgewählte Apps über Proxy';
	@override String get proxySelectedModeDesc => 'Ausgewählte Apps nutzen den Proxy, alle anderen verbinden sich direkt';
	@override String get bypassSelectedMode => 'Ausgewählte Apps umgehen Proxy';
	@override String get bypassSelectedModeDesc => 'Ausgewählte Apps verbinden sich direkt, alle anderen nutzen den Proxy';
	@override String get invertSelection => 'Auswahl umkehren';
	@override String get all => 'Alle';
	@override String get showAppIcon => 'App-Symbol anzeigen';
	@override String get proxySelection => 'Proxy-Auswahl';
	@override String get regionHk => '🇭🇰 Hongkong';
	@override String get regionJp => '🇯🇵 Japan';
	@override String get regionSg => '🇸🇬 Singapur';
	@override String get regionTw => '🇹🇼 Taiwan';
	@override String get regionUs => '🇺🇸 Vereinigte Staaten';
	@override String get regionKr => '🇰🇷 Südkorea';
	@override String get macMoveToApplications => 'Bitte verschieben Sie Wmimo vor dem Start in den Ordner „Programme“';
	@override String get notifCurrentNode => 'Knoten';
	@override String get notifMode => 'Modus';
	@override String get notifPort => 'Port';
	@override String get notifProfile => 'Profil';
	@override String get notifDisconnect => 'Trennen';
	@override String get notifSwitchNode => 'Knoten wechseln';
	@override String get notifVpnConnected => 'VPN-Proxy verbunden';
	@override String get connectionDetails => 'Verbindungsdetails';
	@override String get sourceAddress => 'Quelladresse';
	@override String get destinationAddress => 'Zieladresse';
	@override String get host => 'Host';
	@override String get process => 'Prozess';
	@override String get processPath => 'Prozesspfad';
	@override String get proxyChain => 'Proxy-Kette';
	@override String get networkProtocol => 'Protokoll';
	@override String get trafficUpload => 'Upload-Daten';
	@override String get trafficDownload => 'Download-Daten';
	@override String get connectionDuration => 'Dauer';
	@override String get connectionStart => 'Startzeit';
	@override String get copyHost => 'Host kopieren';
	@override String get copyAllDetails => 'Alle Details kopieren';
	@override String get closeThisConnection => 'Verbindung schließen';
	@override String get sortByDownload => 'Nach Download';
	@override String get sortByUpload => 'Nach Upload';
	@override String get sortBySpeed => 'Nach Tempo';
	@override String get sortByDuration => 'Nach Dauer';
	@override String get sortByHost => 'Nach Host';
	@override String get realtimeSpeed => 'Echtzeit-Tempo';
	@override String get totalUpload => 'Upload gesamt';
	@override String get totalDownload => 'Download gesamt';
	@override String get activeConnections => 'Aktiv';
	@override String get openInFolder => 'Im Ordner anzeigen';
	@override String get openProfilesDir => 'Profilverzeichnis öffnen';
	@override String get profilePatches => 'Profil-Überschreibungen';
	@override String nodeCount({required Object p}) => '${p} Knoten';
	@override String get copyFilePath => 'Dateipfad kopieren';
	@override String get duplicateProfile => 'Profil duplizieren';
	@override String get useThisProfile => 'Dieses Profil verwenden';
	@override String get websiteTest => 'Webseiten-Test';
	@override String get testAll => 'Alle testen';
	@override String get addTestWebsite => 'Testwebseite hinzufügen';
	@override String get websiteName => 'Webseitenname';
	@override String get websiteUrl => 'Test-URL';
	@override String get websiteNameHint => 'Webseitenname (z. B. Cloudflare)';
	@override String get websiteInputEmpty => 'Bitte Webseitenname und URL eingeben';
	@override String get autoRefresh => 'Auto-Aktualisierung';
	@override String get currentProfile => 'Aktuelles Profil';
	@override String get quickActions => 'Schnellaktionen';
	@override String get fastest => 'Schnellster';
	@override String get hideTimeout => 'Timeouts ausblenden';
	@override String get filteredTimeout => 'Timeouts gefiltert';
	@override String get tunDeviceCreateFailed => 'Virtueller TUN-Netzwerkadapter konnte nicht erstellt werden';
	@override String get test => 'Testen';
	@override String get addWebsite => 'Webseite hinzufügen';
	@override String get maxWebsitesReached => 'Es können maximal 6 Testwebseiten hinzugefügt werden';
	@override String get sideBySideLayout => 'Nebeneinander-Layout';
	@override String get sideBySideLayoutTips => 'Dashboard-Karten und Abonnementlisten auf breiten Bildschirmen nebeneinander anzeigen';
	@override String get uiAnimations => 'UI-Animationen';
	@override String get uiAnimationsTips => 'Sanfte Übergänge für Seitenwechsel, Statusanzeigen und Karten aktivieren';
	@override String get homeCardsManage => 'Dashboard-Karten';
	@override String get homeCardsManageTips => 'Sichtbarkeit der Karten auf der Startseite anpassen';
	@override String get cardTrafficChart => 'Datenverkehrsstatistik';
	@override String get cardWebsiteTest => 'Webseiten-Latenztest';
	@override String get cardIpInfo => 'IP- & Ausgangsinfos';
	@override String get cardSubscription => 'Abonnement & Kontingent';
	@override String get cardQuickActions => 'Schnellwerkzeuge';
	@override String get resetDefaultCards => 'Standard wiederherstellen';
	@override String get collapseAllCards => 'Alle einklappen';
	@override String get expandAllCards => 'Alle ausklappen';
	@override String get sectionGeneral => 'Allgemein & Kern';
	@override String get sectionRoutingTools => 'Routing, Kette & Diagnose';
	@override String get sectionData => 'Daten & Sync';
	@override String get sectionSupport => 'Hilfe & Über';
	@override String get sectionAppearance => 'Darstellung & Verhalten';
	@override String get sectionNetworkSub => 'Speedtest & Anfragen';
	@override String get sectionDesktop => 'Desktop-Integration (Autostart, Tray & Proxy)';
	@override String get sectionMobile => 'Mobil-Hintergrund & Berechtigungen';
	@override String get sectionLaunchConnect => 'Start & Verbindung';
	@override String get sectionUpdates => 'Updates';
	@override String get sectionReset => 'Zurücksetzen';
	@override String get sectionCoreBasic => 'Listener & Steuerung';
	@override String get sectionCoreRouting => 'Routing, TUN & Zugriff';
	@override String get sectionCoreRules => 'Regeln & Überschreibung';
	@override String get sectionCoreProtocol => 'Transport & Protokolle';
	@override String get sectionCoreServices => 'Kerndienste';
	@override String get batteryOptimization => 'Akkuoptimierung (Hintergrundbetrieb)';
	@override String get batteryOptimizationExempted => 'Ausgenommen';
	@override String get batteryOptimizationRestricted => 'Eingeschränkt (Tippen zum Erlauben)';
	@override String get appPermissionsSettings => 'System-App-Berechtigungen';
	@override String get previewFinalConfig => 'Endgültige Kernkonfiguration anzeigen';
	@override String filterCategory({required Object p}) => '${p} filtern';
	@override String get directModeBannerTip => 'Direktmodus ist aktiv. Der gesamte Datenverkehr wird direkt ohne Proxy-Knoten verbunden.';
	@override String get iconUrlOptional => 'Symbol-URL (leer lassen für automatisches Favicon)';
	@override String get schemeConnectConfirm => 'Eine externe Anfrage möchte den Proxy verbinden. Erlauben?';
	@override String get schemeDisconnectConfirm => 'Eine externe Anfrage möchte den Proxy trennen. Erlauben?';
	@override String get schemeReconnectConfirm => 'Eine externe Anfrage möchte den Proxy neu verbinden. Erlauben?';
	@override String get tvModeTips => 'Optimiert für Android TV & Steuerkreuz-Fernbedienungen: Fokus-Führung, Eingabedialog bei Auswahl und kontrastreicher Fokusrahmen';
	@override String get tapQrToEnlarge => 'QR-Code zum Vergrößern antippen';
	@override String get keepVpnOnTaskRemoved => 'Verbindung beim Entfernen aus letzten Apps halten';
	@override String get keepVpnOnTaskRemovedTips => 'VPN beim Wischen aus den letzten Apps verbunden lassen; über die Benachrichtigung trennen';
	@override String get tunMtuTips => 'Empfohlen 1280-1500 (Standard 1500), bis 9000 für Jumbo-Frames; TUN danach neu verbinden';
	@override String get mergeProfiles => 'Abos zusammenführen';
	@override String get mergeProfilesDesc => 'Knoten mehrerer Abonnements mit Quellenfilter in einem Profil vereinen';
	@override String get mergeProfilesBadge => 'Kombiniert';
	@override String get mergeSelectSources => 'Quellprofile wählen (mindestens 2)';
	@override String get mergeMinTwoError => 'Bitte mindestens 2 Quellprofile auswählen';
	@override String get mergeRuleSource => 'Quelle der Routing-Regeln';
	@override String get mergeRuleDefault => 'Integrierte Standardregeln';
	@override String get loadBalanceStrategy => 'Load-Balance-Strategie';
	@override String get loadBalanceRoundRobin => 'Round-Robin (Reihum wechseln)';
	@override String get loadBalanceConsistentHash => 'Consistent Hashing (Ziel-Bindung)';
	@override String get loadBalanceRoundRobinTip => 'Anfragen der Reihe nach über gesunde Knoten verteilen; Hashing bindet ein Ziel an einen Knoten';
	@override String get allSources => 'Alle Quellen';
}

// Path: permission
class _Translations$permission$de implements Translations$permission$en {
	_Translations$permission$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get camera => 'Kamera';
	@override String get screen => 'Bildschirmaufnahme';
	@override String get appQuery => 'App-Liste abrufen';
	@override String request({required Object p}) => 'Berechtigung [${p}] aktivieren';
	@override String requestNeed({required Object p}) => 'Bitte aktivieren Sie die Berechtigung [${p}]';
}

// Path: tls
class _Translations$tls$de implements Translations$tls$en {
	_Translations$tls$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get insecure => 'Zertifikatsprüfung überspringen';
	@override String get certificate => 'Zertifikat';
	@override String get privateKey => 'Privater Schlüssel';
	@override String get customTrustCert => 'Benutzerdefinierte Zertifikate';
}

// Path: tun
class _Translations$tun$de implements Translations$tun$en {
	_Translations$tun$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get stack => 'Netzwerk-Stack';
	@override String get stackGvisor => 'gVisor';
	@override String get stackGvisorDesc => 'Userspace-Netzwerk-Stack mit hoher Stabilität und Kompatibilität';
	@override String get stackSystem => 'System';
	@override String get stackSystemDesc => 'Nativer OS-Netzwerk-Stack, hohe Leistung, systemabhängig';
	@override String get stackMixed => 'Gemischt';
	@override String get stackMixedDesc => 'Gemischter Stack-Modus, ausgewogenes Verhältnis aus Leistung und Kompatibilität';
	@override String get stackMips => 'MIPS (Mihomo IP Stack)';
	@override String get stackMipsDesc => 'Hochleistungs-IP-Stack von Mihomo mit hohem Durchsatz und geringer Latenz';
	@override String get inet4Address => 'IPv4-Gateway-Adresse';
	@override String get inet6Address => 'IPv6-Gateway-Adresse';
	@override String get dnsHijack => 'DNS-Hijack';
	@override String get strictRoute => 'Striktes Routing';
	@override String get tunDefaultRoute => 'Standardroute';
	@override String get icmpForward => 'ICMP-Weiterleitung';
	@override String get allowBypass => 'Apps dürfen VPN umgehen';
	@override String get appendHttpProxy => 'HTTP-Proxy an VPN anhängen';
	@override String get bypassHttpProxyDomain => 'Domains, die den HTTP-Proxy umgehen dürfen';
}

// Path: dns
class _Translations$dns$de implements Translations$dns$en {
	_Translations$dns$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get listen => 'Listen-Adresse';
	@override String get fakeIp => 'fake-ip';
	@override String get fallback => 'Fallback';
	@override String get preferH3 => 'DoH H3 bevorzugen';
	@override String get useHosts => 'Hosts verwenden';
	@override String get useSystemHosts => 'System-Hosts verwenden';
	@override String get enhancedMode => 'Erweiterter Modus';
	@override String get fakeIPFilterMode => '${_root.dns.fakeIp} Filtermodus';
	@override String get fakeIPFilter => 'fake-ip-Filter';
	@override String get respectRules => 'Regeln beachten';
	@override String get nameServer => 'Nameserver';
	@override String get defaultNameServer => '${_root.meta.byDefault} ${_root.dns.nameServer}';
	@override String get proxyNameServer => '${_root.meta.proxy} ${_root.dns.nameServer}';
	@override String get directNameServer => '${_root.meta.direct} ${_root.dns.nameServer}';
	@override String get fallbackNameServer => '${_root.dns.fallback} ${_root.dns.nameServer}';
	@override String get fallbackGeoIp => '${_root.dns.fallback} GeoIp';
	@override String get fallbackGeoIpCode => '${_root.dns.fallback} GeoIpCode';
	@override String get flushCache => 'DNS-Cache leeren';
	@override String get flushCacheSuccess => 'DNS- und Fake-IP-Cache erfolgreich geleert';
	@override String get presets => 'Schnelle DNS-Vorlagen';
	@override String get presetSpeed => 'High-Speed Dual-Stack';
	@override String get presetSpeedDesc => 'AliDNS DoH3 + DNSPod DoH: Schnelle lokale Verbindung, intelligentes Split-Routing';
	@override String get presetSecure => 'Anti-Zensur & Datenschutz';
	@override String get presetSecureDesc => 'Cloudflare DoH3 + Google DoH: Schutz vor DNS-Hijacking und Zensur';
	@override String get presetAdGuard => 'AdGuard Werbeblocker & Sauber';
	@override String get presetAdGuardDesc => 'AdGuard DoQ + AliDNS DoH: Tiefgehende Filterung und Datenschutz';
	@override String get overwriteDesc => 'DNS-Konfiguration aus Abonnementprofilen überschreiben';
	@override String get enableDesc => 'Benutzerdefinierten DNS-Resolver aktivieren';
	@override String get resetFakeIpFilter => 'Standard wiederherstellen';
	@override String get resetFakeIpFilterConfirm => 'Möchten Sie wirklich die empfohlene Fake-IP-Filterliste wiederherstellen?';
	@override String get dnsTester => 'Live-DNS-Abfragediagnose';
	@override String get testQuery => 'Testen';
	@override String get fakeIpDetected => 'Fake-IP erkannt';
	@override String get realIpDetected => 'Echte öffentliche IP';
	@override String get addServer => 'DNS-Server hinzufügen';
	@override String get geoAssetsTitle => 'GEO-Offline-Datenbanken';
	@override String get geoAssetsDesc => 'GeoSite-Domainregeln, GeoIP- und ASN-Datenbanken verwalten';
	@override String get cdnSource => 'Download-CDN-Spiegel';
	@override String get updateAll => 'Alle aktualisieren';
	@override String get updateSuccess => 'Aktualisierung erfolgreich';
	@override String get updateFailed => 'Aktualisierung fehlgeschlagen';
	@override String get addPresetServer => 'Vorlagen-DNS hinzufügen';
	@override String manageFakeIpFilter({required Object p}) => 'Filterliste verwalten (${p})';
	@override String fakeIpFilterDesc({required Object p}) => '${p} Domainregeln umgehen die Fake-IP-Auflösung, um Netzwerkprobleme zu vermeiden.';
	@override String get geoInstalled => 'Installiert';
	@override String get geoNotInstalled => 'Nicht installiert';
	@override String get geoNeverUpdated => 'Nie';
	@override String get geoDownloading => 'Wird geladen...';
	@override String geoIntervalHours({required Object p}) => '${p} Std.';
	@override String geoIntervalDays({required Object p}) => '${p} T.';
	@override String get cdnJsdelivrName => 'jsDelivr Global CDN (Empfohlen)';
	@override String get cdnJsdelivrDesc => 'Cloudflare-beschleunigtes CDN, ideal für direkten Download';
	@override String get cdnFastgitName => 'GitHub High-Speed-Spiegel (Direkt)';
	@override String get cdnFastgitDesc => 'Reverse-Proxy-Spiegel für GitHub Releases ohne Proxy';
	@override String get cdnGithubName => 'GitHub Offiziell (MetaCubeX)';
	@override String get cdnGithubDesc => 'Offizielles MetaCubeX-Releases-Repository';
	@override String get assetGeositeName => 'GeoSite-Domainregel-Datenbank';
	@override String get assetGeositeDesc => 'Domain-Kategorien für präzises GEOSITE-Routing';
	@override String get assetGeoipName => 'GeoIP-Routing-Datenbank';
	@override String get assetGeoipDesc => 'Globale IP-Subnetz-Zuordnung für GEOIP-Regeln';
	@override String get assetCountryName => 'GeoLite2-Länderdatenbank (MMDB)';
	@override String get assetCountryDesc => 'Wichtige MaxMind-Länderdatenbank für Kern-DNS & Routing';
	@override String get assetAsnName => 'GeoLite2-ASN-Anbieterdatenbank';
	@override String get assetAsnDesc => 'Erkennt Ziel-IP-Netzbetreiber und ASN (IP-ASN-Regeln)';
}

// Path: sniffer
class _Translations$sniffer$de implements Translations$sniffer$en {
	_Translations$sniffer$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get overrideDest => 'Überschreiben';
}

// Path: profilePatchMode
class _Translations$profilePatchMode$de implements Translations$profilePatchMode$en {
	_Translations$profilePatchMode$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get currentSelected => 'Aktuell ausgewählt';
	@override String get overwrite => 'Integrierte Überschreibung';
	@override String get noOverwrite => 'Integriert – ohne Überschreibung';
}

// Path: hotkeys
class _Translations$hotkeys$de implements Translations$hotkeys$en {
	_Translations$hotkeys$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tastenkürzel';
	@override String get enableGlobal => 'Globale Tastenkürzel aktivieren';
	@override String get enableGlobalTip => 'Auch im Hintergrund oder bei inaktivem Fenster auf Tastenkürzel reagieren';
	@override String get shortcutsList => 'Tastenkürzel-Liste';
	@override String get shortcutsDesc => 'Systemweite Tastenkürzel und Umschalter konfigurieren';
	@override String get toggleWindow => 'Hauptfenster ein-/ausblenden';
	@override String get toggleWindowTip => 'Schnell zwischen Desktop und System-Tray umschalten';
	@override String get toggleProxy => 'Proxy verbinden / trennen';
	@override String get toggleProxyTip => 'Proxy-Verbindungsstatus mit einem Tastendruck umschalten';
	@override String get toggleSystemProxy => 'Systemproxy umschalten';
	@override String get toggleSystemProxyTip => 'Systemproxy schnell ein- oder ausschalten';
	@override String get cycleMode => 'Routing-Modus durchschalten';
	@override String get cycleModeTip => 'Nacheinander wechseln: Regel ➔ Global ➔ Direkt';
	@override String get resetDefault => 'Auf Standard zurücksetzen';
	@override String get toggleTun => 'TUN-Modus umschalten';
	@override String get toggleTunTip => 'Virtuellen TUN-Adapter schnell ein- oder ausschalten';
	@override String get pressShortcut => 'Tastenkürzel drücken…';
	@override String get recordHint => 'Zum Ändern klicken (Esc abbrechen, Rücktaste löschen)';
	@override String get unbound => 'Nicht belegt';
	@override String conflictTip({required Object action}) => 'Konflikt mit „${action}“';
	@override String get modifierRequired => 'Mindestens eine Modifikatortaste erforderlich (Ctrl / Alt / Shift / ⌘)';
	@override String get registerFailed => 'Registrierung fehlgeschlagen (evtl. belegt)';
	@override String get clearShortcut => 'Tastenkürzel löschen';
}

// Path: chain_proxy
class _Translations$chain_proxy$de implements Translations$chain_proxy$en {
	_Translations$chain_proxy$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ketten-Proxy';
	@override String get desc => 'Verketten Sie 2+ Knoten (Eingang ➔ Transit ➔ Ausgang) über dialer-proxy, um niedrige Latenz mit Wohn-IP-Freischaltung zu kombinieren und automatisch mit Auswahlgruppen zu synchronisieren.';
	@override String get add => 'Neuer Ketten-Proxy';
	@override String get edit => 'Ketten-Proxy bearbeiten';
	@override String get delete => 'Löschen';
	@override String get delete_confirm => 'Möchten Sie diesen Ketten-Proxy wirklich löschen?';
	@override String get name => 'Name des Ketten-Proxys';
	@override String get name_hint => 'z. B. HK Transit ➔ US Residential';
	@override String get hop1 => 'Hop 1: Eingangs-Relay (Transit)';
	@override String get hop1_select_title => 'Hop-1-Knoten wählen (Eingangs-Relay)';
	@override String get hop1_placeholder => 'Hop-1-Knoten';
	@override String get hop2 => 'Hop 2: Ausgangsknoten (Ziel)';
	@override String get hop2_select_title => 'Hop-2-Knoten wählen (Ausgangsknoten)';
	@override String get hop2_placeholder => 'Hop-2-Knoten';
	@override String get select_node => 'Tippen zum Auswählen eines Knotens';
	@override String get preview => 'Topologie-Vorschau';
	@override String get local_device => 'Gerät';
	@override String get internet => 'Internet';
	@override String get save_success => 'Ketten-Proxy gespeichert & mit Auswahlgruppen synchronisiert';
	@override String get empty_tip => 'Noch keine Ketten-Proxys. Tippen Sie oben, um einen zu erstellen.';
	@override String get test_latency => 'Ping';
	@override String get node_missing_warning => 'Einige Hops existieren im aktuellen Profil nicht und wurden sicher übersprungen.';
	@override String get name_empty_warning => 'Bitte einen Namen für den Ketten-Proxy eingeben';
	@override String get hop1_empty_warning => 'Bitte den Eingangsknoten auswählen';
	@override String get hop2_empty_warning => 'Bitte den Ausgangsknoten auswählen';
	@override String get hop_same_warning => 'Hops derselben Kette dürfen denselben Knoten nicht wiederholen';
	@override String active_count({required Object active, required Object total}) => '${active} / ${total} aktiv';
	@override String hop_count_badge({required Object count}) => '${count} Hops';
	@override String get hop_entry => 'Hop 1: Eingangs-Relay';
	@override String hop_transit({required Object index}) => 'Hop ${index}: Transit';
	@override String hop_exit({required Object index}) => 'Hop ${index}: Ausgangsknoten';
	@override String get add_transit_hop => 'Transit-Hop hinzufügen';
	@override String get swap_hops => 'Benachbarte Hops tauschen';
	@override String get remove_hop => 'Hop entfernen';
	@override String get reset_name => 'Automatisch aus Hops benennen';
	@override String get use_now => 'Jetzt nutzen';
	@override String switched_to_chain({required Object group, required Object name}) => '„${group}“ zu „${name}“ gewechselt';
	@override String get enable_before_use => 'Bitte aktivieren Sie diesen Ketten-Proxy zuerst';
	@override String get enable_before_test => 'Bitte aktivieren Sie diesen Ketten-Proxy vor dem Latenztest';
	@override String get hop_duplicate_warning => 'Doppelte Knoten in derselben Kette sind nicht zulässig';
	@override String get hop_group_not_exit_warning => 'Transit- und Ausgangs-Hops müssen konkrete Proxy-Knoten sein, keine Gruppen';
	@override String get picker_entry_hint => 'Der Eingangs-Hop unterstützt sowohl Proxy-Knoten als auch Richtliniengruppen';
	@override String get picker_node_only_hint => 'Transit- und Ausgangs-Hops unterstützen nur konkrete Proxy-Knoten';
	@override String get hops_label => 'Hop-Reihenfolge (Ziehen zum Sortieren / Tauschen)';
	@override String get all_nodes => 'Alle';
}

// Path: widget
class _Translations$widget$de implements Translations$widget$en {
	_Translations$widget$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get statusTitle => 'Knotenstatus';
	@override String get statusDesc => 'VPN-Status und Latenz ansehen sowie Proxy mit einem Tipp umschalten';
	@override String get trafficTitle => 'Live-Datenverkehr';
	@override String get trafficDesc => 'Upload-/Download-Geschwindigkeit, Sitzungsdaten und Kontingent überwachen';
	@override String get quickSwitchTitle => 'Schnellwechsel';
	@override String get quickSwitchDesc => 'Knoten, Modi und Profile direkt vom Startbildschirm wechseln';
	@override String get upload => 'Upload';
	@override String get download => 'Download';
	@override String get sessionTotal => 'Sitzung';
	@override String get quota => 'Kontingent';
	@override String get remaining => 'Rest';
	@override String get noProfile => 'Kein Profil';
	@override String get noNodes => 'Keine Knoten';
	@override String get tapToConnect => 'Zum Verbinden tippen';
	@override String get tapToDisconnect => 'Zum Trennen tippen';
	@override String get modeRule => 'Regel';
	@override String get modeGlobal => 'Global';
	@override String get modeDirect => 'Direkt';
	@override String get refresh => 'Aktualisieren';
	@override String get switchNode => 'Knoten wechseln';
	@override String get switchProfile => 'Profil wechseln';
}

// Path: main.tray
class _Translations$main$tray$de implements Translations$main$tray$en {
	_Translations$main$tray$de._(this._root);

	final TranslationsDe _root; // ignore: unused_field

	// Translations
	@override String get menuOpen => 'Fenster anzeigen';
	@override String get menuExit => 'Beenden';
	@override String get coreDisconnected => 'Getrennt';
	@override String get coreRunning => 'Verbunden';
	@override String get startProxy => 'Verbinden';
	@override String get stopProxy => 'Trennen';
	@override String get restartCore => 'Kern neu starten';
	@override String get systemProxyItem => 'Systemproxy';
	@override String get tunModeItem => 'TUN-Modus';
	@override String get outboundMode => 'Proxy-Modus';
	@override String get modeRule => 'Regel';
	@override String get modeGlobal => 'Global';
	@override String get modeDirect => 'Direkt';
	@override String get profilesMenu => 'Profile';
	@override String get updateAllProfiles => 'Alle Profile aktualisieren';
	@override String get proxyNodes => 'Proxy-Knoten';
	@override String get tools => 'Werkzeuge';
	@override String get copyProxyCmd => 'Proxy-Befehl kopieren';
	@override String get delayTestAll => 'Alle Knoten testen';
	@override String get openDashboard => 'Dashboard öffnen';
	@override String get resetSystemProxy => 'Netzwerk reparieren / Systemproxy zurücksetzen';
	@override String get copyCmdPowerShell => 'PowerShell-Befehl';
	@override String get copyCmdCmd => 'CMD-Befehl';
	@override String get copyCmdBash => 'Bash/Zsh-Befehl';
}

/// The flat map containing all translations for locale <de>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsDe {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'WelcomeLanguageScreen.welcomeTitle' => 'Willkommen bei Wmimo',
			'WelcomeLanguageScreen.selectLanguage' => 'Sprache wählen',
			'WelcomeLanguageScreen.subtitle' => 'Bitte wählen Sie Ihre bevorzugte Sprache. Sie können sie jederzeit in den Einstellungen ändern.',
			'WelcomeLanguageScreen.start' => 'Loslegen',
			'BackupAndSyncWebdavScreen.webdavServerUrl' => 'Server-URL',
			'BackupAndSyncWebdavScreen.webdavRequired' => 'Darf nicht leer sein',
			'BackupAndSyncWebdavScreen.webdavLoginFailed' => 'Anmeldung fehlgeschlagen:',
			'BackupAndSyncWebdavScreen.webdavListFailed' => 'Dateiliste konnte nicht abgerufen werden:',
			'BackupAndSyncWebdavScreen.noBackupsYet' => 'Noch keine Cloud-Backups vorhanden. Tippen Sie oben auf Hochladen, um eines zu erstellen.',
			'BackupAndSyncWebdavScreen.deleteConfirm' => ({required Object name}) => 'Cloud-Backup [${name}] dauerhaft löschen?',
			'BackupAndSyncWebdavScreen.backupSuccess' => 'Backup erfolgreich hochgeladen',
			'LaunchFailedScreen.invalidProcess' => 'App-Start fehlgeschlagen [Ungültiger Prozessname], bitte installieren Sie die App in ein separates Verzeichnis neu',
			'LaunchFailedScreen.invalidProfile' => 'App-Start fehlgeschlagen [Zugriff auf Profil fehlgeschlagen], bitte installieren Sie die App neu',
			'LaunchFailedScreen.invalidVersion' => 'App-Start fehlgeschlagen [Ungültige Version], bitte installieren Sie die App neu',
			'LaunchFailedScreen.systemVersionLow' => 'App-Start fehlgeschlagen [Systemversion zu alt]',
			'LaunchFailedScreen.invalidInstallPath' => 'Der Installationspfad ist ungültig, bitte installieren Sie die App in einem gültigen Pfad neu',
			'PerAppAndroidScreen.title' => 'App-spezifischer Proxy',
			'PerAppAndroidScreen.whiteListMode' => 'Whitelist-Modus',
			'PerAppAndroidScreen.whiteListModeTip' => 'Wenn aktiviert: Nur ausgewählte Apps werden über den Proxy geleitet; wenn deaktiviert: Alle nicht ausgewählten Apps werden über den Proxy geleitet',
			'PerAppAndroidScreen.manualAddPackage' => 'Paketnamen manuell hinzufügen',
			'PerAppAndroidScreen.manualAddPackageHint' => 'Geben Sie Paketnamen für den Proxy ein (mehrere möglich, getrennt durch Leerzeichen, Kommas oder Zeilenumbrüche, z. B.: org.telegram.messenger, com.google.android.youtube):',
			'PerAppAndroidScreen.quickAddPresets' => 'Häufige Proxy-Apps schnell hinzufügen',
			'PerAppAndroidScreen.saveSelected' => 'Auswahl speichern',
			'PerAppAndroidScreen.permissionRestrictedTip' => 'Das System schränkt das Lesen der App-Liste ein. Tippen Sie unten auf [Systemberechtigungen öffnen], um „Installierte Apps abrufen“ zu aktivieren, oder nutzen Sie die Vorlagen ohne Berechtigung.',
			'PerAppAndroidScreen.openSystemPermission' => 'Systemberechtigungen öffnen',
			'PerAppAndroidScreen.presetApps' => 'Häufige Apps schnell hinzufügen (Vorlage)',
			'PerAppAndroidScreen.requestPermissionPopup' => 'Berechtigung anfordern (Systemdialog)',
			'PerAppAndroidScreen.rulesAppliedLive' => 'App-Proxy-Regeln nahtlos angewendet',
			'PerAppAndroidScreen.rulesChangedBanner' => 'Routing-Regeln geändert. Jetzt anwenden, um sie sofort zu aktivieren',
			'PerAppAndroidScreen.applyNow' => 'Jetzt anwenden',
			'PerAppAndroidScreen.partialPermissionBanner' => 'Zugriff auf die App-Liste eingeschränkt; es werden nur teilweise sichtbare Apps angezeigt',
			'PerAppAndroidScreen.grantPermission' => 'Freigeben',
			'PerAppAndroidScreen.searchHint' => 'App-Name / Paket-ID',
			'PerAppAndroidScreen.emptyWhitelistWarning' => 'Eine leere Whitelist leitet keine App über den Proxy. Bitte wählen Sie mindestens 1 App aus',
			'PerAppAndroidScreen.cleanupInvalidItems' => ({required Object p}) => '${p} ungültige bereinigen',
			'PerAppAndroidScreen.uninstalledBadge' => 'Deinstalliert',
			'PerAppAndroidScreen.systemGuideTitle' => 'Anleitung für Systemberechtigungen',
			'PerAppAndroidScreen.systemGuideBody' => '• Xiaomi / HyperOS / MIUI: Tippen Sie unten auf [Systemberechtigungen öffnen] und aktivieren Sie „Installierte Apps abrufen“.\n• Huawei / Honor: Einstellungen -> Apps -> Wmimo -> Berechtigungen -> „Installierte App-Liste lesen“ aktivieren.\n• OPPO / vivo: „App-Liste lesen“ in den App-Berechtigungen aktivieren.\n• Kehren Sie danach zu Wmimo zurück, um die Liste automatisch neu zu laden.',
			'PerAppAndroidScreen.configuredAppsCount' => ({required Object p}) => '${p} Apps konfiguriert',
			'UserAgreementScreen.privacyFirst' => 'Nutzungsbedingungen & Datenschutz',
			'UserAgreementScreen.subtitle' => 'Bitte lesen und akzeptieren Sie die folgenden Bedingungen, um fortzufahren',
			'UserAgreementScreen.agreeAndContinue' => 'Zustimmen & Weiter',
			'UserAgreementScreen.disagreeAndExit' => 'Ablehnen & Beenden',
			'UserAgreementScreen.zeroData' => 'Keine Datenerhebung',
			'UserAgreementScreen.localExecution' => 'Rein lokale Ausführung',
			'UserAgreementScreen.zeroTelemetry' => 'Keine kommerzielle Telemetrie',
			'UserAgreementScreen.loading' => 'Vereinbarung wird geladen...',
			'UserAgreementScreen.privacySubtitle' => 'Datenschutzrichtlinie ohne Datenerhebung & mit rein lokaler Ausführung',
			'UserAgreementScreen.copied' => 'In die Zwischenablage kopiert',
			'VersionUpdateScreen.versionReady' => ({required Object p}) => 'Die neue Version [${p}] ist bereit',
			'VersionUpdateScreen.update' => 'Zum Aktualisieren neu starten',
			'VersionUpdateScreen.cancel' => 'Später',
			'VersionUpdateScreen.dpkgNotFoundError' => 'dpkg wurde auf diesem System nicht gefunden, daher können .deb-Pakete nicht installiert werden.\nInkompatible Cache-Dateien wurden gelöscht. Bitte suchen Sie erneut nach Updates, um ein kompatibles Paket (z. B. pacman / AppImage) abzurufen.',
			'NetCheckScreen.title' => 'Netzwerkdiagnose',
			'NetCheckScreen.fullDiagnosticsTab' => 'Vollständige Diagnose',
			'NetCheckScreen.advancedCheckTab' => 'Erweiterte Domain-Abfrage',
			'NetCheckScreen.startDiagnostics' => 'Diagnose starten',
			'NetCheckScreen.reDiagnostics' => 'Erneut testen',
			'NetCheckScreen.diagnosing' => 'Netzwerkpfad wird diagnostiziert...',
			'NetCheckScreen.healthScore' => 'Zustandswert',
			'NetCheckScreen.scorePerfect' => 'Ausgezeichnet',
			'NetCheckScreen.scoreGood' => 'Gut',
			'NetCheckScreen.scoreWarning' => 'Warnung',
			'NetCheckScreen.scoreCritical' => 'Blockiert',
			'NetCheckScreen.oneClickRepair' => '1-Klick-Reparatur',
			'NetCheckScreen.repairSuccess' => 'Automatische Reparatur erfolgreich, Netzwerk wiederhergestellt',
			'NetCheckScreen.repairFailed' => 'Reparatur angewendet, manuelle Prüfung eventuell erforderlich',
			'NetCheckScreen.repairing' => 'Automatische Reparatur läuft...',
			'NetCheckScreen.issueFound' => ({required Object count}) => '${count} Problem(e) gefunden',
			'NetCheckScreen.noIssue' => 'Alle Prüfungen bestanden',
			'NetCheckScreen.details' => 'Technische Details',
			'NetCheckScreen.copyDetails' => 'Details kopieren',
			'NetCheckScreen.detailsCopied' => 'Diagnoseprotokoll in die Zwischenablage kopiert',
			'NetCheckScreen.stepPhysical' => 'Physisches Netzwerk & Gateway',
			'NetCheckScreen.stepDns' => 'DNS & Fake-IP-Engine',
			'NetCheckScreen.stepCore' => 'Kernprozess & Ports',
			'NetCheckScreen.stepProxy' => 'Systemproxy-Konfiguration',
			'NetCheckScreen.stepHandshake' => 'Ende-zu-Ende-Internet-Handshake',
			'NetCheckScreen.suggestedAction' => 'Empfehlung',
			'NetCheckScreen.autoRepairAction' => 'Jetzt reparieren',
			'NetCheckScreen.enterDomain' => 'Bitte eine Domain eingeben',
			'NetCheckScreen.checking' => 'Wird geprüft...',
			'NetCheckScreen.aQueryFailed' => ({required Object p}) => 'A-Abfrage fehlgeschlagen: ${p}',
			'NetCheckScreen.aaaaQueryFailed' => ({required Object p}) => 'AAAA-Abfrage fehlgeschlagen: ${p}',
			'NetCheckScreen.success' => 'Erfolgreich',
			'NetCheckScreen.failed' => 'Fehlgeschlagen',
			'NetCheckScreen.suspectedPollution' => 'Verdacht auf DNS-Verfälschung',
			'NetCheckScreen.domainLabel' => 'Domain',
			'NetCheckScreen.checkButton' => 'Prüfen',
			'NetCheckScreen.dnsSection' => '1. DNS-Abfrage',
			'NetCheckScreen.directHttpSection' => '2. HTTP (über TUN, zuerst TUN aktivieren)',
			'NetCheckScreen.proxyHttpSection' => ({required Object p}) => '3. HTTP (über Proxy, Port: ${p})',
			'NetCheckScreen.tunNotEnabled' => 'TUN ist nicht aktiviert',
			'NetCheckScreen.routeTableSection' => '4. Routing-Tabelle',
			'NetCheckScreen.stepPhysicalDesc' => 'Prüft Netzwerkadapter, lokale IP und Gateway-Erreichbarkeit',
			'NetCheckScreen.stepDnsDesc' => 'Prüft lokale DNS-Auflösungslatenz und Status der Kern-DNS-Engine',
			'NetCheckScreen.stepCoreDesc' => 'Prüft Mihomo-Prozessstatus sowie Mixed-Port- und API-Ports',
			'NetCheckScreen.stepProxyDesc' => 'Prüft Systemproxy-Einstellungen und sucht nach verwaisten Proxy-Resten',
			'NetCheckScreen.stepHandshakeDesc' => 'Testet Ende-zu-Ende-Latenz und Erreichbarkeit globaler CDNs über den aktiven Knoten',
			'NetCheckScreen.shortStepPhysical' => 'NIC',
			'NetCheckScreen.shortStepDns' => 'DNS',
			'NetCheckScreen.shortStepCore' => 'Kern',
			'NetCheckScreen.shortStepProxy' => 'Proxy',
			'NetCheckScreen.shortStepHandshake' => 'WAN',
			'NetCheckScreen.valNicNormal' => ({required Object p}) => 'Netzwerk verbunden (${p})',
			'NetCheckScreen.valNicNone' => 'Keine verfügbaren Netzwerkschnittstellen gefunden',
			'NetCheckScreen.valNicGatewayTimeout' => 'Lokale IP erhalten, aber Zeitüberschreitung am externen Gateway',
			'NetCheckScreen.valNicError' => 'Fehler bei der Prüfung der Netzwerkschnittstelle',
			'NetCheckScreen.valDnsNormal' => ({required Object p}) => 'DNS-Antwort normal (${p})',
			'NetCheckScreen.valDnsEmpty' => 'DNS-Abfrage lieferte eine leere Liste',
			'NetCheckScreen.valDnsTimeout' => 'DNS-Abfrage fehlgeschlagen oder Zeitüberschreitung',
			'NetCheckScreen.valCoreNormal' => ({required Object port, required Object mode}) => 'Kern aktiv (Mixed-Port: ${port}, Modus: ${mode})',
			'NetCheckScreen.valCoreNotRunning' => 'Kerndienst läuft nicht',
			'NetCheckScreen.valCorePortConflict' => ({required Object p}) => 'Port ${p} wird von einem anderen Programm belegt',
			'NetCheckScreen.valCoreApiFailed' => 'Kern reagiert nicht (API-Kommunikation fehlgeschlagen)',
			'NetCheckScreen.valCoreError' => 'Fehler bei der Kernprüfung',
			'NetCheckScreen.valProxyActive' => ({required Object port}) => 'Systemproxy aktiv (127.0.0.1:${port})',
			'NetCheckScreen.valProxyDisabled' => 'Systemproxy deaktiviert (Direkt / TUN / Manuell)',
			'NetCheckScreen.valProxyZombie' => 'Verwaister Systemproxy erkannt (blockiert Internetzugang)',
			'NetCheckScreen.valProxyFailed' => 'Systemproxy konnte nicht aktiviert werden',
			'NetCheckScreen.valProxyWarning' => 'Warnung beim Systemproxy-Status',
			'NetCheckScreen.valHandshakeNormal' => ({required Object node, required Object delay}) => 'Internet-Handshake normal (${node} • ${delay} ms)',
			'NetCheckScreen.valHandshakeFailed' => ({required Object node, required Object err}) => 'Handshake für Knoten [${node}] fehlgeschlagen (${err})',
			'NetCheckScreen.valHandshakeSkipped' => 'Kern nicht gestartet, Internet-Handshake übersprungen',
			'NetCheckScreen.valHandshakeError' => 'Fehler beim Internet-Handshake',
			'NetCheckScreen.issueNicDisconnected' => 'Netzwerkkarte mit keinem Netzwerk verbunden (Kabel getrennt, WLAN aus oder Flugmodus)',
			'NetCheckScreen.suggestNicCheck' => 'Bitte prüfen Sie Ethernet-Kabel, WLAN-Verbindung oder Adapterstatus',
			'NetCheckScreen.suggestNicReset' => 'Deaktivieren und aktivieren Sie den Netzwerkadapter in den Systemeinstellungen neu',
			'NetCheckScreen.issueNicGatewayUnreachable' => 'Mit LAN verbunden, aber externes Gateway nicht erreichbar (Captive Portal, Anmeldung erforderlich oder Router offline)',
			'NetCheckScreen.suggestNicGateway' => 'Routerstatus prüfen oder Browser öffnen, um die Web-Anmeldung abzuschließen',
			'NetCheckScreen.issueDnsPollution' => 'Lokaler DNS-Dienst antwortet nicht; mögliche DNS-Verfälschung oder Gateway-Hijacking',
			'NetCheckScreen.suggestDnsReset' => 'System-DNS zurücksetzen oder verschlüsseltes DNS (DoH/DoT) in Wmimo aktivieren',
			'NetCheckScreen.actionFlushDns' => 'System-DNS-Cache leeren',
			'NetCheckScreen.suggestDnsSlow' => 'DNS-Latenz ist hoch; erwägen Sie verschlüsseltes DNS',
			'NetCheckScreen.issueDnsFailed' => 'Lokale DNS-Auflösung fehlgeschlagen; Domains können nicht in IP-Adressen aufgelöst werden',
			'NetCheckScreen.suggestDnsFlush' => 'Klicken Sie zum Leeren des DNS-Cache oder aktivieren Sie verschlüsseltes DNS in den Einstellungen',
			'NetCheckScreen.issueCorePortConflict' => 'Portkonflikt erkannt! Eine andere Proxy-App oder ein Dienst belegt den Port',
			'NetCheckScreen.suggestCoreChangePort' => 'Beenden Sie andere Proxy-Clients vollständig oder ändern Sie den Port in Wmimo',
			'NetCheckScreen.actionRestartCore' => 'Kern neu starten',
			'NetCheckScreen.issueCoreStopped' => 'Der Wmimo-Kernprozess ist derzeit gestoppt',
			'NetCheckScreen.suggestCoreStart' => 'Aktivieren Sie den Verbindungsschalter auf der Startseite oder starten Sie den Kern unten',
			'NetCheckScreen.actionStartCore' => 'Kernprozess starten',
			'NetCheckScreen.issueCoreFrozen' => 'Kernprozess reagiert nicht oder API-Authentifizierung stimmt nicht überein',
			'NetCheckScreen.suggestCoreRestart' => 'Starten Sie den Kern neu, um den Dienst wiederherzustellen',
			'NetCheckScreen.suggestCoreReinstall' => 'Starten Sie den Kern neu oder installieren Sie die Diensttreiber erneut',
			'NetCheckScreen.issueProxyZombie' => 'Verwaister Systemproxy leitet Datenverkehr an einen inaktiven Port weiter und unterbricht das Internet',
			'NetCheckScreen.suggestProxyReset' => 'Klicken Sie unten auf „Systemproxy bereinigen & zurücksetzen“, um den Internetzugang sofort wiederherzustellen',
			'NetCheckScreen.actionResetProxy' => 'Systemproxy bereinigen & zurücksetzen',
			'NetCheckScreen.issueProxyBlocked' => 'Systemproxy wurde nicht übernommen, möglicherweise durch Antivirenprogramm oder Rechte blockiert',
			'NetCheckScreen.suggestProxyReapply' => 'Klicken Sie unten, um den Systemproxy erneut zu registrieren und anzuwenden',
			'NetCheckScreen.actionReapplyProxy' => 'Systemproxy erneut anwenden',
			'NetCheckScreen.issueProxyRead' => 'Nicht-kritischer Fehler beim Lesen der Systemproxy-Einstellungen',
			'NetCheckScreen.issueHandshakeBlocked' => 'Aktueller Proxy-Knoten kann keine Internetverbindung herstellen; Handshake fehlgeschlagen oder blockiert',
			'NetCheckScreen.suggestHandshakeSwitch' => 'Der Knoten ist möglicherweise offline oder nicht erreichbar; bitte wechseln Sie zu einem anderen Knoten',
			'NetCheckScreen.suggestHandshakeSlow' => ({required Object delay}) => 'Hohe Knotenlatenz (${delay} ms); testen und wählen Sie einen näheren Knoten',
			'NetCheckScreen.suggestHandshakeCheck' => 'Knotenkonfiguration prüfen oder Ziel für den Latenztest ändern',
			'NetCheckScreen.conclusionPerfect' => 'Alles optimal! Alle Netzwerkknoten und Proxy-Konfigurationen arbeiten einwandfrei.',
			'NetCheckScreen.conclusionGood' => 'Verbindung weitgehend normal, nur geringfügige Latenz oder unkritische Hinweise erkannt.',
			'NetCheckScreen.conclusionWarning' => 'Probleme im Netzwerk- oder Proxy-Pfad erkannt; nutzen Sie unten die 1-Klick-Reparatur.',
			'NetCheckScreen.conclusionCritical' => 'Schwere Netzwerkblockade! Lokales Netzwerk getrennt oder Proxy-Kern blockiert.',
			'NetCheckScreen.valProxyTunActive' => ({required Object mode}) => 'Virtueller TUN-Adapter aktiv (${mode})',
			'NetCheckScreen.fakeIpActive' => ({required Object ip}) => 'Fake-IP aktiv (${ip})',
			'SpeedTestScreen.title' => 'Geschwindigkeitstest',
			'SpeedTestScreen.startTest' => 'Test starten',
			'SpeedTestScreen.stopTest' => 'Test stoppen',
			'SpeedTestScreen.reTest' => 'Erneut testen',
			'SpeedTestScreen.ready' => 'Bereit',
			'SpeedTestScreen.testingPing' => 'Ping & Jitter werden getestet...',
			'SpeedTestScreen.testingDownload' => 'Download-Geschwindigkeit wird getestet...',
			'SpeedTestScreen.testingUpload' => 'Upload-Geschwindigkeit wird getestet...',
			'SpeedTestScreen.completed' => 'Test abgeschlossen',
			'SpeedTestScreen.stopped' => 'Gestoppt',
			'SpeedTestScreen.ping' => 'Ping',
			'SpeedTestScreen.jitter' => 'Jitter',
			'SpeedTestScreen.download' => 'Download',
			'SpeedTestScreen.upload' => 'Upload',
			'SpeedTestScreen.currentProxy' => 'Aktueller Proxy',
			'SpeedTestScreen.directConnection' => 'Direktmodus',
			'SpeedTestScreen.server' => 'Testserver',
			'SpeedTestScreen.serverLocation' => 'Serverstandort',
			'SpeedTestScreen.realtimeSpeed' => 'Echtzeit-Geschwindigkeitskurve',
			'SpeedTestScreen.peakSpeed' => 'Spitzenwert',
			'SpeedTestScreen.avgSpeed' => 'Durchschnitt',
			'SpeedTestScreen.testHistory' => 'Verlauf',
			'SpeedTestScreen.clearHistory' => 'Verlauf leeren',
			'SpeedTestScreen.proxyNotRunningTip' => 'Proxy-Kern läuft nicht. Verbinden Sie sich zuerst oder wechseln Sie in den Direktmodus.',
			'SpeedTestScreen.switchToDirect' => 'Direkt nutzen',
			'SpeedTestScreen.testFailedNoData' => 'Geschwindigkeitstest fehlgeschlagen: Server nicht erreichbar. Netzwerk prüfen oder Server wechseln.',
			'SpeedTestScreen.activeNode' => 'Aktiver Ausgangsknoten',
			'SpeedTestScreen.serverRegionCloudflare' => 'Globales Anycast-CDN',
			'SpeedTestScreen.serverRegionFast' => 'Streaming-Backbone',
			'SpeedTestScreen.serverRegionApple' => 'Apple / Akamai Edge-CDN',
			'SpeedTestScreen.serverRegionCachefly' => 'Globales Backbone-CDN',
			'SpeedTestScreen.gradeS' => 'Stufe S',
			'SpeedTestScreen.gradeSDesc' => 'Pro-eSports-Niveau / extrem flüssig',
			'SpeedTestScreen.gradeA' => 'Stufe A',
			'SpeedTestScreen.gradeADesc' => 'Stabil & flüssig / problemlos',
			'SpeedTestScreen.gradeB' => 'Stufe B',
			'SpeedTestScreen.gradeBDesc' => 'Leichte Latenz / Gelegenheitsspiele',
			'SpeedTestScreen.gradeC' => 'Stufe C',
			'SpeedTestScreen.gradeCDesc' => 'Hohe Latenz / besserer Knoten empfohlen',
			'SpeedTestScreen.stream8k' => '8K Ultra HD',
			'SpeedTestScreen.stream8kDesc' => 'Sofortiger Start / verlustfreie Qualität',
			'SpeedTestScreen.stream4k' => '4K UHD',
			'SpeedTestScreen.stream4kDesc' => 'Flüssige Wiedergabe / Dolby Vision',
			'SpeedTestScreen.stream1080pDesc' => 'Full HD / nahtlose Wiedergabe',
			'SpeedTestScreen.streamSd' => 'SD',
			'SpeedTestScreen.streamSdDesc' => 'Leichtes Puffern / einfaches Surfen',
			'SpeedTestScreen.meetingExcellent' => 'Ausgezeichnet',
			'SpeedTestScreen.meetingExcellentDesc' => 'HD-Videokonferenzen / verzögerungsfrei',
			'SpeedTestScreen.meetingGood' => 'Gut',
			'SpeedTestScreen.meetingGoodDesc' => 'Klare & stabile Sprach-/Videoanrufe',
			'SpeedTestScreen.meetingFair' => 'Mittel',
			'SpeedTestScreen.meetingFairDesc' => 'Langsamer Upload / Audio empfohlen',
			'SpeedTestScreen.reportTitle' => 'Wmimo Geschwindigkeitstest-Bericht',
			'SpeedTestScreen.reportTestNode' => 'Testknoten',
			'SpeedTestScreen.reportModeProxy' => 'Proxy',
			'SpeedTestScreen.reportModeDirect' => 'Direkt',
			'SpeedTestScreen.reportGaming' => 'Gaming',
			'SpeedTestScreen.reportStreaming' => 'Streaming',
			'SpeedTestScreen.reportMeeting' => 'Videokonferenz',
			'SpeedTestScreen.reportTestTime' => 'Testzeitpunkt',
			'loginScreen.login' => 'Anmelden',
			'loginScreen.register' => 'Konto registrieren',
			'loginScreen.forgotPassword' => 'Passwort vergessen',
			'loginScreen.provider' => 'Anbieter',
			'loginScreen.providerName' => '${_root.loginScreen.provider} Code/Alias/URL',
			'loginScreen.providerNameRequired' => 'Bitte geben Sie Code/Alias/URL für ${_root.loginScreen.provider} ein',
			'loginScreen.account' => 'Konto',
			'loginScreen.accountRequired' => 'Bitte Konto eingeben',
			'loginScreen.email' => 'E-Mail',
			'loginScreen.emailRequired' => 'Bitte E-Mail-Adresse eingeben',
			'loginScreen.password' => 'Passwort',
			'loginScreen.passwordRequired' => 'Bitte Passwort eingeben',
			'loginScreen.validEmailRequired' => 'Bitte eine gültige E-Mail-Adresse eingeben',
			'loginScreen.passwordMinLength' => ({required Object minLength}) => 'Passwort muss mindestens ${minLength} Zeichen lang sein',
			'loginScreen.unsupportedProvider' => 'Nicht unterstützter ${_root.loginScreen.provider}',
			'loginScreen.unsupportedProviderType' => 'Nicht unterstützter ${_root.loginScreen.provider}-Typ',
			'loginScreen.unActivedProvider' => 'Anmeldefunktion ist nicht aktiviert',
			'loginScreen.providerLoginSupportRequired' => ({required Object p}) => 'Bitte fordern Sie den Anbieter-Code/Alias bei Ihrem ${_root.loginScreen.provider} an.\nInformationen zur ${_root.loginScreen.provider}-Integration finden Sie unter: ${p}',
			'loginScreen.providerDisclaimer' => 'Hinweis: ${_root.loginScreen.provider} ist ein Drittanbieterdienst und steht in keiner Verbindung zu dieser App',
			'loginScreen.createSessionFailed' => 'Sitzung konnte nicht erstellt werden, bitte Anbieter oder Konto prüfen',
			'main.tray.menuOpen' => 'Fenster anzeigen',
			'main.tray.menuExit' => 'Beenden',
			'main.tray.coreDisconnected' => 'Getrennt',
			'main.tray.coreRunning' => 'Verbunden',
			'main.tray.startProxy' => 'Verbinden',
			'main.tray.stopProxy' => 'Trennen',
			'main.tray.restartCore' => 'Kern neu starten',
			'main.tray.systemProxyItem' => 'Systemproxy',
			'main.tray.tunModeItem' => 'TUN-Modus',
			'main.tray.outboundMode' => 'Proxy-Modus',
			'main.tray.modeRule' => 'Regel',
			'main.tray.modeGlobal' => 'Global',
			'main.tray.modeDirect' => 'Direkt',
			'main.tray.profilesMenu' => 'Profile',
			'main.tray.updateAllProfiles' => 'Alle Profile aktualisieren',
			'main.tray.proxyNodes' => 'Proxy-Knoten',
			'main.tray.tools' => 'Werkzeuge',
			'main.tray.copyProxyCmd' => 'Proxy-Befehl kopieren',
			'main.tray.delayTestAll' => 'Alle Knoten testen',
			'main.tray.openDashboard' => 'Dashboard öffnen',
			'main.tray.resetSystemProxy' => 'Netzwerk reparieren / Systemproxy zurücksetzen',
			'main.tray.copyCmdPowerShell' => 'PowerShell-Befehl',
			'main.tray.copyCmdCmd' => 'CMD-Befehl',
			'main.tray.copyCmdBash' => 'Bash/Zsh-Befehl',
			'meta.enable' => 'Aktivieren',
			'meta.disable' => 'Deaktivieren',
			'meta.open' => 'Öffnen',
			'meta.close' => 'Schließen',
			'meta.quit' => 'Beenden',
			'meta.add' => 'Hinzufügen',
			'meta.addSuccess' => 'Erfolgreich hinzugefügt',
			'meta.addFailed' => ({required Object p}) => 'Hinzufügen fehlgeschlagen: ${p}',
			'meta.remove' => 'Entfernen',
			'meta.removeConfirm' => 'Möchten Sie dies wirklich löschen?',
			'meta.edit' => 'Bearbeiten',
			'meta.view' => 'Ansehen',
			'meta.remark' => 'Bemerkung',
			'meta.byDefault' => 'Standard',
			'meta.editRemark' => 'Bemerkung bearbeiten',
			'meta.more' => 'Mehr',
			'meta.tips' => 'Hinweis',
			'meta.selectAll' => 'Alle auswählen',
			'meta.copy' => 'Kopieren',
			'meta.paste' => 'Einfügen',
			'meta.cut' => 'Ausschneiden',
			'meta.save' => 'Speichern',
			'meta.ok' => 'OK',
			'meta.cancel' => 'Abbrechen',
			'meta.faq' => 'FAQ',
			'meta.doc' => 'Dokumentation',
			'meta.htmlTools' => 'HTML-Werkzeuge',
			'meta.download' => 'Download',
			'meta.loading' => 'Wird geladen...',
			'meta.days' => 'Tage',
			'meta.hours' => 'Stunden',
			'meta.minutes' => 'Minuten',
			'meta.seconds' => 'Sekunden',
			'meta.milliseconds' => 'Millisekunden',
			'meta.protocol' => 'Protokoll',
			'meta.search' => 'Suchen',
			'meta.custom' => 'Benutzerdefiniert',
			'meta.connect' => 'Verbinden',
			'meta.disconnect' => 'Trennen',
			'meta.connected' => 'Verbunden',
			'meta.disconnected' => 'Getrennt',
			'meta.connecting' => 'Verbinde...',
			'meta.connectTimeout' => 'Verbindungs-Zeitüberschreitung',
			'meta.timeout' => 'Zeitüberschreitung',
			'meta.timeoutDuration' => 'Zeitüberschreitungsdauer',
			'meta.latency' => 'Latenz',
			'meta.latencyTest' => 'Latenztest',
			'meta.networkCheck' => 'Netzwerkdiagnose',
			'meta.speedTest' => 'Geschwindigkeitstest',
			'meta.language' => 'Sprache',
			'meta.next' => 'Weiter',
			'meta.done' => 'Fertig',
			'meta.apply' => 'Anwenden',
			'meta.refresh' => 'Aktualisieren',
			'meta.retry' => 'Erneut versuchen?',
			'meta.update' => 'Aktualisieren',
			'meta.updateInterval' => 'Aktualisierungsintervall',
			'meta.updateFailed' => ({required Object p}) => 'Aktualisierung fehlgeschlagen: ${p}',
			'meta.updateInterval5mTips' => 'Minimum: 5 Min.',
			'meta.updateIntervalPreferByProfile' => 'Anbietereinstellungen bevorzugen',
			'meta.none' => 'Keine',
			'meta.reset' => 'Zurücksetzen',
			'meta.resetConfirm' => 'Möchten Sie wirklich alle App-Einstellungen zurücksetzen?',
			'meta.resetSuccess' => 'App-Einstellungen wurden auf Standardwerte zurückgesetzt',
			'meta.resetCoreConfirm' => 'Möchten Sie wirklich alle Kerneinstellungen und Überschreibungen zurücksetzen?',
			'meta.resetCoreSuccess' => 'Kerneinstellungen wurden auf Standardwerte zurückgesetzt',
			'meta.authentication' => 'Authentifizierung',
			'meta.submit' => 'Absenden',
			'meta.user' => 'Benutzer',
			'meta.account' => 'Konto',
			'meta.password' => 'Passwort',
			'meta.decryptPassword' => 'Entschlüsselungspasswort',
			'meta.required' => 'Erforderlich',
			'meta.go' => 'Fortfahren',
			'meta.sudoPassword' => 'sudo-Passwort (für TUN-Modus erforderlich)',
			'meta.other' => 'Sonstiges',
			'meta.dns' => 'DNS',
			'meta.url' => 'URL',
			'meta.urlInvalid' => 'Ungültige URL',
			'meta.urlCannotEmpty' => 'Link darf nicht leer sein',
			'meta.urlTooLong' => 'URL ist zu lang (>8182)',
			'meta.copyUrl' => 'Link kopieren',
			'meta.openUrl' => 'Link öffnen',
			'meta.shareUrl' => 'Link teilen',
			'meta.coreSettingTips' => 'Hinweis: Nach Änderungen an der Konfiguration ist eine Neuverbindung erforderlich',
			'meta.overwrite' => 'Überschreiben',
			'meta.overwriteCustom' => 'Benutzerdefinierte Überschreibung',
			'meta.overwriteAppend' => 'Anhängen',
			'meta.overwriteTips' => 'Originalprofil <- Benutzerdefiniert <- App-Überschreibung',
			'meta.noOverwrite' => 'Nicht überschreiben',
			'meta.overwriteSettings' => 'Überschreibungseinstellungen',
			'meta.diversionTemplates' => 'Routing-Vorlagen',
			'meta.ruleProviders' => 'Regelsätze (RuleSet)',
			'meta.ruleTemplates' => 'Regelvorlagen',
			'meta.proxyGroupsTemplates' => 'Gruppenvorlagen',
			'meta.proxyGroups' => 'Proxy-Gruppen',
			'meta.proxyNodeList' => 'Proxy-Knotenliste',
			'meta.proxyNodeFailure' => ({required Object p}) => 'Folgende Proxy-Knoten sind abgelaufen und wurden automatisch entfernt: ${p}',
			'meta.externalController' => 'Externer Controller',
			'meta.secret' => 'Geheimschlüssel',
			'meta.tcpConcurrent' => 'Paralleler TCP-Handshake',
			'meta.globalClientFingerprint' => 'Globaler TLS-Fingerabdruck',
			'meta.allowLanAccess' => 'Zugriff aus dem LAN erlauben',
			'meta.mixedPort' => 'Gemischter Proxy-Port',
			'meta.logLevel' => 'Protokollstufe',
			'meta.findProcessMode' => 'Prozesserkennungsmodus',
			'meta.tcpkeepAliveInterval' => 'TCP-Keep-Alive-Intervall',
			'meta.delayTestUrl' => 'Latenztest-URL',
			'meta.delayTestTimeout' => 'Latenztest-Timeout (ms)',
			'meta.tun' => 'TUN',
			'meta.ntp' => 'NTP',
			'meta.tls' => 'TLS',
			'meta.geo' => 'GEO',
			'meta.geoDownloadByProxy' => 'Geo-Regelsätze über Proxy laden',
			'meta.geoRulesetTips' => 'Geosite/Geoip werden in entsprechende RuleSets umgewandelt',
			'meta.asnNotSupportInIosTips' => 'Aufgrund von iOS-Speicherbeschränkungen werden IP-ASN- und SRC-IP-ASN-Regeln unter iOS ignoriert.',
			'meta.sniffer' => 'Sniffer',
			'meta.userAgent' => 'UserAgent',
			'meta.launchAtStartup' => 'Beim Systemstart starten',
			'meta.launchAtStartupRunAsAdmin' => 'Bitte starten Sie Wmimo als Administrator neu',
			'meta.launchAtStartupMacTips' => 'Registriert einen Benutzer-LaunchAgent (~/Library/LaunchAgents). Falls Wmimo unter macOS 13+ nicht automatisch startet, erlauben Sie es unter Systemeinstellungen → Allgemein → Anmeldeobjekte.',
			'meta.launchAtStartupLinuxTips' => 'Erstellt einen XDG-Autostart-Eintrag (~/.config/autostart). Bei Verwendung eines AppImage bewahren Sie die Datei an einem festen Ort auf.',
			'meta.launchAtStartupOpenSystemSettings' => 'Autostart-Eintrag verwalten',
			'meta.launchAtStartupMacTranslocationError' => 'Wmimo läuft aus einem temporären macOS App-Translocation-Pfad. Bitte verschieben Sie Wmimo.app in den Ordner „Programme“, bevor Sie den Autostart aktivieren.',
			'meta.tunModeRunAsAdmin' => 'Der TUN-Modus erfordert Administratorrechte. Bitte starten Sie die App als Administrator neu',
			'meta.tunSwitchToSystemProxy' => 'Möchten Sie vorübergehend in den [Systemproxy-Modus] wechseln, um die Verbindung fortzusetzen?',
			'meta.tunCreateAdapterFailedAdmin' => 'Virtueller TUN-Adapter konnte nicht erstellt werden: Zugriff verweigert.\nDer TUN-Modus erfordert Administratorrechte. Bitte mit Rechtsklick [Als Administrator ausführen] wählen oder den TUN-Modus deaktivieren und den Systemproxy verwenden.',
			'meta.portableMode' => 'Portabler Modus',
			'meta.portableModeDisableTips' => 'Um den portablen Modus zu beenden, schließen Sie [Wmimo] und löschen Sie manuell den Ordner [portable] im selben Verzeichnis wie [wmimo.exe]',
			'meta.systemProxy' => 'Systemproxy',
			'meta.autoConnectAfterLaunch' => 'Nach dem Start automatisch verbinden',
			'meta.autoConnectAtBoot' => 'Nach dem Systemstart automatisch verbinden',
			'meta.autoConnectAtBootTips' => 'Systemunterstützung erforderlich; auf einigen Systemen muss zusätzlich [Autostart] aktiviert sein.',
			'meta.hideAfterLaunch' => 'Fenster nach dem Start ausblenden',
			'meta.autoSetSystemProxy' => 'Systemproxy bei Verbindung automatisch setzen',
			'meta.bypassSystemProxy' => 'Domains, die den Systemproxy umgehen dürfen',
			'meta.excludeFromRecent' => 'In [Letzte Apps] ausblenden',
			'meta.wakeLock' => 'Wachhalte-Sperre',
			'meta.hideVpn' => 'VPN-Symbol ausblenden',
			'meta.hideVpnTips' => 'Das Aktivieren von IPv6 führt dazu, dass diese Funktion nicht wirkt',
			'meta.hideDockIcon' => 'Dock-Symbol ausblenden',
			'meta.showTrayTraffic' => 'Datenverkehr im Tray anzeigen',
			'meta.website' => 'Webseite',
			'meta.homePage' => 'Startseite',
			'meta.rule' => 'Regel',
			'meta.global' => 'Global',
			'meta.direct' => 'Direkt',
			'meta.block' => 'Blockieren',
			'meta.qrcode' => 'QR-Code',
			'meta.qrcodeTooLong' => 'Der Text ist zu lang für die Anzeige',
			'meta.qrcodeShare' => 'QR-Code teilen',
			'meta.textToQrcode' => 'Text zu QR-Code',
			'meta.qrcodeScan' => 'QR-Code scannen',
			'meta.qrcodeScanResult' => 'Scan-Ergebnis',
			'meta.qrcodeScanFromImage' => 'Aus Bild scannen',
			'meta.qrcodeScanFromClipboard' => 'Aus Zwischenablage',
			'meta.qrcodeRecognized' => 'QR-Code erkannt',
			'meta.qrcodeDropHint' => 'Nutzen Sie die Schaltflächen oben für Screenshot oder Bildauswahl',
			'meta.confirmImport' => 'Import bestätigen',
			'meta.reScan' => 'Erneut scannen',
			'meta.qrcodeScanResultFailed' => 'Bild konnte nicht gelesen werden, bitte stellen Sie sicher, dass es ein gültiger QR-Code ist',
			'meta.qrcodeScanResultEmpty' => 'Scan-Ergebnis ist leer',
			'meta.screenshot' => 'Screenshot',
			'meta.backupAndSync' => 'Backup & Synchronisation',
			'meta.importSuccess' => 'Import erfolgreich',
			'meta.rewriteConfirm' => 'Diese Datei überschreibt die vorhandene lokale Konfiguration. Fortfahren?',
			'meta.importAndExport' => 'Import & Export',
			'meta.import' => 'Importieren',
			'meta.importFromUrl' => 'Von URL importieren',
			'meta.export' => 'Exportieren',
			'meta.send' => 'Senden',
			'meta.receive' => 'Empfangen',
			'meta.sendConfirm' => 'Senden bestätigen?',
			'meta.continueConnectConfirm' => 'Verbindung fortsetzen?',
			'meta.termOfUse' => 'Nutzungsbedingungen',
			'meta.privacyPolicy' => 'Datenschutz',
			'meta.log' => 'Protokoll',
			'meta.coreLog' => 'Kernprotokolle',
			'meta.core' => 'Kern',
			'meta.help' => 'Hilfe',
			'meta.tutorial' => 'Anleitung',
			'meta.board' => 'Dashboard',
			'meta.boardOnline' => 'Online-Dashboard verwenden',
			'meta.boardOnlineUrl' => 'Online-Dashboard-URL',
			'meta.boardLocalPort' => 'Lokaler Dashboard-Port',
			'meta.connections' => 'Verbindungen',
			'meta.closeAllConnections' => 'Alle Verbindungen schließen',
			'meta.searchConnections' => 'Verbindungen suchen (Domain/IP/Regel/Prozess)',
			'meta.noFilterResults' => 'Keine passenden Verbindungen',
			'meta.searchRules' => 'Regeln suchen (Typ/Ziel/Proxy)',
			'meta.searchProfiles' => 'Profile suchen (Name/URL/Bemerkung)',
			'meta.searchProxies' => 'Proxys suchen (Name/Region/Regex)',
			'meta.noMatchingProfiles' => 'Keine passenden Profile gefunden',
			'meta.rules' => 'Routing-Regeln',
			'meta.clear' => 'Leeren',
			'meta.copySuccess' => 'In die Zwischenablage kopiert',
			'meta.alwayOnVPN' => 'Dauerhafte Verbindung',
			'meta.disableFontScaler' => 'Schriftskalierung deaktivieren (Neustart erforderlich)',
			'meta.autoOrientation' => 'Mit dem Bildschirm drehen',
			'meta.restartTakesEffect' => 'Wird nach Neustart wirksam',
			'meta.reconnectTakesEffect' => 'Wird nach Neuverbindung wirksam',
			'meta.runtimeProfile' => 'Laufzeitprofil',
			'meta.willCompleteAfterRebootInstall' => 'Bitte starten Sie Ihr Gerät neu, um die Installation der Systemerweiterung abzuschließen',
			'meta.willCompleteAfterRebootUninstall' => 'Bitte starten Sie Ihr Gerät neu, um die Deinstallation der Systemerweiterung abzuschließen',
			'meta.requestNeedsUserApproval' => '1. Bitte [Erlauben] Sie Wmimo in [Systemeinstellungen]-[Datenschutz & Sicherheit], Systemerweiterungen zu installieren\n2. Aktivieren Sie unter [Systemeinstellungen]-[Allgemein]-[Anmeldeobjekte & Erweiterungen]-[Netzwerkerweiterungen] [wmimoServiceSE]\nDanach erneut verbinden',
			'meta.FullDiskAccessPermissionRequired' => 'Bitte aktivieren Sie die Berechtigung für wmimoServiceSE unter [Systemeinstellungen]-[Datenschutz & Sicherheit]-[Festplattenvollzugriff] und verbinden Sie sich erneut.',
			'meta.proxy' => 'Proxy',
			'meta.theme' => 'Design',
			'meta.tvMode' => 'TV-Modus',
			'meta.autoUpdate' => 'Automatische Updates',
			'meta.updateChannel' => 'Update-Kanal',
			'meta.onlineCustomerService' => 'Online-Support',
			'meta.subscriptionChannel' => 'Abonnement-Kanal',
			'meta.hasNewVersion' => ({required Object p}) => 'Neue Version ${p} verfügbar',
			'meta.autoDownloadPkg' => 'Update-Pakete automatisch laden',
			'meta.devOptions' => 'Entwickleroptionen',
			'meta.joinUs' => 'Community',
			'meta.about' => 'Über',
			'meta.name' => 'Name',
			'meta.version' => 'Version',
			'meta.notice' => 'Hinweis',
			'meta.sort' => 'Sortieren',
			'meta.recommended' => 'Empfohlen',
			'meta.innerError' => ({required Object p}) => 'Interner Fehler: ${p}',
			'meta.share' => 'Teilen',
			'meta.importFromClipboard' => 'Aus Zwischenablage importieren',
			'meta.exportToClipboard' => 'In Zwischenablage exportieren',
			'meta.server' => 'Server',
			'meta.port' => 'Port',
			'meta.donate' => 'Spenden',
			'meta.setting' => 'Einstellungen',
			'meta.settingCore' => 'Kerneinstellungen',
			'meta.settingApp' => 'App-Einstellungen',
			'meta.coreOverwrite' => 'Kern-Überschreibung',
			'meta.iCloud' => 'iCloud',
			'meta.webdav' => 'WebDAV',
			'meta.lanSync' => 'LAN-Sync',
			'meta.lanSyncNotQuitTips' => 'Verlassen Sie diese Ansicht nicht, bevor die Synchronisation abgeschlossen ist',
			'meta.deviceNoSpace' => 'Nicht genügend Speicherplatz',
			'meta.hideSystemApp' => 'System-Apps ausblenden',
			'meta.hideAppIcon' => 'App-Symbole ausblenden',
			'meta.openDir' => 'Dateiverzeichnis öffnen',
			'meta.type' => 'Typ',
			'meta.fileChoose' => 'Datei auswählen',
			'meta.filePathCannotEmpty' => 'Dateipfad darf nicht leer sein',
			'meta.fileNotExist' => ({required Object p}) => 'Datei existiert nicht: ${p}',
			_ => null,
		} ?? switch (path) {
			'meta.fileTypeInvalid' => ({required Object p}) => 'Ungültiger Dateityp: ${p}',
			'meta.uwpExemption' => 'UWP-Netzwerkisolation-Ausnahmen',
			'meta.getProfile' => 'Abonnement abrufen',
			'meta.buyProfile' => 'Abonnement kaufen',
			'meta.addProfile' => 'Abonnement hinzufügen',
			'meta.myProfiles' => 'Abonnements',
			'meta.profileEdit' => 'Profil bearbeiten',
			'meta.profileNeedActive' => 'Bitte wählen Sie dieses Profil zuerst als aktives Profil aus und starten/verbinden Sie dann neu',
			'meta.profileDownloadBackupChannel' => 'Backup-Downloadkanal aktivieren',
			'meta.profileDownloadBackupChannelTips' => 'Von Wmimo bereitgestellter Proxy-Downloadkanal (es werden keine Daten gespeichert)',
			'meta.profileEditReloadAfterProfileUpdate' => 'Nach Profilaktualisierung neu laden',
			'meta.profileRulesAppendApplePush' => 'Apple-Push-Benachrichtigungsregeln anhängen',
			'meta.profileRulesAppendProxyTips' => 'Regeln werden automatisch auf den ersten Proxy vom Typ [url-test] oder [select] in [proxy-groups] gesetzt',
			'meta.profileImport' => 'Profil importieren',
			'meta.profileAddUrlOrContent' => 'Abonnement-URL hinzufügen',
			'meta.profileUrlOrContent' => 'Abonnement-URL / Inhalt',
			'meta.profileUrlOrContentHit' => 'Abonnement-URL oder Inhalt [Erforderlich]',
			'meta.profileUrlOrContentCannotEmpty' => 'Abonnement-URL oder Inhalt darf nicht leer sein',
			'meta.overview' => 'Übersicht',
			'meta.trafficStats' => 'Datenverkehr',
			'meta.realtimeMonitor' => 'Echtzeit-Monitor',
			'meta.realtimeUpload' => 'Echtzeit-Upload',
			'meta.realtimeDownload' => 'Echtzeit-Download',
			'meta.sessionUpload' => 'Sitzungs-Upload',
			'meta.sessionDownload' => 'Sitzungs-Download',
			'meta.planUsage' => 'Tarifverbrauch',
			'meta.memoryUsage' => 'Speicher',
			'meta.remaining' => 'Verbleibend',
			'meta.expireTime' => 'Ablaufdatum',
			'meta.tunMode' => 'TUN-Modus',
			'meta.daysAgo' => ({required Object p}) => 'vor ${p} Tagen',
			'meta.hoursAgo' => ({required Object p}) => 'vor ${p} Stunden',
			'meta.lessThanOneHourAgo' => '< vor 1 Stunde',
			'meta.inUse' => 'Aktiv',
			'meta.remoteSubscription' => 'Online-Abonnement',
			'meta.noTrafficData' => 'Keine Verbrauchsdaten verfügbar',
			'meta.localProfile' => 'Lokale Datei',
			'meta.viewYamlConfig' => 'YAML-Konfiguration ansehen',
			'meta.editYamlConfig' => 'YAML-Konfiguration bearbeiten',
			'meta.copySubscriptionUrl' => 'Abonnement-URL kopieren',
			'meta.qrCode' => 'QR-Code',
			'meta.deleteProfile' => 'Profil löschen',
			'meta.noProfilesYet' => 'Noch keine Abonnements',
			'meta.addProfilePrompt' => 'Tippen Sie oben rechts auf +, um eine URL hinzuzufügen oder eine Datei zu importieren',
			'meta.subscriptionUrlCopied' => 'Abonnement-URL in die Zwischenablage kopiert',
			'meta.autoGroupTip' => ({required Object group, required Object type}) => '[${group}] ist eine automatische Gruppe (${type}), die Knoten nach Latenz/Verfügbarkeit wählt. Für manuelle Auswahl wechseln Sie bitte zu einer manuellen Gruppe.',
			'meta.switchNodeFailed' => ({required Object p}) => 'Knotenwechsel fehlgeschlagen: ${p}',
			'meta.nodeSelected' => ({required Object p}) => 'Knoten ausgewählt: ${p}',
			'meta.startingCoreAndTesting' => 'Kern wird gestartet und Latenz getestet...',
			'meta.chartMinutes' => ({required Object p}) => '${p} Min.',
			'meta.chartUpload' => 'Upload',
			'meta.chartDownload' => 'Download',
			'meta.author' => 'Autor',
			'meta.githubRepo' => 'Open-Source-Repository',
			'meta.openSourceLicense' => 'Lizenz',
			'meta.submitFeedback' => 'Feedback & Fehler melden',
			'meta.copiedToClipboard' => 'In die Zwischenablage kopiert',
			'meta.autoScrollEnabled' => 'Automatisches Scrollen aktiviert',
			'meta.autoScrollDisabled' => 'Automatisches Scrollen deaktiviert',
			'meta.pauseLogs' => 'Live-Protokolle pausieren',
			'meta.resumeLogs' => 'Live-Protokolle fortsetzen',
			'meta.scrollToLatest' => 'Zum neuesten Eintrag',
			'meta.scrollToBottom' => 'Nach unten scrollen',
			'meta.newLogsCount' => ({required Object p}) => '(${p} neue Einträge)',
			'meta.copiedLogContent' => 'Protokollinhalt kopiert',
			'meta.copyLog' => 'Protokoll kopieren',
			'meta.noLogsPrompt' => 'Noch keine Protokolle. Kernprotokolle erscheinen nach dem Start des Proxys.',
			'meta.searchLogsHint' => ' (IP, Domain, Regel, Fehler...)',
			'meta.offlinePreviewPrompt' => 'Offline-Vorschaumodus. Starten Sie den Proxy für Routing und Latenztests.',
			'meta.manualSelect' => 'Manuell',
			'meta.autoSelect' => 'Automatisch',
			'meta.speedTestGroup' => 'Gruppenlatenz testen',
			'meta.pause' => 'Pause',
			'meta.resume' => 'Fortsetzen',
			'meta.ipInfo' => 'IP-Informationen',
			'meta.ipFetching' => 'IP-Daten werden abgerufen...',
			'meta.ipCopied' => 'IP-Adresse in die Zwischenablage kopiert',
			'meta.ipLocation' => 'Standort',
			'meta.ipIsp' => 'Anbieter',
			'meta.ipTapToFetch' => 'Tippen zum Abrufen der IP-Daten',
			'meta.ipProxy' => 'Proxy-Ausgang',
			'meta.ipDirect' => 'Lokal direkt',
			'meta.ipAsn' => 'ASN',
			'meta.ipOrg' => 'Organisation',
			'meta.ipTimezone' => 'Zeitzone',
			'meta.ipCoordinates' => 'Koordinaten',
			'meta.ipMoreDetails' => 'Mehr Details',
			'meta.ipLessDetails' => 'Einklappen',
			'meta.collapseAll' => 'Alle Gruppen einklappen',
			'meta.expandAll' => 'Alle Gruppen ausklappen',
			'meta.donateTitle' => 'Wmimo unterstützen',
			'meta.donateThankYou' => 'Wmimo ist kostenlos und Open Source. Wenn es Ihr Netzwerkerlebnis verbessert, hilft Ihre Unterstützung bei der kontinuierlichen Weiterentwicklung und Pflege.',
			'meta.tokenCurrency' => 'Token',
			'meta.networkChain' => 'Netzwerk',
			'meta.depositAddress' => 'APTOS-Einzahlungsadresse',
			'meta.clickToCopy' => 'Zum Kopieren tippen',
			'meta.copyAddressBtn' => 'Adresse kopieren',
			'meta.donateAddressCopied' => 'Adresse kopiert. Vielen Dank für Ihre Unterstützung.',
			'meta.donateTip' => 'Bitte stellen Sie vor der Überweisung sicher, dass das Netzwerk APTOS gewählt ist. Kompatibel mit Bybit und jeder Aptos-Wallet.',
			'meta.qrcodeParsing' => 'QR-Code wird ausgewertet...',
			'meta.qrcodeNotFound' => 'Kein QR-Code erkannt',
			'meta.qrcodeSupportHint' => 'Unterstützt Abonnement-, Knoten- und Konfigurations-QR-Codes',
			'meta.qrcodeCameraHint' => 'QR-Code im Rahmen ausrichten zum automatischen Scannen',
			'meta.flashlight' => 'Taschenlampe',
			'meta.screenshotDesc' => 'Bildschirm erfassen',
			'meta.fromImageDesc' => 'Lokales Bild',
			'meta.fromClipboardDesc' => 'Zwischenablage lesen',
			'meta.errorPrompt' => 'Fehler',
			'meta.copied' => 'Kopiert',
			'meta.sortAndFilterNodes' => 'Knoten sortieren & filtern',
			'meta.sortOptions' => 'Sortieroptionen',
			'meta.sortDefault' => 'Standard',
			'meta.sortLatency' => 'Nach Latenz',
			'meta.sortName' => 'Name A–Z',
			'meta.sortRegion' => 'Region',
			'meta.filterOptions' => 'Filteroptionen',
			'meta.portableUpdateTip' => ({required Object version}) => 'Portabler Modus erkannt:\nAutomatische Updates innerhalb der App werden im portablen Modus nicht unterstützt. Bitte laden Sie das neueste portable ZIP aus dem Repository herunter und entpacken Sie es zum Überschreiben.\n\nNeueste Version: v${version}',
			'meta.portableModeTipTitle' => 'Hinweis zum portablen Modus',
			'meta.noNodesToSpeedTest' => 'Keine verfügbaren Knoten zum Testen',
			'meta.alreadyLatestVersion' => ({required Object version}) => 'Bereits auf der neuesten Version (v${version})',
			'meta.checkUpdateFailed' => 'Update-Prüfung fehlgeschlagen, bitte Netzwerkverbindung prüfen',
			'meta.hideTimeoutNodes' => 'Zeitüberschrittene & Offline-Knoten ausblenden',
			'meta.hideTimeoutNodesDesc' => 'Nicht erreichbare Knoten automatisch ausblenden',
			'meta.speedtestScenario' => 'Testziel-Szenario',
			'meta.speedtestScenarioSwitch' => 'Testziel-Szenario',
			'meta.speedtestScenarioDesc' => 'Ziele wählen, um reale Erreichbarkeit und Latenz zu testen',
			'meta.speedtestAllNodes' => 'Alle Knoten testen',
			'meta.retestTimeoutNodes' => 'Zeitüberschrittene Knoten erneut testen',
			'meta.switchedTargetScenario' => ({required Object target}) => 'Testziel gewechselt: ${target}',
			'meta.notTested' => 'Nicht getestet',
			'meta.timeoutOrFailed' => 'Timeout / Nicht erreichbar',
			'meta.identifiedRegion' => 'Region',
			'meta.nodeProtocol' => 'Protokoll',
			'meta.currentLatency' => 'Latenz',
			'meta.testScenario' => 'Testszenario',
			'meta.belongsToGroup' => 'Gruppe',
			'meta.copyNodeName' => 'Namen kopieren',
			'meta.nodeNameCopied' => 'Knotenname kopiert',
			'meta.testSingleNode' => 'Knoten testen',
			'meta.selectThisNode' => 'Knoten wählen',
			'meta.allNodesNormal' => 'Alle Knoten sind erreichbar, kein erneuter Test nötig',
			'meta.customUrlPrompt' => 'Benutzerdefinierte URL (z. B. http://...)',
			'meta.customTarget' => 'Benutzerdefiniertes Ziel',
			'meta.downloadFailedTip' => 'Download des Update-Pakets fehlgeschlagen. Bitte Netzwerk prüfen oder von der Webseite laden.',
			'meta.discoveredNewVersion' => ({required Object version}) => 'Neue Version gefunden: v${version}',
			'meta.preparingUpdate' => 'Update wird vorbereitet...',
			'meta.downloadingPackage' => 'Update-Paket wird heruntergeladen, bitte warten...',
			'meta.downloadUpdateNow' => 'Update jetzt laden',
			'meta.downloadFromWeb' => 'Von Webseite laden',
			'meta.switchSource' => 'Wechseln',
			'meta.serverSwitch' => 'Testserver',
			'meta.autoDetectBest' => 'Besten automatisch wählen',
			'meta.serverSwitchDesc' => 'CDN oder benutzerdefiniertes Ziel zur Verbindungsprüfung wählen',
			'meta.autoSelectedBest' => ({required Object server, required Object ping}) => 'Bester Server automatisch gewählt: ${server} (${ping} ms)',
			'meta.networkGradeTitle' => 'Netzwerkqualitäts-Bewertung',
			'meta.copyReport' => 'Bericht kopieren',
			'meta.reportCopied' => 'Bericht in die Zwischenablage kopiert, bereit zum Teilen',
			'meta.gamingExperience' => 'Gaming',
			'meta.streamingExperience' => 'Streaming',
			'meta.meetingExperience' => 'Konferenzen',
			'meta.customSpeedtestUrl' => 'Benutzerdefinierte Download-URL (https://...)',
			'meta.customSpeedtestSource' => 'Eigener Server',
			'meta.userSpecifiedUrl' => 'Benutzerdefinierte URL',
			'meta.cannotBeEmpty' => ({required Object item}) => '${item} darf nicht leer sein',
			'meta.alreadyExists' => ({required Object item}) => '${item} existiert bereits',
			'meta.installFailedWithCode' => ({required Object installer, required Object code}) => 'Installation von ${installer} fehlgeschlagen, Exit-Code: ${code}',
			'meta.resetSystemProxy' => 'Netzwerk reparieren / Systemproxy zurücksetzen',
			'meta.resetSystemProxyDesc' => 'Entfernt verwaiste Systemproxy-Einstellungen und aktualisiert das Netzwerk nach unerwarteten Abstürzen',
			'meta.resetSystemProxySuccess' => 'Systemproxy bereinigt und zurückgesetzt, Netzwerk wiederhergestellt',
			'meta.networkDiagnostics' => 'Netzwerkdiagnose & Auto-Reparatur',
			'meta.networkDiagnosticsDesc' => 'Prüft Netzwerkschnittstelle, DNS, Kernports und Proxy-Status mit 1-Klick-Reparatur',
			'meta.sortLatencyDesc' => 'Höchste Latenz',
			'meta.sortNameDesc' => 'Name Z–A',
			'meta.sortMultiplier' => 'Niedrigster Multiplikator',
			'meta.uwpLoopback' => 'UWP-Loopback-Ausnahmewerkzeug',
			'meta.uwpLoopbackDesc' => 'Erlaubt Microsoft Store, Xbox, Minecraft und UWP-Apps die Nutzung des lokalen Proxys',
			'meta.uwpExemptAllCommon' => 'Empfohlene ausnehmen',
			'meta.uwpApplySuccess' => 'UWP-Loopback-Ausnahmen erfolgreich angewendet',
			'meta.common' => 'Häufig',
			'meta.exempted' => 'Ausgenommen',
			'meta.notExempted' => 'Nicht ausgenommen',
			'meta.deselectAll' => 'Auswahl aufheben',
			'meta.userApps' => 'Benutzer-Apps',
			'meta.systemApps' => 'System-Apps',
			'meta.selectedOnly' => 'Ausgewählt',
			'meta.proxySelectedMode' => 'Nur ausgewählte Apps über Proxy',
			'meta.proxySelectedModeDesc' => 'Ausgewählte Apps nutzen den Proxy, alle anderen verbinden sich direkt',
			'meta.bypassSelectedMode' => 'Ausgewählte Apps umgehen Proxy',
			'meta.bypassSelectedModeDesc' => 'Ausgewählte Apps verbinden sich direkt, alle anderen nutzen den Proxy',
			'meta.invertSelection' => 'Auswahl umkehren',
			'meta.all' => 'Alle',
			'meta.showAppIcon' => 'App-Symbol anzeigen',
			'meta.proxySelection' => 'Proxy-Auswahl',
			'meta.regionHk' => '🇭🇰 Hongkong',
			'meta.regionJp' => '🇯🇵 Japan',
			'meta.regionSg' => '🇸🇬 Singapur',
			'meta.regionTw' => '🇹🇼 Taiwan',
			'meta.regionUs' => '🇺🇸 Vereinigte Staaten',
			'meta.regionKr' => '🇰🇷 Südkorea',
			'meta.macMoveToApplications' => 'Bitte verschieben Sie Wmimo vor dem Start in den Ordner „Programme“',
			'meta.notifCurrentNode' => 'Knoten',
			'meta.notifMode' => 'Modus',
			'meta.notifPort' => 'Port',
			'meta.notifProfile' => 'Profil',
			'meta.notifDisconnect' => 'Trennen',
			'meta.notifSwitchNode' => 'Knoten wechseln',
			'meta.notifVpnConnected' => 'VPN-Proxy verbunden',
			'meta.connectionDetails' => 'Verbindungsdetails',
			'meta.sourceAddress' => 'Quelladresse',
			'meta.destinationAddress' => 'Zieladresse',
			'meta.host' => 'Host',
			'meta.process' => 'Prozess',
			'meta.processPath' => 'Prozesspfad',
			'meta.proxyChain' => 'Proxy-Kette',
			'meta.networkProtocol' => 'Protokoll',
			'meta.trafficUpload' => 'Upload-Daten',
			'meta.trafficDownload' => 'Download-Daten',
			'meta.connectionDuration' => 'Dauer',
			'meta.connectionStart' => 'Startzeit',
			'meta.copyHost' => 'Host kopieren',
			'meta.copyAllDetails' => 'Alle Details kopieren',
			'meta.closeThisConnection' => 'Verbindung schließen',
			'meta.sortByDownload' => 'Nach Download',
			'meta.sortByUpload' => 'Nach Upload',
			'meta.sortBySpeed' => 'Nach Tempo',
			'meta.sortByDuration' => 'Nach Dauer',
			'meta.sortByHost' => 'Nach Host',
			'meta.realtimeSpeed' => 'Echtzeit-Tempo',
			'meta.totalUpload' => 'Upload gesamt',
			'meta.totalDownload' => 'Download gesamt',
			'meta.activeConnections' => 'Aktiv',
			'meta.openInFolder' => 'Im Ordner anzeigen',
			'meta.openProfilesDir' => 'Profilverzeichnis öffnen',
			'meta.profilePatches' => 'Profil-Überschreibungen',
			'meta.nodeCount' => ({required Object p}) => '${p} Knoten',
			'meta.copyFilePath' => 'Dateipfad kopieren',
			'meta.duplicateProfile' => 'Profil duplizieren',
			'meta.useThisProfile' => 'Dieses Profil verwenden',
			'meta.websiteTest' => 'Webseiten-Test',
			'meta.testAll' => 'Alle testen',
			'meta.addTestWebsite' => 'Testwebseite hinzufügen',
			'meta.websiteName' => 'Webseitenname',
			'meta.websiteUrl' => 'Test-URL',
			'meta.websiteNameHint' => 'Webseitenname (z. B. Cloudflare)',
			'meta.websiteInputEmpty' => 'Bitte Webseitenname und URL eingeben',
			'meta.autoRefresh' => 'Auto-Aktualisierung',
			'meta.currentProfile' => 'Aktuelles Profil',
			'meta.quickActions' => 'Schnellaktionen',
			'meta.fastest' => 'Schnellster',
			'meta.hideTimeout' => 'Timeouts ausblenden',
			'meta.filteredTimeout' => 'Timeouts gefiltert',
			'meta.tunDeviceCreateFailed' => 'Virtueller TUN-Netzwerkadapter konnte nicht erstellt werden',
			'meta.test' => 'Testen',
			'meta.addWebsite' => 'Webseite hinzufügen',
			'meta.maxWebsitesReached' => 'Es können maximal 6 Testwebseiten hinzugefügt werden',
			'meta.sideBySideLayout' => 'Nebeneinander-Layout',
			'meta.sideBySideLayoutTips' => 'Dashboard-Karten und Abonnementlisten auf breiten Bildschirmen nebeneinander anzeigen',
			'meta.uiAnimations' => 'UI-Animationen',
			'meta.uiAnimationsTips' => 'Sanfte Übergänge für Seitenwechsel, Statusanzeigen und Karten aktivieren',
			'meta.homeCardsManage' => 'Dashboard-Karten',
			'meta.homeCardsManageTips' => 'Sichtbarkeit der Karten auf der Startseite anpassen',
			'meta.cardTrafficChart' => 'Datenverkehrsstatistik',
			'meta.cardWebsiteTest' => 'Webseiten-Latenztest',
			'meta.cardIpInfo' => 'IP- & Ausgangsinfos',
			'meta.cardSubscription' => 'Abonnement & Kontingent',
			'meta.cardQuickActions' => 'Schnellwerkzeuge',
			'meta.resetDefaultCards' => 'Standard wiederherstellen',
			'meta.collapseAllCards' => 'Alle einklappen',
			'meta.expandAllCards' => 'Alle ausklappen',
			'meta.sectionGeneral' => 'Allgemein & Kern',
			'meta.sectionRoutingTools' => 'Routing, Kette & Diagnose',
			'meta.sectionData' => 'Daten & Sync',
			'meta.sectionSupport' => 'Hilfe & Über',
			'meta.sectionAppearance' => 'Darstellung & Verhalten',
			'meta.sectionNetworkSub' => 'Speedtest & Anfragen',
			'meta.sectionDesktop' => 'Desktop-Integration (Autostart, Tray & Proxy)',
			'meta.sectionMobile' => 'Mobil-Hintergrund & Berechtigungen',
			'meta.sectionLaunchConnect' => 'Start & Verbindung',
			'meta.sectionUpdates' => 'Updates',
			'meta.sectionReset' => 'Zurücksetzen',
			'meta.sectionCoreBasic' => 'Listener & Steuerung',
			'meta.sectionCoreRouting' => 'Routing, TUN & Zugriff',
			'meta.sectionCoreRules' => 'Regeln & Überschreibung',
			'meta.sectionCoreProtocol' => 'Transport & Protokolle',
			'meta.sectionCoreServices' => 'Kerndienste',
			'meta.batteryOptimization' => 'Akkuoptimierung (Hintergrundbetrieb)',
			'meta.batteryOptimizationExempted' => 'Ausgenommen',
			'meta.batteryOptimizationRestricted' => 'Eingeschränkt (Tippen zum Erlauben)',
			'meta.appPermissionsSettings' => 'System-App-Berechtigungen',
			'meta.previewFinalConfig' => 'Endgültige Kernkonfiguration anzeigen',
			'meta.filterCategory' => ({required Object p}) => '${p} filtern',
			'meta.directModeBannerTip' => 'Direktmodus ist aktiv. Der gesamte Datenverkehr wird direkt ohne Proxy-Knoten verbunden.',
			'meta.iconUrlOptional' => 'Symbol-URL (leer lassen für automatisches Favicon)',
			'meta.schemeConnectConfirm' => 'Eine externe Anfrage möchte den Proxy verbinden. Erlauben?',
			'meta.schemeDisconnectConfirm' => 'Eine externe Anfrage möchte den Proxy trennen. Erlauben?',
			'meta.schemeReconnectConfirm' => 'Eine externe Anfrage möchte den Proxy neu verbinden. Erlauben?',
			'meta.tvModeTips' => 'Optimiert für Android TV & Steuerkreuz-Fernbedienungen: Fokus-Führung, Eingabedialog bei Auswahl und kontrastreicher Fokusrahmen',
			'meta.tapQrToEnlarge' => 'QR-Code zum Vergrößern antippen',
			'meta.keepVpnOnTaskRemoved' => 'Verbindung beim Entfernen aus letzten Apps halten',
			'meta.keepVpnOnTaskRemovedTips' => 'VPN beim Wischen aus den letzten Apps verbunden lassen; über die Benachrichtigung trennen',
			'meta.tunMtuTips' => 'Empfohlen 1280-1500 (Standard 1500), bis 9000 für Jumbo-Frames; TUN danach neu verbinden',
			'meta.mergeProfiles' => 'Abos zusammenführen',
			'meta.mergeProfilesDesc' => 'Knoten mehrerer Abonnements mit Quellenfilter in einem Profil vereinen',
			'meta.mergeProfilesBadge' => 'Kombiniert',
			'meta.mergeSelectSources' => 'Quellprofile wählen (mindestens 2)',
			'meta.mergeMinTwoError' => 'Bitte mindestens 2 Quellprofile auswählen',
			'meta.mergeRuleSource' => 'Quelle der Routing-Regeln',
			'meta.mergeRuleDefault' => 'Integrierte Standardregeln',
			'meta.loadBalanceStrategy' => 'Load-Balance-Strategie',
			'meta.loadBalanceRoundRobin' => 'Round-Robin (Reihum wechseln)',
			'meta.loadBalanceConsistentHash' => 'Consistent Hashing (Ziel-Bindung)',
			'meta.loadBalanceRoundRobinTip' => 'Anfragen der Reihe nach über gesunde Knoten verteilen; Hashing bindet ein Ziel an einen Knoten',
			'meta.allSources' => 'Alle Quellen',
			'permission.camera' => 'Kamera',
			'permission.screen' => 'Bildschirmaufnahme',
			'permission.appQuery' => 'App-Liste abrufen',
			'permission.request' => ({required Object p}) => 'Berechtigung [${p}] aktivieren',
			'permission.requestNeed' => ({required Object p}) => 'Bitte aktivieren Sie die Berechtigung [${p}]',
			'tls.insecure' => 'Zertifikatsprüfung überspringen',
			'tls.certificate' => 'Zertifikat',
			'tls.privateKey' => 'Privater Schlüssel',
			'tls.customTrustCert' => 'Benutzerdefinierte Zertifikate',
			'tun.stack' => 'Netzwerk-Stack',
			'tun.stackGvisor' => 'gVisor',
			'tun.stackGvisorDesc' => 'Userspace-Netzwerk-Stack mit hoher Stabilität und Kompatibilität',
			'tun.stackSystem' => 'System',
			'tun.stackSystemDesc' => 'Nativer OS-Netzwerk-Stack, hohe Leistung, systemabhängig',
			'tun.stackMixed' => 'Gemischt',
			'tun.stackMixedDesc' => 'Gemischter Stack-Modus, ausgewogenes Verhältnis aus Leistung und Kompatibilität',
			'tun.stackMips' => 'MIPS (Mihomo IP Stack)',
			'tun.stackMipsDesc' => 'Hochleistungs-IP-Stack von Mihomo mit hohem Durchsatz und geringer Latenz',
			'tun.inet4Address' => 'IPv4-Gateway-Adresse',
			'tun.inet6Address' => 'IPv6-Gateway-Adresse',
			'tun.dnsHijack' => 'DNS-Hijack',
			'tun.strictRoute' => 'Striktes Routing',
			'tun.tunDefaultRoute' => 'Standardroute',
			'tun.icmpForward' => 'ICMP-Weiterleitung',
			'tun.allowBypass' => 'Apps dürfen VPN umgehen',
			'tun.appendHttpProxy' => 'HTTP-Proxy an VPN anhängen',
			'tun.bypassHttpProxyDomain' => 'Domains, die den HTTP-Proxy umgehen dürfen',
			'dns.listen' => 'Listen-Adresse',
			'dns.fakeIp' => 'fake-ip',
			'dns.fallback' => 'Fallback',
			'dns.preferH3' => 'DoH H3 bevorzugen',
			'dns.useHosts' => 'Hosts verwenden',
			'dns.useSystemHosts' => 'System-Hosts verwenden',
			'dns.enhancedMode' => 'Erweiterter Modus',
			'dns.fakeIPFilterMode' => '${_root.dns.fakeIp} Filtermodus',
			'dns.fakeIPFilter' => 'fake-ip-Filter',
			'dns.respectRules' => 'Regeln beachten',
			'dns.nameServer' => 'Nameserver',
			'dns.defaultNameServer' => '${_root.meta.byDefault} ${_root.dns.nameServer}',
			'dns.proxyNameServer' => '${_root.meta.proxy} ${_root.dns.nameServer}',
			'dns.directNameServer' => '${_root.meta.direct} ${_root.dns.nameServer}',
			'dns.fallbackNameServer' => '${_root.dns.fallback} ${_root.dns.nameServer}',
			'dns.fallbackGeoIp' => '${_root.dns.fallback} GeoIp',
			'dns.fallbackGeoIpCode' => '${_root.dns.fallback} GeoIpCode',
			'dns.flushCache' => 'DNS-Cache leeren',
			'dns.flushCacheSuccess' => 'DNS- und Fake-IP-Cache erfolgreich geleert',
			'dns.presets' => 'Schnelle DNS-Vorlagen',
			'dns.presetSpeed' => 'High-Speed Dual-Stack',
			'dns.presetSpeedDesc' => 'AliDNS DoH3 + DNSPod DoH: Schnelle lokale Verbindung, intelligentes Split-Routing',
			'dns.presetSecure' => 'Anti-Zensur & Datenschutz',
			'dns.presetSecureDesc' => 'Cloudflare DoH3 + Google DoH: Schutz vor DNS-Hijacking und Zensur',
			'dns.presetAdGuard' => 'AdGuard Werbeblocker & Sauber',
			'dns.presetAdGuardDesc' => 'AdGuard DoQ + AliDNS DoH: Tiefgehende Filterung und Datenschutz',
			'dns.overwriteDesc' => 'DNS-Konfiguration aus Abonnementprofilen überschreiben',
			'dns.enableDesc' => 'Benutzerdefinierten DNS-Resolver aktivieren',
			'dns.resetFakeIpFilter' => 'Standard wiederherstellen',
			'dns.resetFakeIpFilterConfirm' => 'Möchten Sie wirklich die empfohlene Fake-IP-Filterliste wiederherstellen?',
			'dns.dnsTester' => 'Live-DNS-Abfragediagnose',
			'dns.testQuery' => 'Testen',
			'dns.fakeIpDetected' => 'Fake-IP erkannt',
			'dns.realIpDetected' => 'Echte öffentliche IP',
			'dns.addServer' => 'DNS-Server hinzufügen',
			'dns.geoAssetsTitle' => 'GEO-Offline-Datenbanken',
			'dns.geoAssetsDesc' => 'GeoSite-Domainregeln, GeoIP- und ASN-Datenbanken verwalten',
			'dns.cdnSource' => 'Download-CDN-Spiegel',
			'dns.updateAll' => 'Alle aktualisieren',
			'dns.updateSuccess' => 'Aktualisierung erfolgreich',
			'dns.updateFailed' => 'Aktualisierung fehlgeschlagen',
			'dns.addPresetServer' => 'Vorlagen-DNS hinzufügen',
			'dns.manageFakeIpFilter' => ({required Object p}) => 'Filterliste verwalten (${p})',
			'dns.fakeIpFilterDesc' => ({required Object p}) => '${p} Domainregeln umgehen die Fake-IP-Auflösung, um Netzwerkprobleme zu vermeiden.',
			'dns.geoInstalled' => 'Installiert',
			'dns.geoNotInstalled' => 'Nicht installiert',
			'dns.geoNeverUpdated' => 'Nie',
			'dns.geoDownloading' => 'Wird geladen...',
			'dns.geoIntervalHours' => ({required Object p}) => '${p} Std.',
			'dns.geoIntervalDays' => ({required Object p}) => '${p} T.',
			'dns.cdnJsdelivrName' => 'jsDelivr Global CDN (Empfohlen)',
			'dns.cdnJsdelivrDesc' => 'Cloudflare-beschleunigtes CDN, ideal für direkten Download',
			'dns.cdnFastgitName' => 'GitHub High-Speed-Spiegel (Direkt)',
			'dns.cdnFastgitDesc' => 'Reverse-Proxy-Spiegel für GitHub Releases ohne Proxy',
			'dns.cdnGithubName' => 'GitHub Offiziell (MetaCubeX)',
			'dns.cdnGithubDesc' => 'Offizielles MetaCubeX-Releases-Repository',
			'dns.assetGeositeName' => 'GeoSite-Domainregel-Datenbank',
			'dns.assetGeositeDesc' => 'Domain-Kategorien für präzises GEOSITE-Routing',
			'dns.assetGeoipName' => 'GeoIP-Routing-Datenbank',
			'dns.assetGeoipDesc' => 'Globale IP-Subnetz-Zuordnung für GEOIP-Regeln',
			'dns.assetCountryName' => 'GeoLite2-Länderdatenbank (MMDB)',
			'dns.assetCountryDesc' => 'Wichtige MaxMind-Länderdatenbank für Kern-DNS & Routing',
			'dns.assetAsnName' => 'GeoLite2-ASN-Anbieterdatenbank',
			'dns.assetAsnDesc' => 'Erkennt Ziel-IP-Netzbetreiber und ASN (IP-ASN-Regeln)',
			'sniffer.overrideDest' => 'Überschreiben',
			'profilePatchMode.currentSelected' => 'Aktuell ausgewählt',
			'profilePatchMode.overwrite' => 'Integrierte Überschreibung',
			'profilePatchMode.noOverwrite' => 'Integriert – ohne Überschreibung',
			'protocolSniff' => 'Protokoll-Sniffing',
			'protocolSniffOverrideDestination' => 'Erkannten Domainnamen als Zieladresse der Verbindung übernehmen',
			'edgeRuntimeNotInstalled' => 'Auf diesem Gerät ist die Edge WebView2 Runtime nicht installiert, sodass die Seite nicht angezeigt werden kann. Bitte laden und installieren Sie die Edge WebView2 Runtime (x64), starten Sie die App neu und versuchen Sie es erneut.',
			'locales.en' => 'English',
			'locales.zh-CN' => '简体中文',
			'locales.zh-TW' => '繁體中文',
			'locales.ja' => '日本語',
			'locales.ko' => '한국어',
			'locales.ar' => 'العربية',
			'locales.ru' => 'Русский',
			'locales.fa' => 'فارسی',
			'locales.es' => 'Español',
			'locales.de' => 'Deutsch',
			'hotkeys.title' => 'Tastenkürzel',
			'hotkeys.enableGlobal' => 'Globale Tastenkürzel aktivieren',
			'hotkeys.enableGlobalTip' => 'Auch im Hintergrund oder bei inaktivem Fenster auf Tastenkürzel reagieren',
			'hotkeys.shortcutsList' => 'Tastenkürzel-Liste',
			'hotkeys.shortcutsDesc' => 'Systemweite Tastenkürzel und Umschalter konfigurieren',
			'hotkeys.toggleWindow' => 'Hauptfenster ein-/ausblenden',
			'hotkeys.toggleWindowTip' => 'Schnell zwischen Desktop und System-Tray umschalten',
			'hotkeys.toggleProxy' => 'Proxy verbinden / trennen',
			'hotkeys.toggleProxyTip' => 'Proxy-Verbindungsstatus mit einem Tastendruck umschalten',
			'hotkeys.toggleSystemProxy' => 'Systemproxy umschalten',
			'hotkeys.toggleSystemProxyTip' => 'Systemproxy schnell ein- oder ausschalten',
			'hotkeys.cycleMode' => 'Routing-Modus durchschalten',
			'hotkeys.cycleModeTip' => 'Nacheinander wechseln: Regel ➔ Global ➔ Direkt',
			'hotkeys.resetDefault' => 'Auf Standard zurücksetzen',
			'hotkeys.toggleTun' => 'TUN-Modus umschalten',
			'hotkeys.toggleTunTip' => 'Virtuellen TUN-Adapter schnell ein- oder ausschalten',
			'hotkeys.pressShortcut' => 'Tastenkürzel drücken…',
			'hotkeys.recordHint' => 'Zum Ändern klicken (Esc abbrechen, Rücktaste löschen)',
			'hotkeys.unbound' => 'Nicht belegt',
			'hotkeys.conflictTip' => ({required Object action}) => 'Konflikt mit „${action}“',
			'hotkeys.modifierRequired' => 'Mindestens eine Modifikatortaste erforderlich (Ctrl / Alt / Shift / ⌘)',
			'hotkeys.registerFailed' => 'Registrierung fehlgeschlagen (evtl. belegt)',
			'hotkeys.clearShortcut' => 'Tastenkürzel löschen',
			'chain_proxy.title' => 'Ketten-Proxy',
			'chain_proxy.desc' => 'Verketten Sie 2+ Knoten (Eingang ➔ Transit ➔ Ausgang) über dialer-proxy, um niedrige Latenz mit Wohn-IP-Freischaltung zu kombinieren und automatisch mit Auswahlgruppen zu synchronisieren.',
			'chain_proxy.add' => 'Neuer Ketten-Proxy',
			'chain_proxy.edit' => 'Ketten-Proxy bearbeiten',
			'chain_proxy.delete' => 'Löschen',
			'chain_proxy.delete_confirm' => 'Möchten Sie diesen Ketten-Proxy wirklich löschen?',
			'chain_proxy.name' => 'Name des Ketten-Proxys',
			'chain_proxy.name_hint' => 'z. B. HK Transit ➔ US Residential',
			'chain_proxy.hop1' => 'Hop 1: Eingangs-Relay (Transit)',
			'chain_proxy.hop1_select_title' => 'Hop-1-Knoten wählen (Eingangs-Relay)',
			'chain_proxy.hop1_placeholder' => 'Hop-1-Knoten',
			'chain_proxy.hop2' => 'Hop 2: Ausgangsknoten (Ziel)',
			'chain_proxy.hop2_select_title' => 'Hop-2-Knoten wählen (Ausgangsknoten)',
			'chain_proxy.hop2_placeholder' => 'Hop-2-Knoten',
			'chain_proxy.select_node' => 'Tippen zum Auswählen eines Knotens',
			'chain_proxy.preview' => 'Topologie-Vorschau',
			'chain_proxy.local_device' => 'Gerät',
			'chain_proxy.internet' => 'Internet',
			'chain_proxy.save_success' => 'Ketten-Proxy gespeichert & mit Auswahlgruppen synchronisiert',
			'chain_proxy.empty_tip' => 'Noch keine Ketten-Proxys. Tippen Sie oben, um einen zu erstellen.',
			'chain_proxy.test_latency' => 'Ping',
			'chain_proxy.node_missing_warning' => 'Einige Hops existieren im aktuellen Profil nicht und wurden sicher übersprungen.',
			'chain_proxy.name_empty_warning' => 'Bitte einen Namen für den Ketten-Proxy eingeben',
			'chain_proxy.hop1_empty_warning' => 'Bitte den Eingangsknoten auswählen',
			'chain_proxy.hop2_empty_warning' => 'Bitte den Ausgangsknoten auswählen',
			'chain_proxy.hop_same_warning' => 'Hops derselben Kette dürfen denselben Knoten nicht wiederholen',
			'chain_proxy.active_count' => ({required Object active, required Object total}) => '${active} / ${total} aktiv',
			'chain_proxy.hop_count_badge' => ({required Object count}) => '${count} Hops',
			'chain_proxy.hop_entry' => 'Hop 1: Eingangs-Relay',
			'chain_proxy.hop_transit' => ({required Object index}) => 'Hop ${index}: Transit',
			'chain_proxy.hop_exit' => ({required Object index}) => 'Hop ${index}: Ausgangsknoten',
			'chain_proxy.add_transit_hop' => 'Transit-Hop hinzufügen',
			'chain_proxy.swap_hops' => 'Benachbarte Hops tauschen',
			'chain_proxy.remove_hop' => 'Hop entfernen',
			'chain_proxy.reset_name' => 'Automatisch aus Hops benennen',
			'chain_proxy.use_now' => 'Jetzt nutzen',
			'chain_proxy.switched_to_chain' => ({required Object group, required Object name}) => '„${group}“ zu „${name}“ gewechselt',
			'chain_proxy.enable_before_use' => 'Bitte aktivieren Sie diesen Ketten-Proxy zuerst',
			'chain_proxy.enable_before_test' => 'Bitte aktivieren Sie diesen Ketten-Proxy vor dem Latenztest',
			'chain_proxy.hop_duplicate_warning' => 'Doppelte Knoten in derselben Kette sind nicht zulässig',
			'chain_proxy.hop_group_not_exit_warning' => 'Transit- und Ausgangs-Hops müssen konkrete Proxy-Knoten sein, keine Gruppen',
			'chain_proxy.picker_entry_hint' => 'Der Eingangs-Hop unterstützt sowohl Proxy-Knoten als auch Richtliniengruppen',
			'chain_proxy.picker_node_only_hint' => 'Transit- und Ausgangs-Hops unterstützen nur konkrete Proxy-Knoten',
			'chain_proxy.hops_label' => 'Hop-Reihenfolge (Ziehen zum Sortieren / Tauschen)',
			'chain_proxy.all_nodes' => 'Alle',
			'widget.statusTitle' => 'Knotenstatus',
			'widget.statusDesc' => 'VPN-Status und Latenz ansehen sowie Proxy mit einem Tipp umschalten',
			'widget.trafficTitle' => 'Live-Datenverkehr',
			'widget.trafficDesc' => 'Upload-/Download-Geschwindigkeit, Sitzungsdaten und Kontingent überwachen',
			'widget.quickSwitchTitle' => 'Schnellwechsel',
			'widget.quickSwitchDesc' => 'Knoten, Modi und Profile direkt vom Startbildschirm wechseln',
			'widget.upload' => 'Upload',
			'widget.download' => 'Download',
			'widget.sessionTotal' => 'Sitzung',
			'widget.quota' => 'Kontingent',
			'widget.remaining' => 'Rest',
			'widget.noProfile' => 'Kein Profil',
			'widget.noNodes' => 'Keine Knoten',
			'widget.tapToConnect' => 'Zum Verbinden tippen',
			'widget.tapToDisconnect' => 'Zum Trennen tippen',
			'widget.modeRule' => 'Regel',
			'widget.modeGlobal' => 'Global',
			'widget.modeDirect' => 'Direkt',
			'widget.refresh' => 'Aktualisieren',
			'widget.switchNode' => 'Knoten wechseln',
			'widget.switchProfile' => 'Profil wechseln',
			_ => null,
		};
	}
}
