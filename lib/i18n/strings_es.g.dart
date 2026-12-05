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
class TranslationsEs with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEs({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.es,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <es>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key);

	late final TranslationsEs _root = this; // ignore: unused_field

	@override 
	TranslationsEs $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEs(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$WelcomeLanguageScreen$es WelcomeLanguageScreen = _Translations$WelcomeLanguageScreen$es._(_root);
	@override late final _Translations$BackupAndSyncWebdavScreen$es BackupAndSyncWebdavScreen = _Translations$BackupAndSyncWebdavScreen$es._(_root);
	@override late final _Translations$LaunchFailedScreen$es LaunchFailedScreen = _Translations$LaunchFailedScreen$es._(_root);
	@override late final _Translations$PerAppAndroidScreen$es PerAppAndroidScreen = _Translations$PerAppAndroidScreen$es._(_root);
	@override late final _Translations$UserAgreementScreen$es UserAgreementScreen = _Translations$UserAgreementScreen$es._(_root);
	@override late final _Translations$VersionUpdateScreen$es VersionUpdateScreen = _Translations$VersionUpdateScreen$es._(_root);
	@override late final _Translations$NetCheckScreen$es NetCheckScreen = _Translations$NetCheckScreen$es._(_root);
	@override late final _Translations$SpeedTestScreen$es SpeedTestScreen = _Translations$SpeedTestScreen$es._(_root);
	@override late final _Translations$loginScreen$es loginScreen = _Translations$loginScreen$es._(_root);
	@override late final _Translations$main$es main = _Translations$main$es._(_root);
	@override late final _Translations$meta$es meta = _Translations$meta$es._(_root);
	@override late final _Translations$permission$es permission = _Translations$permission$es._(_root);
	@override late final _Translations$tls$es tls = _Translations$tls$es._(_root);
	@override late final _Translations$tun$es tun = _Translations$tun$es._(_root);
	@override late final _Translations$dns$es dns = _Translations$dns$es._(_root);
	@override late final _Translations$sniffer$es sniffer = _Translations$sniffer$es._(_root);
	@override late final _Translations$profilePatchMode$es profilePatchMode = _Translations$profilePatchMode$es._(_root);
	@override String get protocolSniff => 'Sniff de Protocolo';
	@override String get protocolSniffOverrideDestination => 'El nombre de dominio Sniff sobrescribe la dirección de destino de la conexión';
	@override String get edgeRuntimeNotInstalled => 'El dispositivo actual no ha instalado el motor de ejecución Edge WebView2, por lo que la página no se puede mostrar. Descargue e instale el motor de ejecución Edge WebView2 (x64), reinicie la App e inténtelo de nuevo.';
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
	@override late final _Translations$hotkeys$es hotkeys = _Translations$hotkeys$es._(_root);
	@override late final _Translations$chain_proxy$es chain_proxy = _Translations$chain_proxy$es._(_root);
	@override late final _Translations$widget$es widget = _Translations$widget$es._(_root);
}

// Path: WelcomeLanguageScreen
class _Translations$WelcomeLanguageScreen$es implements Translations$WelcomeLanguageScreen$en {
	_Translations$WelcomeLanguageScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get welcomeTitle => 'Bienvenido a Wmimo';
	@override String get selectLanguage => 'Seleccionar idioma';
	@override String get subtitle => 'Seleccione su idioma preferido. Puede cambiarlo en cualquier momento en la configuración.';
	@override String get start => 'Comenzar';
}

// Path: BackupAndSyncWebdavScreen
class _Translations$BackupAndSyncWebdavScreen$es implements Translations$BackupAndSyncWebdavScreen$en {
	_Translations$BackupAndSyncWebdavScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get webdavServerUrl => 'URL del Servidor';
	@override String get webdavRequired => 'No puede estar vacío';
	@override String get webdavLoginFailed => 'Fallo al iniciar sesión:';
	@override String get webdavListFailed => 'Fallo al obtener la lista de archivos:';
	@override String get noBackupsYet => 'Aún no hay copias en la nube. Pulse subir arriba para crear una.';
	@override String deleteConfirm({required Object name}) => '¿Eliminar permanentemente la copia [${name}]?';
	@override String get backupSuccess => 'Copia de seguridad subida correctamente';
}

// Path: LaunchFailedScreen
class _Translations$LaunchFailedScreen$es implements Translations$LaunchFailedScreen$en {
	_Translations$LaunchFailedScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get invalidProcess => 'La aplicación no pudo iniciarse [Nombre de proceso no válido], por favor reinstale la aplicación en un directorio separado';
	@override String get invalidProfile => 'La aplicación no pudo iniciarse [Fallo al acceder al perfil], por favor reinstale la aplicación';
	@override String get invalidVersion => 'La aplicación no pudo iniciarse [Versión no válida], por favor reinstale la aplicación';
	@override String get systemVersionLow => 'La aplicación no pudo iniciarse [versión del sistema demasiado baja]';
	@override String get invalidInstallPath => 'La ruta de instalación no es válida, por favor reinstálela en una ruta válida';
}

// Path: PerAppAndroidScreen
class _Translations$PerAppAndroidScreen$es implements Translations$PerAppAndroidScreen$en {
	_Translations$PerAppAndroidScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Proxy por Aplicación';
	@override String get whiteListMode => 'Modo Lista Blanca';
	@override String get whiteListModeTip => 'Cuando está habilitado: solo las aplicaciones marcadas son proxies; cuando no está habilitado: solo las aplicaciones no marcadas son proxies';
	@override String get manualAddPackage => 'Añadir nombre de paquete manualmente';
	@override String get manualAddPackageHint => 'Ingrese los nombres de paquetes para usar proxy (separados por espacios, comas o saltos de línea, ej.: org.telegram.messenger, com.google.android.youtube):';
	@override String get quickAddPresets => 'Añadir rápidamente apps comunes para proxy';
	@override String get saveSelected => 'Guardar seleccionados';
	@override String get permissionRestrictedTip => 'El sistema restringió la lectura de la lista de aplicaciones. Toque 【Abrir configuración de permisos】 abajo para habilitar el acceso o use ajustes preestablecidos sin permisos.';
	@override String get openSystemPermission => 'Abrir configuración de permisos del sistema';
	@override String get presetApps => 'Añadir apps comunes (sin permisos)';
	@override String get requestPermissionPopup => 'Solicitar permiso (diálogo del sistema)';
	@override String get rulesAppliedLive => 'Reglas de proxy por aplicación aplicadas sin interrupciones';
	@override String get rulesChangedBanner => 'Las reglas han cambiado. Aplique para activar inmediatamente';
	@override String get applyNow => 'Aplicar ahora';
	@override String get partialPermissionBanner => 'Permiso de lista de apps restringido; solo se muestran algunas aplicaciones';
	@override String get grantPermission => 'Autorizar';
	@override String get searchHint => 'Nombre de app / Paquete';
	@override String get emptyWhitelistWarning => 'Una lista blanca vacía no aplica proxy a ninguna app. Seleccione al menos 1 app';
	@override String cleanupInvalidItems({required Object p}) => 'Limpiar ${p} inválidos';
	@override String get uninstalledBadge => 'Desinstalado';
	@override String get systemGuideTitle => 'Guía de permisos del sistema';
	@override String get systemGuideBody => '• Xiaomi / HyperOS / MIUI: Toque [Abrir configuración de permisos] abajo y active \'Obtener lista de aplicaciones\'.\n• Huawei / Honor: Ajustes -> Aplicaciones -> Wmimo -> Permisos -> active \'Leer lista de apps instaladas\'.\n• OPPO / vivo: Active \'Leer lista de aplicaciones\' en Permisos.\n• Regrese a Wmimo tras conceder el permiso para cargar automáticamente.';
	@override String configuredAppsCount({required Object p}) => '${p} aplicaciones configuradas';
}

// Path: UserAgreementScreen
class _Translations$UserAgreementScreen$es implements Translations$UserAgreementScreen$en {
	_Translations$UserAgreementScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get privacyFirst => 'Términos del Servicio y Privacidad';
	@override String get subtitle => 'Por favor, revise y acepte los siguientes términos antes de usar Wmimo';
	@override String get agreeAndContinue => 'Aceptar y Continuar';
	@override String get disagreeAndExit => 'Rechazar y Salir';
	@override String get zeroData => 'Cero Recopilación de Datos';
	@override String get localExecution => 'Ejecución Solo Local';
	@override String get zeroTelemetry => 'Sin Telemetría Comercial';
	@override String get loading => 'Cargando acuerdo...';
	@override String get privacySubtitle => 'Política de privacidad: cero recopilación y ejecución local';
	@override String get copied => 'Copiado al portapapeles';
}

// Path: VersionUpdateScreen
class _Translations$VersionUpdateScreen$es implements Translations$VersionUpdateScreen$en {
	_Translations$VersionUpdateScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String versionReady({required Object p}) => 'La nueva versión [${p}] está lista';
	@override String get update => 'Reiniciar para Actualizar';
	@override String get cancel => 'Ahora no';
	@override String get dpkgNotFoundError => 'No se detectó dpkg en este sistema, por lo que no se pueden instalar paquetes .deb.\nSe limpió la caché incompatible. Vuelva a buscar actualizaciones para obtener un paquete compatible (p. ej., pacman / AppImage).';
}

// Path: NetCheckScreen
class _Translations$NetCheckScreen$es implements Translations$NetCheckScreen$en {
	_Translations$NetCheckScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Diagnóstico de red';
	@override String get fullDiagnosticsTab => 'Diagnóstico completo';
	@override String get advancedCheckTab => 'Consulta avanzada de dominio';
	@override String get startDiagnostics => 'Iniciar diagnóstico';
	@override String get reDiagnostics => 'Repetir diagnóstico';
	@override String get diagnosing => 'Diagnosticando enlace de red...';
	@override String get healthScore => 'Puntuación de salud';
	@override String get scorePerfect => 'Excelente';
	@override String get scoreGood => 'Bueno';
	@override String get scoreWarning => 'Advertencia';
	@override String get scoreCritical => 'Bloqueado';
	@override String get oneClickRepair => 'Autorreparación inteligente';
	@override String get repairSuccess => 'Autorreparación exitosa, red restaurada';
	@override String get repairFailed => 'Reparación aplicada, puede requerir verificación manual';
	@override String get repairing => 'Ejecutando autorreparación...';
	@override String issueFound({required Object count}) => '${count} problema(s) detectado(s)';
	@override String get noIssue => 'Todas las comprobaciones superadas';
	@override String get details => 'Detalles técnicos';
	@override String get copyDetails => 'Copiar registro';
	@override String get detailsCopied => 'Registro de diagnóstico copiado al portapapeles';
	@override String get stepPhysical => 'Adaptador de red y puerta de enlace';
	@override String get stepDns => 'DNS y motor Fake-IP';
	@override String get stepCore => 'Proceso del núcleo y puertos';
	@override String get stepProxy => 'Configuración del proxy del sistema';
	@override String get stepHandshake => 'Apretón de manos de extremo a extremo';
	@override String get suggestedAction => 'Sugerencia';
	@override String get autoRepairAction => 'Reparar ahora';
	@override String get enterDomain => 'Por favor, introduzca un dominio';
	@override String get checking => 'Comprobando...';
	@override String aQueryFailed({required Object p}) => 'Fallo en consulta A: ${p}';
	@override String aaaaQueryFailed({required Object p}) => 'Fallo en consulta AAAA: ${p}';
	@override String get success => 'Éxito';
	@override String get failed => 'Fallo';
	@override String get suspectedPollution => 'Sospecha de contaminación DNS';
	@override String get domainLabel => 'Dominio';
	@override String get checkButton => 'Comprobar';
	@override String get dnsSection => '1. Consulta DNS';
	@override String get directHttpSection => '2. HTTP (vía TUN, active TUN primero)';
	@override String proxyHttpSection({required Object p}) => '3. HTTP (vía Proxy, puerto: ${p})';
	@override String get tunNotEnabled => 'TUN no está activado';
	@override String get routeTableSection => '4. Tabla de rutas';
	@override String get stepPhysicalDesc => 'Comprueba el adaptador de red físico, la IP local y la conectividad de la puerta de enlace';
	@override String get stepDnsDesc => 'Verifica la latencia de resolución DNS local y el estado del motor DNS del núcleo';
	@override String get stepCoreDesc => 'Comprueba el estado del proceso Mihomo y los puertos de escucha Mixed-Port/API';
	@override String get stepProxyDesc => 'Verifica la configuración del proxy del sistema y busca restos que causen desconexión';
	@override String get stepHandshakeDesc => 'Prueba la latencia de extremo a extremo y la conectividad a CDN global mediante el nodo activo';
	@override String get shortStepPhysical => 'Red';
	@override String get shortStepDns => 'DNS';
	@override String get shortStepCore => 'Núcleo';
	@override String get shortStepProxy => 'Proxy';
	@override String get shortStepHandshake => 'WAN';
	@override String valNicNormal({required Object p}) => 'Red conectada (${p})';
	@override String get valNicNone => 'No se encontraron interfaces de red disponibles';
	@override String get valNicGatewayTimeout => 'IP local obtenida, pero se agotó el tiempo de espera de la puerta de enlace externa';
	@override String get valNicError => 'Error al verificar la interfaz de red';
	@override String valDnsNormal({required Object p}) => 'Respuesta DNS normal (${p})';
	@override String get valDnsEmpty => 'La consulta DNS devolvió una lista vacía';
	@override String get valDnsTimeout => 'Tiempo de espera de consulta DNS agotado o fallido';
	@override String valCoreNormal({required Object port, required Object mode}) => 'Núcleo funcionando correctamente (Puerto mixto: ${port}, Modo: ${mode})';
	@override String get valCoreNotRunning => 'El servicio del núcleo no se está ejecutando';
	@override String valCorePortConflict({required Object p}) => 'El puerto ${p} está ocupado por otro programa';
	@override String get valCoreApiFailed => 'Núcleo no responde (Falló la comunicación API)';
	@override String get valCoreError => 'Error al comprobar el núcleo';
	@override String valProxyActive({required Object port}) => 'Proxy del sistema activo (127.0.0.1:${port})';
	@override String get valProxyDisabled => 'Proxy del sistema desactivado (Directo / TUN / Manual)';
	@override String get valProxyZombie => 'Proxy del sistema residual detectado (bloquea la red)';
	@override String get valProxyFailed => 'Error al activar el proxy del sistema';
	@override String get valProxyWarning => 'Advertencia sobre el estado del proxy del sistema';
	@override String valHandshakeNormal({required Object node, required Object delay}) => 'Conexión a Internet normal (${node} • ${delay} ms)';
	@override String valHandshakeFailed({required Object node, required Object err}) => 'Falló la conexión del nodo [${node}] (${err})';
	@override String get valHandshakeSkipped => 'Núcleo no iniciado, prueba de conexión omitida';
	@override String get valHandshakeError => 'Error en la conexión a Internet';
	@override String get issueNicDisconnected => 'Adaptador de red desconectado (cable desconectado, Wi-Fi apagado o modo avión)';
	@override String get suggestNicCheck => 'Compruebe el cable Ethernet, la conexión Wi-Fi o el estado del adaptador de red';
	@override String get suggestNicReset => 'Intente desactivar y volver a activar el adaptador de red en la configuración del sistema';
	@override String get issueNicGatewayUnreachable => 'Conectado a la LAN, pero la puerta de enlace externa no es accesible (portal cautivo o router sin conexión)';
	@override String get suggestNicGateway => 'Compruebe el estado del router o abra el navegador para la autenticación web';
	@override String get issueDnsPollution => 'El servicio DNS local no responde; posible contaminación de DNS o secuestro de puerta de enlace';
	@override String get suggestDnsReset => 'Restablezca el DNS del sistema o active DNS cifrado inteligente (DoH/DoT) en Wmimo';
	@override String get actionFlushDns => 'Vaciar caché DNS del sistema';
	@override String get suggestDnsSlow => 'La latencia de DNS es alta; se recomienda habilitar DNS cifrado inteligente';
	@override String get issueDnsFailed => 'Error de resolución DNS local; no se pueden resolver los nombres de dominio a IP';
	@override String get suggestDnsFlush => 'Haga clic para vaciar la caché DNS o active DNS cifrado en los ajustes de Wmimo';
	@override String get issueCorePortConflict => '¡Conflicto de puertos! Otra aplicación de proxy o servicio está usando el puerto';
	@override String get suggestCoreChangePort => 'Cierre otros clientes proxy o cambie el número de puerto en los ajustes de Wmimo';
	@override String get actionRestartCore => 'Reiniciar núcleo';
	@override String get issueCoreStopped => 'El proceso del núcleo Wmimo está actualmente detenido';
	@override String get suggestCoreStart => 'Haga clic en el interruptor de conexión o en Iniciar núcleo abajo';
	@override String get actionStartCore => 'Iniciar proceso del núcleo';
	@override String get issueCoreFrozen => 'El proceso del núcleo no responde o la autenticación de la API no coincide';
	@override String get suggestCoreRestart => 'Se recomienda hacer clic en Reiniciar núcleo para recuperar el servicio';
	@override String get suggestCoreReinstall => 'Intente reiniciar el núcleo o reinstalar los controladores del servicio';
	@override String get issueProxyZombie => 'El proxy residual redirige el tráfico a un puerto inactivo, provocando la pérdida de red';
	@override String get suggestProxyReset => 'Haga clic en Limpiar y restablecer proxy del sistema abajo para restaurar el acceso';
	@override String get actionResetProxy => 'Limpiar y restablecer proxy';
	@override String get issueProxyBlocked => 'El proxy del sistema no se aplicó, posiblemente bloqueado por antivirus o permisos';
	@override String get suggestProxyReapply => 'Haga clic en el botón de abajo para forzar la aplicación del proxy';
	@override String get actionReapplyProxy => 'Volver a aplicar proxy';
	@override String get issueProxyRead => 'Excepción no grave al leer la configuración del proxy del sistema';
	@override String get issueHandshakeBlocked => 'El nodo proxy actual no puede conectarse a Internet; conexión bloqueada';
	@override String get suggestHandshakeSwitch => 'El nodo puede estar caído o no disponible; cambie a otro nodo';
	@override String suggestHandshakeSlow({required Object delay}) => 'Latencia alta (${delay} ms); pruebe y elija un nodo más cercano';
	@override String get suggestHandshakeCheck => 'Compruebe la configuración del nodo o cambie el destino de prueba';
	@override String get conclusionPerfect => '¡Excelente! Todos los nodos y configuraciones proxy funcionan correctamente.';
	@override String get conclusionGood => 'Red generalmente normal, se detectaron advertencias o latencia menor no crítica.';
	@override String get conclusionWarning => 'Problemas detectados en la red o proxy; use la Reparación en un clic abajo.';
	@override String get conclusionCritical => '¡Bloqueo grave de red! Red local desconectada o núcleo proxy bloqueado.';
	@override String valProxyTunActive({required Object mode}) => 'Adaptador virtual TUN activo (${mode})';
	@override String fakeIpActive({required Object ip}) => 'Fake-IP activo (${ip})';
}

// Path: SpeedTestScreen
class _Translations$SpeedTestScreen$es implements Translations$SpeedTestScreen$en {
	_Translations$SpeedTestScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Test de velocidad';
	@override String get startTest => 'Iniciar prueba';
	@override String get stopTest => 'Detener';
	@override String get reTest => 'Reintentar';
	@override String get ready => 'Listo';
	@override String get testingPing => 'Comprobando Ping y Jitter...';
	@override String get testingDownload => 'Probando descarga...';
	@override String get testingUpload => 'Probando subida...';
	@override String get completed => 'Prueba completada';
	@override String get stopped => 'Detenido';
	@override String get ping => 'Ping';
	@override String get jitter => 'Jitter';
	@override String get download => 'Descarga';
	@override String get upload => 'Subida';
	@override String get currentProxy => 'Proxy actual';
	@override String get directConnection => 'Conexión directa';
	@override String get server => 'Servidor de prueba';
	@override String get serverLocation => 'Ubicación';
	@override String get realtimeSpeed => 'Gráfico de velocidad';
	@override String get peakSpeed => 'Velocidad máxima';
	@override String get avgSpeed => 'Velocidad media';
	@override String get testHistory => 'Historial';
	@override String get clearHistory => 'Borrar historial';
	@override String get proxyNotRunningTip => 'El núcleo proxy no está activo. Conéctese primero o use el modo directo.';
	@override String get switchToDirect => 'Modo directo';
	@override String get testFailedNoData => 'Error en la prueba: no se pudo conectar con el servidor.';
	@override String get activeNode => 'Nodo activo';
	@override String get serverRegionCloudflare => 'CDN Anycast global';
	@override String get serverRegionFast => 'Red troncal de streaming';
	@override String get serverRegionApple => 'Nodos perimetrales Apple / Akamai';
	@override String get serverRegionCachefly => 'CDN troncal internacional';
	@override String get gradeS => 'Nivel S';
	@override String get gradeSDesc => 'Nivel eSports / ultra fluido';
	@override String get gradeA => 'Nivel A';
	@override String get gradeADesc => 'Estable y fluido / sin problemas';
	@override String get gradeB => 'Nivel B';
	@override String get gradeBDesc => 'Latencia leve / juego casual';
	@override String get gradeC => 'Nivel C';
	@override String get gradeCDesc => 'Latencia alta / conviene cambiar de nodo';
	@override String get stream8k => '8K Ultra HD';
	@override String get stream8kDesc => 'Carga instantánea / calidad sin pérdidas';
	@override String get stream4k => '4K UHD';
	@override String get stream4kDesc => 'Reproducción fluida / Dolby Vision';
	@override String get stream1080pDesc => 'Full HD / reproducción continua';
	@override String get streamSd => 'SD';
	@override String get streamSdDesc => 'Leve almacenamiento en búfer / web básica';
	@override String get meetingExcellent => 'Excelente';
	@override String get meetingExcellentDesc => 'Videollamadas HD / pantalla compartida sin retraso';
	@override String get meetingGood => 'Buena';
	@override String get meetingGoodDesc => 'Voz y video claros y estables';
	@override String get meetingFair => 'Regular';
	@override String get meetingFairDesc => 'Subida lenta / preferible solo audio';
	@override String get reportTitle => 'Informe de velocidad de Wmimo';
	@override String get reportTestNode => 'Nodo de prueba';
	@override String get reportModeProxy => 'Proxy';
	@override String get reportModeDirect => 'Directo';
	@override String get reportGaming => 'Juegos';
	@override String get reportStreaming => 'Streaming';
	@override String get reportMeeting => 'Videoconferencia';
	@override String get reportTestTime => 'Hora de prueba';
}

// Path: loginScreen
class _Translations$loginScreen$es implements Translations$loginScreen$en {
	_Translations$loginScreen$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get login => 'Iniciar sesión';
	@override String get register => 'Registrar cuenta';
	@override String get forgotPassword => 'Olvidé mi contraseña';
	@override String get provider => 'Proveedor';
	@override String get providerName => 'Código, alias o URL del ${_root.loginScreen.provider}';
	@override String get providerNameRequired => 'Por favor, introduzca el código, alias o URL del ${_root.loginScreen.provider}';
	@override String get account => 'Cuenta';
	@override String get accountRequired => 'Por favor, introduzca la cuenta';
	@override String get email => 'Correo electrónico';
	@override String get emailRequired => 'Por favor, introduzca la dirección de correo electrónico';
	@override String get password => 'Contraseña';
	@override String get passwordRequired => 'Por favor, introduzca la contraseña';
	@override String get validEmailRequired => 'Por favor, introduzca una dirección de correo electrónico válida';
	@override String passwordMinLength({required Object minLength}) => 'La contraseña debe tener al menos ${minLength} caracteres';
	@override String get unsupportedProvider => '${_root.loginScreen.provider} no compatible';
	@override String get unsupportedProviderType => 'Tipo de ${_root.loginScreen.provider} no compatible';
	@override String get unActivedProvider => 'La función de inicio de sesión no está activada';
	@override String providerLoginSupportRequired({required Object p}) => 'Solicita el código/alias del proveedor a tu ${_root.loginScreen.provider}.\nPara la integración con ${_root.loginScreen.provider}, consulta: ${p}';
	@override String get providerDisclaimer => 'Aviso legal: ${_root.loginScreen.provider} es un servicio de terceros y no está relacionado con esta aplicación';
	@override String get createSessionFailed => 'Error al crear la sesión, verifique el proveedor o la cuenta';
}

// Path: main
class _Translations$main$es implements Translations$main$en {
	_Translations$main$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override late final _Translations$main$tray$es tray = _Translations$main$tray$es._(_root);
}

// Path: meta
class _Translations$meta$es implements Translations$meta$en {
	_Translations$meta$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get enable => 'Habilitar';
	@override String get disable => 'Deshabilitar';
	@override String get open => 'Abrir';
	@override String get close => 'Cerrar';
	@override String get quit => 'Salir';
	@override String get add => 'Añadir';
	@override String get addSuccess => 'Añadido con éxito';
	@override String addFailed({required Object p}) => 'Fallo al añadir: ${p}';
	@override String get remove => 'Eliminar';
	@override String get removeConfirm => '¿Está seguro de eliminar?';
	@override String get edit => 'Editar';
	@override String get view => 'Ver';
	@override String get remark => 'Observación';
	@override String get byDefault => 'Por defecto';
	@override String get editRemark => 'Editar Observación';
	@override String get more => 'Más';
	@override String get tips => 'Información';
	@override String get selectAll => 'Seleccionar Todo';
	@override String get copy => 'Copiar';
	@override String get paste => 'Pegar';
	@override String get cut => 'Cortar';
	@override String get save => 'Guardar';
	@override String get ok => 'Vale';
	@override String get cancel => 'Cancelar';
	@override String get faq => 'Preguntas frecuentes';
	@override String get doc => 'Documento';
	@override String get htmlTools => 'Herramientas HTML';
	@override String get download => 'Descargar';
	@override String get loading => 'Cargando...';
	@override String get days => 'Días';
	@override String get hours => 'Horas';
	@override String get minutes => 'Minutos';
	@override String get seconds => 'Segundos';
	@override String get milliseconds => 'Milisegundos';
	@override String get protocol => 'Protocolo';
	@override String get search => 'Buscar';
	@override String get custom => 'Personalizado';
	@override String get connect => 'Conectar';
	@override String get disconnect => 'Desconectar';
	@override String get connected => 'Conectado';
	@override String get disconnected => 'Desconectado';
	@override String get connecting => 'Conectando';
	@override String get connectTimeout => 'Tiempo de espera de conexión agotado';
	@override String get timeout => 'Tiempo agotado';
	@override String get timeoutDuration => 'Duración del tiempo de espera';
	@override String get latency => 'Latencia';
	@override String get latencyTest => 'Prueba de latencia';
	@override String get networkCheck => 'Comprobación de red';
	@override String get speedTest => 'Test de velocidad';
	@override String get language => 'Idioma';
	@override String get next => 'Siguiente';
	@override String get done => 'Hecho';
	@override String get apply => 'Aplicar';
	@override String get refresh => 'Actualizar';
	@override String get retry => '¿Reintentar?';
	@override String get update => 'Actualizar';
	@override String get updateInterval => 'Intervalo de actualización';
	@override String updateFailed({required Object p}) => 'Fallo al actualizar: ${p}';
	@override String get updateInterval5mTips => 'Mínimo: 5m';
	@override String get updateIntervalPreferByProfile => 'Preferir configuración del proveedor';
	@override String get none => 'Ninguno';
	@override String get reset => 'Restablecer';
	@override String get resetConfirm => '¿Está seguro de que desea restablecer todas las configuraciones de la aplicación?';
	@override String get resetSuccess => 'La configuración de la aplicación se ha restablecido a los valores predeterminados';
	@override String get resetCoreConfirm => '¿Está seguro de que desea restablecer la configuración del núcleo y las anulaciones?';
	@override String get resetCoreSuccess => 'La configuración del núcleo se ha restablecido a los valores predeterminados';
	@override String get authentication => 'Autenticación';
	@override String get submit => 'Enviar';
	@override String get user => 'Usuario';
	@override String get account => 'Cuenta';
	@override String get password => 'Contraseña';
	@override String get decryptPassword => 'Descifrar Contraseña';
	@override String get required => 'Requerido';
	@override String get go => 'Continuar';
	@override String get sudoPassword => 'contraseña sudo (requerida para el modo TUN)';
	@override String get other => 'Otro';
	@override String get dns => 'DNS';
	@override String get url => 'URL';
	@override String get urlInvalid => 'URL no válida';
	@override String get urlCannotEmpty => 'El enlace no puede estar vacío';
	@override String get urlTooLong => 'La URL es demasiado larga (>8182)';
	@override String get copyUrl => 'Copiar Enlace';
	@override String get openUrl => 'Abrir Enlace';
	@override String get shareUrl => 'Compartir Enlace';
	@override String get coreSettingTips => 'Nota: Después de modificar la configuración, debe volver a conectar para que surta efecto';
	@override String get overwrite => 'Sobrescribir';
	@override String get overwriteCustom => 'Sobrescritura Personalizada';
	@override String get overwriteAppend => 'Sobrescritura adicional';
	@override String get overwriteTips => 'Perfil Original <- Sobrescritura Personalizada <- Sobrescritura de App';
	@override String get noOverwrite => 'No sobrescribir';
	@override String get overwriteSettings => 'Ajustes de Sobrescritura';
	@override String get diversionTemplates => 'Plantillas de enrutamiento';
	@override String get ruleProviders => 'Conjuntos de reglas (RuleSet)';
	@override String get ruleTemplates => 'Plantillas de Reglas';
	@override String get proxyGroupsTemplates => 'Plantillas de grupos';
	@override String get proxyGroups => 'Grupos de proxy';
	@override String get proxyNodeList => 'Lista de Nodos Proxy';
	@override String proxyNodeFailure({required Object p}) => 'Los siguientes nodos proxy han caducado y han sido eliminados automáticamente: ${p}';
	@override String get externalController => 'Controlador Externo';
	@override String get secret => 'Secreto';
	@override String get tcpConcurrent => 'Apretón de manos TCP Concurrente';
	@override String get globalClientFingerprint => 'Huella Digital Global TLS';
	@override String get allowLanAccess => 'Acceso de dispositivos LAN';
	@override String get mixedPort => 'Puerto Proxy Mixto';
	@override String get logLevel => 'Nivel de Registro';
	@override String get findProcessMode => 'Modo de Búsqueda de Procesos';
	@override String get tcpkeepAliveInterval => 'Intervalo Keep-alive TCP';
	@override String get delayTestUrl => 'URL de Prueba de Retraso';
	@override String get delayTestTimeout => 'Tiempo de Espera de Prueba de Retraso (ms)';
	@override String get tun => 'TUN';
	@override String get ntp => 'NTP';
	@override String get tls => 'TLS';
	@override String get geo => 'GEO';
	@override String get geoDownloadByProxy => 'Descargando Geo RuleSet por proxy';
	@override String get geoRulesetTips => 'Geosite/Geoip se convertirán en el RuleSet correspondiente';
	@override String get asnNotSupportInIosTips => 'Debido a las limitaciones de memoria del sistema iOS, las reglas IP-ASN y SRC-IP-ASN se ignorarán en iOS.';
	@override String get sniffer => 'Sniffer';
	@override String get userAgent => 'UserAgent';
	@override String get launchAtStartup => 'Ejecutar al Inicio';
	@override String get launchAtStartupRunAsAdmin => 'Por favor, reinicie Wmimo como administrador';
	@override String get launchAtStartupMacTips => 'Registra un LaunchAgent de usuario (~/Library/LaunchAgents). En macOS 13+, si no inicia automáticamente, permite Wmimo en Ajustes del Sistema → General → Ítems de inicio.';
	@override String get launchAtStartupLinuxTips => 'Crea una entrada de inicio automático XDG (~/.config/autostart). Si usas AppImage, mantén el archivo en una ubicación fija.';
	@override String get launchAtStartupOpenSystemSettings => 'Gestionar inicio automático';
	@override String get launchAtStartupMacTranslocationError => 'Wmimo se está ejecutando desde una ruta temporal de App Translocation de macOS. Mueve Wmimo.app a la carpeta Aplicaciones antes de activar el inicio automático.';
	@override String get tunModeRunAsAdmin => 'El modo TUN requiere permisos de administrador del sistema, por favor reinicie la aplicación como administrador';
	@override String get tunSwitchToSystemProxy => '¿Desea cambiar temporalmente al [Modo de proxy del sistema] para continuar conectando?';
	@override String get tunCreateAdapterFailedAdmin => 'Error al crear el adaptador de red virtual TUN: Access is denied.\nEl modo TUN requiere privilegios de administrador. Haga clic derecho y seleccione 【Ejecutar como administrador】, o desactive el modo TUN en la pantalla principal/ajustes del núcleo y conéctese mediante proxy del sistema.';
	@override String get portableMode => 'Modo Portátil';
	@override String get portableModeDisableTips => 'Si necesita salir del modo portátil, cierre [Wmimo] y elimine manualmente la carpeta [portable] en el mismo directorio que [wmimo.exe]';
	@override String get systemProxy => 'Proxy del Sistema';
	@override String get autoConnectAfterLaunch => 'Conexión Automática tras Inicio';
	@override String get autoConnectAtBoot => 'Conexión Automática tras Inicio del Sistema';
	@override String get autoConnectAtBootTips => 'Se requiere soporte del sistema; algunos sistemas también pueden requerir que el [autoinicio] esté habilitado.';
	@override String get hideAfterLaunch => 'Ocultar ventana después del inicio';
	@override String get autoSetSystemProxy => 'Autoestablecer Proxy del Sistema al Conectar';
	@override String get bypassSystemProxy => 'Nombres de dominio permitidos para omitir el proxy del sistema';
	@override String get excludeFromRecent => 'Ocultar de [Tareas Recientes]';
	@override String get wakeLock => 'Bloqueo de Despertar';
	@override String get hideVpn => 'Ocultar Icono VPN';
	@override String get hideVpnTips => 'Habilitar IPv6 causará que esta función falle';
	@override String get hideDockIcon => 'Ocultar Icono del Dock';
	@override String get showTrayTraffic => 'Mostrar información de tráfico en la bandeja';
	@override String get website => 'Sitio Web';
	@override String get homePage => 'Página principal';
	@override String get rule => 'Regla';
	@override String get global => 'Global';
	@override String get direct => 'Directo';
	@override String get block => 'Bloquear';
	@override String get qrcode => 'Código QR';
	@override String get qrcodeTooLong => 'El texto es demasiado largo para mostrarse';
	@override String get qrcodeShare => 'Compartir Código QR';
	@override String get textToQrcode => 'Texto a Código QR';
	@override String get qrcodeScan => 'Escanear Código QR';
	@override String get qrcodeScanResult => 'Resultado del Escaneo';
	@override String get qrcodeScanFromImage => 'Escanear desde Imagen';
	@override String get qrcodeScanFromClipboard => 'Desde Portapapeles';
	@override String get qrcodeRecognized => 'Código QR Reconocido';
	@override String get qrcodeDropHint => 'Haga clic arriba para capturar pantalla o seleccionar imagen';
	@override String get confirmImport => 'Confirmar Importación';
	@override String get reScan => 'Escanear de Nuevo';
	@override String get qrcodeScanResultFailed => 'Error al analizar la imagen, asegúrese de que la captura sea un código QR válido';
	@override String get qrcodeScanResultEmpty => 'El resultado del escaneo está vacío';
	@override String get screenshot => 'Captura de pantalla';
	@override String get backupAndSync => 'Copia de Seguridad y Sincronización';
	@override String get importSuccess => 'Importación Exitosa';
	@override String get rewriteConfirm => 'Este archivo sobrescribirá la configuración local existente. ¿Desea continuar?';
	@override String get importAndExport => 'Importar y Exportar';
	@override String get import => 'Importar';
	@override String get importFromUrl => 'Importar desde URL';
	@override String get export => 'Exportar';
	@override String get send => 'Enviar';
	@override String get receive => 'Recibir';
	@override String get sendConfirm => '¿Confirmar envío?';
	@override String get continueConnectConfirm => '¿Continuar conectando?';
	@override String get termOfUse => 'Términos de Servicio';
	@override String get privacyPolicy => 'Privacidad y Política';
	@override String get log => 'Registro';
	@override String get coreLog => 'Registros del núcleo';
	@override String get core => 'Núcleo';
	@override String get help => 'Ayuda';
	@override String get tutorial => 'Tutorial';
	@override String get board => 'Tablero';
	@override String get boardOnline => 'Usar Tablero En Línea';
	@override String get boardOnlineUrl => 'URL del Tablero En Línea';
	@override String get boardLocalPort => 'Puerto del Tablero Local';
	@override String get connections => 'Conexiones Activas';
	@override String get closeAllConnections => 'Cerrar todas las conexiones';
	@override String get searchConnections => 'Buscar conexiones (Dominio/IP/Regla/Proceso)';
	@override String get noFilterResults => 'No hay conexiones coincidentes';
	@override String get searchRules => 'Buscar reglas (Tipo/Carga útil/Proxy)';
	@override String get searchProfiles => 'Buscar perfiles (Nombre/URL/Nota)';
	@override String get searchProxies => 'Buscar proxies (Nombre/Región/Regex)';
	@override String get noMatchingProfiles => 'No se encontraron perfiles coincidentes';
	@override String get rules => 'Reglas de enrutamiento';
	@override String get clear => 'Limpiar';
	@override String get copySuccess => 'Copiado con éxito';
	@override String get alwayOnVPN => 'Conexión permanente';
	@override String get disableFontScaler => 'Deshabilitar escala de fuente (el reinicio surte efecto)';
	@override String get autoOrientation => 'Girar con la pantalla';
	@override String get restartTakesEffect => 'El reinicio surte efecto';
	@override String get reconnectTakesEffect => 'La reconexión surte efecto';
	@override String get runtimeProfile => 'Perfil de Tiempo de Ejecución';
	@override String get willCompleteAfterRebootInstall => 'Por favor, reinicie su dispositivo para completar la instalación de la extensión del sistema';
	@override String get willCompleteAfterRebootUninstall => 'Por favor, reinicie su dispositivo para completar la desinstalación de la extensión del sistema';
	@override String get requestNeedsUserApproval => '1. Por favor [Permitir] que Wmimo instale extensiones del sistema en [Ajustes del Sistema]-[Privacidad y Seguridad]\n2. [Ajustes del Sistema]-[General]-[Extensiones de Ítems de Inicio]-[Extensión de Red] habilite [wmimoServiceSE]\nreconnecte después de completar';
	@override String get FullDiskAccessPermissionRequired => 'Por favor, habilite el permiso wmimoServiceSE en [Ajustes del Sistema]-[Privacidad y Seguridad]-[Acceso Total al Disco] y vuelva a conectar.';
	@override String get proxy => 'Proxy';
	@override String get theme => 'Tema';
	@override String get tvMode => 'Modo TV';
	@override String get autoUpdate => 'Actualización Automática';
	@override String get updateChannel => 'Canal de Actualización Automática';
	@override String get onlineCustomerService => 'Atención al cliente en línea';
	@override String get subscriptionChannel => 'Canal de suscripción';
	@override String hasNewVersion({required Object p}) => 'Actualizar Versión ${p}';
	@override String get autoDownloadPkg => 'Descargar Paquetes de Actualización Automáticamente';
	@override String get devOptions => 'Opciones de Desarrollador';
	@override String get joinUs => 'Únete a nosotros';
	@override String get about => 'Acerca de';
	@override String get name => 'Nombre';
	@override String get version => 'Versión';
	@override String get notice => 'Aviso';
	@override String get sort => 'Reordenar';
	@override String get recommended => 'Recomendar';
	@override String innerError({required Object p}) => 'Error Interno: ${p}';
	@override String get share => 'Compartir';
	@override String get importFromClipboard => 'Importar desde el Portapapeles';
	@override String get exportToClipboard => 'Exportar al Portapapeles';
	@override String get server => 'Servidor';
	@override String get port => 'Puerto';
	@override String get donate => 'Donar';
	@override String get setting => 'Ajustes';
	@override String get settingCore => 'Configuración del núcleo';
	@override String get settingApp => 'Configuración de la app';
	@override String get coreOverwrite => 'Sobrescritura del núcleo';
	@override String get iCloud => 'iCloud';
	@override String get webdav => 'Webdav';
	@override String get lanSync => 'Sincronización LAN';
	@override String get lanSyncNotQuitTips => 'No salga de esta interfaz antes de que se complete la sincronización';
	@override String get deviceNoSpace => 'No hay suficiente espacio en disco';
	@override String get hideSystemApp => 'Ocultar Aplicaciones del Sistema';
	@override String get hideAppIcon => 'Ocultar Iconos de App';
	@override String get openDir => 'Abrir Directorio de Archivos';
	@override String get type => 'Tipo';
	@override String get fileChoose => 'Seleccionar Archivo';
	@override String get filePathCannotEmpty => 'La ruta del archivo no puede estar vacía';
	@override String fileNotExist({required Object p}) => 'El archivo no existe: ${p}';
	@override String fileTypeInvalid({required Object p}) => 'Tipo de archivo no válido: ${p}';
	@override String get uwpExemption => 'Exenciones de Aislamiento de Red UWP';
	@override String get getProfile => 'Obtener suscripción';
	@override String get buyProfile => 'Comprar suscripción';
	@override String get addProfile => 'Añadir suscripción';
	@override String get myProfiles => 'Suscripciones';
	@override String get profileEdit => 'Editar suscripción';
	@override String get profileNeedActive => 'Primero establece este perfil como perfil actual y luego inicia/reconecta';
	@override String get profileDownloadBackupChannel => 'Habilitar canal de descarga de respaldo';
	@override String get profileDownloadBackupChannelTips => 'Canal de descarga por proxy proporcionado por Wmimo (no se almacena ninguna información)';
	@override String get profileEditReloadAfterProfileUpdate => 'Recargar tras actualización del Perfil';
	@override String get profileRulesAppendApplePush => 'Añadir reglas de notificaciones Push de Apple';
	@override String get profileRulesAppendProxyTips => 'Las reglas se establecerán automáticamente en el primer proxy de tipo [url-test] o [select] en [proxy-groups] de la configuración original';
	@override String get profileImport => 'Importar archivo de configuración';
	@override String get profileAddUrlOrContent => 'Añadir enlace de suscripción';
	@override String get profileUrlOrContent => 'Enlace / Contenido de suscripción';
	@override String get profileUrlOrContentHit => 'Enlace de suscripción o YAML [Obligatorio]';
	@override String get profileUrlOrContentCannotEmpty => 'El enlace o contenido no puede estar vacío';
	@override String get overview => 'Resumen';
	@override String get trafficStats => 'Estadísticas de tráfico';
	@override String get realtimeMonitor => 'Monitoreo en tiempo real';
	@override String get realtimeUpload => 'Subida en tiempo real';
	@override String get realtimeDownload => 'Descarga en tiempo real';
	@override String get sessionUpload => 'Subida de la sesión';
	@override String get sessionDownload => 'Descarga de la sesión';
	@override String get planUsage => 'Uso del plan';
	@override String get memoryUsage => 'Memoria';
	@override String get remaining => 'Restante';
	@override String get expireTime => 'Fecha de caducidad';
	@override String get tunMode => 'Modo TUN';
	@override String daysAgo({required Object p}) => 'hace ${p} días';
	@override String hoursAgo({required Object p}) => 'hace ${p} horas';
	@override String get lessThanOneHourAgo => '< 1 hora';
	@override String get inUse => 'En uso';
	@override String get remoteSubscription => 'Suscripción remota';
	@override String get noTrafficData => 'Sin estadísticas de uso';
	@override String get localProfile => 'Archivo local';
	@override String get viewYamlConfig => 'Ver configuración YAML';
	@override String get editYamlConfig => 'Editar configuración YAML';
	@override String get copySubscriptionUrl => 'Copiar URL de suscripción';
	@override String get qrCode => 'Código QR';
	@override String get deleteProfile => 'Eliminar configuración';
	@override String get noProfilesYet => 'No hay suscripciones disponibles';
	@override String get addProfilePrompt => 'Pulse + arriba a la derecha para añadir URL o importar archivo';
	@override String get subscriptionUrlCopied => 'URL de suscripción copiada al portapapeles';
	@override String autoGroupTip({required Object group, required Object type}) => '«${group}» es un grupo de políticas automáticas (${type}). Para seleccionar manualmente un nodo, cámbielo en grupos manuales como \'Selección de nodos\'.';
	@override String switchNodeFailed({required Object p}) => 'Error al cambiar de nodo: ${p}';
	@override String nodeSelected({required Object p}) => 'Nodo seleccionado: ${p}';
	@override String get startingCoreAndTesting => 'Iniciando núcleo y probando latencia...';
	@override String chartMinutes({required Object p}) => '${p} min';
	@override String get chartUpload => 'Subida';
	@override String get chartDownload => 'Descarga';
	@override String get author => 'Autor';
	@override String get githubRepo => 'Repositorio de código abierto';
	@override String get openSourceLicense => 'Licencia de código abierto';
	@override String get submitFeedback => 'Comentarios y sugerencias';
	@override String get copiedToClipboard => 'Copiado al portapapeles';
	@override String get autoScrollEnabled => 'Autodesplazamiento activado';
	@override String get autoScrollDisabled => 'Autodesplazamiento desactivado';
	@override String get pauseLogs => 'Pausar registros en vivo';
	@override String get resumeLogs => 'Reanudar registros en vivo';
	@override String get scrollToLatest => 'Desplazar al final';
	@override String get scrollToBottom => 'Desplazar hacia abajo';
	@override String newLogsCount({required Object p}) => '(${p} nuevos registros)';
	@override String get copiedLogContent => 'Contenido del registro copiado';
	@override String get copyLog => 'Copiar registro';
	@override String get noLogsPrompt => 'Aún no hay registros. Aparecerán tras iniciar el proxy.';
	@override String get searchLogsHint => ' (IP, Dominio, Regla, Error...)';
	@override String get offlinePreviewPrompt => 'Modo de vista previa. Inicie el proxy para habilitar enrutamiento y prueba de latencia.';
	@override String get manualSelect => 'Selección manual';
	@override String get autoSelect => 'Selección automática';
	@override String get speedTestGroup => 'Probar velocidad de grupo';
	@override String get pause => 'Pausar';
	@override String get resume => 'Reanudar';
	@override String get ipInfo => 'Información de IP';
	@override String get ipFetching => 'Obteniendo información de IP...';
	@override String get ipCopied => 'Dirección IP copiada al portapapeles';
	@override String get ipLocation => 'Ubicación';
	@override String get ipIsp => 'Proveedor';
	@override String get ipTapToFetch => 'Toca para obtener IP';
	@override String get ipProxy => 'Salida Proxy';
	@override String get ipDirect => 'Conexión Directa';
	@override String get ipAsn => 'ASN';
	@override String get ipOrg => 'Organización';
	@override String get ipTimezone => 'Zona horaria';
	@override String get ipCoordinates => 'Coordenadas';
	@override String get ipMoreDetails => 'Más detalles';
	@override String get ipLessDetails => 'Contraer';
	@override String get collapseAll => 'Contraer todos los grupos';
	@override String get expandAll => 'Expandir todos los grupos';
	@override String get donateTitle => 'Apoyar a Wmimo';
	@override String get donateThankYou => 'Wmimo es gratuito y de código abierto. Si mejora tu experiencia de red, tu apoyo ayuda a mantener su desarrollo continuo.';
	@override String get tokenCurrency => 'Token';
	@override String get networkChain => 'Red';
	@override String get depositAddress => 'Dirección de depósito APTOS';
	@override String get clickToCopy => 'Clic para copiar';
	@override String get copyAddressBtn => 'Copiar dirección';
	@override String get donateAddressCopied => 'Dirección copiada. Gracias por tu apoyo.';
	@override String get donateTip => 'Asegúrate de seleccionar la red APTOS antes de transferir. Compatible con Bybit y cualquier billetera Aptos.';
	@override String get qrcodeParsing => 'Analizando código QR...';
	@override String get qrcodeNotFound => 'No se detectó ningún código QR';
	@override String get qrcodeSupportHint => 'Soporta QR de suscripciones, nodos y configuraciones';
	@override String get qrcodeCameraHint => 'Coloque el código QR dentro del marco para escanear automáticamente';
	@override String get flashlight => 'Linterna';
	@override String get screenshotDesc => 'Capturar pantalla';
	@override String get fromImageDesc => 'Imagen local';
	@override String get fromClipboardDesc => 'Leer portapapeles';
	@override String get errorPrompt => 'Error';
	@override String get copied => 'Copiado';
	@override String get sortAndFilterNodes => 'Ordenar y filtrar nodos';
	@override String get sortOptions => 'Opciones de ordenación';
	@override String get sortDefault => 'Por defecto';
	@override String get sortLatency => 'Ordenar por latencia';
	@override String get sortName => 'Por nombre (A-Z)';
	@override String get sortRegion => 'Por región';
	@override String get filterOptions => 'Opciones de filtro';
	@override String portableUpdateTip({required Object version}) => 'Modo portátil detectado:\nLa actualización en la app no es compatible en modo portátil. Descargue el ZIP portátil más reciente y extráigalo para sobrescribir.\n\nÚltima versión: v${version}';
	@override String get portableModeTipTitle => 'Aviso de modo portátil';
	@override String get noNodesToSpeedTest => 'No hay nodos disponibles para probar';
	@override String alreadyLatestVersion({required Object version}) => 'Ya está en la versión más reciente (v${version})';
	@override String get checkUpdateFailed => 'Error al buscar actualizaciones, compruebe su conexión de red';
	@override String get hideTimeoutNodes => 'Ocultar nodos sin conexión o agotados';
	@override String get hideTimeoutNodesDesc => 'Filtrar automáticamente nodos no accesibles';
	@override String get speedtestScenario => 'Escenario de prueba de velocidad';
	@override String get speedtestScenarioSwitch => 'Cambiar escenario de prueba';
	@override String get speedtestScenarioDesc => 'Seleccione destinos para probar la latencia y disponibilidad reales';
	@override String get speedtestAllNodes => 'Probar todos los nodos';
	@override String get retestTimeoutNodes => 'Volver a probar solo agotados';
	@override String switchedTargetScenario({required Object target}) => 'Escenario cambiado a: ${target}';
	@override String get notTested => 'No probado';
	@override String get timeoutOrFailed => 'Tiempo agotado / Inaccesible';
	@override String get identifiedRegion => 'Región';
	@override String get nodeProtocol => 'Protocolo';
	@override String get currentLatency => 'Latencia';
	@override String get testScenario => 'Escenario de prueba';
	@override String get belongsToGroup => 'Grupo';
	@override String get copyNodeName => 'Copiar nombre';
	@override String get nodeNameCopied => 'Nombre de nodo copiado';
	@override String get testSingleNode => 'Probar nodo';
	@override String get selectThisNode => 'Seleccionar nodo';
	@override String get allNodesNormal => 'Todos los nodos están disponibles, no es necesario volver a probar';
	@override String get customUrlPrompt => 'URL personalizada (ej. http://...)';
	@override String get customTarget => 'Destino personalizado';
	@override String get downloadFailedTip => 'Error al descargar el paquete de actualización. Compruebe la red o descargue desde el sitio web.';
	@override String discoveredNewVersion({required Object version}) => 'Nueva versión descubierta: v${version}';
	@override String get preparingUpdate => 'Preparando actualización...';
	@override String get downloadingPackage => 'Descargando paquete de actualización, espere...';
	@override String get downloadUpdateNow => 'Descargar actualización ahora';
	@override String get downloadFromWeb => 'Descargar desde la web';
	@override String get switchSource => 'Cambiar';
	@override String get serverSwitch => 'Servidor de prueba';
	@override String get autoDetectBest => 'Detectar mejor servidor';
	@override String get serverSwitchDesc => 'Seleccione CDN o destino personalizado para probar la conexión';
	@override String autoSelectedBest({required Object server, required Object ping}) => 'Mejor servidor seleccionado automáticamente: ${server} (${ping} ms)';
	@override String get networkGradeTitle => 'Puntuación de calidad de red';
	@override String get copyReport => 'Copiar informe';
	@override String get reportCopied => 'Informe copiado al portapapeles, listo para compartir';
	@override String get gamingExperience => 'Juegos online';
	@override String get streamingExperience => 'Transmisión';
	@override String get meetingExperience => 'Videoconferencias';
	@override String get customSpeedtestUrl => 'URL de descarga personalizada (https://...)';
	@override String get customSpeedtestSource => 'Servidor personalizado';
	@override String get userSpecifiedUrl => 'URL especificada por el usuario';
	@override String cannotBeEmpty({required Object item}) => '${item} no puede estar vacío';
	@override String alreadyExists({required Object item}) => '${item} ya existe';
	@override String installFailedWithCode({required Object installer, required Object code}) => 'Error al instalar ${installer}, código: ${code}';
	@override String get resetSystemProxy => 'Reparar red / Restablecer proxy del sistema';
	@override String get resetSystemProxyDesc => 'Limpiar la configuración residual del proxy del sistema y actualizar la red';
	@override String get resetSystemProxySuccess => 'Proxy del sistema restablecido y red recuperada';
	@override String get networkDiagnostics => 'Diagnóstico de red y autorreparación';
	@override String get networkDiagnosticsDesc => 'Diagnostica adaptador de red, DNS, puertos del núcleo y proxy con reparación en un clic';
	@override String get sortLatencyDesc => 'Mayor latencia';
	@override String get sortNameDesc => 'Nombre Z-A';
	@override String get sortMultiplier => 'Menor multiplicador';
	@override String get uwpLoopback => 'Utilidad de exención de bucle invertido UWP';
	@override String get uwpLoopbackDesc => 'Permitir que las aplicaciones UWP (Store, Xbox) usen el proxy local';
	@override String get uwpExemptAllCommon => 'Eximir recomendadas';
	@override String get uwpApplySuccess => 'Reglas de exención de UWP aplicadas con éxito';
	@override String get common => 'Comunes';
	@override String get exempted => 'Eximidas';
	@override String get notExempted => 'No eximidas';
	@override String get deselectAll => 'Deseleccionar todo';
	@override String get userApps => 'Aplicaciones de usuario';
	@override String get systemApps => 'Aplicaciones del sistema';
	@override String get selectedOnly => 'Seleccionadas';
	@override String get proxySelectedMode => 'Solo proxy para seleccionadas';
	@override String get proxySelectedModeDesc => 'Las apps seleccionadas usan proxy, las demás van directas';
	@override String get bypassSelectedMode => 'Omitir aplicaciones seleccionadas';
	@override String get bypassSelectedModeDesc => 'Las apps seleccionadas van directas, las demás usan proxy';
	@override String get invertSelection => 'Invertir selección';
	@override String get all => 'Todo';
	@override String get showAppIcon => 'Mostrar icono de aplicación';
	@override String get proxySelection => 'Selección de proxy';
	@override String get regionHk => '🇭🇰 Hong Kong (China)';
	@override String get regionJp => '🇯🇵 Japón';
	@override String get regionSg => '🇸🇬 Singapur';
	@override String get regionTw => '🇹🇼 Taiwán';
	@override String get regionUs => '🇺🇸 Estados Unidos';
	@override String get regionKr => '🇰🇷 Corea del Sur';
	@override String get macMoveToApplications => 'Por favor mueva Wmimo a la carpeta Aplicaciones antes de iniciar';
	@override String get notifCurrentNode => 'Nodo actual';
	@override String get notifMode => 'Modo';
	@override String get notifPort => 'Puerto';
	@override String get notifProfile => 'Perfil';
	@override String get notifDisconnect => 'Desconectar';
	@override String get notifSwitchNode => 'Cambiar nodo';
	@override String get notifVpnConnected => 'Proxy VPN conectado';
	@override String get connectionDetails => 'Detalles de la conexión';
	@override String get sourceAddress => 'Dirección de origen';
	@override String get destinationAddress => 'Dirección de destino';
	@override String get host => 'Host';
	@override String get process => 'Proceso';
	@override String get processPath => 'Ruta del proceso';
	@override String get proxyChain => 'Cadena de proxy';
	@override String get networkProtocol => 'Protocolo';
	@override String get trafficUpload => 'Subida';
	@override String get trafficDownload => 'Bajada';
	@override String get connectionDuration => 'Duración';
	@override String get connectionStart => 'Hora de inicio';
	@override String get copyHost => 'Copiar host';
	@override String get copyAllDetails => 'Copiar todos los detalles';
	@override String get closeThisConnection => 'Cerrar conexión';
	@override String get sortByDownload => 'Por descarga';
	@override String get sortByUpload => 'Por subida';
	@override String get sortBySpeed => 'Por velocidad';
	@override String get sortByDuration => 'Por duración';
	@override String get sortByHost => 'Por host';
	@override String get realtimeSpeed => 'Velocidad actual';
	@override String get totalUpload => 'Subida total';
	@override String get totalDownload => 'Bajada total';
	@override String get activeConnections => 'Activas';
	@override String get openInFolder => 'Mostrar en carpeta';
	@override String get openProfilesDir => 'Abrir carpeta de perfiles';
	@override String get profilePatches => 'Sobrescritura de perfil';
	@override String nodeCount({required Object p}) => '${p} nodos';
	@override String get copyFilePath => 'Copiar ruta del archivo';
	@override String get duplicateProfile => 'Duplicar perfil';
	@override String get useThisProfile => 'Usar este perfil';
	@override String get websiteTest => 'Prueba de sitios';
	@override String get testAll => 'Probar todo';
	@override String get addTestWebsite => 'Añadir sitio de prueba';
	@override String get websiteName => 'Nombre del sitio';
	@override String get websiteUrl => 'URL de prueba';
	@override String get websiteNameHint => 'Nombre del sitio (ej. Cloudflare)';
	@override String get websiteInputEmpty => 'Por favor ingrese el nombre del sitio y la URL';
	@override String get autoRefresh => 'Actualización automática';
	@override String get currentProfile => 'Perfil actual';
	@override String get quickActions => 'Acciones rápidas';
	@override String get fastest => 'Más rápido';
	@override String get hideTimeout => 'Ocultar tiempos agotados';
	@override String get filteredTimeout => 'Tiempos agotados filtrados';
	@override String get tunDeviceCreateFailed => 'Error al crear el adaptador de red virtual TUN';
	@override String get test => 'Probar';
	@override String get addWebsite => 'Añadir sitio';
	@override String get maxWebsitesReached => 'Se pueden agregar hasta 6 sitios web de prueba';
	@override String get sideBySideLayout => 'Diseño en paralelo';
	@override String get sideBySideLayoutTips => 'Muestra las tarjetas y suscripciones lado a lado en pantallas anchas';
	@override String get uiAnimations => 'Animaciones de interfaz';
	@override String get uiAnimationsTips => 'Activa transiciones fluidas al cambiar de página, indicadores de estado y plegar tarjetas';
	@override String get homeCardsManage => 'Tarjetas del Panel';
	@override String get homeCardsManageTips => 'Personaliza la visibilidad de las tarjetas en la pantalla principal';
	@override String get cardTrafficChart => 'Estadísticas de Tráfico';
	@override String get cardWebsiteTest => 'Prueba de Latencia de Sitios';
	@override String get cardIpInfo => 'Información de IP y Salida';
	@override String get cardSubscription => 'Suscripción y Cuota';
	@override String get cardQuickActions => 'Herramientas Rápidas';
	@override String get resetDefaultCards => 'Restablecer';
	@override String get collapseAllCards => 'Colapsar todo';
	@override String get expandAllCards => 'Expandir todo';
	@override String get sectionGeneral => 'General y Núcleo';
	@override String get sectionRoutingTools => 'Enrutamiento, Cadena y Diagnóstico';
	@override String get sectionData => 'Datos y Sincronización';
	@override String get sectionSupport => 'Ayuda y Acerca de';
	@override String get sectionAppearance => 'Apariencia y Comportamiento';
	@override String get sectionNetworkSub => 'Prueba de velocidad y Solicitudes';
	@override String get sectionDesktop => 'Integración de Escritorio (Inicio, Bandeja y Proxy)';
	@override String get sectionMobile => 'Segundo plano y Permisos Móviles';
	@override String get sectionLaunchConnect => 'Inicio y Conexión';
	@override String get sectionUpdates => 'Actualizaciones';
	@override String get sectionReset => 'Restablecer';
	@override String get sectionCoreBasic => 'Escucha y Control';
	@override String get sectionCoreRouting => 'Enrutamiento, TUN y Acceso';
	@override String get sectionCoreRules => 'Reglas y Sobrescritura';
	@override String get sectionCoreProtocol => 'Transporte y Protocolos';
	@override String get sectionCoreServices => 'Servicios del Núcleo';
	@override String get batteryOptimization => 'Optimización de Batería (Segundo Plano)';
	@override String get batteryOptimizationExempted => 'Exento';
	@override String get batteryOptimizationRestricted => 'Restringido (Toca para permitir)';
	@override String get appPermissionsSettings => 'Permisos de la Aplicación';
	@override String get previewFinalConfig => 'Vista previa de configuración final';
	@override String filterCategory({required Object p}) => 'Filtrar ${p}';
	@override String get directModeBannerTip => 'El modo directo está activo. Todo el tráfico se conecta directamente sin usar nodos proxy.';
	@override String get iconUrlOptional => 'URL del icono (dejar vacío para obtener Favicon automáticamente)';
	@override String get schemeConnectConfirm => 'Una solicitud externa desea conectar el proxy. ¿Permitir?';
	@override String get schemeDisconnectConfirm => 'Una solicitud externa desea desconectar el proxy. ¿Permitir?';
	@override String get schemeReconnectConfirm => 'Una solicitud externa desea reconectar el proxy. ¿Permitir?';
	@override String get tvModeTips => 'Optimizado para Android TV y control remoto: navegación fluida con cruceta, entrada emergente y borde de enfoque';
	@override String get tapQrToEnlarge => 'Toca el código QR para ampliar';
	@override String get keepVpnOnTaskRemoved => 'Mantener conexión al quitar tarea en segundo plano';
	@override String get keepVpnOnTaskRemovedTips => 'Mantiene la VPN al deslizar la app en recientes; toca Desconectar en la notificación para detener';
	@override String get tunMtuTips => 'Recomendado 1280-1500 (por defecto 1500), hasta 9000 para tramas jumbo; reconecta TUN tras cambiar';
	@override String get mergeProfiles => 'Combinar suscripciones';
	@override String get mergeProfilesDesc => 'Unifica nodos de varias suscripciones en un perfil con filtro por origen';
	@override String get mergeProfilesBadge => 'Combinado';
	@override String get mergeSelectSources => 'Seleccionar orígenes (mínimo 2)';
	@override String get mergeMinTwoError => 'Selecciona al menos 2 perfiles de origen';
	@override String get mergeRuleSource => 'Origen de reglas de enrutamiento';
	@override String get mergeRuleDefault => 'Reglas predeterminadas integradas';
	@override String get loadBalanceStrategy => 'Estrategia de balanceo';
	@override String get loadBalanceRoundRobin => 'Round-Robin (por turnos)';
	@override String get loadBalanceConsistentHash => 'Hash consistente (por destino)';
	@override String get loadBalanceRoundRobinTip => 'Distribuye peticiones por turnos entre nodos sanos; el hash fija cada destino a un nodo';
	@override String get allSources => 'Todos los orígenes';
}

// Path: permission
class _Translations$permission$es implements Translations$permission$en {
	_Translations$permission$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get camera => 'Cámara';
	@override String get screen => 'Grabación de Pantalla';
	@override String get appQuery => 'Obtener Lista de Aplicaciones';
	@override String request({required Object p}) => 'Activar permiso de [${p}]';
	@override String requestNeed({required Object p}) => 'Por favor, active el permiso de [${p}]';
}

// Path: tls
class _Translations$tls$es implements Translations$tls$en {
	_Translations$tls$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get insecure => 'Omitir Verificación de Certificado';
	@override String get certificate => 'Certificado';
	@override String get privateKey => 'Clave Privada';
	@override String get customTrustCert => 'Certificados Personalizados';
}

// Path: tun
class _Translations$tun$es implements Translations$tun$en {
	_Translations$tun$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get stack => 'Pila de red';
	@override String get stackGvisor => 'gVisor';
	@override String get stackGvisorDesc => 'Pila de red de espacio de usuario, alta estabilidad y compatibilidad';
	@override String get stackSystem => 'System';
	@override String get stackSystemDesc => 'Pila de red nativa del sistema, alto rendimiento pero depende del SO';
	@override String get stackMixed => 'Mixed';
	@override String get stackMixedDesc => 'Modo de pila mixta, equilibra rendimiento y compatibilidad';
	@override String get stackMips => 'MIPS (Mihomo IP Stack)';
	@override String get stackMipsDesc => 'Pila IP de alto rendimiento de Mihomo, alto rendimiento y baja latencia';
	@override String get inet4Address => 'Dirección de Puerta de Enlace IPv4';
	@override String get inet6Address => 'Dirección de Puerta de Enlace IPv6';
	@override String get dnsHijack => 'Secuestro de DNS';
	@override String get strictRoute => 'Ruta Estricta';
	@override String get tunDefaultRoute => 'Ruta predeterminada';
	@override String get icmpForward => 'Reenvío ICMP';
	@override String get allowBypass => 'Permitir aplicaciones para omitir VPN';
	@override String get appendHttpProxy => 'Anexar Proxy HTTP a VPN';
	@override String get bypassHttpProxyDomain => 'Dominios permitidos para omitir el proxy HTTP';
}

// Path: dns
class _Translations$dns$es implements Translations$dns$en {
	_Translations$dns$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get listen => 'Escuchar';
	@override String get fakeIp => 'fake-ip';
	@override String get fallback => 'Fallback';
	@override String get preferH3 => 'Preferir DoH H3';
	@override String get useHosts => 'Usar Hosts';
	@override String get useSystemHosts => 'Usar Hosts del Sistema';
	@override String get enhancedMode => 'Modo Mejorado';
	@override String get fakeIPFilterMode => 'Modo de Filtro ${_root.dns.fakeIp}';
	@override String get fakeIPFilter => 'Filtro fake-ip';
	@override String get respectRules => 'Respetar Reglas';
	@override String get nameServer => 'Servidor de Nombres';
	@override String get defaultNameServer => '${_root.meta.byDefault} ${_root.dns.nameServer}';
	@override String get proxyNameServer => '${_root.meta.proxy} ${_root.dns.nameServer}';
	@override String get directNameServer => '${_root.meta.direct} ${_root.dns.nameServer}';
	@override String get fallbackNameServer => '${_root.dns.fallback} ${_root.dns.nameServer}';
	@override String get fallbackGeoIp => '${_root.dns.fallback} GeoIp';
	@override String get fallbackGeoIpCode => '${_root.dns.fallback} GeoIpCode';
	@override String get flushCache => 'Vaciar caché de DNS';
	@override String get flushCacheSuccess => 'La caché de DNS y Fake-IP se vació correctamente';
	@override String get presets => 'Ajustes preestablecidos de DNS';
	@override String get presetSpeed => 'Doble pila de alta velocidad';
	@override String get presetSpeedDesc => 'AliDNS DoH3 + DNSPod DoH: conexión nacional instantánea y enrutamiento inteligente';
	@override String get presetSecure => 'Anticontaminación y privacidad';
	@override String get presetSecureDesc => 'Cloudflare DoH3 + Google DoH: elimine el secuestro y la censura';
	@override String get presetAdGuard => 'Bloqueo de anuncios de AdGuard';
	@override String get presetAdGuardDesc => 'AdGuard DoQ + AliDNS DoH: filtrado de solicitudes y protección de privacidad';
	@override String get overwriteDesc => 'Sobrescribir la configuración de DNS de los perfiles';
	@override String get enableDesc => 'Habilitar el solucionador DNS personalizado';
	@override String get resetFakeIpFilter => 'Restaurar valores predeterminados';
	@override String get resetFakeIpFilterConfirm => '¿Está seguro de que desea restaurar la lista de filtros Fake-IP recomendada?';
	@override String get dnsTester => 'Diagnóstico de consultas DNS en vivo';
	@override String get testQuery => 'Probar';
	@override String get fakeIpDetected => 'Fake-IP coincidente';
	@override String get realIpDetected => 'IP pública real';
	@override String get addServer => 'Agregar servidor DNS';
	@override String get geoAssetsTitle => 'Bases de datos sin conexión de GEO';
	@override String get geoAssetsDesc => 'Administrar el conjunto de reglas de dominio de GeoSite, GeoIP y ASN';
	@override String get cdnSource => 'Espejo CDN de descarga';
	@override String get updateAll => 'Actualizar todo';
	@override String get updateSuccess => 'Actualización exitosa';
	@override String get updateFailed => 'Error al actualizar';
	@override String get addPresetServer => 'Añadir DNS preestablecido';
	@override String manageFakeIpFilter({required Object p}) => 'Gestionar lista de filtros (${p})';
	@override String fakeIpFilterDesc({required Object p}) => '${p} reglas de dominio omiten la resolución Fake-IP para evitar problemas de aislamiento de red.';
	@override String get geoInstalled => 'Instalado';
	@override String get geoNotInstalled => 'No instalado';
	@override String get geoNeverUpdated => 'Nunca';
	@override String get geoDownloading => 'Descargando...';
	@override String geoIntervalHours({required Object p}) => '${p} h';
	@override String geoIntervalDays({required Object p}) => '${p} d';
	@override String get cdnJsdelivrName => 'CDN Global jsDelivr (Recomendado)';
	@override String get cdnJsdelivrDesc => 'Acelerado por nodos de Cloudflare, ideal para descarga directa';
	@override String get cdnFastgitName => 'Espejo rápido de GitHub (Directo)';
	@override String get cdnFastgitDesc => 'Espejo de proxy inverso para GitHub Releases sin proxy';
	@override String get cdnGithubName => 'GitHub Oficial (MetaCubeX)';
	@override String get cdnGithubDesc => 'Repositorio oficial de lanzamientos de MetaCubeX';
	@override String get assetGeositeName => 'Base de datos de dominios GeoSite';
	@override String get assetGeositeDesc => 'Categorías de dominios para el enrutamiento preciso de reglas GEOSITE';
	@override String get assetGeoipName => 'Base de datos de enrutamiento GeoIP';
	@override String get assetGeoipDesc => 'Datos globales de subredes IP para coincidencia de reglas GEOIP';
	@override String get assetCountryName => 'Base de datos de países GeoLite2 (MMDB)';
	@override String get assetCountryDesc => 'Base de datos esencial de países MaxMind para DNS y enrutamiento del núcleo';
	@override String get assetAsnName => 'Base de datos de sistemas autónomos GeoLite2 ASN';
	@override String get assetAsnDesc => 'Identifica el operador y número de sistema autónomo de la IP (reglas IP-ASN)';
}

// Path: sniffer
class _Translations$sniffer$es implements Translations$sniffer$en {
	_Translations$sniffer$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get overrideDest => 'Sobrescribir';
}

// Path: profilePatchMode
class _Translations$profilePatchMode$es implements Translations$profilePatchMode$en {
	_Translations$profilePatchMode$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get currentSelected => 'Seleccionado Actual';
	@override String get overwrite => 'Sobrescritura Integrada';
	@override String get noOverwrite => 'Integrado - sin sobrescritura';
}

// Path: hotkeys
class _Translations$hotkeys$es implements Translations$hotkeys$en {
	_Translations$hotkeys$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Ajustes de Atajos';
	@override String get enableGlobal => 'Activar Atajos Globales';
	@override String get enableGlobalTip => 'Responder a atajos incluso en segundo plano';
	@override String get shortcutsList => 'Lista de Atajos';
	@override String get shortcutsDesc => 'Configurar atajos globales a nivel de sistema';
	@override String get toggleWindow => 'Mostrar / Ocultar Ventana';
	@override String get toggleWindowTip => 'Alternar rápidamente entre el escritorio y la bandeja';
	@override String get toggleProxy => 'Conectar / Desconectar Proxy';
	@override String get toggleProxyTip => 'Alternar con una tecla la conexión del proxy';
	@override String get toggleSystemProxy => 'Alternar Proxy del Sistema';
	@override String get toggleSystemProxyTip => 'Activar o desactivar rápidamente el proxy del sistema';
	@override String get cycleMode => 'Alternar Modo de Enrutamiento';
	@override String get cycleModeTip => 'Secuencia: Regla ➔ Global ➔ Directo';
	@override String get resetDefault => 'Restablecer por Defecto';
	@override String get toggleTun => 'Alternar modo TUN';
	@override String get toggleTunTip => 'Activa o desactiva rápidamente el adaptador virtual TUN';
	@override String get pressShortcut => 'Pulsa el atajo…';
	@override String get recordHint => 'Haz clic para grabar un atajo (Esc cancela, Backspace borra)';
	@override String get unbound => 'Sin asignar';
	@override String conflictTip({required Object action}) => 'Conflicto con "${action}"';
	@override String get modifierRequired => 'Incluye al menos una tecla modificadora (Ctrl / Alt / Shift / ⌘)';
	@override String get registerFailed => 'Error al registrar (puede estar en uso)';
	@override String get clearShortcut => 'Borrar atajo';
}

// Path: chain_proxy
class _Translations$chain_proxy$es implements Translations$chain_proxy$en {
	_Translations$chain_proxy$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get title => 'Proxy en cadena';
	@override String get desc => 'Encadena dos nodos (retransmisión de entrada ➔ salida final) para combinar baja latencia y desbloqueo de servicios.';
	@override String get add => 'Nuevo proxy en cadena';
	@override String get edit => 'Editar proxy en cadena';
	@override String get delete => 'Eliminar';
	@override String get delete_confirm => '¿Seguro que desea eliminar este proxy en cadena?';
	@override String get name => 'Nombre del proxy en cadena';
	@override String get name_hint => 'Ej: Tránsito HK ➔ Residencial EE.UU.';
	@override String get hop1 => 'Salto 1: Retransmisión de entrada';
	@override String get hop1_select_title => 'Seleccionar nodo del salto 1 (Entrada)';
	@override String get hop1_placeholder => 'Nodo del salto 1';
	@override String get hop2 => 'Salto 2: Nodo de salida';
	@override String get hop2_select_title => 'Seleccionar nodo del salto 2 (Salida)';
	@override String get hop2_placeholder => 'Nodo del salto 2';
	@override String get select_node => 'Toca para seleccionar nodo';
	@override String get preview => 'Vista previa de topología';
	@override String get local_device => 'Dispositivo';
	@override String get internet => 'Internet';
	@override String get save_success => 'Proxy en cadena guardado correctamente';
	@override String get empty_tip => 'No hay proxies en cadena. Toca abajo para crear uno.';
	@override String get test_latency => 'Prueba';
	@override String get node_missing_warning => 'Algunos nodos no existen en el perfil actual. Por favor actualízalos.';
	@override String get name_empty_warning => 'Introduce un nombre para el proxy en cadena';
	@override String get hop1_empty_warning => 'Selecciona el primer nodo (entrada)';
	@override String get hop2_empty_warning => 'Selecciona el segundo nodo (salida)';
	@override String get hop_same_warning => 'El salto 1 y el salto 2 no pueden ser el mismo nodo';
	@override String active_count({required Object active, required Object total}) => '${active} / ${total} activos';
	@override String hop_count_badge({required Object count}) => '${count} Saltos';
	@override String get hop_entry => 'Salto 1: Entrada';
	@override String hop_transit({required Object index}) => 'Salto ${index}: Tránsito';
	@override String hop_exit({required Object index}) => 'Salto ${index}: Salida Final';
	@override String get add_transit_hop => 'Añadir salto intermedio';
	@override String get swap_hops => 'Intercambiar saltos adyacentes';
	@override String get remove_hop => 'Eliminar salto';
	@override String get reset_name => 'Autonombrar según saltos';
	@override String get use_now => 'Usar ahora';
	@override String switched_to_chain({required Object group, required Object name}) => 'Se cambió "${group}" a "${name}"';
	@override String get enable_before_use => 'Active primero este proxy en cadena';
	@override String get enable_before_test => 'Active primero este proxy en cadena antes de probar latencia';
	@override String get hop_duplicate_warning => 'No se pueden seleccionar nodos duplicados en la misma cadena';
	@override String get hop_group_not_exit_warning => 'Los saltos intermedios y de salida deben ser nodos concretos, no grupos';
	@override String get picker_entry_hint => 'El salto de entrada admite tanto nodos como grupos de políticas';
	@override String get picker_node_only_hint => 'Los saltos intermedios y de salida solo admiten nodos concretos';
	@override String get hops_label => 'Secuencia de saltos (Arrastra para reordenar)';
	@override String get all_nodes => 'Todos';
}

// Path: widget
class _Translations$widget$es implements Translations$widget$en {
	_Translations$widget$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get statusTitle => 'Estado del nodo';
	@override String get statusDesc => 'Ver estado de VPN, latencia del nodo y activar con un toque';
	@override String get trafficTitle => 'Tráfico en vivo';
	@override String get trafficDesc => 'Monitorear velocidad de subida/bajada, tráfico de sesión y cuota';
	@override String get quickSwitchTitle => 'Cambio rápido';
	@override String get quickSwitchDesc => 'Cambiar nodos, modos y perfiles desde la pantalla de inicio';
	@override String get upload => 'Subida';
	@override String get download => 'Bajada';
	@override String get sessionTotal => 'Sesión';
	@override String get quota => 'Cuota del plan';
	@override String get remaining => 'Restante';
	@override String get noProfile => 'Sin perfil';
	@override String get noNodes => 'Sin nodos';
	@override String get tapToConnect => 'Toca para conectar';
	@override String get tapToDisconnect => 'Toca para desconectar';
	@override String get modeRule => 'Regla';
	@override String get modeGlobal => 'Global';
	@override String get modeDirect => 'Directo';
	@override String get refresh => 'Actualizar';
	@override String get switchNode => 'Cambiar nodo';
	@override String get switchProfile => 'Cambiar perfil';
}

// Path: main.tray
class _Translations$main$tray$es implements Translations$main$tray$en {
	_Translations$main$tray$es._(this._root);

	final TranslationsEs _root; // ignore: unused_field

	// Translations
	@override String get menuOpen => 'Abrir';
	@override String get menuExit => 'Salir';
	@override String get coreDisconnected => 'Wmimo · Núcleo no iniciado';
	@override String get coreRunning => 'Wmimo · Núcleo en ejecución';
	@override String get startProxy => 'Iniciar conexión proxy';
	@override String get stopProxy => 'Desconectar proxy';
	@override String get restartCore => 'Reiniciar núcleo proxy';
	@override String get systemProxyItem => 'Proxy del sistema';
	@override String get tunModeItem => 'Modo TUN';
	@override String get outboundMode => 'Modo de salida';
	@override String get modeRule => 'Por reglas';
	@override String get modeGlobal => 'Proxy global';
	@override String get modeDirect => 'Conexión directa';
	@override String get profilesMenu => 'Suscripciones';
	@override String get updateAllProfiles => 'Actualizar todas las suscripciones';
	@override String get proxyNodes => 'Nodos de proxy';
	@override String get tools => 'Herramientas';
	@override String get copyProxyCmd => 'Copiar comando de proxy de terminal (CMD / Bash)';
	@override String get delayTestAll => 'Probar latencia de todos los nodos';
	@override String get openDashboard => 'Abrir panel de control';
	@override String get resetSystemProxy => 'Reparar Red / Restablecer Proxy del Sistema';
	@override String get copyCmdPowerShell => 'Comando PowerShell';
	@override String get copyCmdCmd => 'Comando CMD';
	@override String get copyCmdBash => 'Comando Bash/Zsh';
}

/// The flat map containing all translations for locale <es>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEs {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'WelcomeLanguageScreen.welcomeTitle' => 'Bienvenido a Wmimo',
			'WelcomeLanguageScreen.selectLanguage' => 'Seleccionar idioma',
			'WelcomeLanguageScreen.subtitle' => 'Seleccione su idioma preferido. Puede cambiarlo en cualquier momento en la configuración.',
			'WelcomeLanguageScreen.start' => 'Comenzar',
			'BackupAndSyncWebdavScreen.webdavServerUrl' => 'URL del Servidor',
			'BackupAndSyncWebdavScreen.webdavRequired' => 'No puede estar vacío',
			'BackupAndSyncWebdavScreen.webdavLoginFailed' => 'Fallo al iniciar sesión:',
			'BackupAndSyncWebdavScreen.webdavListFailed' => 'Fallo al obtener la lista de archivos:',
			'BackupAndSyncWebdavScreen.noBackupsYet' => 'Aún no hay copias en la nube. Pulse subir arriba para crear una.',
			'BackupAndSyncWebdavScreen.deleteConfirm' => ({required Object name}) => '¿Eliminar permanentemente la copia [${name}]?',
			'BackupAndSyncWebdavScreen.backupSuccess' => 'Copia de seguridad subida correctamente',
			'LaunchFailedScreen.invalidProcess' => 'La aplicación no pudo iniciarse [Nombre de proceso no válido], por favor reinstale la aplicación en un directorio separado',
			'LaunchFailedScreen.invalidProfile' => 'La aplicación no pudo iniciarse [Fallo al acceder al perfil], por favor reinstale la aplicación',
			'LaunchFailedScreen.invalidVersion' => 'La aplicación no pudo iniciarse [Versión no válida], por favor reinstale la aplicación',
			'LaunchFailedScreen.systemVersionLow' => 'La aplicación no pudo iniciarse [versión del sistema demasiado baja]',
			'LaunchFailedScreen.invalidInstallPath' => 'La ruta de instalación no es válida, por favor reinstálela en una ruta válida',
			'PerAppAndroidScreen.title' => 'Proxy por Aplicación',
			'PerAppAndroidScreen.whiteListMode' => 'Modo Lista Blanca',
			'PerAppAndroidScreen.whiteListModeTip' => 'Cuando está habilitado: solo las aplicaciones marcadas son proxies; cuando no está habilitado: solo las aplicaciones no marcadas son proxies',
			'PerAppAndroidScreen.manualAddPackage' => 'Añadir nombre de paquete manualmente',
			'PerAppAndroidScreen.manualAddPackageHint' => 'Ingrese los nombres de paquetes para usar proxy (separados por espacios, comas o saltos de línea, ej.: org.telegram.messenger, com.google.android.youtube):',
			'PerAppAndroidScreen.quickAddPresets' => 'Añadir rápidamente apps comunes para proxy',
			'PerAppAndroidScreen.saveSelected' => 'Guardar seleccionados',
			'PerAppAndroidScreen.permissionRestrictedTip' => 'El sistema restringió la lectura de la lista de aplicaciones. Toque 【Abrir configuración de permisos】 abajo para habilitar el acceso o use ajustes preestablecidos sin permisos.',
			'PerAppAndroidScreen.openSystemPermission' => 'Abrir configuración de permisos del sistema',
			'PerAppAndroidScreen.presetApps' => 'Añadir apps comunes (sin permisos)',
			'PerAppAndroidScreen.requestPermissionPopup' => 'Solicitar permiso (diálogo del sistema)',
			'PerAppAndroidScreen.rulesAppliedLive' => 'Reglas de proxy por aplicación aplicadas sin interrupciones',
			'PerAppAndroidScreen.rulesChangedBanner' => 'Las reglas han cambiado. Aplique para activar inmediatamente',
			'PerAppAndroidScreen.applyNow' => 'Aplicar ahora',
			'PerAppAndroidScreen.partialPermissionBanner' => 'Permiso de lista de apps restringido; solo se muestran algunas aplicaciones',
			'PerAppAndroidScreen.grantPermission' => 'Autorizar',
			'PerAppAndroidScreen.searchHint' => 'Nombre de app / Paquete',
			'PerAppAndroidScreen.emptyWhitelistWarning' => 'Una lista blanca vacía no aplica proxy a ninguna app. Seleccione al menos 1 app',
			'PerAppAndroidScreen.cleanupInvalidItems' => ({required Object p}) => 'Limpiar ${p} inválidos',
			'PerAppAndroidScreen.uninstalledBadge' => 'Desinstalado',
			'PerAppAndroidScreen.systemGuideTitle' => 'Guía de permisos del sistema',
			'PerAppAndroidScreen.systemGuideBody' => '• Xiaomi / HyperOS / MIUI: Toque [Abrir configuración de permisos] abajo y active \'Obtener lista de aplicaciones\'.\n• Huawei / Honor: Ajustes -> Aplicaciones -> Wmimo -> Permisos -> active \'Leer lista de apps instaladas\'.\n• OPPO / vivo: Active \'Leer lista de aplicaciones\' en Permisos.\n• Regrese a Wmimo tras conceder el permiso para cargar automáticamente.',
			'PerAppAndroidScreen.configuredAppsCount' => ({required Object p}) => '${p} aplicaciones configuradas',
			'UserAgreementScreen.privacyFirst' => 'Términos del Servicio y Privacidad',
			'UserAgreementScreen.subtitle' => 'Por favor, revise y acepte los siguientes términos antes de usar Wmimo',
			'UserAgreementScreen.agreeAndContinue' => 'Aceptar y Continuar',
			'UserAgreementScreen.disagreeAndExit' => 'Rechazar y Salir',
			'UserAgreementScreen.zeroData' => 'Cero Recopilación de Datos',
			'UserAgreementScreen.localExecution' => 'Ejecución Solo Local',
			'UserAgreementScreen.zeroTelemetry' => 'Sin Telemetría Comercial',
			'UserAgreementScreen.loading' => 'Cargando acuerdo...',
			'UserAgreementScreen.privacySubtitle' => 'Política de privacidad: cero recopilación y ejecución local',
			'UserAgreementScreen.copied' => 'Copiado al portapapeles',
			'VersionUpdateScreen.versionReady' => ({required Object p}) => 'La nueva versión [${p}] está lista',
			'VersionUpdateScreen.update' => 'Reiniciar para Actualizar',
			'VersionUpdateScreen.cancel' => 'Ahora no',
			'VersionUpdateScreen.dpkgNotFoundError' => 'No se detectó dpkg en este sistema, por lo que no se pueden instalar paquetes .deb.\nSe limpió la caché incompatible. Vuelva a buscar actualizaciones para obtener un paquete compatible (p. ej., pacman / AppImage).',
			'NetCheckScreen.title' => 'Diagnóstico de red',
			'NetCheckScreen.fullDiagnosticsTab' => 'Diagnóstico completo',
			'NetCheckScreen.advancedCheckTab' => 'Consulta avanzada de dominio',
			'NetCheckScreen.startDiagnostics' => 'Iniciar diagnóstico',
			'NetCheckScreen.reDiagnostics' => 'Repetir diagnóstico',
			'NetCheckScreen.diagnosing' => 'Diagnosticando enlace de red...',
			'NetCheckScreen.healthScore' => 'Puntuación de salud',
			'NetCheckScreen.scorePerfect' => 'Excelente',
			'NetCheckScreen.scoreGood' => 'Bueno',
			'NetCheckScreen.scoreWarning' => 'Advertencia',
			'NetCheckScreen.scoreCritical' => 'Bloqueado',
			'NetCheckScreen.oneClickRepair' => 'Autorreparación inteligente',
			'NetCheckScreen.repairSuccess' => 'Autorreparación exitosa, red restaurada',
			'NetCheckScreen.repairFailed' => 'Reparación aplicada, puede requerir verificación manual',
			'NetCheckScreen.repairing' => 'Ejecutando autorreparación...',
			'NetCheckScreen.issueFound' => ({required Object count}) => '${count} problema(s) detectado(s)',
			'NetCheckScreen.noIssue' => 'Todas las comprobaciones superadas',
			'NetCheckScreen.details' => 'Detalles técnicos',
			'NetCheckScreen.copyDetails' => 'Copiar registro',
			'NetCheckScreen.detailsCopied' => 'Registro de diagnóstico copiado al portapapeles',
			'NetCheckScreen.stepPhysical' => 'Adaptador de red y puerta de enlace',
			'NetCheckScreen.stepDns' => 'DNS y motor Fake-IP',
			'NetCheckScreen.stepCore' => 'Proceso del núcleo y puertos',
			'NetCheckScreen.stepProxy' => 'Configuración del proxy del sistema',
			'NetCheckScreen.stepHandshake' => 'Apretón de manos de extremo a extremo',
			'NetCheckScreen.suggestedAction' => 'Sugerencia',
			'NetCheckScreen.autoRepairAction' => 'Reparar ahora',
			'NetCheckScreen.enterDomain' => 'Por favor, introduzca un dominio',
			'NetCheckScreen.checking' => 'Comprobando...',
			'NetCheckScreen.aQueryFailed' => ({required Object p}) => 'Fallo en consulta A: ${p}',
			'NetCheckScreen.aaaaQueryFailed' => ({required Object p}) => 'Fallo en consulta AAAA: ${p}',
			'NetCheckScreen.success' => 'Éxito',
			'NetCheckScreen.failed' => 'Fallo',
			'NetCheckScreen.suspectedPollution' => 'Sospecha de contaminación DNS',
			'NetCheckScreen.domainLabel' => 'Dominio',
			'NetCheckScreen.checkButton' => 'Comprobar',
			'NetCheckScreen.dnsSection' => '1. Consulta DNS',
			'NetCheckScreen.directHttpSection' => '2. HTTP (vía TUN, active TUN primero)',
			'NetCheckScreen.proxyHttpSection' => ({required Object p}) => '3. HTTP (vía Proxy, puerto: ${p})',
			'NetCheckScreen.tunNotEnabled' => 'TUN no está activado',
			'NetCheckScreen.routeTableSection' => '4. Tabla de rutas',
			'NetCheckScreen.stepPhysicalDesc' => 'Comprueba el adaptador de red físico, la IP local y la conectividad de la puerta de enlace',
			'NetCheckScreen.stepDnsDesc' => 'Verifica la latencia de resolución DNS local y el estado del motor DNS del núcleo',
			'NetCheckScreen.stepCoreDesc' => 'Comprueba el estado del proceso Mihomo y los puertos de escucha Mixed-Port/API',
			'NetCheckScreen.stepProxyDesc' => 'Verifica la configuración del proxy del sistema y busca restos que causen desconexión',
			'NetCheckScreen.stepHandshakeDesc' => 'Prueba la latencia de extremo a extremo y la conectividad a CDN global mediante el nodo activo',
			'NetCheckScreen.shortStepPhysical' => 'Red',
			'NetCheckScreen.shortStepDns' => 'DNS',
			'NetCheckScreen.shortStepCore' => 'Núcleo',
			'NetCheckScreen.shortStepProxy' => 'Proxy',
			'NetCheckScreen.shortStepHandshake' => 'WAN',
			'NetCheckScreen.valNicNormal' => ({required Object p}) => 'Red conectada (${p})',
			'NetCheckScreen.valNicNone' => 'No se encontraron interfaces de red disponibles',
			'NetCheckScreen.valNicGatewayTimeout' => 'IP local obtenida, pero se agotó el tiempo de espera de la puerta de enlace externa',
			'NetCheckScreen.valNicError' => 'Error al verificar la interfaz de red',
			'NetCheckScreen.valDnsNormal' => ({required Object p}) => 'Respuesta DNS normal (${p})',
			'NetCheckScreen.valDnsEmpty' => 'La consulta DNS devolvió una lista vacía',
			'NetCheckScreen.valDnsTimeout' => 'Tiempo de espera de consulta DNS agotado o fallido',
			'NetCheckScreen.valCoreNormal' => ({required Object port, required Object mode}) => 'Núcleo funcionando correctamente (Puerto mixto: ${port}, Modo: ${mode})',
			'NetCheckScreen.valCoreNotRunning' => 'El servicio del núcleo no se está ejecutando',
			'NetCheckScreen.valCorePortConflict' => ({required Object p}) => 'El puerto ${p} está ocupado por otro programa',
			'NetCheckScreen.valCoreApiFailed' => 'Núcleo no responde (Falló la comunicación API)',
			'NetCheckScreen.valCoreError' => 'Error al comprobar el núcleo',
			'NetCheckScreen.valProxyActive' => ({required Object port}) => 'Proxy del sistema activo (127.0.0.1:${port})',
			'NetCheckScreen.valProxyDisabled' => 'Proxy del sistema desactivado (Directo / TUN / Manual)',
			'NetCheckScreen.valProxyZombie' => 'Proxy del sistema residual detectado (bloquea la red)',
			'NetCheckScreen.valProxyFailed' => 'Error al activar el proxy del sistema',
			'NetCheckScreen.valProxyWarning' => 'Advertencia sobre el estado del proxy del sistema',
			'NetCheckScreen.valHandshakeNormal' => ({required Object node, required Object delay}) => 'Conexión a Internet normal (${node} • ${delay} ms)',
			'NetCheckScreen.valHandshakeFailed' => ({required Object node, required Object err}) => 'Falló la conexión del nodo [${node}] (${err})',
			'NetCheckScreen.valHandshakeSkipped' => 'Núcleo no iniciado, prueba de conexión omitida',
			'NetCheckScreen.valHandshakeError' => 'Error en la conexión a Internet',
			'NetCheckScreen.issueNicDisconnected' => 'Adaptador de red desconectado (cable desconectado, Wi-Fi apagado o modo avión)',
			'NetCheckScreen.suggestNicCheck' => 'Compruebe el cable Ethernet, la conexión Wi-Fi o el estado del adaptador de red',
			'NetCheckScreen.suggestNicReset' => 'Intente desactivar y volver a activar el adaptador de red en la configuración del sistema',
			'NetCheckScreen.issueNicGatewayUnreachable' => 'Conectado a la LAN, pero la puerta de enlace externa no es accesible (portal cautivo o router sin conexión)',
			'NetCheckScreen.suggestNicGateway' => 'Compruebe el estado del router o abra el navegador para la autenticación web',
			'NetCheckScreen.issueDnsPollution' => 'El servicio DNS local no responde; posible contaminación de DNS o secuestro de puerta de enlace',
			'NetCheckScreen.suggestDnsReset' => 'Restablezca el DNS del sistema o active DNS cifrado inteligente (DoH/DoT) en Wmimo',
			'NetCheckScreen.actionFlushDns' => 'Vaciar caché DNS del sistema',
			'NetCheckScreen.suggestDnsSlow' => 'La latencia de DNS es alta; se recomienda habilitar DNS cifrado inteligente',
			'NetCheckScreen.issueDnsFailed' => 'Error de resolución DNS local; no se pueden resolver los nombres de dominio a IP',
			'NetCheckScreen.suggestDnsFlush' => 'Haga clic para vaciar la caché DNS o active DNS cifrado en los ajustes de Wmimo',
			'NetCheckScreen.issueCorePortConflict' => '¡Conflicto de puertos! Otra aplicación de proxy o servicio está usando el puerto',
			'NetCheckScreen.suggestCoreChangePort' => 'Cierre otros clientes proxy o cambie el número de puerto en los ajustes de Wmimo',
			'NetCheckScreen.actionRestartCore' => 'Reiniciar núcleo',
			'NetCheckScreen.issueCoreStopped' => 'El proceso del núcleo Wmimo está actualmente detenido',
			'NetCheckScreen.suggestCoreStart' => 'Haga clic en el interruptor de conexión o en Iniciar núcleo abajo',
			'NetCheckScreen.actionStartCore' => 'Iniciar proceso del núcleo',
			'NetCheckScreen.issueCoreFrozen' => 'El proceso del núcleo no responde o la autenticación de la API no coincide',
			'NetCheckScreen.suggestCoreRestart' => 'Se recomienda hacer clic en Reiniciar núcleo para recuperar el servicio',
			'NetCheckScreen.suggestCoreReinstall' => 'Intente reiniciar el núcleo o reinstalar los controladores del servicio',
			'NetCheckScreen.issueProxyZombie' => 'El proxy residual redirige el tráfico a un puerto inactivo, provocando la pérdida de red',
			'NetCheckScreen.suggestProxyReset' => 'Haga clic en Limpiar y restablecer proxy del sistema abajo para restaurar el acceso',
			'NetCheckScreen.actionResetProxy' => 'Limpiar y restablecer proxy',
			'NetCheckScreen.issueProxyBlocked' => 'El proxy del sistema no se aplicó, posiblemente bloqueado por antivirus o permisos',
			'NetCheckScreen.suggestProxyReapply' => 'Haga clic en el botón de abajo para forzar la aplicación del proxy',
			'NetCheckScreen.actionReapplyProxy' => 'Volver a aplicar proxy',
			'NetCheckScreen.issueProxyRead' => 'Excepción no grave al leer la configuración del proxy del sistema',
			'NetCheckScreen.issueHandshakeBlocked' => 'El nodo proxy actual no puede conectarse a Internet; conexión bloqueada',
			'NetCheckScreen.suggestHandshakeSwitch' => 'El nodo puede estar caído o no disponible; cambie a otro nodo',
			'NetCheckScreen.suggestHandshakeSlow' => ({required Object delay}) => 'Latencia alta (${delay} ms); pruebe y elija un nodo más cercano',
			'NetCheckScreen.suggestHandshakeCheck' => 'Compruebe la configuración del nodo o cambie el destino de prueba',
			'NetCheckScreen.conclusionPerfect' => '¡Excelente! Todos los nodos y configuraciones proxy funcionan correctamente.',
			'NetCheckScreen.conclusionGood' => 'Red generalmente normal, se detectaron advertencias o latencia menor no crítica.',
			'NetCheckScreen.conclusionWarning' => 'Problemas detectados en la red o proxy; use la Reparación en un clic abajo.',
			'NetCheckScreen.conclusionCritical' => '¡Bloqueo grave de red! Red local desconectada o núcleo proxy bloqueado.',
			'NetCheckScreen.valProxyTunActive' => ({required Object mode}) => 'Adaptador virtual TUN activo (${mode})',
			'NetCheckScreen.fakeIpActive' => ({required Object ip}) => 'Fake-IP activo (${ip})',
			'SpeedTestScreen.title' => 'Test de velocidad',
			'SpeedTestScreen.startTest' => 'Iniciar prueba',
			'SpeedTestScreen.stopTest' => 'Detener',
			'SpeedTestScreen.reTest' => 'Reintentar',
			'SpeedTestScreen.ready' => 'Listo',
			'SpeedTestScreen.testingPing' => 'Comprobando Ping y Jitter...',
			'SpeedTestScreen.testingDownload' => 'Probando descarga...',
			'SpeedTestScreen.testingUpload' => 'Probando subida...',
			'SpeedTestScreen.completed' => 'Prueba completada',
			'SpeedTestScreen.stopped' => 'Detenido',
			'SpeedTestScreen.ping' => 'Ping',
			'SpeedTestScreen.jitter' => 'Jitter',
			'SpeedTestScreen.download' => 'Descarga',
			'SpeedTestScreen.upload' => 'Subida',
			'SpeedTestScreen.currentProxy' => 'Proxy actual',
			'SpeedTestScreen.directConnection' => 'Conexión directa',
			'SpeedTestScreen.server' => 'Servidor de prueba',
			'SpeedTestScreen.serverLocation' => 'Ubicación',
			'SpeedTestScreen.realtimeSpeed' => 'Gráfico de velocidad',
			'SpeedTestScreen.peakSpeed' => 'Velocidad máxima',
			'SpeedTestScreen.avgSpeed' => 'Velocidad media',
			'SpeedTestScreen.testHistory' => 'Historial',
			'SpeedTestScreen.clearHistory' => 'Borrar historial',
			'SpeedTestScreen.proxyNotRunningTip' => 'El núcleo proxy no está activo. Conéctese primero o use el modo directo.',
			'SpeedTestScreen.switchToDirect' => 'Modo directo',
			'SpeedTestScreen.testFailedNoData' => 'Error en la prueba: no se pudo conectar con el servidor.',
			'SpeedTestScreen.activeNode' => 'Nodo activo',
			'SpeedTestScreen.serverRegionCloudflare' => 'CDN Anycast global',
			'SpeedTestScreen.serverRegionFast' => 'Red troncal de streaming',
			'SpeedTestScreen.serverRegionApple' => 'Nodos perimetrales Apple / Akamai',
			'SpeedTestScreen.serverRegionCachefly' => 'CDN troncal internacional',
			'SpeedTestScreen.gradeS' => 'Nivel S',
			'SpeedTestScreen.gradeSDesc' => 'Nivel eSports / ultra fluido',
			'SpeedTestScreen.gradeA' => 'Nivel A',
			'SpeedTestScreen.gradeADesc' => 'Estable y fluido / sin problemas',
			'SpeedTestScreen.gradeB' => 'Nivel B',
			'SpeedTestScreen.gradeBDesc' => 'Latencia leve / juego casual',
			'SpeedTestScreen.gradeC' => 'Nivel C',
			'SpeedTestScreen.gradeCDesc' => 'Latencia alta / conviene cambiar de nodo',
			'SpeedTestScreen.stream8k' => '8K Ultra HD',
			'SpeedTestScreen.stream8kDesc' => 'Carga instantánea / calidad sin pérdidas',
			'SpeedTestScreen.stream4k' => '4K UHD',
			'SpeedTestScreen.stream4kDesc' => 'Reproducción fluida / Dolby Vision',
			'SpeedTestScreen.stream1080pDesc' => 'Full HD / reproducción continua',
			'SpeedTestScreen.streamSd' => 'SD',
			'SpeedTestScreen.streamSdDesc' => 'Leve almacenamiento en búfer / web básica',
			'SpeedTestScreen.meetingExcellent' => 'Excelente',
			'SpeedTestScreen.meetingExcellentDesc' => 'Videollamadas HD / pantalla compartida sin retraso',
			'SpeedTestScreen.meetingGood' => 'Buena',
			'SpeedTestScreen.meetingGoodDesc' => 'Voz y video claros y estables',
			'SpeedTestScreen.meetingFair' => 'Regular',
			'SpeedTestScreen.meetingFairDesc' => 'Subida lenta / preferible solo audio',
			'SpeedTestScreen.reportTitle' => 'Informe de velocidad de Wmimo',
			'SpeedTestScreen.reportTestNode' => 'Nodo de prueba',
			'SpeedTestScreen.reportModeProxy' => 'Proxy',
			'SpeedTestScreen.reportModeDirect' => 'Directo',
			'SpeedTestScreen.reportGaming' => 'Juegos',
			'SpeedTestScreen.reportStreaming' => 'Streaming',
			'SpeedTestScreen.reportMeeting' => 'Videoconferencia',
			'SpeedTestScreen.reportTestTime' => 'Hora de prueba',
			'loginScreen.login' => 'Iniciar sesión',
			'loginScreen.register' => 'Registrar cuenta',
			'loginScreen.forgotPassword' => 'Olvidé mi contraseña',
			'loginScreen.provider' => 'Proveedor',
			'loginScreen.providerName' => 'Código, alias o URL del ${_root.loginScreen.provider}',
			'loginScreen.providerNameRequired' => 'Por favor, introduzca el código, alias o URL del ${_root.loginScreen.provider}',
			'loginScreen.account' => 'Cuenta',
			'loginScreen.accountRequired' => 'Por favor, introduzca la cuenta',
			'loginScreen.email' => 'Correo electrónico',
			'loginScreen.emailRequired' => 'Por favor, introduzca la dirección de correo electrónico',
			'loginScreen.password' => 'Contraseña',
			'loginScreen.passwordRequired' => 'Por favor, introduzca la contraseña',
			'loginScreen.validEmailRequired' => 'Por favor, introduzca una dirección de correo electrónico válida',
			'loginScreen.passwordMinLength' => ({required Object minLength}) => 'La contraseña debe tener al menos ${minLength} caracteres',
			'loginScreen.unsupportedProvider' => '${_root.loginScreen.provider} no compatible',
			'loginScreen.unsupportedProviderType' => 'Tipo de ${_root.loginScreen.provider} no compatible',
			'loginScreen.unActivedProvider' => 'La función de inicio de sesión no está activada',
			'loginScreen.providerLoginSupportRequired' => ({required Object p}) => 'Solicita el código/alias del proveedor a tu ${_root.loginScreen.provider}.\nPara la integración con ${_root.loginScreen.provider}, consulta: ${p}',
			'loginScreen.providerDisclaimer' => 'Aviso legal: ${_root.loginScreen.provider} es un servicio de terceros y no está relacionado con esta aplicación',
			'loginScreen.createSessionFailed' => 'Error al crear la sesión, verifique el proveedor o la cuenta',
			'main.tray.menuOpen' => 'Abrir',
			'main.tray.menuExit' => 'Salir',
			'main.tray.coreDisconnected' => 'Wmimo · Núcleo no iniciado',
			'main.tray.coreRunning' => 'Wmimo · Núcleo en ejecución',
			'main.tray.startProxy' => 'Iniciar conexión proxy',
			'main.tray.stopProxy' => 'Desconectar proxy',
			'main.tray.restartCore' => 'Reiniciar núcleo proxy',
			'main.tray.systemProxyItem' => 'Proxy del sistema',
			'main.tray.tunModeItem' => 'Modo TUN',
			'main.tray.outboundMode' => 'Modo de salida',
			'main.tray.modeRule' => 'Por reglas',
			'main.tray.modeGlobal' => 'Proxy global',
			'main.tray.modeDirect' => 'Conexión directa',
			'main.tray.profilesMenu' => 'Suscripciones',
			'main.tray.updateAllProfiles' => 'Actualizar todas las suscripciones',
			'main.tray.proxyNodes' => 'Nodos de proxy',
			'main.tray.tools' => 'Herramientas',
			'main.tray.copyProxyCmd' => 'Copiar comando de proxy de terminal (CMD / Bash)',
			'main.tray.delayTestAll' => 'Probar latencia de todos los nodos',
			'main.tray.openDashboard' => 'Abrir panel de control',
			'main.tray.resetSystemProxy' => 'Reparar Red / Restablecer Proxy del Sistema',
			'main.tray.copyCmdPowerShell' => 'Comando PowerShell',
			'main.tray.copyCmdCmd' => 'Comando CMD',
			'main.tray.copyCmdBash' => 'Comando Bash/Zsh',
			'meta.enable' => 'Habilitar',
			'meta.disable' => 'Deshabilitar',
			'meta.open' => 'Abrir',
			'meta.close' => 'Cerrar',
			'meta.quit' => 'Salir',
			'meta.add' => 'Añadir',
			'meta.addSuccess' => 'Añadido con éxito',
			'meta.addFailed' => ({required Object p}) => 'Fallo al añadir: ${p}',
			'meta.remove' => 'Eliminar',
			'meta.removeConfirm' => '¿Está seguro de eliminar?',
			'meta.edit' => 'Editar',
			'meta.view' => 'Ver',
			'meta.remark' => 'Observación',
			'meta.byDefault' => 'Por defecto',
			'meta.editRemark' => 'Editar Observación',
			'meta.more' => 'Más',
			'meta.tips' => 'Información',
			'meta.selectAll' => 'Seleccionar Todo',
			'meta.copy' => 'Copiar',
			'meta.paste' => 'Pegar',
			'meta.cut' => 'Cortar',
			'meta.save' => 'Guardar',
			'meta.ok' => 'Vale',
			'meta.cancel' => 'Cancelar',
			'meta.faq' => 'Preguntas frecuentes',
			'meta.doc' => 'Documento',
			'meta.htmlTools' => 'Herramientas HTML',
			'meta.download' => 'Descargar',
			'meta.loading' => 'Cargando...',
			'meta.days' => 'Días',
			'meta.hours' => 'Horas',
			'meta.minutes' => 'Minutos',
			'meta.seconds' => 'Segundos',
			'meta.milliseconds' => 'Milisegundos',
			'meta.protocol' => 'Protocolo',
			'meta.search' => 'Buscar',
			'meta.custom' => 'Personalizado',
			'meta.connect' => 'Conectar',
			'meta.disconnect' => 'Desconectar',
			'meta.connected' => 'Conectado',
			'meta.disconnected' => 'Desconectado',
			'meta.connecting' => 'Conectando',
			'meta.connectTimeout' => 'Tiempo de espera de conexión agotado',
			'meta.timeout' => 'Tiempo agotado',
			'meta.timeoutDuration' => 'Duración del tiempo de espera',
			'meta.latency' => 'Latencia',
			'meta.latencyTest' => 'Prueba de latencia',
			'meta.networkCheck' => 'Comprobación de red',
			'meta.speedTest' => 'Test de velocidad',
			'meta.language' => 'Idioma',
			'meta.next' => 'Siguiente',
			'meta.done' => 'Hecho',
			'meta.apply' => 'Aplicar',
			'meta.refresh' => 'Actualizar',
			'meta.retry' => '¿Reintentar?',
			'meta.update' => 'Actualizar',
			'meta.updateInterval' => 'Intervalo de actualización',
			'meta.updateFailed' => ({required Object p}) => 'Fallo al actualizar: ${p}',
			'meta.updateInterval5mTips' => 'Mínimo: 5m',
			'meta.updateIntervalPreferByProfile' => 'Preferir configuración del proveedor',
			'meta.none' => 'Ninguno',
			'meta.reset' => 'Restablecer',
			'meta.resetConfirm' => '¿Está seguro de que desea restablecer todas las configuraciones de la aplicación?',
			'meta.resetSuccess' => 'La configuración de la aplicación se ha restablecido a los valores predeterminados',
			'meta.resetCoreConfirm' => '¿Está seguro de que desea restablecer la configuración del núcleo y las anulaciones?',
			'meta.resetCoreSuccess' => 'La configuración del núcleo se ha restablecido a los valores predeterminados',
			'meta.authentication' => 'Autenticación',
			'meta.submit' => 'Enviar',
			'meta.user' => 'Usuario',
			'meta.account' => 'Cuenta',
			'meta.password' => 'Contraseña',
			'meta.decryptPassword' => 'Descifrar Contraseña',
			'meta.required' => 'Requerido',
			'meta.go' => 'Continuar',
			'meta.sudoPassword' => 'contraseña sudo (requerida para el modo TUN)',
			'meta.other' => 'Otro',
			'meta.dns' => 'DNS',
			'meta.url' => 'URL',
			'meta.urlInvalid' => 'URL no válida',
			'meta.urlCannotEmpty' => 'El enlace no puede estar vacío',
			'meta.urlTooLong' => 'La URL es demasiado larga (>8182)',
			'meta.copyUrl' => 'Copiar Enlace',
			'meta.openUrl' => 'Abrir Enlace',
			'meta.shareUrl' => 'Compartir Enlace',
			'meta.coreSettingTips' => 'Nota: Después de modificar la configuración, debe volver a conectar para que surta efecto',
			'meta.overwrite' => 'Sobrescribir',
			'meta.overwriteCustom' => 'Sobrescritura Personalizada',
			'meta.overwriteAppend' => 'Sobrescritura adicional',
			'meta.overwriteTips' => 'Perfil Original <- Sobrescritura Personalizada <- Sobrescritura de App',
			'meta.noOverwrite' => 'No sobrescribir',
			'meta.overwriteSettings' => 'Ajustes de Sobrescritura',
			'meta.diversionTemplates' => 'Plantillas de enrutamiento',
			'meta.ruleProviders' => 'Conjuntos de reglas (RuleSet)',
			'meta.ruleTemplates' => 'Plantillas de Reglas',
			'meta.proxyGroupsTemplates' => 'Plantillas de grupos',
			'meta.proxyGroups' => 'Grupos de proxy',
			'meta.proxyNodeList' => 'Lista de Nodos Proxy',
			'meta.proxyNodeFailure' => ({required Object p}) => 'Los siguientes nodos proxy han caducado y han sido eliminados automáticamente: ${p}',
			'meta.externalController' => 'Controlador Externo',
			'meta.secret' => 'Secreto',
			'meta.tcpConcurrent' => 'Apretón de manos TCP Concurrente',
			'meta.globalClientFingerprint' => 'Huella Digital Global TLS',
			'meta.allowLanAccess' => 'Acceso de dispositivos LAN',
			'meta.mixedPort' => 'Puerto Proxy Mixto',
			'meta.logLevel' => 'Nivel de Registro',
			'meta.findProcessMode' => 'Modo de Búsqueda de Procesos',
			'meta.tcpkeepAliveInterval' => 'Intervalo Keep-alive TCP',
			'meta.delayTestUrl' => 'URL de Prueba de Retraso',
			'meta.delayTestTimeout' => 'Tiempo de Espera de Prueba de Retraso (ms)',
			'meta.tun' => 'TUN',
			'meta.ntp' => 'NTP',
			'meta.tls' => 'TLS',
			'meta.geo' => 'GEO',
			'meta.geoDownloadByProxy' => 'Descargando Geo RuleSet por proxy',
			'meta.geoRulesetTips' => 'Geosite/Geoip se convertirán en el RuleSet correspondiente',
			'meta.asnNotSupportInIosTips' => 'Debido a las limitaciones de memoria del sistema iOS, las reglas IP-ASN y SRC-IP-ASN se ignorarán en iOS.',
			'meta.sniffer' => 'Sniffer',
			'meta.userAgent' => 'UserAgent',
			'meta.launchAtStartup' => 'Ejecutar al Inicio',
			'meta.launchAtStartupRunAsAdmin' => 'Por favor, reinicie Wmimo como administrador',
			'meta.launchAtStartupMacTips' => 'Registra un LaunchAgent de usuario (~/Library/LaunchAgents). En macOS 13+, si no inicia automáticamente, permite Wmimo en Ajustes del Sistema → General → Ítems de inicio.',
			'meta.launchAtStartupLinuxTips' => 'Crea una entrada de inicio automático XDG (~/.config/autostart). Si usas AppImage, mantén el archivo en una ubicación fija.',
			'meta.launchAtStartupOpenSystemSettings' => 'Gestionar inicio automático',
			'meta.launchAtStartupMacTranslocationError' => 'Wmimo se está ejecutando desde una ruta temporal de App Translocation de macOS. Mueve Wmimo.app a la carpeta Aplicaciones antes de activar el inicio automático.',
			'meta.tunModeRunAsAdmin' => 'El modo TUN requiere permisos de administrador del sistema, por favor reinicie la aplicación como administrador',
			'meta.tunSwitchToSystemProxy' => '¿Desea cambiar temporalmente al [Modo de proxy del sistema] para continuar conectando?',
			'meta.tunCreateAdapterFailedAdmin' => 'Error al crear el adaptador de red virtual TUN: Access is denied.\nEl modo TUN requiere privilegios de administrador. Haga clic derecho y seleccione 【Ejecutar como administrador】, o desactive el modo TUN en la pantalla principal/ajustes del núcleo y conéctese mediante proxy del sistema.',
			'meta.portableMode' => 'Modo Portátil',
			'meta.portableModeDisableTips' => 'Si necesita salir del modo portátil, cierre [Wmimo] y elimine manualmente la carpeta [portable] en el mismo directorio que [wmimo.exe]',
			'meta.systemProxy' => 'Proxy del Sistema',
			'meta.autoConnectAfterLaunch' => 'Conexión Automática tras Inicio',
			'meta.autoConnectAtBoot' => 'Conexión Automática tras Inicio del Sistema',
			'meta.autoConnectAtBootTips' => 'Se requiere soporte del sistema; algunos sistemas también pueden requerir que el [autoinicio] esté habilitado.',
			'meta.hideAfterLaunch' => 'Ocultar ventana después del inicio',
			'meta.autoSetSystemProxy' => 'Autoestablecer Proxy del Sistema al Conectar',
			'meta.bypassSystemProxy' => 'Nombres de dominio permitidos para omitir el proxy del sistema',
			'meta.excludeFromRecent' => 'Ocultar de [Tareas Recientes]',
			'meta.wakeLock' => 'Bloqueo de Despertar',
			'meta.hideVpn' => 'Ocultar Icono VPN',
			'meta.hideVpnTips' => 'Habilitar IPv6 causará que esta función falle',
			'meta.hideDockIcon' => 'Ocultar Icono del Dock',
			'meta.showTrayTraffic' => 'Mostrar información de tráfico en la bandeja',
			'meta.website' => 'Sitio Web',
			'meta.homePage' => 'Página principal',
			'meta.rule' => 'Regla',
			'meta.global' => 'Global',
			'meta.direct' => 'Directo',
			'meta.block' => 'Bloquear',
			'meta.qrcode' => 'Código QR',
			'meta.qrcodeTooLong' => 'El texto es demasiado largo para mostrarse',
			'meta.qrcodeShare' => 'Compartir Código QR',
			'meta.textToQrcode' => 'Texto a Código QR',
			'meta.qrcodeScan' => 'Escanear Código QR',
			'meta.qrcodeScanResult' => 'Resultado del Escaneo',
			'meta.qrcodeScanFromImage' => 'Escanear desde Imagen',
			'meta.qrcodeScanFromClipboard' => 'Desde Portapapeles',
			'meta.qrcodeRecognized' => 'Código QR Reconocido',
			'meta.qrcodeDropHint' => 'Haga clic arriba para capturar pantalla o seleccionar imagen',
			'meta.confirmImport' => 'Confirmar Importación',
			'meta.reScan' => 'Escanear de Nuevo',
			'meta.qrcodeScanResultFailed' => 'Error al analizar la imagen, asegúrese de que la captura sea un código QR válido',
			'meta.qrcodeScanResultEmpty' => 'El resultado del escaneo está vacío',
			'meta.screenshot' => 'Captura de pantalla',
			'meta.backupAndSync' => 'Copia de Seguridad y Sincronización',
			'meta.importSuccess' => 'Importación Exitosa',
			'meta.rewriteConfirm' => 'Este archivo sobrescribirá la configuración local existente. ¿Desea continuar?',
			'meta.importAndExport' => 'Importar y Exportar',
			'meta.import' => 'Importar',
			'meta.importFromUrl' => 'Importar desde URL',
			'meta.export' => 'Exportar',
			'meta.send' => 'Enviar',
			'meta.receive' => 'Recibir',
			'meta.sendConfirm' => '¿Confirmar envío?',
			'meta.continueConnectConfirm' => '¿Continuar conectando?',
			'meta.termOfUse' => 'Términos de Servicio',
			'meta.privacyPolicy' => 'Privacidad y Política',
			'meta.log' => 'Registro',
			'meta.coreLog' => 'Registros del núcleo',
			'meta.core' => 'Núcleo',
			'meta.help' => 'Ayuda',
			'meta.tutorial' => 'Tutorial',
			'meta.board' => 'Tablero',
			'meta.boardOnline' => 'Usar Tablero En Línea',
			'meta.boardOnlineUrl' => 'URL del Tablero En Línea',
			'meta.boardLocalPort' => 'Puerto del Tablero Local',
			'meta.connections' => 'Conexiones Activas',
			'meta.closeAllConnections' => 'Cerrar todas las conexiones',
			'meta.searchConnections' => 'Buscar conexiones (Dominio/IP/Regla/Proceso)',
			'meta.noFilterResults' => 'No hay conexiones coincidentes',
			'meta.searchRules' => 'Buscar reglas (Tipo/Carga útil/Proxy)',
			'meta.searchProfiles' => 'Buscar perfiles (Nombre/URL/Nota)',
			'meta.searchProxies' => 'Buscar proxies (Nombre/Región/Regex)',
			'meta.noMatchingProfiles' => 'No se encontraron perfiles coincidentes',
			'meta.rules' => 'Reglas de enrutamiento',
			'meta.clear' => 'Limpiar',
			'meta.copySuccess' => 'Copiado con éxito',
			'meta.alwayOnVPN' => 'Conexión permanente',
			'meta.disableFontScaler' => 'Deshabilitar escala de fuente (el reinicio surte efecto)',
			'meta.autoOrientation' => 'Girar con la pantalla',
			'meta.restartTakesEffect' => 'El reinicio surte efecto',
			'meta.reconnectTakesEffect' => 'La reconexión surte efecto',
			'meta.runtimeProfile' => 'Perfil de Tiempo de Ejecución',
			'meta.willCompleteAfterRebootInstall' => 'Por favor, reinicie su dispositivo para completar la instalación de la extensión del sistema',
			'meta.willCompleteAfterRebootUninstall' => 'Por favor, reinicie su dispositivo para completar la desinstalación de la extensión del sistema',
			'meta.requestNeedsUserApproval' => '1. Por favor [Permitir] que Wmimo instale extensiones del sistema en [Ajustes del Sistema]-[Privacidad y Seguridad]\n2. [Ajustes del Sistema]-[General]-[Extensiones de Ítems de Inicio]-[Extensión de Red] habilite [wmimoServiceSE]\nreconnecte después de completar',
			'meta.FullDiskAccessPermissionRequired' => 'Por favor, habilite el permiso wmimoServiceSE en [Ajustes del Sistema]-[Privacidad y Seguridad]-[Acceso Total al Disco] y vuelva a conectar.',
			'meta.proxy' => 'Proxy',
			'meta.theme' => 'Tema',
			'meta.tvMode' => 'Modo TV',
			'meta.autoUpdate' => 'Actualización Automática',
			'meta.updateChannel' => 'Canal de Actualización Automática',
			'meta.onlineCustomerService' => 'Atención al cliente en línea',
			'meta.subscriptionChannel' => 'Canal de suscripción',
			'meta.hasNewVersion' => ({required Object p}) => 'Actualizar Versión ${p}',
			'meta.autoDownloadPkg' => 'Descargar Paquetes de Actualización Automáticamente',
			'meta.devOptions' => 'Opciones de Desarrollador',
			'meta.joinUs' => 'Únete a nosotros',
			'meta.about' => 'Acerca de',
			'meta.name' => 'Nombre',
			'meta.version' => 'Versión',
			'meta.notice' => 'Aviso',
			'meta.sort' => 'Reordenar',
			'meta.recommended' => 'Recomendar',
			'meta.innerError' => ({required Object p}) => 'Error Interno: ${p}',
			'meta.share' => 'Compartir',
			'meta.importFromClipboard' => 'Importar desde el Portapapeles',
			'meta.exportToClipboard' => 'Exportar al Portapapeles',
			'meta.server' => 'Servidor',
			'meta.port' => 'Puerto',
			'meta.donate' => 'Donar',
			'meta.setting' => 'Ajustes',
			'meta.settingCore' => 'Configuración del núcleo',
			'meta.settingApp' => 'Configuración de la app',
			'meta.coreOverwrite' => 'Sobrescritura del núcleo',
			'meta.iCloud' => 'iCloud',
			'meta.webdav' => 'Webdav',
			'meta.lanSync' => 'Sincronización LAN',
			'meta.lanSyncNotQuitTips' => 'No salga de esta interfaz antes de que se complete la sincronización',
			'meta.deviceNoSpace' => 'No hay suficiente espacio en disco',
			'meta.hideSystemApp' => 'Ocultar Aplicaciones del Sistema',
			'meta.hideAppIcon' => 'Ocultar Iconos de App',
			'meta.openDir' => 'Abrir Directorio de Archivos',
			'meta.type' => 'Tipo',
			'meta.fileChoose' => 'Seleccionar Archivo',
			'meta.filePathCannotEmpty' => 'La ruta del archivo no puede estar vacía',
			'meta.fileNotExist' => ({required Object p}) => 'El archivo no existe: ${p}',
			_ => null,
		} ?? switch (path) {
			'meta.fileTypeInvalid' => ({required Object p}) => 'Tipo de archivo no válido: ${p}',
			'meta.uwpExemption' => 'Exenciones de Aislamiento de Red UWP',
			'meta.getProfile' => 'Obtener suscripción',
			'meta.buyProfile' => 'Comprar suscripción',
			'meta.addProfile' => 'Añadir suscripción',
			'meta.myProfiles' => 'Suscripciones',
			'meta.profileEdit' => 'Editar suscripción',
			'meta.profileNeedActive' => 'Primero establece este perfil como perfil actual y luego inicia/reconecta',
			'meta.profileDownloadBackupChannel' => 'Habilitar canal de descarga de respaldo',
			'meta.profileDownloadBackupChannelTips' => 'Canal de descarga por proxy proporcionado por Wmimo (no se almacena ninguna información)',
			'meta.profileEditReloadAfterProfileUpdate' => 'Recargar tras actualización del Perfil',
			'meta.profileRulesAppendApplePush' => 'Añadir reglas de notificaciones Push de Apple',
			'meta.profileRulesAppendProxyTips' => 'Las reglas se establecerán automáticamente en el primer proxy de tipo [url-test] o [select] en [proxy-groups] de la configuración original',
			'meta.profileImport' => 'Importar archivo de configuración',
			'meta.profileAddUrlOrContent' => 'Añadir enlace de suscripción',
			'meta.profileUrlOrContent' => 'Enlace / Contenido de suscripción',
			'meta.profileUrlOrContentHit' => 'Enlace de suscripción o YAML [Obligatorio]',
			'meta.profileUrlOrContentCannotEmpty' => 'El enlace o contenido no puede estar vacío',
			'meta.overview' => 'Resumen',
			'meta.trafficStats' => 'Estadísticas de tráfico',
			'meta.realtimeMonitor' => 'Monitoreo en tiempo real',
			'meta.realtimeUpload' => 'Subida en tiempo real',
			'meta.realtimeDownload' => 'Descarga en tiempo real',
			'meta.sessionUpload' => 'Subida de la sesión',
			'meta.sessionDownload' => 'Descarga de la sesión',
			'meta.planUsage' => 'Uso del plan',
			'meta.memoryUsage' => 'Memoria',
			'meta.remaining' => 'Restante',
			'meta.expireTime' => 'Fecha de caducidad',
			'meta.tunMode' => 'Modo TUN',
			'meta.daysAgo' => ({required Object p}) => 'hace ${p} días',
			'meta.hoursAgo' => ({required Object p}) => 'hace ${p} horas',
			'meta.lessThanOneHourAgo' => '< 1 hora',
			'meta.inUse' => 'En uso',
			'meta.remoteSubscription' => 'Suscripción remota',
			'meta.noTrafficData' => 'Sin estadísticas de uso',
			'meta.localProfile' => 'Archivo local',
			'meta.viewYamlConfig' => 'Ver configuración YAML',
			'meta.editYamlConfig' => 'Editar configuración YAML',
			'meta.copySubscriptionUrl' => 'Copiar URL de suscripción',
			'meta.qrCode' => 'Código QR',
			'meta.deleteProfile' => 'Eliminar configuración',
			'meta.noProfilesYet' => 'No hay suscripciones disponibles',
			'meta.addProfilePrompt' => 'Pulse + arriba a la derecha para añadir URL o importar archivo',
			'meta.subscriptionUrlCopied' => 'URL de suscripción copiada al portapapeles',
			'meta.autoGroupTip' => ({required Object group, required Object type}) => '«${group}» es un grupo de políticas automáticas (${type}). Para seleccionar manualmente un nodo, cámbielo en grupos manuales como \'Selección de nodos\'.',
			'meta.switchNodeFailed' => ({required Object p}) => 'Error al cambiar de nodo: ${p}',
			'meta.nodeSelected' => ({required Object p}) => 'Nodo seleccionado: ${p}',
			'meta.startingCoreAndTesting' => 'Iniciando núcleo y probando latencia...',
			'meta.chartMinutes' => ({required Object p}) => '${p} min',
			'meta.chartUpload' => 'Subida',
			'meta.chartDownload' => 'Descarga',
			'meta.author' => 'Autor',
			'meta.githubRepo' => 'Repositorio de código abierto',
			'meta.openSourceLicense' => 'Licencia de código abierto',
			'meta.submitFeedback' => 'Comentarios y sugerencias',
			'meta.copiedToClipboard' => 'Copiado al portapapeles',
			'meta.autoScrollEnabled' => 'Autodesplazamiento activado',
			'meta.autoScrollDisabled' => 'Autodesplazamiento desactivado',
			'meta.pauseLogs' => 'Pausar registros en vivo',
			'meta.resumeLogs' => 'Reanudar registros en vivo',
			'meta.scrollToLatest' => 'Desplazar al final',
			'meta.scrollToBottom' => 'Desplazar hacia abajo',
			'meta.newLogsCount' => ({required Object p}) => '(${p} nuevos registros)',
			'meta.copiedLogContent' => 'Contenido del registro copiado',
			'meta.copyLog' => 'Copiar registro',
			'meta.noLogsPrompt' => 'Aún no hay registros. Aparecerán tras iniciar el proxy.',
			'meta.searchLogsHint' => ' (IP, Dominio, Regla, Error...)',
			'meta.offlinePreviewPrompt' => 'Modo de vista previa. Inicie el proxy para habilitar enrutamiento y prueba de latencia.',
			'meta.manualSelect' => 'Selección manual',
			'meta.autoSelect' => 'Selección automática',
			'meta.speedTestGroup' => 'Probar velocidad de grupo',
			'meta.pause' => 'Pausar',
			'meta.resume' => 'Reanudar',
			'meta.ipInfo' => 'Información de IP',
			'meta.ipFetching' => 'Obteniendo información de IP...',
			'meta.ipCopied' => 'Dirección IP copiada al portapapeles',
			'meta.ipLocation' => 'Ubicación',
			'meta.ipIsp' => 'Proveedor',
			'meta.ipTapToFetch' => 'Toca para obtener IP',
			'meta.ipProxy' => 'Salida Proxy',
			'meta.ipDirect' => 'Conexión Directa',
			'meta.ipAsn' => 'ASN',
			'meta.ipOrg' => 'Organización',
			'meta.ipTimezone' => 'Zona horaria',
			'meta.ipCoordinates' => 'Coordenadas',
			'meta.ipMoreDetails' => 'Más detalles',
			'meta.ipLessDetails' => 'Contraer',
			'meta.collapseAll' => 'Contraer todos los grupos',
			'meta.expandAll' => 'Expandir todos los grupos',
			'meta.donateTitle' => 'Apoyar a Wmimo',
			'meta.donateThankYou' => 'Wmimo es gratuito y de código abierto. Si mejora tu experiencia de red, tu apoyo ayuda a mantener su desarrollo continuo.',
			'meta.tokenCurrency' => 'Token',
			'meta.networkChain' => 'Red',
			'meta.depositAddress' => 'Dirección de depósito APTOS',
			'meta.clickToCopy' => 'Clic para copiar',
			'meta.copyAddressBtn' => 'Copiar dirección',
			'meta.donateAddressCopied' => 'Dirección copiada. Gracias por tu apoyo.',
			'meta.donateTip' => 'Asegúrate de seleccionar la red APTOS antes de transferir. Compatible con Bybit y cualquier billetera Aptos.',
			'meta.qrcodeParsing' => 'Analizando código QR...',
			'meta.qrcodeNotFound' => 'No se detectó ningún código QR',
			'meta.qrcodeSupportHint' => 'Soporta QR de suscripciones, nodos y configuraciones',
			'meta.qrcodeCameraHint' => 'Coloque el código QR dentro del marco para escanear automáticamente',
			'meta.flashlight' => 'Linterna',
			'meta.screenshotDesc' => 'Capturar pantalla',
			'meta.fromImageDesc' => 'Imagen local',
			'meta.fromClipboardDesc' => 'Leer portapapeles',
			'meta.errorPrompt' => 'Error',
			'meta.copied' => 'Copiado',
			'meta.sortAndFilterNodes' => 'Ordenar y filtrar nodos',
			'meta.sortOptions' => 'Opciones de ordenación',
			'meta.sortDefault' => 'Por defecto',
			'meta.sortLatency' => 'Ordenar por latencia',
			'meta.sortName' => 'Por nombre (A-Z)',
			'meta.sortRegion' => 'Por región',
			'meta.filterOptions' => 'Opciones de filtro',
			'meta.portableUpdateTip' => ({required Object version}) => 'Modo portátil detectado:\nLa actualización en la app no es compatible en modo portátil. Descargue el ZIP portátil más reciente y extráigalo para sobrescribir.\n\nÚltima versión: v${version}',
			'meta.portableModeTipTitle' => 'Aviso de modo portátil',
			'meta.noNodesToSpeedTest' => 'No hay nodos disponibles para probar',
			'meta.alreadyLatestVersion' => ({required Object version}) => 'Ya está en la versión más reciente (v${version})',
			'meta.checkUpdateFailed' => 'Error al buscar actualizaciones, compruebe su conexión de red',
			'meta.hideTimeoutNodes' => 'Ocultar nodos sin conexión o agotados',
			'meta.hideTimeoutNodesDesc' => 'Filtrar automáticamente nodos no accesibles',
			'meta.speedtestScenario' => 'Escenario de prueba de velocidad',
			'meta.speedtestScenarioSwitch' => 'Cambiar escenario de prueba',
			'meta.speedtestScenarioDesc' => 'Seleccione destinos para probar la latencia y disponibilidad reales',
			'meta.speedtestAllNodes' => 'Probar todos los nodos',
			'meta.retestTimeoutNodes' => 'Volver a probar solo agotados',
			'meta.switchedTargetScenario' => ({required Object target}) => 'Escenario cambiado a: ${target}',
			'meta.notTested' => 'No probado',
			'meta.timeoutOrFailed' => 'Tiempo agotado / Inaccesible',
			'meta.identifiedRegion' => 'Región',
			'meta.nodeProtocol' => 'Protocolo',
			'meta.currentLatency' => 'Latencia',
			'meta.testScenario' => 'Escenario de prueba',
			'meta.belongsToGroup' => 'Grupo',
			'meta.copyNodeName' => 'Copiar nombre',
			'meta.nodeNameCopied' => 'Nombre de nodo copiado',
			'meta.testSingleNode' => 'Probar nodo',
			'meta.selectThisNode' => 'Seleccionar nodo',
			'meta.allNodesNormal' => 'Todos los nodos están disponibles, no es necesario volver a probar',
			'meta.customUrlPrompt' => 'URL personalizada (ej. http://...)',
			'meta.customTarget' => 'Destino personalizado',
			'meta.downloadFailedTip' => 'Error al descargar el paquete de actualización. Compruebe la red o descargue desde el sitio web.',
			'meta.discoveredNewVersion' => ({required Object version}) => 'Nueva versión descubierta: v${version}',
			'meta.preparingUpdate' => 'Preparando actualización...',
			'meta.downloadingPackage' => 'Descargando paquete de actualización, espere...',
			'meta.downloadUpdateNow' => 'Descargar actualización ahora',
			'meta.downloadFromWeb' => 'Descargar desde la web',
			'meta.switchSource' => 'Cambiar',
			'meta.serverSwitch' => 'Servidor de prueba',
			'meta.autoDetectBest' => 'Detectar mejor servidor',
			'meta.serverSwitchDesc' => 'Seleccione CDN o destino personalizado para probar la conexión',
			'meta.autoSelectedBest' => ({required Object server, required Object ping}) => 'Mejor servidor seleccionado automáticamente: ${server} (${ping} ms)',
			'meta.networkGradeTitle' => 'Puntuación de calidad de red',
			'meta.copyReport' => 'Copiar informe',
			'meta.reportCopied' => 'Informe copiado al portapapeles, listo para compartir',
			'meta.gamingExperience' => 'Juegos online',
			'meta.streamingExperience' => 'Transmisión',
			'meta.meetingExperience' => 'Videoconferencias',
			'meta.customSpeedtestUrl' => 'URL de descarga personalizada (https://...)',
			'meta.customSpeedtestSource' => 'Servidor personalizado',
			'meta.userSpecifiedUrl' => 'URL especificada por el usuario',
			'meta.cannotBeEmpty' => ({required Object item}) => '${item} no puede estar vacío',
			'meta.alreadyExists' => ({required Object item}) => '${item} ya existe',
			'meta.installFailedWithCode' => ({required Object installer, required Object code}) => 'Error al instalar ${installer}, código: ${code}',
			'meta.resetSystemProxy' => 'Reparar red / Restablecer proxy del sistema',
			'meta.resetSystemProxyDesc' => 'Limpiar la configuración residual del proxy del sistema y actualizar la red',
			'meta.resetSystemProxySuccess' => 'Proxy del sistema restablecido y red recuperada',
			'meta.networkDiagnostics' => 'Diagnóstico de red y autorreparación',
			'meta.networkDiagnosticsDesc' => 'Diagnostica adaptador de red, DNS, puertos del núcleo y proxy con reparación en un clic',
			'meta.sortLatencyDesc' => 'Mayor latencia',
			'meta.sortNameDesc' => 'Nombre Z-A',
			'meta.sortMultiplier' => 'Menor multiplicador',
			'meta.uwpLoopback' => 'Utilidad de exención de bucle invertido UWP',
			'meta.uwpLoopbackDesc' => 'Permitir que las aplicaciones UWP (Store, Xbox) usen el proxy local',
			'meta.uwpExemptAllCommon' => 'Eximir recomendadas',
			'meta.uwpApplySuccess' => 'Reglas de exención de UWP aplicadas con éxito',
			'meta.common' => 'Comunes',
			'meta.exempted' => 'Eximidas',
			'meta.notExempted' => 'No eximidas',
			'meta.deselectAll' => 'Deseleccionar todo',
			'meta.userApps' => 'Aplicaciones de usuario',
			'meta.systemApps' => 'Aplicaciones del sistema',
			'meta.selectedOnly' => 'Seleccionadas',
			'meta.proxySelectedMode' => 'Solo proxy para seleccionadas',
			'meta.proxySelectedModeDesc' => 'Las apps seleccionadas usan proxy, las demás van directas',
			'meta.bypassSelectedMode' => 'Omitir aplicaciones seleccionadas',
			'meta.bypassSelectedModeDesc' => 'Las apps seleccionadas van directas, las demás usan proxy',
			'meta.invertSelection' => 'Invertir selección',
			'meta.all' => 'Todo',
			'meta.showAppIcon' => 'Mostrar icono de aplicación',
			'meta.proxySelection' => 'Selección de proxy',
			'meta.regionHk' => '🇭🇰 Hong Kong (China)',
			'meta.regionJp' => '🇯🇵 Japón',
			'meta.regionSg' => '🇸🇬 Singapur',
			'meta.regionTw' => '🇹🇼 Taiwán',
			'meta.regionUs' => '🇺🇸 Estados Unidos',
			'meta.regionKr' => '🇰🇷 Corea del Sur',
			'meta.macMoveToApplications' => 'Por favor mueva Wmimo a la carpeta Aplicaciones antes de iniciar',
			'meta.notifCurrentNode' => 'Nodo actual',
			'meta.notifMode' => 'Modo',
			'meta.notifPort' => 'Puerto',
			'meta.notifProfile' => 'Perfil',
			'meta.notifDisconnect' => 'Desconectar',
			'meta.notifSwitchNode' => 'Cambiar nodo',
			'meta.notifVpnConnected' => 'Proxy VPN conectado',
			'meta.connectionDetails' => 'Detalles de la conexión',
			'meta.sourceAddress' => 'Dirección de origen',
			'meta.destinationAddress' => 'Dirección de destino',
			'meta.host' => 'Host',
			'meta.process' => 'Proceso',
			'meta.processPath' => 'Ruta del proceso',
			'meta.proxyChain' => 'Cadena de proxy',
			'meta.networkProtocol' => 'Protocolo',
			'meta.trafficUpload' => 'Subida',
			'meta.trafficDownload' => 'Bajada',
			'meta.connectionDuration' => 'Duración',
			'meta.connectionStart' => 'Hora de inicio',
			'meta.copyHost' => 'Copiar host',
			'meta.copyAllDetails' => 'Copiar todos los detalles',
			'meta.closeThisConnection' => 'Cerrar conexión',
			'meta.sortByDownload' => 'Por descarga',
			'meta.sortByUpload' => 'Por subida',
			'meta.sortBySpeed' => 'Por velocidad',
			'meta.sortByDuration' => 'Por duración',
			'meta.sortByHost' => 'Por host',
			'meta.realtimeSpeed' => 'Velocidad actual',
			'meta.totalUpload' => 'Subida total',
			'meta.totalDownload' => 'Bajada total',
			'meta.activeConnections' => 'Activas',
			'meta.openInFolder' => 'Mostrar en carpeta',
			'meta.openProfilesDir' => 'Abrir carpeta de perfiles',
			'meta.profilePatches' => 'Sobrescritura de perfil',
			'meta.nodeCount' => ({required Object p}) => '${p} nodos',
			'meta.copyFilePath' => 'Copiar ruta del archivo',
			'meta.duplicateProfile' => 'Duplicar perfil',
			'meta.useThisProfile' => 'Usar este perfil',
			'meta.websiteTest' => 'Prueba de sitios',
			'meta.testAll' => 'Probar todo',
			'meta.addTestWebsite' => 'Añadir sitio de prueba',
			'meta.websiteName' => 'Nombre del sitio',
			'meta.websiteUrl' => 'URL de prueba',
			'meta.websiteNameHint' => 'Nombre del sitio (ej. Cloudflare)',
			'meta.websiteInputEmpty' => 'Por favor ingrese el nombre del sitio y la URL',
			'meta.autoRefresh' => 'Actualización automática',
			'meta.currentProfile' => 'Perfil actual',
			'meta.quickActions' => 'Acciones rápidas',
			'meta.fastest' => 'Más rápido',
			'meta.hideTimeout' => 'Ocultar tiempos agotados',
			'meta.filteredTimeout' => 'Tiempos agotados filtrados',
			'meta.tunDeviceCreateFailed' => 'Error al crear el adaptador de red virtual TUN',
			'meta.test' => 'Probar',
			'meta.addWebsite' => 'Añadir sitio',
			'meta.maxWebsitesReached' => 'Se pueden agregar hasta 6 sitios web de prueba',
			'meta.sideBySideLayout' => 'Diseño en paralelo',
			'meta.sideBySideLayoutTips' => 'Muestra las tarjetas y suscripciones lado a lado en pantallas anchas',
			'meta.uiAnimations' => 'Animaciones de interfaz',
			'meta.uiAnimationsTips' => 'Activa transiciones fluidas al cambiar de página, indicadores de estado y plegar tarjetas',
			'meta.homeCardsManage' => 'Tarjetas del Panel',
			'meta.homeCardsManageTips' => 'Personaliza la visibilidad de las tarjetas en la pantalla principal',
			'meta.cardTrafficChart' => 'Estadísticas de Tráfico',
			'meta.cardWebsiteTest' => 'Prueba de Latencia de Sitios',
			'meta.cardIpInfo' => 'Información de IP y Salida',
			'meta.cardSubscription' => 'Suscripción y Cuota',
			'meta.cardQuickActions' => 'Herramientas Rápidas',
			'meta.resetDefaultCards' => 'Restablecer',
			'meta.collapseAllCards' => 'Colapsar todo',
			'meta.expandAllCards' => 'Expandir todo',
			'meta.sectionGeneral' => 'General y Núcleo',
			'meta.sectionRoutingTools' => 'Enrutamiento, Cadena y Diagnóstico',
			'meta.sectionData' => 'Datos y Sincronización',
			'meta.sectionSupport' => 'Ayuda y Acerca de',
			'meta.sectionAppearance' => 'Apariencia y Comportamiento',
			'meta.sectionNetworkSub' => 'Prueba de velocidad y Solicitudes',
			'meta.sectionDesktop' => 'Integración de Escritorio (Inicio, Bandeja y Proxy)',
			'meta.sectionMobile' => 'Segundo plano y Permisos Móviles',
			'meta.sectionLaunchConnect' => 'Inicio y Conexión',
			'meta.sectionUpdates' => 'Actualizaciones',
			'meta.sectionReset' => 'Restablecer',
			'meta.sectionCoreBasic' => 'Escucha y Control',
			'meta.sectionCoreRouting' => 'Enrutamiento, TUN y Acceso',
			'meta.sectionCoreRules' => 'Reglas y Sobrescritura',
			'meta.sectionCoreProtocol' => 'Transporte y Protocolos',
			'meta.sectionCoreServices' => 'Servicios del Núcleo',
			'meta.batteryOptimization' => 'Optimización de Batería (Segundo Plano)',
			'meta.batteryOptimizationExempted' => 'Exento',
			'meta.batteryOptimizationRestricted' => 'Restringido (Toca para permitir)',
			'meta.appPermissionsSettings' => 'Permisos de la Aplicación',
			'meta.previewFinalConfig' => 'Vista previa de configuración final',
			'meta.filterCategory' => ({required Object p}) => 'Filtrar ${p}',
			'meta.directModeBannerTip' => 'El modo directo está activo. Todo el tráfico se conecta directamente sin usar nodos proxy.',
			'meta.iconUrlOptional' => 'URL del icono (dejar vacío para obtener Favicon automáticamente)',
			'meta.schemeConnectConfirm' => 'Una solicitud externa desea conectar el proxy. ¿Permitir?',
			'meta.schemeDisconnectConfirm' => 'Una solicitud externa desea desconectar el proxy. ¿Permitir?',
			'meta.schemeReconnectConfirm' => 'Una solicitud externa desea reconectar el proxy. ¿Permitir?',
			'meta.tvModeTips' => 'Optimizado para Android TV y control remoto: navegación fluida con cruceta, entrada emergente y borde de enfoque',
			'meta.tapQrToEnlarge' => 'Toca el código QR para ampliar',
			'meta.keepVpnOnTaskRemoved' => 'Mantener conexión al quitar tarea en segundo plano',
			'meta.keepVpnOnTaskRemovedTips' => 'Mantiene la VPN al deslizar la app en recientes; toca Desconectar en la notificación para detener',
			'meta.tunMtuTips' => 'Recomendado 1280-1500 (por defecto 1500), hasta 9000 para tramas jumbo; reconecta TUN tras cambiar',
			'meta.mergeProfiles' => 'Combinar suscripciones',
			'meta.mergeProfilesDesc' => 'Unifica nodos de varias suscripciones en un perfil con filtro por origen',
			'meta.mergeProfilesBadge' => 'Combinado',
			'meta.mergeSelectSources' => 'Seleccionar orígenes (mínimo 2)',
			'meta.mergeMinTwoError' => 'Selecciona al menos 2 perfiles de origen',
			'meta.mergeRuleSource' => 'Origen de reglas de enrutamiento',
			'meta.mergeRuleDefault' => 'Reglas predeterminadas integradas',
			'meta.loadBalanceStrategy' => 'Estrategia de balanceo',
			'meta.loadBalanceRoundRobin' => 'Round-Robin (por turnos)',
			'meta.loadBalanceConsistentHash' => 'Hash consistente (por destino)',
			'meta.loadBalanceRoundRobinTip' => 'Distribuye peticiones por turnos entre nodos sanos; el hash fija cada destino a un nodo',
			'meta.allSources' => 'Todos los orígenes',
			'permission.camera' => 'Cámara',
			'permission.screen' => 'Grabación de Pantalla',
			'permission.appQuery' => 'Obtener Lista de Aplicaciones',
			'permission.request' => ({required Object p}) => 'Activar permiso de [${p}]',
			'permission.requestNeed' => ({required Object p}) => 'Por favor, active el permiso de [${p}]',
			'tls.insecure' => 'Omitir Verificación de Certificado',
			'tls.certificate' => 'Certificado',
			'tls.privateKey' => 'Clave Privada',
			'tls.customTrustCert' => 'Certificados Personalizados',
			'tun.stack' => 'Pila de red',
			'tun.stackGvisor' => 'gVisor',
			'tun.stackGvisorDesc' => 'Pila de red de espacio de usuario, alta estabilidad y compatibilidad',
			'tun.stackSystem' => 'System',
			'tun.stackSystemDesc' => 'Pila de red nativa del sistema, alto rendimiento pero depende del SO',
			'tun.stackMixed' => 'Mixed',
			'tun.stackMixedDesc' => 'Modo de pila mixta, equilibra rendimiento y compatibilidad',
			'tun.stackMips' => 'MIPS (Mihomo IP Stack)',
			'tun.stackMipsDesc' => 'Pila IP de alto rendimiento de Mihomo, alto rendimiento y baja latencia',
			'tun.inet4Address' => 'Dirección de Puerta de Enlace IPv4',
			'tun.inet6Address' => 'Dirección de Puerta de Enlace IPv6',
			'tun.dnsHijack' => 'Secuestro de DNS',
			'tun.strictRoute' => 'Ruta Estricta',
			'tun.tunDefaultRoute' => 'Ruta predeterminada',
			'tun.icmpForward' => 'Reenvío ICMP',
			'tun.allowBypass' => 'Permitir aplicaciones para omitir VPN',
			'tun.appendHttpProxy' => 'Anexar Proxy HTTP a VPN',
			'tun.bypassHttpProxyDomain' => 'Dominios permitidos para omitir el proxy HTTP',
			'dns.listen' => 'Escuchar',
			'dns.fakeIp' => 'fake-ip',
			'dns.fallback' => 'Fallback',
			'dns.preferH3' => 'Preferir DoH H3',
			'dns.useHosts' => 'Usar Hosts',
			'dns.useSystemHosts' => 'Usar Hosts del Sistema',
			'dns.enhancedMode' => 'Modo Mejorado',
			'dns.fakeIPFilterMode' => 'Modo de Filtro ${_root.dns.fakeIp}',
			'dns.fakeIPFilter' => 'Filtro fake-ip',
			'dns.respectRules' => 'Respetar Reglas',
			'dns.nameServer' => 'Servidor de Nombres',
			'dns.defaultNameServer' => '${_root.meta.byDefault} ${_root.dns.nameServer}',
			'dns.proxyNameServer' => '${_root.meta.proxy} ${_root.dns.nameServer}',
			'dns.directNameServer' => '${_root.meta.direct} ${_root.dns.nameServer}',
			'dns.fallbackNameServer' => '${_root.dns.fallback} ${_root.dns.nameServer}',
			'dns.fallbackGeoIp' => '${_root.dns.fallback} GeoIp',
			'dns.fallbackGeoIpCode' => '${_root.dns.fallback} GeoIpCode',
			'dns.flushCache' => 'Vaciar caché de DNS',
			'dns.flushCacheSuccess' => 'La caché de DNS y Fake-IP se vació correctamente',
			'dns.presets' => 'Ajustes preestablecidos de DNS',
			'dns.presetSpeed' => 'Doble pila de alta velocidad',
			'dns.presetSpeedDesc' => 'AliDNS DoH3 + DNSPod DoH: conexión nacional instantánea y enrutamiento inteligente',
			'dns.presetSecure' => 'Anticontaminación y privacidad',
			'dns.presetSecureDesc' => 'Cloudflare DoH3 + Google DoH: elimine el secuestro y la censura',
			'dns.presetAdGuard' => 'Bloqueo de anuncios de AdGuard',
			'dns.presetAdGuardDesc' => 'AdGuard DoQ + AliDNS DoH: filtrado de solicitudes y protección de privacidad',
			'dns.overwriteDesc' => 'Sobrescribir la configuración de DNS de los perfiles',
			'dns.enableDesc' => 'Habilitar el solucionador DNS personalizado',
			'dns.resetFakeIpFilter' => 'Restaurar valores predeterminados',
			'dns.resetFakeIpFilterConfirm' => '¿Está seguro de que desea restaurar la lista de filtros Fake-IP recomendada?',
			'dns.dnsTester' => 'Diagnóstico de consultas DNS en vivo',
			'dns.testQuery' => 'Probar',
			'dns.fakeIpDetected' => 'Fake-IP coincidente',
			'dns.realIpDetected' => 'IP pública real',
			'dns.addServer' => 'Agregar servidor DNS',
			'dns.geoAssetsTitle' => 'Bases de datos sin conexión de GEO',
			'dns.geoAssetsDesc' => 'Administrar el conjunto de reglas de dominio de GeoSite, GeoIP y ASN',
			'dns.cdnSource' => 'Espejo CDN de descarga',
			'dns.updateAll' => 'Actualizar todo',
			'dns.updateSuccess' => 'Actualización exitosa',
			'dns.updateFailed' => 'Error al actualizar',
			'dns.addPresetServer' => 'Añadir DNS preestablecido',
			'dns.manageFakeIpFilter' => ({required Object p}) => 'Gestionar lista de filtros (${p})',
			'dns.fakeIpFilterDesc' => ({required Object p}) => '${p} reglas de dominio omiten la resolución Fake-IP para evitar problemas de aislamiento de red.',
			'dns.geoInstalled' => 'Instalado',
			'dns.geoNotInstalled' => 'No instalado',
			'dns.geoNeverUpdated' => 'Nunca',
			'dns.geoDownloading' => 'Descargando...',
			'dns.geoIntervalHours' => ({required Object p}) => '${p} h',
			'dns.geoIntervalDays' => ({required Object p}) => '${p} d',
			'dns.cdnJsdelivrName' => 'CDN Global jsDelivr (Recomendado)',
			'dns.cdnJsdelivrDesc' => 'Acelerado por nodos de Cloudflare, ideal para descarga directa',
			'dns.cdnFastgitName' => 'Espejo rápido de GitHub (Directo)',
			'dns.cdnFastgitDesc' => 'Espejo de proxy inverso para GitHub Releases sin proxy',
			'dns.cdnGithubName' => 'GitHub Oficial (MetaCubeX)',
			'dns.cdnGithubDesc' => 'Repositorio oficial de lanzamientos de MetaCubeX',
			'dns.assetGeositeName' => 'Base de datos de dominios GeoSite',
			'dns.assetGeositeDesc' => 'Categorías de dominios para el enrutamiento preciso de reglas GEOSITE',
			'dns.assetGeoipName' => 'Base de datos de enrutamiento GeoIP',
			'dns.assetGeoipDesc' => 'Datos globales de subredes IP para coincidencia de reglas GEOIP',
			'dns.assetCountryName' => 'Base de datos de países GeoLite2 (MMDB)',
			'dns.assetCountryDesc' => 'Base de datos esencial de países MaxMind para DNS y enrutamiento del núcleo',
			'dns.assetAsnName' => 'Base de datos de sistemas autónomos GeoLite2 ASN',
			'dns.assetAsnDesc' => 'Identifica el operador y número de sistema autónomo de la IP (reglas IP-ASN)',
			'sniffer.overrideDest' => 'Sobrescribir',
			'profilePatchMode.currentSelected' => 'Seleccionado Actual',
			'profilePatchMode.overwrite' => 'Sobrescritura Integrada',
			'profilePatchMode.noOverwrite' => 'Integrado - sin sobrescritura',
			'protocolSniff' => 'Sniff de Protocolo',
			'protocolSniffOverrideDestination' => 'El nombre de dominio Sniff sobrescribe la dirección de destino de la conexión',
			'edgeRuntimeNotInstalled' => 'El dispositivo actual no ha instalado el motor de ejecución Edge WebView2, por lo que la página no se puede mostrar. Descargue e instale el motor de ejecución Edge WebView2 (x64), reinicie la App e inténtelo de nuevo.',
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
			'hotkeys.title' => 'Ajustes de Atajos',
			'hotkeys.enableGlobal' => 'Activar Atajos Globales',
			'hotkeys.enableGlobalTip' => 'Responder a atajos incluso en segundo plano',
			'hotkeys.shortcutsList' => 'Lista de Atajos',
			'hotkeys.shortcutsDesc' => 'Configurar atajos globales a nivel de sistema',
			'hotkeys.toggleWindow' => 'Mostrar / Ocultar Ventana',
			'hotkeys.toggleWindowTip' => 'Alternar rápidamente entre el escritorio y la bandeja',
			'hotkeys.toggleProxy' => 'Conectar / Desconectar Proxy',
			'hotkeys.toggleProxyTip' => 'Alternar con una tecla la conexión del proxy',
			'hotkeys.toggleSystemProxy' => 'Alternar Proxy del Sistema',
			'hotkeys.toggleSystemProxyTip' => 'Activar o desactivar rápidamente el proxy del sistema',
			'hotkeys.cycleMode' => 'Alternar Modo de Enrutamiento',
			'hotkeys.cycleModeTip' => 'Secuencia: Regla ➔ Global ➔ Directo',
			'hotkeys.resetDefault' => 'Restablecer por Defecto',
			'hotkeys.toggleTun' => 'Alternar modo TUN',
			'hotkeys.toggleTunTip' => 'Activa o desactiva rápidamente el adaptador virtual TUN',
			'hotkeys.pressShortcut' => 'Pulsa el atajo…',
			'hotkeys.recordHint' => 'Haz clic para grabar un atajo (Esc cancela, Backspace borra)',
			'hotkeys.unbound' => 'Sin asignar',
			'hotkeys.conflictTip' => ({required Object action}) => 'Conflicto con "${action}"',
			'hotkeys.modifierRequired' => 'Incluye al menos una tecla modificadora (Ctrl / Alt / Shift / ⌘)',
			'hotkeys.registerFailed' => 'Error al registrar (puede estar en uso)',
			'hotkeys.clearShortcut' => 'Borrar atajo',
			'chain_proxy.title' => 'Proxy en cadena',
			'chain_proxy.desc' => 'Encadena dos nodos (retransmisión de entrada ➔ salida final) para combinar baja latencia y desbloqueo de servicios.',
			'chain_proxy.add' => 'Nuevo proxy en cadena',
			'chain_proxy.edit' => 'Editar proxy en cadena',
			'chain_proxy.delete' => 'Eliminar',
			'chain_proxy.delete_confirm' => '¿Seguro que desea eliminar este proxy en cadena?',
			'chain_proxy.name' => 'Nombre del proxy en cadena',
			'chain_proxy.name_hint' => 'Ej: Tránsito HK ➔ Residencial EE.UU.',
			'chain_proxy.hop1' => 'Salto 1: Retransmisión de entrada',
			'chain_proxy.hop1_select_title' => 'Seleccionar nodo del salto 1 (Entrada)',
			'chain_proxy.hop1_placeholder' => 'Nodo del salto 1',
			'chain_proxy.hop2' => 'Salto 2: Nodo de salida',
			'chain_proxy.hop2_select_title' => 'Seleccionar nodo del salto 2 (Salida)',
			'chain_proxy.hop2_placeholder' => 'Nodo del salto 2',
			'chain_proxy.select_node' => 'Toca para seleccionar nodo',
			'chain_proxy.preview' => 'Vista previa de topología',
			'chain_proxy.local_device' => 'Dispositivo',
			'chain_proxy.internet' => 'Internet',
			'chain_proxy.save_success' => 'Proxy en cadena guardado correctamente',
			'chain_proxy.empty_tip' => 'No hay proxies en cadena. Toca abajo para crear uno.',
			'chain_proxy.test_latency' => 'Prueba',
			'chain_proxy.node_missing_warning' => 'Algunos nodos no existen en el perfil actual. Por favor actualízalos.',
			'chain_proxy.name_empty_warning' => 'Introduce un nombre para el proxy en cadena',
			'chain_proxy.hop1_empty_warning' => 'Selecciona el primer nodo (entrada)',
			'chain_proxy.hop2_empty_warning' => 'Selecciona el segundo nodo (salida)',
			'chain_proxy.hop_same_warning' => 'El salto 1 y el salto 2 no pueden ser el mismo nodo',
			'chain_proxy.active_count' => ({required Object active, required Object total}) => '${active} / ${total} activos',
			'chain_proxy.hop_count_badge' => ({required Object count}) => '${count} Saltos',
			'chain_proxy.hop_entry' => 'Salto 1: Entrada',
			'chain_proxy.hop_transit' => ({required Object index}) => 'Salto ${index}: Tránsito',
			'chain_proxy.hop_exit' => ({required Object index}) => 'Salto ${index}: Salida Final',
			'chain_proxy.add_transit_hop' => 'Añadir salto intermedio',
			'chain_proxy.swap_hops' => 'Intercambiar saltos adyacentes',
			'chain_proxy.remove_hop' => 'Eliminar salto',
			'chain_proxy.reset_name' => 'Autonombrar según saltos',
			'chain_proxy.use_now' => 'Usar ahora',
			'chain_proxy.switched_to_chain' => ({required Object group, required Object name}) => 'Se cambió "${group}" a "${name}"',
			'chain_proxy.enable_before_use' => 'Active primero este proxy en cadena',
			'chain_proxy.enable_before_test' => 'Active primero este proxy en cadena antes de probar latencia',
			'chain_proxy.hop_duplicate_warning' => 'No se pueden seleccionar nodos duplicados en la misma cadena',
			'chain_proxy.hop_group_not_exit_warning' => 'Los saltos intermedios y de salida deben ser nodos concretos, no grupos',
			'chain_proxy.picker_entry_hint' => 'El salto de entrada admite tanto nodos como grupos de políticas',
			'chain_proxy.picker_node_only_hint' => 'Los saltos intermedios y de salida solo admiten nodos concretos',
			'chain_proxy.hops_label' => 'Secuencia de saltos (Arrastra para reordenar)',
			'chain_proxy.all_nodes' => 'Todos',
			'widget.statusTitle' => 'Estado del nodo',
			'widget.statusDesc' => 'Ver estado de VPN, latencia del nodo y activar con un toque',
			'widget.trafficTitle' => 'Tráfico en vivo',
			'widget.trafficDesc' => 'Monitorear velocidad de subida/bajada, tráfico de sesión y cuota',
			'widget.quickSwitchTitle' => 'Cambio rápido',
			'widget.quickSwitchDesc' => 'Cambiar nodos, modos y perfiles desde la pantalla de inicio',
			'widget.upload' => 'Subida',
			'widget.download' => 'Bajada',
			'widget.sessionTotal' => 'Sesión',
			'widget.quota' => 'Cuota del plan',
			'widget.remaining' => 'Restante',
			'widget.noProfile' => 'Sin perfil',
			'widget.noNodes' => 'Sin nodos',
			'widget.tapToConnect' => 'Toca para conectar',
			'widget.tapToDisconnect' => 'Toca para desconectar',
			'widget.modeRule' => 'Regla',
			'widget.modeGlobal' => 'Global',
			'widget.modeDirect' => 'Directo',
			'widget.refresh' => 'Actualizar',
			'widget.switchNode' => 'Cambiar nodo',
			'widget.switchProfile' => 'Cambiar perfil',
			_ => null,
		};
	}
}
