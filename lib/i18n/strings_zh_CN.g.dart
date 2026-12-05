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
class TranslationsZhCn with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsZhCn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.zhCn,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <zh-CN>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key);

	late final TranslationsZhCn _root = this; // ignore: unused_field

	@override 
	TranslationsZhCn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsZhCn(meta: meta ?? this.$meta);

	// Translations
	@override late final Translations$WelcomeLanguageScreen$zh_CN WelcomeLanguageScreen = Translations$WelcomeLanguageScreen$zh_CN.internal(_root);
	@override late final Translations$BackupAndSyncWebdavScreen$zh_CN BackupAndSyncWebdavScreen = Translations$BackupAndSyncWebdavScreen$zh_CN.internal(_root);
	@override late final Translations$LaunchFailedScreen$zh_CN LaunchFailedScreen = Translations$LaunchFailedScreen$zh_CN.internal(_root);
	@override late final Translations$PerAppAndroidScreen$zh_CN PerAppAndroidScreen = Translations$PerAppAndroidScreen$zh_CN.internal(_root);
	@override late final Translations$UserAgreementScreen$zh_CN UserAgreementScreen = Translations$UserAgreementScreen$zh_CN.internal(_root);
	@override late final Translations$NetCheckScreen$zh_CN NetCheckScreen = Translations$NetCheckScreen$zh_CN.internal(_root);
	@override late final Translations$SpeedTestScreen$zh_CN SpeedTestScreen = Translations$SpeedTestScreen$zh_CN.internal(_root);
	@override late final Translations$VersionUpdateScreen$zh_CN VersionUpdateScreen = Translations$VersionUpdateScreen$zh_CN.internal(_root);
	@override late final Translations$loginScreen$zh_CN loginScreen = Translations$loginScreen$zh_CN.internal(_root);
	@override late final Translations$main$zh_CN main = Translations$main$zh_CN.internal(_root);
	@override late final Translations$meta$zh_CN meta = Translations$meta$zh_CN.internal(_root);
	@override late final Translations$permission$zh_CN permission = Translations$permission$zh_CN.internal(_root);
	@override late final Translations$tls$zh_CN tls = Translations$tls$zh_CN.internal(_root);
	@override late final Translations$tun$zh_CN tun = Translations$tun$zh_CN.internal(_root);
	@override late final Translations$dns$zh_CN dns = Translations$dns$zh_CN.internal(_root);
	@override late final Translations$sniffer$zh_CN sniffer = Translations$sniffer$zh_CN.internal(_root);
	@override late final Translations$profilePatchMode$zh_CN profilePatchMode = Translations$profilePatchMode$zh_CN.internal(_root);
	@override String get protocolSniff => '协议探测';
	@override String get protocolSniffOverrideDestination => '探测的域名覆盖连接目标地址';
	@override String get edgeRuntimeNotInstalled => '当前设备尚未安装Edge WebView2运行时,无法展示页面,请下载安装Edge WebView2运行时(x64)后,重启App再试';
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
	@override late final Translations$hotkeys$zh_CN hotkeys = Translations$hotkeys$zh_CN.internal(_root);
	@override late final Translations$chain_proxy$zh_CN chain_proxy = Translations$chain_proxy$zh_CN.internal(_root);
	@override late final Translations$widget$zh_CN widget = Translations$widget$zh_CN.internal(_root);
}

// Path: WelcomeLanguageScreen
class Translations$WelcomeLanguageScreen$zh_CN implements Translations$WelcomeLanguageScreen$en {
	Translations$WelcomeLanguageScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get welcomeTitle => '欢迎使用 Wmimo';
	@override String get selectLanguage => '选择软件语言';
	@override String get subtitle => '请选择您的首选语言，您随时可以在设置中更改';
	@override String get start => '进入应用';
}

// Path: BackupAndSyncWebdavScreen
class Translations$BackupAndSyncWebdavScreen$zh_CN implements Translations$BackupAndSyncWebdavScreen$en {
	Translations$BackupAndSyncWebdavScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get webdavServerUrl => '服务器地址';
	@override String get webdavRequired => '不能为空';
	@override String get webdavLoginFailed => '登录失败:';
	@override String get webdavListFailed => '获取文件列表失败:';
	@override String get noBackupsYet => '暂无云端备份，点击右上角上传图标立即创建备份';
	@override String deleteConfirm({required Object name}) => '确定要永久删除云端备份 [${name}] 吗？';
	@override String get backupSuccess => '备份已成功上传';
}

// Path: LaunchFailedScreen
class Translations$LaunchFailedScreen$zh_CN implements Translations$LaunchFailedScreen$en {
	Translations$LaunchFailedScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get invalidProcess => '应用启动失败[无效的进程名称],请重新安装应用到独立目录';
	@override String get invalidProfile => '应用启动失败[访问配置文件失败],请重新安装应用';
	@override String get invalidVersion => '应用启动失败[无效版本],请重新安装应用';
	@override String get systemVersionLow => '应用启动失败[系统版本过低]';
	@override String get invalidInstallPath => '无效的安装路径,请重新安装到有效路径';
}

// Path: PerAppAndroidScreen
class Translations$PerAppAndroidScreen$zh_CN implements Translations$PerAppAndroidScreen$en {
	Translations$PerAppAndroidScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '分应用代理';
	@override String get whiteListMode => '白名单模式';
	@override String get whiteListModeTip => '启用后:仅代理已勾选的App;未启用:仅代理未勾选的App';
	@override String get manualAddPackage => '手动添加应用包名';
	@override String get manualAddPackageHint => '请输入需要代理的应用包名（支持多个，使用空格、逗号或换行分隔，例如：org.telegram.messenger, com.google.android.youtube）：';
	@override String get quickAddPresets => '快捷添加常用代理应用';
	@override String get saveSelected => '保存所选';
	@override String get permissionRestrictedTip => '当前系统限制了读取软件列表。请点击下方【前往系统权限设置页】开启「获取应用列表」，或直接使用免授权的「常用应用预设」一键代理。';
	@override String get openSystemPermission => '前往系统权限设置页';
	@override String get presetApps => '快捷添加常用应用 (免授权预设)';
	@override String get requestPermissionPopup => '尝试一键申请权限 (系统弹窗)';
	@override String get rulesAppliedLive => '分应用代理规则已平滑生效';
	@override String get rulesChangedBanner => '分流规则已变更，应用后立即生效';
	@override String get applyNow => '立即应用';
	@override String get partialPermissionBanner => '读取应用列表权限受限，当前仅展示部分可见应用';
	@override String get grantPermission => '去授权';
	@override String get searchHint => '应用名 / 包名';
	@override String get emptyWhitelistWarning => '白名单为空时不会代理任何应用，请至少勾选 1 个应用';
	@override String cleanupInvalidItems({required Object p}) => '清理 ${p} 个失效项';
	@override String get uninstalledBadge => '已卸载';
	@override String get systemGuideTitle => '常见系统开启指引';
	@override String get systemGuideBody => '• 小米 / HyperOS / MIUI：点击下方【前往系统权限设置页】直达安全中心，开启「获取应用列表」权限。\n• 华为 / 荣耀：设置 -> 应用管理 -> Wmimo -> 权限，开启「读取已安装应用列表」。\n• OPPO / vivo：在应用权限中开启「读取应用列表」。\n• 开启权限后切回 Wmimo 即可自动加载，无需重复进入。';
	@override String configuredAppsCount({required Object p}) => '已配置 ${p} 个分流应用';
}

// Path: UserAgreementScreen
class Translations$UserAgreementScreen$zh_CN implements Translations$UserAgreementScreen$en {
	Translations$UserAgreementScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get privacyFirst => '用户协议与隐私保护';
	@override String get subtitle => '在使用 Wmimo 之前，请仔细阅读并同意以下条款';
	@override String get agreeAndContinue => '同意并继续';
	@override String get disagreeAndExit => '不同意并退出';
	@override String get zeroData => '数据零收集';
	@override String get localExecution => '纯本地独立运行';
	@override String get zeroTelemetry => '纯净无商业遥测';
	@override String get loading => '正在加载用户协议...';
	@override String get privacySubtitle => '数据零收集与纯本地执行保护政策';
	@override String get copied => '已复制到剪贴板';
}

// Path: NetCheckScreen
class Translations$NetCheckScreen$zh_CN implements Translations$NetCheckScreen$en {
	Translations$NetCheckScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '网络链路体检与诊断';
	@override String get fullDiagnosticsTab => '一键链路体检';
	@override String get advancedCheckTab => '高级单域名排查';
	@override String get startDiagnostics => '开始全链路体检';
	@override String get reDiagnostics => '重新体检';
	@override String get diagnosing => '正在全面诊断链路...';
	@override String get healthScore => '健康评分';
	@override String get scorePerfect => '链路极佳';
	@override String get scoreGood => '基本良好';
	@override String get scoreWarning => '存在警告';
	@override String get scoreCritical => '链路受阻';
	@override String get oneClickRepair => '一键智能自愈';
	@override String get repairSuccess => '自愈修复成功，网络已恢复正常';
	@override String get repairFailed => '部分项可能需手动确认';
	@override String get repairing => '正在执行自愈修复...';
	@override String issueFound({required Object count}) => '发现 ${count} 处异常';
	@override String get noIssue => '全项检测正常';
	@override String get details => '技术详情';
	@override String get copyDetails => '复制日志';
	@override String get detailsCopied => '诊断日志已复制到剪贴板';
	@override String get stepPhysical => '物理网卡与网关';
	@override String get stepDns => 'DNS 解析与 Fake-IP';
	@override String get stepCore => '核心服务与端口';
	@override String get stepProxy => '系统代理配置';
	@override String get stepHandshake => '公网端到端握手';
	@override String get suggestedAction => '排障建议';
	@override String get autoRepairAction => '立即修复';
	@override String get enterDomain => '请输入域名';
	@override String get checking => '检测中...';
	@override String aQueryFailed({required Object p}) => 'A 查询失败: ${p}';
	@override String aaaaQueryFailed({required Object p}) => 'AAAA 查询失败: ${p}';
	@override String get success => '成功';
	@override String get failed => '失败';
	@override String get suspectedPollution => '疑似被污染';
	@override String get domainLabel => '域名';
	@override String get checkButton => '检测';
	@override String get dnsSection => '1. DNS查询';
	@override String get directHttpSection => '2. HTTP (经由TUN,请先开启TUN)';
	@override String proxyHttpSection({required Object p}) => '3. HTTP (经由代理,端口:${p})';
	@override String get tunNotEnabled => 'TUN 未开启';
	@override String get routeTableSection => '4. 路由表';
	@override String get stepPhysicalDesc => '检测物理网卡状态、本机局域网 IP 与本地网关连通性';
	@override String get stepDnsDesc => '验证本地域名解析链路耗时与内核 DNS 响应状态';
	@override String get stepCoreDesc => '检测 Mihomo 进程存活状态与 Mixed-Port/API 端口监听';
	@override String get stepProxyDesc => '验证系统底层代理是否正确对齐并排查残留断网隐患';
	@override String get stepHandshakeDesc => '通过激活代理节点向全球 CDN 测定实际端到端延迟与可用性';
	@override String get shortStepPhysical => '网卡';
	@override String get shortStepDns => 'DNS';
	@override String get shortStepCore => '内核';
	@override String get shortStepProxy => '代理';
	@override String get shortStepHandshake => '公网';
	@override String valNicNormal({required Object p}) => '网卡连接正常 (${p})';
	@override String get valNicNone => '未找到可用网络接口';
	@override String get valNicGatewayTimeout => '局域网 IP 已获取，但外部网关握手超时';
	@override String get valNicError => '网络接口检查异常';
	@override String valDnsNormal({required Object p}) => 'DNS 响应正常 (${p})';
	@override String get valDnsEmpty => 'DNS 查询返回空列表';
	@override String get valDnsTimeout => 'DNS 查询超时或失败';
	@override String valCoreNormal({required Object port, required Object mode}) => '核心运行良好 (混合端口: ${port}, 模式: ${mode})';
	@override String get valCoreNotRunning => '核心服务未运行';
	@override String valCorePortConflict({required Object p}) => '端口 ${p} 已被外部程序占用';
	@override String get valCoreApiFailed => '内核进程无响应 (API 端口通讯失败)';
	@override String get valCoreError => '核心检测异常';
	@override String valProxyActive({required Object port}) => '系统代理已生效 (127.0.0.1:${port})';
	@override String get valProxyDisabled => '系统代理未启用（当前走直连/TUN/手动模式）';
	@override String get valProxyZombie => '检测到残留系统代理（导致断网）';
	@override String get valProxyFailed => '系统代理未能成功启用';
	@override String get valProxyWarning => '系统代理状态读取警告';
	@override String valHandshakeNormal({required Object node, required Object delay}) => '公网握手畅通 (${node} • ${delay} ms)';
	@override String valHandshakeFailed({required Object node, required Object err}) => '当前节点 [${node}] 握手失败 (${err})';
	@override String get valHandshakeSkipped => '核心未启动，跳过公网握手测试';
	@override String get valHandshakeError => '公网握手发生异常';
	@override String get issueNicDisconnected => '本机网卡未连接到任何网络（网线拔出、Wi-Fi 未连或飞行模式）';
	@override String get suggestNicCheck => '请检查电脑物理网线连接、Wi-Fi 无线网络或网络适配器状态';
	@override String get suggestNicReset => '尝试在系统设置中禁用并重新启用网络适配器';
	@override String get issueNicGatewayUnreachable => '电脑已接入局域网，但无法访问外部基础路由（可能受限于校园网/酒店认证或路由器断网）';
	@override String get suggestNicGateway => '请检查路由器光纤指示灯，或打开浏览器确认是否需要 Web 登录认证';
	@override String get issueDnsPollution => '本地域名解析服务未响应，可能存在 DNS 污染或网关劫持';
	@override String get suggestDnsReset => '建议重置系统 DNS 或在 Wmimo 中启用智能加密 DNS (DoH/DoT)';
	@override String get actionFlushDns => '刷新系统 DNS 缓存';
	@override String get suggestDnsSlow => 'DNS 解析耗时偏长，建议开启 Smart Encrypted DNS 加速';
	@override String get issueDnsFailed => '本地 DNS 解析失败，系统无法将域名转换为 IP 地址';
	@override String get suggestDnsFlush => '点击一键刷新系统 DNS 缓存，或在 Wmimo 设置中启用加密 DNS';
	@override String get issueCorePortConflict => '检测到端口冲突！其他代理软件或系统服务正在占用本应用端口';
	@override String get suggestCoreChangePort => '请完全退出其他代理客户端，或在 Wmimo 设置中修改端口号';
	@override String get actionRestartCore => '一键重启内核';
	@override String get issueCoreStopped => 'Wmimo 内核进程当前处于停止状态';
	@override String get suggestCoreStart => '点击主界面连接开关或点击下方【启动核心】';
	@override String get actionStartCore => '启动核心进程';
	@override String get issueCoreFrozen => '内核进程发生僵死或 API Secret 鉴权失配';
	@override String get suggestCoreRestart => '建议点击【一键重启内核】恢复服务';
	@override String get suggestCoreReinstall => '尝试重启核心或重装服务驱动';
	@override String get issueProxyZombie => '残留的系统代理将流量转发到未启动的端口，导致断网';
	@override String get suggestProxyReset => '点击下方【一键清理并重置系统代理】，即可立即恢复上网';
	@override String get actionResetProxy => '一键清理并重置代理';
	@override String get issueProxyBlocked => '系统代理配置未生效，可能被第三方安全软件拦截或权限受限';
	@override String get suggestProxyReapply => '点击下方按钮尝试重新注册并强制应用系统代理';
	@override String get actionReapplyProxy => '重新应用系统代理';
	@override String get issueProxyRead => '读取系统代理设置时产生非致命异常';
	@override String get issueHandshakeBlocked => '当前选中的代理节点无法连接外部互联网，握手失败或被阻断';
	@override String get suggestHandshakeSwitch => '该节点可能正在维护或不可达，请切换至其他可用节点';
	@override String suggestHandshakeSlow({required Object delay}) => '节点延迟稍高 (${delay} ms)，建议测速选择更近的边缘节点';
	@override String get suggestHandshakeCheck => '检查节点配置或更换测速目标';
	@override String get conclusionPerfect => '全链路极佳！所有网络节点与代理配置均正常畅通。';
	@override String get conclusionGood => '链路基本正常，检测到部分非致命延迟或警告，建议查看详情。';
	@override String get conclusionWarning => '检测到部分网络或代理环节异常，请使用下方【一键修复】恢复。';
	@override String get conclusionCritical => '严重网络受阻！本地网络未连通或代理内核遭遇阻断。';
	@override String valProxyTunActive({required Object mode}) => 'TUN 虚拟网卡接管中 (${mode})';
	@override String fakeIpActive({required Object ip}) => 'Fake-IP 已激活 (${ip})';
}

// Path: SpeedTestScreen
class Translations$SpeedTestScreen$zh_CN implements Translations$SpeedTestScreen$en {
	Translations$SpeedTestScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '网络测速';
	@override String get startTest => '开始测速';
	@override String get stopTest => '停止测速';
	@override String get reTest => '重新测速';
	@override String get ready => '准备就绪';
	@override String get testingPing => '正在测试延迟与抖动...';
	@override String get testingDownload => '正在测试下载带宽...';
	@override String get testingUpload => '正在测试上传带宽...';
	@override String get completed => '测速完成';
	@override String get stopped => '已停止';
	@override String get ping => '延迟';
	@override String get jitter => '抖动';
	@override String get download => '下载速度';
	@override String get upload => '上传速度';
	@override String get currentProxy => '当前代理';
	@override String get directConnection => '直连模式';
	@override String get server => '测速服务器';
	@override String get serverLocation => '服务器位置';
	@override String get realtimeSpeed => '实时带宽曲线';
	@override String get peakSpeed => '峰值速率';
	@override String get avgSpeed => '平均速率';
	@override String get testHistory => '测速历史';
	@override String get clearHistory => '清空历史';
	@override String get proxyNotRunningTip => '代理服务尚未启动，请先连接或切换为直连模式';
	@override String get switchToDirect => '切至直连';
	@override String get testFailedNoData => '测速失败：无法连通当前测速服务器，请检查网络或切换线路';
	@override String get activeNode => '当前出口节点';
	@override String get serverRegionCloudflare => '全球边缘加速 (Anycast)';
	@override String get serverRegionFast => '流媒体专属加速骨干';
	@override String get serverRegionApple => '全球高可用边缘节点';
	@override String get serverRegionCachefly => '国际骨干 CDN 节点';
	@override String get gradeS => 'S 级';
	@override String get gradeSDesc => '职业电竞级 / 极速丝滑';
	@override String get gradeA => 'A 级';
	@override String get gradeADesc => '稳定顺畅 / 主流竞技无压力';
	@override String get gradeB => 'B 级';
	@override String get gradeBDesc => '略有延迟 / 轻度休闲可用';
	@override String get gradeC => 'C 级';
	@override String get gradeCDesc => '延迟偏高 / 建议切换优质节点';
	@override String get stream8k => '8K 超清';
	@override String get stream8kDesc => '极速秒开 / 蓝光无损画质';
	@override String get stream4k => '4K 臻彩';
	@override String get stream4kDesc => '秒播无阻 / 杜比视界';
	@override String get stream1080pDesc => '高清流畅 / 无缝播放';
	@override String get streamSd => '标清';
	@override String get streamSdDesc => '轻微缓冲 / 适合基础网页';
	@override String get meetingExcellent => '极佳';
	@override String get meetingExcellentDesc => '高清多方视讯 / 桌面演示无延迟';
	@override String get meetingGood => '良好';
	@override String get meetingGoodDesc => '日常语音视频清晰连贯';
	@override String get meetingFair => '一般';
	@override String get meetingFairDesc => '上行较慢 / 建议优先音频';
	@override String get reportTitle => 'Wmimo 网络测速战报';
	@override String get reportTestNode => '测试节点';
	@override String get reportModeProxy => '代理加速';
	@override String get reportModeDirect => '本地直连';
	@override String get reportGaming => '电竞体验';
	@override String get reportStreaming => '超清流媒体';
	@override String get reportMeeting => '协同办公';
	@override String get reportTestTime => '测速时间';
}

// Path: VersionUpdateScreen
class Translations$VersionUpdateScreen$zh_CN implements Translations$VersionUpdateScreen$en {
	Translations$VersionUpdateScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String versionReady({required Object p}) => '新版本[${p}]已就绪';
	@override String get update => '重启更新';
	@override String get cancel => '暂不更新';
	@override String get dpkgNotFoundError => '当前系统未检测到 dpkg，无法安装 .deb 软件包。\n已清除不兼容的缓存文件，请重新检查更新以获取适用于当前系统的软件包（如 pacman / AppImage）。';
}

// Path: loginScreen
class Translations$loginScreen$zh_CN implements Translations$loginScreen$en {
	Translations$loginScreen$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get login => '登录';
	@override String get register => '注册账号';
	@override String get forgotPassword => '忘记密码';
	@override String get provider => '服务商(机场)';
	@override String get providerName => '${_root.loginScreen.provider}编码/别名/URL';
	@override String get providerNameRequired => '请输入${_root.loginScreen.provider}编码/别名/URL';
	@override String get account => '账号';
	@override String get accountRequired => '请输入账号';
	@override String get email => '邮箱';
	@override String get emailRequired => '请输入邮箱地址';
	@override String get password => '密码';
	@override String get passwordRequired => '请输入密码';
	@override String get validEmailRequired => '请输入有效的邮箱地址';
	@override String passwordMinLength({required Object minLength}) => '密码长度至少${minLength}位';
	@override String get unsupportedProvider => '不支持的${_root.loginScreen.provider}';
	@override String get unsupportedProviderType => '不支持的${_root.loginScreen.provider}类型';
	@override String get unActivedProvider => '登录功能未激活';
	@override String providerLoginSupportRequired({required Object p}) => '编码/别名请找${_root.loginScreen.provider}索要\n${_root.loginScreen.provider}接入请参考:${p}';
	@override String get providerDisclaimer => '免责声明:${_root.loginScreen.provider}为三方服务,与本App无关';
	@override String get createSessionFailed => '创建会话失败，请检查服务商或账号密码';
}

// Path: main
class Translations$main$zh_CN implements Translations$main$en {
	Translations$main$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override late final Translations$main$tray$zh_CN tray = Translations$main$tray$zh_CN.internal(_root);
}

// Path: meta
class Translations$meta$zh_CN implements Translations$meta$en {
	Translations$meta$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get enable => '启用';
	@override String get disable => '禁用';
	@override String get open => '打开';
	@override String get close => '关闭';
	@override String get quit => '退出';
	@override String get add => '添加';
	@override String get addSuccess => '添加成功';
	@override String addFailed({required Object p}) => '添加失败:${p}';
	@override String get remove => '删除';
	@override String get removeConfirm => '确认删除?';
	@override String get edit => '编辑';
	@override String get view => '查看';
	@override String get remark => '备注';
	@override String get byDefault => '默认';
	@override String get editRemark => '修改备注';
	@override String get more => '更多';
	@override String get tips => '提示';
	@override String get selectAll => '全选';
	@override String get copy => '复制';
	@override String get paste => '粘贴';
	@override String get cut => '剪切';
	@override String get save => '保存';
	@override String get ok => '确定';
	@override String get cancel => '取消';
	@override String get faq => '常见问题';
	@override String get doc => '文档';
	@override String get htmlTools => 'HTML工具集';
	@override String get download => '下载';
	@override String get loading => '加载中...';
	@override String get days => '天';
	@override String get hours => '时';
	@override String get minutes => '分';
	@override String get seconds => '秒';
	@override String get milliseconds => '毫秒';
	@override String get protocol => '协议';
	@override String get search => '搜索';
	@override String get custom => '自定义';
	@override String get connect => '连接';
	@override String get disconnect => '断开';
	@override String get connected => '已连接';
	@override String get disconnected => '未连接';
	@override String get connecting => '连接中';
	@override String get connectTimeout => '连接超时';
	@override String get timeout => '超时';
	@override String get timeoutDuration => '超时时长';
	@override String get latency => '延迟';
	@override String get latencyTest => '延迟测速';
	@override String get networkCheck => '网络检测';
	@override String get speedTest => '网络测速';
	@override String get language => '语言';
	@override String get next => '下一步';
	@override String get done => '完成';
	@override String get apply => '应用';
	@override String get refresh => '刷新';
	@override String get retry => '是否重试?';
	@override String get update => '更新';
	@override String get updateInterval => '更新时间间隔';
	@override String get updateInterval5mTips => '最小:5m';
	@override String get updateIntervalPreferByProfile => '优先使用服务商(机场)设置';
	@override String updateFailed({required Object p}) => '更新失败:${p}';
	@override String get none => '无';
	@override String get reset => '重置';
	@override String get resetConfirm => '确定重置所有应用设置吗？';
	@override String get resetSuccess => '应用设置已重置为默认值';
	@override String get resetCoreConfirm => '确定重置内核设置与覆写配置吗？';
	@override String get resetCoreSuccess => '内核设置已重置为默认值';
	@override String get authentication => '授权';
	@override String get submit => '提交';
	@override String get user => '用户';
	@override String get account => '账号';
	@override String get password => '密码';
	@override String get decryptPassword => '解密密码';
	@override String get required => '必填';
	@override String get go => '继续';
	@override String get sudoPassword => 'sudo 密码(TUN模式需要)';
	@override String get other => '其他';
	@override String get dns => 'DNS';
	@override String get url => 'URL';
	@override String get urlInvalid => 'URL无效';
	@override String get urlCannotEmpty => 'URL不能为空';
	@override String get urlTooLong => 'URL过长(>8182)';
	@override String get copyUrl => '复制链接';
	@override String get openUrl => '打开链接';
	@override String get shareUrl => '分享链接';
	@override String get coreSettingTips => '注意:修改配置后,需要重新连接才会生效';
	@override String get overwrite => '覆写';
	@override String get overwriteCustom => '自定义覆写';
	@override String get overwriteAppend => '追加覆写';
	@override String get overwriteTips => '原始配置<-自定义覆写<-App覆写';
	@override String get noOverwrite => '不覆写';
	@override String get overwriteSettings => '覆写设置';
	@override String get diversionTemplates => '分流模板';
	@override String get ruleProviders => '规则集 (RuleSet)';
	@override String get ruleTemplates => '规则模板';
	@override String get proxyGroupsTemplates => '策略组模板';
	@override String get proxyGroups => '策略组';
	@override String get proxyNodeList => '代理节点列表';
	@override String proxyNodeFailure({required Object p}) => '下列代理节点已失效,已自动移除:${p}';
	@override String get externalController => '外部控制';
	@override String get secret => 'Secret';
	@override String get tcpConcurrent => 'TCP并发握手';
	@override String get globalClientFingerprint => 'TLS全局指纹';
	@override String get allowLanAccess => '局域网设备接入';
	@override String get mixedPort => '混合代理端口';
	@override String get logLevel => '日志等级';
	@override String get findProcessMode => '进程匹配模式';
	@override String get tcpkeepAliveInterval => 'TCP保活时间间隔';
	@override String get delayTestUrl => '延迟测试URL';
	@override String get delayTestTimeout => '延迟测试超时(ms)';
	@override String get tun => 'TUN';
	@override String get ntp => 'NTP';
	@override String get tls => 'TLS';
	@override String get geo => 'GEO';
	@override String get geoDownloadByProxy => '使用代理下载Geo RuleSet';
	@override String get geoRulesetTips => 'Geosite/Geoip 会被转换成 对应的RuleSet';
	@override String get asnNotSupportInIosTips => '由于iOS系统内存限制,IP-ASN及SRC-IP-ASN规则在iOS上将被忽略';
	@override String get sniffer => '嗅探';
	@override String get userAgent => 'UserAgent';
	@override String get launchAtStartup => '开机启动';
	@override String get launchAtStartupRunAsAdmin => '请以管理员身份重新启动Wmimo';
	@override String get launchAtStartupMacTips => '将写入用户登录代理 (~/Library/LaunchAgents)。在 macOS 13 及以上系统中，如未生效请前往「系统设置 → 通用 → 登录项」允许 Wmimo。';
	@override String get launchAtStartupLinuxTips => '将写入 XDG 自启动项 (~/.config/autostart)。若使用 AppImage，请将其保存在固定路径后再开启。';
	@override String get launchAtStartupOpenSystemSettings => '管理自启动配置';
	@override String get launchAtStartupMacTranslocationError => '当前应用运行于 macOS 临时隔离路径，请先将 Wmimo.app 移动到「应用程序」目录后再开启开机启动。';
	@override String get tunModeRunAsAdmin => 'TUN模式需要系统管理员权限,请以管理员身份重新启动应用';
	@override String get tunSwitchToSystemProxy => '是否临时切换为【系统代理模式】继续连接？';
	@override String get tunCreateAdapterFailedAdmin => 'TUN 虚拟网卡创建失败: Access is denied。\nTUN 模式需要管理员权限，请右键选择【以管理员身份运行】应用，或在主界面/内核设置中关闭 TUN 模式并使用系统代理连接。';
	@override String get portableMode => '便携模式';
	@override String get portableModeDisableTips => '如需退出便携模式,请退出[Wmimo]后,手动删除[wmimo.exe]同目录下的[portable]文件夹即可';
	@override String get systemProxy => '系统代理';
	@override String get autoConnectAfterLaunch => '启动后自动连接';
	@override String get autoConnectAtBoot => '系统启动后自动连接';
	@override String get autoConnectAtBootTips => '需要系统支持,部分系统可能还需要开启[自启动]';
	@override String get hideAfterLaunch => '启动后隐藏窗口';
	@override String get autoSetSystemProxy => '连接后自动设置系统代理';
	@override String get bypassSystemProxy => '允许绕过系统代理的域名';
	@override String get excludeFromRecent => '从[最近任务]中隐藏';
	@override String get wakeLock => '唤醒锁';
	@override String get hideVpn => '隐藏VPN图标';
	@override String get hideVpnTips => '开启IPv6会导致此功能失效';
	@override String get hideDockIcon => '隐藏Dock图标';
	@override String get showTrayTraffic => '托盘上显示流量信息';
	@override String get website => '官网';
	@override String get homePage => '主页';
	@override String get rule => '规则';
	@override String get global => '全局';
	@override String get direct => '直连';
	@override String get block => '拦截';
	@override String get qrcode => '二维码';
	@override String get qrcodeTooLong => '文本过长,无法展示';
	@override String get qrcodeShare => '分享二维码';
	@override String get textToQrcode => '文本转二维码';
	@override String get qrcodeScan => '扫描二维码';
	@override String get qrcodeScanResult => '扫描结果';
	@override String get qrcodeScanFromImage => '打开二维码图片';
	@override String get qrcodeScanFromClipboard => '剪贴板识别';
	@override String get qrcodeRecognized => '二维码识别成功';
	@override String get qrcodeDropHint => '点击上方按钮截取屏幕或选择图片';
	@override String get confirmImport => '确认导入';
	@override String get reScan => '重新扫描';
	@override String get qrcodeScanResultFailed => '解析图片失败,请确保截图为有效的二维码';
	@override String get qrcodeScanResultEmpty => '扫描结果为空';
	@override String get screenshot => '截图';
	@override String get backupAndSync => '备份与同步';
	@override String get importSuccess => '导入成功';
	@override String get rewriteConfirm => '该文件将覆盖本地已有配置,是否继续?';
	@override String get importAndExport => '导入/导出';
	@override String get import => '导入';
	@override String get importFromUrl => '从URL导入';
	@override String get export => '导出';
	@override String get send => '发送';
	@override String get receive => '接收';
	@override String get sendConfirm => '确认发送?';
	@override String get continueConnectConfirm => '是否继续连接?';
	@override String get termOfUse => '使用条款';
	@override String get privacyPolicy => '隐私政策';
	@override String get log => '日志';
	@override String get coreLog => '内核日志';
	@override String get core => '内核';
	@override String get help => '帮助';
	@override String get tutorial => '使用教程';
	@override String get board => '面板';
	@override String get boardOnline => '使用在线面板';
	@override String get boardOnlineUrl => '在线面板URL';
	@override String get boardLocalPort => '本地面板端口';
	@override String get connections => '连接';
	@override String get closeAllConnections => '关闭全部连接';
	@override String get searchConnections => '搜索连接 (域名/IP/规则/进程)';
	@override String get noFilterResults => '没有匹配的连接';
	@override String get searchRules => '搜索规则 (类型/特征/目标代理)';
	@override String get searchProfiles => '搜索配置 (名称/链接/备注)';
	@override String get searchProxies => '搜索节点 (名称/地区/正则)';
	@override String get noMatchingProfiles => '未找到匹配的订阅配置';
	@override String get rules => '分流规则';
	@override String get clear => '清除';
	@override String get copySuccess => '复制成功';
	@override String get alwayOnVPN => '始终开启连接';
	@override String get disableFontScaler => '禁用字体缩放';
	@override String get autoOrientation => '跟随屏幕旋转';
	@override String get restartTakesEffect => '重启生效';
	@override String get reconnectTakesEffect => '重新连接后生效';
	@override String get runtimeProfile => '运行时配置';
	@override String get willCompleteAfterRebootInstall => '请重启设备,以便完成系统扩展安装';
	@override String get willCompleteAfterRebootUninstall => '请重启设备,以便完成系统扩展卸载';
	@override String get requestNeedsUserApproval => '1. 请在[系统设置]-[隐私与安全性]里[允许] Wmimo安装系统扩展\n2. :[系统设置]-[通用]-[登录项与扩展-网络扩展]启用[wmimoServiceSE]\n完成后重新连接';
	@override String get FullDiskAccessPermissionRequired => '请在[系统设置]-[隐私与安全性]-[完全磁盘访问权限]里开启wmimoServiceSE权限后,重新连接';
	@override String get proxy => '代理';
	@override String get theme => '主题';
	@override String get tvMode => 'TV模式';
	@override String get autoUpdate => '自动更新';
	@override String get updateChannel => '自动更新通道';
	@override String get onlineCustomerService => '在线客服';
	@override String get subscriptionChannel => '订阅频道';
	@override String hasNewVersion({required Object p}) => '更新版本 ${p}';
	@override String get autoDownloadPkg => '自动下载更新包';
	@override String get devOptions => '开发者选项';
	@override String get joinUs => '加入我们';
	@override String get about => '关于';
	@override String get name => '名称';
	@override String get version => '版本';
	@override String get notice => '通知';
	@override String get sort => '排序';
	@override String get recommended => '推荐';
	@override String innerError({required Object p}) => '内部错误:${p}';
	@override String get share => '分享';
	@override String get importFromClipboard => '从剪贴板导入';
	@override String get exportToClipboard => '导出到剪贴板';
	@override String get server => '服务器';
	@override String get port => '端口';
	@override String get donate => '捐助';
	@override String get setting => '设置';
	@override String get settingCore => '内核设置';
	@override String get settingApp => '应用设置';
	@override String get coreOverwrite => '内核覆写';
	@override String get iCloud => 'iCloud';
	@override String get webdav => 'Webdav';
	@override String get lanSync => '局域网同步';
	@override String get lanSyncNotQuitTips => '同步完成前请勿退出此界面';
	@override String get deviceNoSpace => '磁盘空间不足';
	@override String get hideSystemApp => '隐藏系统应用';
	@override String get hideAppIcon => '隐藏应用图标';
	@override String get openDir => '打开文件目录';
	@override String get type => '类型';
	@override String get fileChoose => '选择文件';
	@override String get filePathCannotEmpty => '文件路径不能为空';
	@override String fileNotExist({required Object p}) => '文件不存在:${p}';
	@override String fileTypeInvalid({required Object p}) => '无效的文件类型:${p}';
	@override String get uwpExemption => 'UWP网络隔离豁免';
	@override String get getProfile => '获取订阅';
	@override String get buyProfile => '购买订阅';
	@override String get addProfile => '添加订阅';
	@override String get myProfiles => '订阅配置';
	@override String get profileEdit => '编辑订阅配置';
	@override String get profileNeedActive => '请先将本配置设置为当前配置,并开启连接/重新连接';
	@override String get profileDownloadBackupChannel => '启用备用下载通道';
	@override String get profileDownloadBackupChannelTips => 'Wmimo提供的代理下载通道(不存储任何信息)';
	@override String get profileEditReloadAfterProfileUpdate => '配置更新后重新加载';
	@override String get profileRulesAppendApplePush => '附加 Apple 推送通知规则';
	@override String get profileRulesAppendProxyTips => '规则将自动设置为原始配置里[proxy-groups]中的第一个类型为[url-test]或[select]的代理';
	@override String get profileImport => '导入配置文件';
	@override String get profileAddUrlOrContent => '添加订阅链接';
	@override String get profileUrlOrContent => '订阅链接 / 节点内容';
	@override String get profileUrlOrContentHit => '订阅链接或配置内容 [必填]';
	@override String get profileUrlOrContentCannotEmpty => '订阅链接或内容不能为空';
	@override String get overview => '首页';
	@override String get trafficStats => '流量统计';
	@override String get realtimeMonitor => '实时监控';
	@override String get realtimeUpload => '实时上传';
	@override String get realtimeDownload => '实时下载';
	@override String get sessionUpload => '本次上传';
	@override String get sessionDownload => '本次下载';
	@override String get planUsage => '套餐用量';
	@override String get memoryUsage => '内存占用';
	@override String get remaining => '剩余';
	@override String get expireTime => '到期时间';
	@override String get tunMode => 'TUN 模式';
	@override String daysAgo({required Object p}) => '${p}天前';
	@override String hoursAgo({required Object p}) => '${p}小时前';
	@override String get lessThanOneHourAgo => '< 1小时前';
	@override String get inUse => '使用中';
	@override String get remoteSubscription => '远程订阅';
	@override String get noTrafficData => '未提供用量统计';
	@override String get localProfile => '本地文件';
	@override String get viewYamlConfig => '查看 YAML 配置';
	@override String get editYamlConfig => '编辑 YAML 配置';
	@override String get copySubscriptionUrl => '复制订阅链接';
	@override String get qrCode => '二维码';
	@override String get deleteProfile => '删除配置';
	@override String get noProfilesYet => '暂无订阅配置';
	@override String get addProfilePrompt => '点击右上角 + 添加订阅链接或导入本地文件';
	@override String get subscriptionUrlCopied => '订阅链接已复制到剪贴板';
	@override String autoGroupTip({required Object group, required Object type}) => '「${group}」属于 ${type} 自动策略组，由系统按延迟/可用性自动优选节点。如需自选节点，请在「节点选择」等手动策略组中切换。';
	@override String switchNodeFailed({required Object p}) => '切换节点失败: ${p}';
	@override String nodeSelected({required Object p}) => '已选择节点: ${p}';
	@override String get startingCoreAndTesting => '正在启动代理内核并测速...';
	@override String chartMinutes({required Object p}) => '${p} 分钟';
	@override String get chartUpload => '上传';
	@override String get chartDownload => '下载';
	@override String get author => '作者';
	@override String get githubRepo => '开源代码仓库';
	@override String get openSourceLicense => '开源许可证';
	@override String get submitFeedback => '提交反馈与建议';
	@override String get copiedToClipboard => '已复制到剪贴板';
	@override String get autoScrollEnabled => '已开启自动滚动';
	@override String get autoScrollDisabled => '已关闭自动滚动';
	@override String get pauseLogs => '暂停实时日志';
	@override String get resumeLogs => '恢复实时日志';
	@override String get scrollToLatest => '滚至最新';
	@override String get scrollToBottom => '滚至底部';
	@override String newLogsCount({required Object p}) => '(${p} 条新日志)';
	@override String get copiedLogContent => '已复制日志内容';
	@override String get copyLog => '复制日志';
	@override String get noLogsPrompt => '暂无日志，启动代理后将实时捕获核心日志';
	@override String get searchLogsHint => ' (IP, 域名, 规则, 错误...)';
	@override String get offlinePreviewPrompt => '离线配置预览中，开启代理后可进行分流与节点测速';
	@override String get manualSelect => '手动选择';
	@override String get autoSelect => '自动选择';
	@override String get speedTestGroup => '策略组测速';
	@override String get pause => '暂停';
	@override String get resume => '恢复';
	@override String get ipInfo => 'IP 信息';
	@override String get ipFetching => '正在获取 IP 信息...';
	@override String get ipCopied => 'IP 地址已复制到剪贴板';
	@override String get ipLocation => '位置';
	@override String get ipIsp => '服务商';
	@override String get ipTapToFetch => '点击获取 IP 信息';
	@override String get ipProxy => '代理出口';
	@override String get ipDirect => '本地直连';
	@override String get ipAsn => '自治系统';
	@override String get ipOrg => '归属组织';
	@override String get ipTimezone => '时区';
	@override String get ipCoordinates => '坐标';
	@override String get ipMoreDetails => '更多详情';
	@override String get ipLessDetails => '收起详情';
	@override String get collapseAll => '折叠所有代理组';
	@override String get expandAll => '展开所有代理组';
	@override String get donateTitle => '支持 Wmimo';
	@override String get donateThankYou => 'Wmimo 保持免费与开源。如果它让你的网络体验更顺畅，欢迎赞助支持项目的持续维护与迭代。';
	@override String get tokenCurrency => '币种';
	@override String get networkChain => '网络';
	@override String get depositAddress => 'APTOS 收款地址';
	@override String get clickToCopy => '点击复制';
	@override String get copyAddressBtn => '复制收款地址';
	@override String get donateAddressCopied => '收款地址已复制，感谢支持';
	@override String get donateTip => '转账前请务必确认网络为 APTOS，支持 Bybit 及任意 Aptos 兼容钱包扫码或复制转账。';
	@override String get qrcodeParsing => '正在解析...';
	@override String get qrcodeNotFound => '未识别到二维码';
	@override String get qrcodeSupportHint => '支持解析各类订阅、节点及配置二维码图片';
	@override String get qrcodeCameraHint => '将二维码放入框内即可自动扫描';
	@override String get flashlight => '闪光灯';
	@override String get screenshotDesc => '截取屏幕';
	@override String get fromImageDesc => '本地文件';
	@override String get fromClipboardDesc => '读取链接';
	@override String get errorPrompt => '错误提示';
	@override String get copied => '已复制';
	@override String get sortAndFilterNodes => '节点排序与筛选';
	@override String get sortOptions => '排序方式';
	@override String get sortDefault => '默认排序';
	@override String get sortLatency => '延迟排序';
	@override String get sortName => '按名称 A-Z';
	@override String get sortRegion => '按地区分组';
	@override String get filterOptions => '筛选选项';
	@override String portableUpdateTip({required Object version}) => '检测到当前为免安装便携模式：\n便携版本暂不支持应用内覆盖更新，请前往官网或仓库下载最新免安装压缩包覆盖解压。\n\n最新版本: v${version}';
	@override String get portableModeTipTitle => '便携模式提示';
	@override String get noNodesToSpeedTest => '无可用节点，无需测速';
	@override String alreadyLatestVersion({required Object version}) => '已是最新版本 (v${version})';
	@override String get checkUpdateFailed => '检查更新失败，请检查网络连接';
	@override String get hideTimeoutNodes => '隐藏超时与不可用节点';
	@override String get hideTimeoutNodesDesc => '自动过滤测速失败或连接超时的节点';
	@override String get speedtestScenario => '当前测速目标场景';
	@override String get speedtestScenarioSwitch => '测速目标场景切换';
	@override String get speedtestScenarioDesc => '选择不同服务测试节点的真实可用性与连通延迟';
	@override String get speedtestAllNodes => '全量极速测速';
	@override String get retestTimeoutNodes => '仅重测超时节点';
	@override String switchedTargetScenario({required Object target}) => '已切换测速目标场景: ${target}';
	@override String get notTested => '未测速';
	@override String get timeoutOrFailed => '超时 / 无法连接';
	@override String get identifiedRegion => '识别地区';
	@override String get nodeProtocol => '节点协议';
	@override String get currentLatency => '当前延迟';
	@override String get testScenario => '测速场景';
	@override String get belongsToGroup => '所属分组';
	@override String get copyNodeName => '复制名称';
	@override String get nodeNameCopied => '已复制节点名称';
	@override String get testSingleNode => '单独测速';
	@override String get selectThisNode => '选择此节点';
	@override String get allNodesNormal => '所有节点均正常可用，无需重测';
	@override String get customUrlPrompt => '自定义 URL (如 http://...)';
	@override String get customTarget => '自定义目标';
	@override String get downloadFailedTip => '下载更新安装包失败，请检查网络或点击下方前往网页下载。';
	@override String discoveredNewVersion({required Object version}) => '发现新版本: v${version}';
	@override String get preparingUpdate => '正在准备启动更新...';
	@override String get downloadingPackage => '安装包正在下载中，请稍候...';
	@override String get downloadUpdateNow => '立即下载更新';
	@override String get downloadFromWeb => '前往网页下载安装包';
	@override String get switchSource => '切换源';
	@override String get serverSwitch => '测速服务器切换';
	@override String get autoDetectBest => '自动探测最优';
	@override String get serverSwitchDesc => '选择不同的测速 CDN 源或自定义节点进行多链路测速';
	@override String autoSelectedBest({required Object server, required Object ping}) => '已自动选择最优测速源: ${server} (${ping} ms)';
	@override String get networkGradeTitle => '网络体质综合评分';
	@override String get copyReport => '复制战报';
	@override String get reportCopied => '战报已复制到剪贴板，可直接粘贴分享';
	@override String get gamingExperience => '电竞体验';
	@override String get streamingExperience => '超清流媒体';
	@override String get meetingExperience => '远程视讯';
	@override String get customSpeedtestUrl => '自定义测速下载 URL (https://...)';
	@override String get customSpeedtestSource => '自定义测速源';
	@override String get userSpecifiedUrl => '用户指定 URL';
	@override String cannotBeEmpty({required Object item}) => '${item}不能为空';
	@override String alreadyExists({required Object item}) => '${item}已存在';
	@override String installFailedWithCode({required Object installer, required Object code}) => '安装 ${installer} 失败，错误码: ${code}';
	@override String get resetSystemProxy => '修复网络 / 重置系统代理';
	@override String get resetSystemProxyDesc => '清理残留系统代理设置并刷新网络，解决异常退出后无法上网问题';
	@override String get resetSystemProxySuccess => '系统代理已清理并重置，网络已恢复正常';
	@override String get networkDiagnostics => '网络链路体检与智能诊断';
	@override String get networkDiagnosticsDesc => '一键逐步诊断网卡、DNS、内核端口与代理健康状态并智能自愈';
	@override String get sortLatencyDesc => '延迟由高到低';
	@override String get sortNameDesc => '名称 Z-A';
	@override String get sortMultiplier => '倍率由低到高';
	@override String get uwpLoopback => 'UWP 回环代理免除工具';
	@override String get uwpLoopbackDesc => '一键放行应用商店、Xbox、Minecraft 等 UWP 应用走本地代理';
	@override String get uwpExemptAllCommon => '一键放行常用应用';
	@override String get uwpApplySuccess => 'UWP 回环代理免除规则已生效';
	@override String get common => '常用';
	@override String get exempted => '已放行';
	@override String get notExempted => '未放行';
	@override String get deselectAll => '全不选';
	@override String get userApps => '用户应用';
	@override String get systemApps => '系统应用';
	@override String get selectedOnly => '已选中';
	@override String get proxySelectedMode => '仅代理选中的应用';
	@override String get proxySelectedModeDesc => '已选应用走代理，其余应用直连';
	@override String get bypassSelectedMode => '绕过选中的应用';
	@override String get bypassSelectedModeDesc => '已选应用直连，其余应用走代理';
	@override String get invertSelection => '反选';
	@override String get all => '全部';
	@override String get showAppIcon => '显示应用图标';
	@override String get proxySelection => '节点选择';
	@override String get regionHk => '🇭🇰 香港节点';
	@override String get regionJp => '🇯🇵 日本节点';
	@override String get regionSg => '🇸🇬 新加坡节点';
	@override String get regionTw => '🇹🇼 台湾节点';
	@override String get regionUs => '🇺🇸 美国节点';
	@override String get regionKr => '🇰🇷 韩国节点';
	@override String get macMoveToApplications => '请先将 Wmimo 拖入【应用程序】(Applications) 文件夹后再打开运行';
	@override String get notifCurrentNode => '当前节点';
	@override String get notifMode => '运行模式';
	@override String get notifPort => '端口';
	@override String get notifProfile => '配置订阅';
	@override String get notifDisconnect => '断开连接';
	@override String get notifSwitchNode => '切换节点';
	@override String get notifVpnConnected => 'VPN 代理已连接';
	@override String get connectionDetails => '连接详情';
	@override String get sourceAddress => '源地址';
	@override String get destinationAddress => '目标地址';
	@override String get host => '域名';
	@override String get process => '关联进程';
	@override String get processPath => '进程完整路径';
	@override String get proxyChain => '代理链路';
	@override String get networkProtocol => '传输协议';
	@override String get trafficUpload => '上传流量';
	@override String get trafficDownload => '下载流量';
	@override String get connectionDuration => '持续时间';
	@override String get connectionStart => '发起时间';
	@override String get copyHost => '复制域名';
	@override String get copyAllDetails => '复制全部信息';
	@override String get closeThisConnection => '断开此连接';
	@override String get sortByDownload => '按下载流量';
	@override String get sortByUpload => '按上传流量';
	@override String get sortBySpeed => '按实时速率';
	@override String get sortByDuration => '按连接时长';
	@override String get sortByHost => '按目标域名';
	@override String get realtimeSpeed => '实时速率';
	@override String get totalUpload => '上传总量';
	@override String get totalDownload => '下载总量';
	@override String get activeConnections => '活跃连接';
	@override String get openInFolder => '在文件夹中显示';
	@override String get openProfilesDir => '打开配置目录';
	@override String get profilePatches => '配置覆写';
	@override String nodeCount({required Object p}) => '${p} 个节点';
	@override String get copyFilePath => '复制文件路径';
	@override String get duplicateProfile => '创建副本';
	@override String get useThisProfile => '使用此配置';
	@override String get websiteTest => '网站测试';
	@override String get testAll => '测试全部';
	@override String get addTestWebsite => '添加测试网站';
	@override String get websiteName => '网站名称';
	@override String get websiteUrl => '测试 URL';
	@override String get websiteNameHint => '网站名称 (如: Cloudflare)';
	@override String get websiteInputEmpty => '请输入网站名称与 URL';
	@override String get autoRefresh => '自动刷新';
	@override String get currentProfile => '当前配置';
	@override String get quickActions => '快捷工具';
	@override String get fastest => '最低延迟';
	@override String get hideTimeout => '隐藏超时';
	@override String get filteredTimeout => '已过滤超时';
	@override String get tunDeviceCreateFailed => 'TUN 虚拟网卡创建失败';
	@override String get test => '测试';
	@override String get addWebsite => '添加网站';
	@override String get maxWebsitesReached => '最多支持添加 6 个测试网站';
	@override String get sideBySideLayout => '并列排版';
	@override String get sideBySideLayoutTips => '开启后首页卡片与订阅列表在宽屏下采用并列排版，关闭则保持单列垂直排版';
	@override String get uiAnimations => '界面动画';
	@override String get uiAnimationsTips => '开启后提供平滑的页面切换、状态指示与卡片折叠过渡动画';
	@override String get homeCardsManage => '首页卡片管理';
	@override String get homeCardsManageTips => '自定义首页显示的卡片模块与显隐状态';
	@override String get cardTrafficChart => '流量统计图表';
	@override String get cardWebsiteTest => '网站连通测试';
	@override String get cardIpInfo => 'IP 与出口信息';
	@override String get cardSubscription => '套餐与到期信息';
	@override String get cardQuickActions => '快捷工具入口';
	@override String get resetDefaultCards => '恢复默认';
	@override String get collapseAllCards => '全部折叠';
	@override String get expandAllCards => '全部展开';
	@override String get sectionGeneral => '常规与内核';
	@override String get sectionRoutingTools => '规则、链式与诊断';
	@override String get sectionData => '数据与同步';
	@override String get sectionSupport => '帮助与关于';
	@override String get sectionAppearance => '外观与交互';
	@override String get sectionNetworkSub => '测速与订阅请求';
	@override String get sectionDesktop => '桌面端集成（启动、托盘与系统代理）';
	@override String get sectionMobile => '移动端后台保活与系统权限';
	@override String get sectionLaunchConnect => '启动与连接';
	@override String get sectionUpdates => '版本更新';
	@override String get sectionReset => '恢复默认';
	@override String get sectionCoreBasic => '基础监听与鉴权';
	@override String get sectionCoreRouting => '路由、TUN 与局域网接入';
	@override String get sectionCoreRules => '规则模板与配置覆写';
	@override String get sectionCoreProtocol => '传输连接与协议';
	@override String get sectionCoreServices => '内置核心组件';
	@override String get batteryOptimization => '后台电池优化豁免（防杀后台）';
	@override String get batteryOptimizationExempted => '已豁免限制';
	@override String get batteryOptimizationRestricted => '未豁免（点击授权）';
	@override String get appPermissionsSettings => '系统应用权限设置';
	@override String get previewFinalConfig => '预览最终生成的内核配置';
	@override String filterCategory({required Object p}) => '仅看 ${p}';
	@override String get directModeBannerTip => '当前为「直连」模式，所有流量直接连接，不经过下方代理节点';
	@override String get iconUrlOptional => '图标地址 (留空自动获取 Favicon)';
	@override String get schemeConnectConfirm => '外部请求连接代理，是否允许？';
	@override String get schemeDisconnectConfirm => '外部请求断开代理，是否允许？';
	@override String get schemeReconnectConfirm => '外部请求重新连接代理，是否允许？';
	@override String get tvModeTips => '专为 Android TV 与遥控器优化：方向键防卡焦点、确认键弹窗输入及高对比度焦点边框';
	@override String get tapQrToEnlarge => '点击二维码放大预览';
	@override String get keepVpnOnTaskRemoved => '移除后台任务时保持连接';
	@override String get keepVpnOnTaskRemovedTips => '从最近任务划掉卡片后继续保持代理连接，可在系统通知栏点击“断开”关闭';
	@override String get tunMtuTips => '建议 1280-1500（默认 1500），最高支持 9000 巨型帧；修改后需重连 TUN';
	@override String get mergeProfiles => '合并多订阅';
	@override String get mergeProfilesDesc => '将多个订阅的节点聚合成一个配置，支持同屏筛选与策略组分流';
	@override String get mergeProfilesBadge => '聚合';
	@override String get mergeSelectSources => '选择订阅源（至少 2 个）';
	@override String get mergeMinTwoError => '请至少选择 2 个源订阅配置';
	@override String get mergeRuleSource => '分流规则来源';
	@override String get mergeRuleDefault => '内置默认规则';
	@override String get loadBalanceStrategy => '负载均衡策略';
	@override String get loadBalanceRoundRobin => '轮询切换 (round-robin)';
	@override String get loadBalanceConsistentHash => '一致性哈希 (consistent-hashing)';
	@override String get loadBalanceRoundRobinTip => '按顺序在可用节点间轮流分发请求；一致性哈希会使同一域名固定走同一节点';
	@override String get allSources => '全部订阅';
}

// Path: permission
class Translations$permission$zh_CN implements Translations$permission$en {
	Translations$permission$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get camera => '摄像头';
	@override String get screen => '屏幕录制';
	@override String get appQuery => '获取应用列表';
	@override String request({required Object p}) => '开启[${p}]权限';
	@override String requestNeed({required Object p}) => '请开启[${p}]权限';
}

// Path: tls
class Translations$tls$zh_CN implements Translations$tls$en {
	Translations$tls$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get insecure => '跳过证书验证';
	@override String get certificate => '证书';
	@override String get privateKey => '私钥';
	@override String get customTrustCert => '自定义证书';
}

// Path: tun
class Translations$tun$zh_CN implements Translations$tun$en {
	Translations$tun$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get stack => '网络栈';
	@override String get stackGvisor => 'gVisor';
	@override String get stackGvisorDesc => '用户空间网络栈，稳定性与兼容性极佳';
	@override String get stackSystem => 'System';
	@override String get stackSystemDesc => '使用系统原生网络栈，性能高但依赖系统实现';
	@override String get stackMixed => 'Mixed';
	@override String get stackMixedDesc => '混合网络栈模式，兼顾性能与兼容性';
	@override String get stackMips => 'MIPS (Mihomo IP Stack)';
	@override String get stackMipsDesc => 'Mihomo 自研高性能 IP 网络栈，高吞吐低延迟';
	@override String get inet4Address => 'IPv4地址段';
	@override String get inet6Address => 'IPv6地址段';
	@override String get dnsHijack => 'DNS劫持';
	@override String get strictRoute => '严格路由';
	@override String get tunDefaultRoute => '默认路由';
	@override String get icmpForward => 'ICMP 转发';
	@override String get allowBypass => '允许应用绕过VPN';
	@override String get appendHttpProxy => '附加HTTP代理到VPN';
	@override String get bypassHttpProxyDomain => '允许绕过HTTP代理的域名';
}

// Path: dns
class Translations$dns$zh_CN implements Translations$dns$en {
	Translations$dns$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get listen => '监听地址';
	@override String get fakeIp => 'fake-ip';
	@override String get fallback => 'Fallback';
	@override String get preferH3 => 'DoH H3优先';
	@override String get useHosts => '使用Hosts';
	@override String get useSystemHosts => '使用系统Hosts';
	@override String get enhancedMode => '增强模式';
	@override String get fakeIPFilterMode => '${_root.dns.fakeIp} 过滤模式';
	@override String get fakeIPFilter => '${_root.dns.fakeIp} 过滤';
	@override String get respectRules => '遵守[rules]规则';
	@override String get nameServer => '域名解析服务器';
	@override String get defaultNameServer => '${_root.meta.byDefault} ${_root.dns.nameServer}';
	@override String get proxyNameServer => '${_root.meta.proxy} ${_root.dns.nameServer}';
	@override String get directNameServer => '${_root.meta.direct} ${_root.dns.nameServer}';
	@override String get fallbackNameServer => '${_root.dns.fallback} ${_root.dns.nameServer}';
	@override String get fallbackGeoIp => '${_root.dns.fallback} GeoIp';
	@override String get fallbackGeoIpCode => '${_root.dns.fallback} GeoIp 代码';
	@override String get flushCache => '清空 DNS 缓存';
	@override String get flushCacheSuccess => 'DNS 与 Fake-IP 缓存已成功清空';
	@override String get presets => '快速预设方案';
	@override String get presetSpeed => '国内极速双栈';
	@override String get presetSpeedDesc => '阿里 DoH3 + 腾讯 DoH，国内直连秒开，国外智能分流';
	@override String get presetSecure => '安全防污染模式';
	@override String get presetSecureDesc => 'Cloudflare DoH3 + Google DoH，杜绝劫持与审查';
	@override String get presetAdGuard => '广告拦截与纯净模式';
	@override String get presetAdGuardDesc => 'AdGuard DoQ + 阿里 DoH，深度净化网络请求与隐私追踪';
	@override String get overwriteDesc => '覆盖机场配置文件中的 DNS 设置';
	@override String get enableDesc => '启用自定义 DNS 解析器';
	@override String get resetFakeIpFilter => '恢复推荐过滤';
	@override String get resetFakeIpFilterConfirm => '确定恢复默认的 Fake-IP 过滤白名单列表吗？';
	@override String get dnsTester => 'DNS 实时解析诊断';
	@override String get testQuery => '测试解析';
	@override String get fakeIpDetected => '命中 Fake-IP';
	@override String get realIpDetected => '真实公网 IP';
	@override String get addServer => '添加 DNS 服务器';
	@override String get geoAssetsTitle => 'GEO 离线数据库';
	@override String get geoAssetsDesc => '管理 GeoSite 域名分流库、GeoIP 与 ASN 地理信息库';
	@override String get cdnSource => '下载加速镜像源';
	@override String get updateAll => '全部更新';
	@override String get updateSuccess => '更新成功';
	@override String get updateFailed => '更新失败';
	@override String get addPresetServer => '添加预设 DNS';
	@override String manageFakeIpFilter({required Object p}) => '管理过滤列表 (${p})';
	@override String fakeIpFilterDesc({required Object p}) => '${p} 条域名规则绕过 Fake-IP 解析，以避免网络隔离问题。';
	@override String get geoInstalled => '已安装';
	@override String get geoNotInstalled => '未安装';
	@override String get geoNeverUpdated => '从未更新';
	@override String get geoDownloading => '正在下载...';
	@override String geoIntervalHours({required Object p}) => '${p}小时';
	@override String geoIntervalDays({required Object p}) => '${p}天';
	@override String get cdnJsdelivrName => 'jsDelivr 全球加速 CDN（推荐）';
	@override String get cdnJsdelivrDesc => 'Cloudflare 边缘节点加速，适合中国大陆与亚太网络直连下载';
	@override String get cdnFastgitName => 'GitHub 高速镜像源（国内直连）';
	@override String get cdnFastgitDesc => '针对 GitHub Releases 的反向代理镜像，免代理直连下载';
	@override String get cdnGithubName => 'GitHub 官方源（MetaCubeX）';
	@override String get cdnGithubDesc => 'MetaCubeX 官方发布仓库，需具备国际网络或开启代理';
	@override String get assetGeositeName => 'GeoSite 域名分流数据库';
	@override String get assetGeositeDesc => '提供 GEOSITE 域名分类与国内外站点精准分流映射';
	@override String get assetGeoipName => 'GeoIP 路由分流数据库';
	@override String get assetGeoipDesc => '提供 GEOIP 规则匹配所需的全球 IP 地址段归属数据';
	@override String get assetCountryName => 'GeoLite2 国家地理位置库 (MMDB)';
	@override String get assetCountryDesc => 'Mihomo 核心内置 DNS 防污染与目标 IP 国家快速查询必用库';
	@override String get assetAsnName => 'GeoLite2 ASN 自治系统数据库';
	@override String get assetAsnDesc => '识别目标 IP 所属运营商与自治系统号（支持 IP-ASN 分流规则）';
}

// Path: sniffer
class Translations$sniffer$zh_CN implements Translations$sniffer$en {
	Translations$sniffer$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get overrideDest => '覆盖';
}

// Path: profilePatchMode
class Translations$profilePatchMode$zh_CN implements Translations$profilePatchMode$en {
	Translations$profilePatchMode$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get currentSelected => '当前选择';
	@override String get overwrite => '内置-覆写';
	@override String get noOverwrite => '内置-不覆写';
}

// Path: hotkeys
class Translations$hotkeys$zh_CN implements Translations$hotkeys$en {
	Translations$hotkeys$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '快捷键设置';
	@override String get enableGlobal => '启用全局快捷键';
	@override String get enableGlobalTip => '在后台或非激活状态下也可响应快捷键';
	@override String get shortcutsList => '快捷键列表';
	@override String get shortcutsDesc => '配置系统级全局快捷键及开关';
	@override String get toggleWindow => '显示 / 隐藏主窗口';
	@override String get toggleWindowTip => '在桌面与系统托盘之间快速显隐';
	@override String get toggleProxy => '连接 / 断开代理';
	@override String get toggleProxyTip => '一键切换核心代理网络连接状态';
	@override String get toggleSystemProxy => '开启 / 关闭系统代理';
	@override String get toggleSystemProxyTip => '快速开关系统网络代理设置';
	@override String get cycleMode => '循环切换分流模式';
	@override String get cycleModeTip => '按序轮转：规则 ➔ 全局 ➔ 直连';
	@override String get resetDefault => '恢复默认设置';
	@override String get toggleTun => '切换 TUN 模式';
	@override String get toggleTunTip => '快速开启或关闭虚拟网卡全局接管';
	@override String get pressShortcut => '请按下组合键…';
	@override String get recordHint => '点击键帽可自定义录制，按 Esc 取消，按 Backspace 清空';
	@override String get unbound => '未设置';
	@override String conflictTip({required Object action}) => '快捷键与「${action}」冲突';
	@override String get modifierRequired => '请至少包含一个修饰键（Ctrl / Alt / Shift / ⌘）';
	@override String get registerFailed => '注册失败，可能已被占用';
	@override String get clearShortcut => '清除快捷键';
}

// Path: chain_proxy
class Translations$chain_proxy$zh_CN implements Translations$chain_proxy$en {
	Translations$chain_proxy$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get title => '链式代理';
	@override String get desc => '通过 dialer-proxy 将 2 跳及以上节点级联转发（前置入口 ➔ 中转 ➔ 落地出口），兼顾低延迟与原生 IP 解锁，开启后自动注入主选择策略组。';
	@override String get add => '新建链式代理';
	@override String get edit => '编辑链式代理';
	@override String get delete => '删除';
	@override String get delete_confirm => '确定要删除该链式代理吗？';
	@override String get name => '链式代理名称';
	@override String get name_hint => '例如：香港中转 ➔ 美国家宽';
	@override String get hop1 => '第一跳：前置跳板 (入口)';
	@override String get hop1_select_title => '选择第一跳节点 (前置跳板)';
	@override String get hop1_placeholder => '第一跳节点';
	@override String get hop2 => '第二跳：落地节点 (出口)';
	@override String get hop2_select_title => '选择第二跳节点 (落地出口)';
	@override String get hop2_placeholder => '第二跳节点';
	@override String get select_node => '点击选择节点';
	@override String get preview => '链路拓扑预览';
	@override String get local_device => '我的设备';
	@override String get internet => '目标网站';
	@override String get save_success => '链式代理已保存并同步到策略组';
	@override String get empty_tip => '暂无链式代理，点击上方按钮立即创建';
	@override String get test_latency => '测速';
	@override String get node_missing_warning => '部分节点在当前配置中不存在，已安全跳过注入以防内核报错';
	@override String get name_empty_warning => '请输入链式代理名称';
	@override String get hop1_empty_warning => '请选择前置入口节点';
	@override String get hop2_empty_warning => '请选择落地出口节点';
	@override String get hop_same_warning => '同一链路中不能重复选择相同的节点';
	@override String active_count({required Object active, required Object total}) => '已启用 ${active} / ${total} 条';
	@override String hop_count_badge({required Object count}) => '${count} 跳';
	@override String get hop_entry => '第 1 跳：前置入口';
	@override String hop_transit({required Object index}) => '第 ${index} 跳：中转跳板';
	@override String hop_exit({required Object index}) => '第 ${index} 跳：落地出口';
	@override String get add_transit_hop => '添加中转节点';
	@override String get swap_hops => '互换相邻节点';
	@override String get remove_hop => '移除此跳';
	@override String get reset_name => '按节点自动命名';
	@override String get use_now => '设为当前';
	@override String switched_to_chain({required Object group, required Object name}) => '已在「${group}」中切换至「${name}」';
	@override String get enable_before_use => '请先开启该链式代理后再应用';
	@override String get enable_before_test => '请先开启该链式代理后再测速';
	@override String get hop_duplicate_warning => '同一链式代理中不能重复选择相同节点';
	@override String get hop_group_not_exit_warning => '中转与落地节点必须为具体代理节点，不能使用策略组';
	@override String get picker_entry_hint => '支持选择具体代理节点或策略组作为前置入口';
	@override String get picker_node_only_hint => '中转与落地跳仅支持选择具体代理节点';
	@override String get hops_label => '链路节点编排（支持拖拽调序 / 一键互换）';
	@override String get all_nodes => '全部';
}

// Path: widget
class Translations$widget$zh_CN implements Translations$widget$en {
	Translations$widget$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get statusTitle => '节点状态';
	@override String get statusDesc => '速览连接状态、当前节点延迟并一键开关 VPN';
	@override String get trafficTitle => '实时流量';
	@override String get trafficDesc => '实时查看上传下载速率、本次流量与套餐余量';
	@override String get quickSwitchTitle => '快捷切换';
	@override String get quickSwitchDesc => '桌面一键切换常用代理节点、分流模式与配置订阅';
	@override String get upload => '上传';
	@override String get download => '下载';
	@override String get sessionTotal => '本次流量';
	@override String get quota => '套餐余量';
	@override String get remaining => '剩余';
	@override String get noProfile => '暂无配置';
	@override String get noNodes => '暂无节点';
	@override String get tapToConnect => '点击连接';
	@override String get tapToDisconnect => '点击断开';
	@override String get modeRule => '规则';
	@override String get modeGlobal => '全局';
	@override String get modeDirect => '直连';
	@override String get refresh => '刷新';
	@override String get switchNode => '切换节点';
	@override String get switchProfile => '切换配置';
}

// Path: main.tray
class Translations$main$tray$zh_CN implements Translations$main$tray$en {
	Translations$main$tray$zh_CN.internal(this._root);

	final TranslationsZhCn _root; // ignore: unused_field

	// Translations
	@override String get menuOpen => '显示主窗口';
	@override String get menuExit => '退出';
	@override String get coreDisconnected => '未连接';
	@override String get coreRunning => '已连接';
	@override String get startProxy => '启动连接';
	@override String get stopProxy => '断开连接';
	@override String get restartCore => '重启核心';
	@override String get systemProxyItem => '系统代理';
	@override String get tunModeItem => 'TUN 模式';
	@override String get outboundMode => '代理模式';
	@override String get modeRule => '规则模式';
	@override String get modeGlobal => '全局模式';
	@override String get modeDirect => '直连模式';
	@override String get profilesMenu => '订阅配置';
	@override String get updateAllProfiles => '更新全部订阅';
	@override String get proxyNodes => '代理节点';
	@override String get tools => '实用工具';
	@override String get copyProxyCmd => '复制代理命令';
	@override String get delayTestAll => '全节点测速';
	@override String get openDashboard => '打开控制面板';
	@override String get resetSystemProxy => '修复网络/重置系统代理';
	@override String get copyCmdPowerShell => 'PowerShell 代理命令';
	@override String get copyCmdCmd => 'CMD 代理命令';
	@override String get copyCmdBash => 'Bash/Zsh 代理命令';
}

/// The flat map containing all translations for locale <zh-CN>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsZhCn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'WelcomeLanguageScreen.welcomeTitle' => '欢迎使用 Wmimo',
			'WelcomeLanguageScreen.selectLanguage' => '选择软件语言',
			'WelcomeLanguageScreen.subtitle' => '请选择您的首选语言，您随时可以在设置中更改',
			'WelcomeLanguageScreen.start' => '进入应用',
			'BackupAndSyncWebdavScreen.webdavServerUrl' => '服务器地址',
			'BackupAndSyncWebdavScreen.webdavRequired' => '不能为空',
			'BackupAndSyncWebdavScreen.webdavLoginFailed' => '登录失败:',
			'BackupAndSyncWebdavScreen.webdavListFailed' => '获取文件列表失败:',
			'BackupAndSyncWebdavScreen.noBackupsYet' => '暂无云端备份，点击右上角上传图标立即创建备份',
			'BackupAndSyncWebdavScreen.deleteConfirm' => ({required Object name}) => '确定要永久删除云端备份 [${name}] 吗？',
			'BackupAndSyncWebdavScreen.backupSuccess' => '备份已成功上传',
			'LaunchFailedScreen.invalidProcess' => '应用启动失败[无效的进程名称],请重新安装应用到独立目录',
			'LaunchFailedScreen.invalidProfile' => '应用启动失败[访问配置文件失败],请重新安装应用',
			'LaunchFailedScreen.invalidVersion' => '应用启动失败[无效版本],请重新安装应用',
			'LaunchFailedScreen.systemVersionLow' => '应用启动失败[系统版本过低]',
			'LaunchFailedScreen.invalidInstallPath' => '无效的安装路径,请重新安装到有效路径',
			'PerAppAndroidScreen.title' => '分应用代理',
			'PerAppAndroidScreen.whiteListMode' => '白名单模式',
			'PerAppAndroidScreen.whiteListModeTip' => '启用后:仅代理已勾选的App;未启用:仅代理未勾选的App',
			'PerAppAndroidScreen.manualAddPackage' => '手动添加应用包名',
			'PerAppAndroidScreen.manualAddPackageHint' => '请输入需要代理的应用包名（支持多个，使用空格、逗号或换行分隔，例如：org.telegram.messenger, com.google.android.youtube）：',
			'PerAppAndroidScreen.quickAddPresets' => '快捷添加常用代理应用',
			'PerAppAndroidScreen.saveSelected' => '保存所选',
			'PerAppAndroidScreen.permissionRestrictedTip' => '当前系统限制了读取软件列表。请点击下方【前往系统权限设置页】开启「获取应用列表」，或直接使用免授权的「常用应用预设」一键代理。',
			'PerAppAndroidScreen.openSystemPermission' => '前往系统权限设置页',
			'PerAppAndroidScreen.presetApps' => '快捷添加常用应用 (免授权预设)',
			'PerAppAndroidScreen.requestPermissionPopup' => '尝试一键申请权限 (系统弹窗)',
			'PerAppAndroidScreen.rulesAppliedLive' => '分应用代理规则已平滑生效',
			'PerAppAndroidScreen.rulesChangedBanner' => '分流规则已变更，应用后立即生效',
			'PerAppAndroidScreen.applyNow' => '立即应用',
			'PerAppAndroidScreen.partialPermissionBanner' => '读取应用列表权限受限，当前仅展示部分可见应用',
			'PerAppAndroidScreen.grantPermission' => '去授权',
			'PerAppAndroidScreen.searchHint' => '应用名 / 包名',
			'PerAppAndroidScreen.emptyWhitelistWarning' => '白名单为空时不会代理任何应用，请至少勾选 1 个应用',
			'PerAppAndroidScreen.cleanupInvalidItems' => ({required Object p}) => '清理 ${p} 个失效项',
			'PerAppAndroidScreen.uninstalledBadge' => '已卸载',
			'PerAppAndroidScreen.systemGuideTitle' => '常见系统开启指引',
			'PerAppAndroidScreen.systemGuideBody' => '• 小米 / HyperOS / MIUI：点击下方【前往系统权限设置页】直达安全中心，开启「获取应用列表」权限。\n• 华为 / 荣耀：设置 -> 应用管理 -> Wmimo -> 权限，开启「读取已安装应用列表」。\n• OPPO / vivo：在应用权限中开启「读取应用列表」。\n• 开启权限后切回 Wmimo 即可自动加载，无需重复进入。',
			'PerAppAndroidScreen.configuredAppsCount' => ({required Object p}) => '已配置 ${p} 个分流应用',
			'UserAgreementScreen.privacyFirst' => '用户协议与隐私保护',
			'UserAgreementScreen.subtitle' => '在使用 Wmimo 之前，请仔细阅读并同意以下条款',
			'UserAgreementScreen.agreeAndContinue' => '同意并继续',
			'UserAgreementScreen.disagreeAndExit' => '不同意并退出',
			'UserAgreementScreen.zeroData' => '数据零收集',
			'UserAgreementScreen.localExecution' => '纯本地独立运行',
			'UserAgreementScreen.zeroTelemetry' => '纯净无商业遥测',
			'UserAgreementScreen.loading' => '正在加载用户协议...',
			'UserAgreementScreen.privacySubtitle' => '数据零收集与纯本地执行保护政策',
			'UserAgreementScreen.copied' => '已复制到剪贴板',
			'NetCheckScreen.title' => '网络链路体检与诊断',
			'NetCheckScreen.fullDiagnosticsTab' => '一键链路体检',
			'NetCheckScreen.advancedCheckTab' => '高级单域名排查',
			'NetCheckScreen.startDiagnostics' => '开始全链路体检',
			'NetCheckScreen.reDiagnostics' => '重新体检',
			'NetCheckScreen.diagnosing' => '正在全面诊断链路...',
			'NetCheckScreen.healthScore' => '健康评分',
			'NetCheckScreen.scorePerfect' => '链路极佳',
			'NetCheckScreen.scoreGood' => '基本良好',
			'NetCheckScreen.scoreWarning' => '存在警告',
			'NetCheckScreen.scoreCritical' => '链路受阻',
			'NetCheckScreen.oneClickRepair' => '一键智能自愈',
			'NetCheckScreen.repairSuccess' => '自愈修复成功，网络已恢复正常',
			'NetCheckScreen.repairFailed' => '部分项可能需手动确认',
			'NetCheckScreen.repairing' => '正在执行自愈修复...',
			'NetCheckScreen.issueFound' => ({required Object count}) => '发现 ${count} 处异常',
			'NetCheckScreen.noIssue' => '全项检测正常',
			'NetCheckScreen.details' => '技术详情',
			'NetCheckScreen.copyDetails' => '复制日志',
			'NetCheckScreen.detailsCopied' => '诊断日志已复制到剪贴板',
			'NetCheckScreen.stepPhysical' => '物理网卡与网关',
			'NetCheckScreen.stepDns' => 'DNS 解析与 Fake-IP',
			'NetCheckScreen.stepCore' => '核心服务与端口',
			'NetCheckScreen.stepProxy' => '系统代理配置',
			'NetCheckScreen.stepHandshake' => '公网端到端握手',
			'NetCheckScreen.suggestedAction' => '排障建议',
			'NetCheckScreen.autoRepairAction' => '立即修复',
			'NetCheckScreen.enterDomain' => '请输入域名',
			'NetCheckScreen.checking' => '检测中...',
			'NetCheckScreen.aQueryFailed' => ({required Object p}) => 'A 查询失败: ${p}',
			'NetCheckScreen.aaaaQueryFailed' => ({required Object p}) => 'AAAA 查询失败: ${p}',
			'NetCheckScreen.success' => '成功',
			'NetCheckScreen.failed' => '失败',
			'NetCheckScreen.suspectedPollution' => '疑似被污染',
			'NetCheckScreen.domainLabel' => '域名',
			'NetCheckScreen.checkButton' => '检测',
			'NetCheckScreen.dnsSection' => '1. DNS查询',
			'NetCheckScreen.directHttpSection' => '2. HTTP (经由TUN,请先开启TUN)',
			'NetCheckScreen.proxyHttpSection' => ({required Object p}) => '3. HTTP (经由代理,端口:${p})',
			'NetCheckScreen.tunNotEnabled' => 'TUN 未开启',
			'NetCheckScreen.routeTableSection' => '4. 路由表',
			'NetCheckScreen.stepPhysicalDesc' => '检测物理网卡状态、本机局域网 IP 与本地网关连通性',
			'NetCheckScreen.stepDnsDesc' => '验证本地域名解析链路耗时与内核 DNS 响应状态',
			'NetCheckScreen.stepCoreDesc' => '检测 Mihomo 进程存活状态与 Mixed-Port/API 端口监听',
			'NetCheckScreen.stepProxyDesc' => '验证系统底层代理是否正确对齐并排查残留断网隐患',
			'NetCheckScreen.stepHandshakeDesc' => '通过激活代理节点向全球 CDN 测定实际端到端延迟与可用性',
			'NetCheckScreen.shortStepPhysical' => '网卡',
			'NetCheckScreen.shortStepDns' => 'DNS',
			'NetCheckScreen.shortStepCore' => '内核',
			'NetCheckScreen.shortStepProxy' => '代理',
			'NetCheckScreen.shortStepHandshake' => '公网',
			'NetCheckScreen.valNicNormal' => ({required Object p}) => '网卡连接正常 (${p})',
			'NetCheckScreen.valNicNone' => '未找到可用网络接口',
			'NetCheckScreen.valNicGatewayTimeout' => '局域网 IP 已获取，但外部网关握手超时',
			'NetCheckScreen.valNicError' => '网络接口检查异常',
			'NetCheckScreen.valDnsNormal' => ({required Object p}) => 'DNS 响应正常 (${p})',
			'NetCheckScreen.valDnsEmpty' => 'DNS 查询返回空列表',
			'NetCheckScreen.valDnsTimeout' => 'DNS 查询超时或失败',
			'NetCheckScreen.valCoreNormal' => ({required Object port, required Object mode}) => '核心运行良好 (混合端口: ${port}, 模式: ${mode})',
			'NetCheckScreen.valCoreNotRunning' => '核心服务未运行',
			'NetCheckScreen.valCorePortConflict' => ({required Object p}) => '端口 ${p} 已被外部程序占用',
			'NetCheckScreen.valCoreApiFailed' => '内核进程无响应 (API 端口通讯失败)',
			'NetCheckScreen.valCoreError' => '核心检测异常',
			'NetCheckScreen.valProxyActive' => ({required Object port}) => '系统代理已生效 (127.0.0.1:${port})',
			'NetCheckScreen.valProxyDisabled' => '系统代理未启用（当前走直连/TUN/手动模式）',
			'NetCheckScreen.valProxyZombie' => '检测到残留系统代理（导致断网）',
			'NetCheckScreen.valProxyFailed' => '系统代理未能成功启用',
			'NetCheckScreen.valProxyWarning' => '系统代理状态读取警告',
			'NetCheckScreen.valHandshakeNormal' => ({required Object node, required Object delay}) => '公网握手畅通 (${node} • ${delay} ms)',
			'NetCheckScreen.valHandshakeFailed' => ({required Object node, required Object err}) => '当前节点 [${node}] 握手失败 (${err})',
			'NetCheckScreen.valHandshakeSkipped' => '核心未启动，跳过公网握手测试',
			'NetCheckScreen.valHandshakeError' => '公网握手发生异常',
			'NetCheckScreen.issueNicDisconnected' => '本机网卡未连接到任何网络（网线拔出、Wi-Fi 未连或飞行模式）',
			'NetCheckScreen.suggestNicCheck' => '请检查电脑物理网线连接、Wi-Fi 无线网络或网络适配器状态',
			'NetCheckScreen.suggestNicReset' => '尝试在系统设置中禁用并重新启用网络适配器',
			'NetCheckScreen.issueNicGatewayUnreachable' => '电脑已接入局域网，但无法访问外部基础路由（可能受限于校园网/酒店认证或路由器断网）',
			'NetCheckScreen.suggestNicGateway' => '请检查路由器光纤指示灯，或打开浏览器确认是否需要 Web 登录认证',
			'NetCheckScreen.issueDnsPollution' => '本地域名解析服务未响应，可能存在 DNS 污染或网关劫持',
			'NetCheckScreen.suggestDnsReset' => '建议重置系统 DNS 或在 Wmimo 中启用智能加密 DNS (DoH/DoT)',
			'NetCheckScreen.actionFlushDns' => '刷新系统 DNS 缓存',
			'NetCheckScreen.suggestDnsSlow' => 'DNS 解析耗时偏长，建议开启 Smart Encrypted DNS 加速',
			'NetCheckScreen.issueDnsFailed' => '本地 DNS 解析失败，系统无法将域名转换为 IP 地址',
			'NetCheckScreen.suggestDnsFlush' => '点击一键刷新系统 DNS 缓存，或在 Wmimo 设置中启用加密 DNS',
			'NetCheckScreen.issueCorePortConflict' => '检测到端口冲突！其他代理软件或系统服务正在占用本应用端口',
			'NetCheckScreen.suggestCoreChangePort' => '请完全退出其他代理客户端，或在 Wmimo 设置中修改端口号',
			'NetCheckScreen.actionRestartCore' => '一键重启内核',
			'NetCheckScreen.issueCoreStopped' => 'Wmimo 内核进程当前处于停止状态',
			'NetCheckScreen.suggestCoreStart' => '点击主界面连接开关或点击下方【启动核心】',
			'NetCheckScreen.actionStartCore' => '启动核心进程',
			'NetCheckScreen.issueCoreFrozen' => '内核进程发生僵死或 API Secret 鉴权失配',
			'NetCheckScreen.suggestCoreRestart' => '建议点击【一键重启内核】恢复服务',
			'NetCheckScreen.suggestCoreReinstall' => '尝试重启核心或重装服务驱动',
			'NetCheckScreen.issueProxyZombie' => '残留的系统代理将流量转发到未启动的端口，导致断网',
			'NetCheckScreen.suggestProxyReset' => '点击下方【一键清理并重置系统代理】，即可立即恢复上网',
			'NetCheckScreen.actionResetProxy' => '一键清理并重置代理',
			'NetCheckScreen.issueProxyBlocked' => '系统代理配置未生效，可能被第三方安全软件拦截或权限受限',
			'NetCheckScreen.suggestProxyReapply' => '点击下方按钮尝试重新注册并强制应用系统代理',
			'NetCheckScreen.actionReapplyProxy' => '重新应用系统代理',
			'NetCheckScreen.issueProxyRead' => '读取系统代理设置时产生非致命异常',
			'NetCheckScreen.issueHandshakeBlocked' => '当前选中的代理节点无法连接外部互联网，握手失败或被阻断',
			'NetCheckScreen.suggestHandshakeSwitch' => '该节点可能正在维护或不可达，请切换至其他可用节点',
			'NetCheckScreen.suggestHandshakeSlow' => ({required Object delay}) => '节点延迟稍高 (${delay} ms)，建议测速选择更近的边缘节点',
			'NetCheckScreen.suggestHandshakeCheck' => '检查节点配置或更换测速目标',
			'NetCheckScreen.conclusionPerfect' => '全链路极佳！所有网络节点与代理配置均正常畅通。',
			'NetCheckScreen.conclusionGood' => '链路基本正常，检测到部分非致命延迟或警告，建议查看详情。',
			'NetCheckScreen.conclusionWarning' => '检测到部分网络或代理环节异常，请使用下方【一键修复】恢复。',
			'NetCheckScreen.conclusionCritical' => '严重网络受阻！本地网络未连通或代理内核遭遇阻断。',
			'NetCheckScreen.valProxyTunActive' => ({required Object mode}) => 'TUN 虚拟网卡接管中 (${mode})',
			'NetCheckScreen.fakeIpActive' => ({required Object ip}) => 'Fake-IP 已激活 (${ip})',
			'SpeedTestScreen.title' => '网络测速',
			'SpeedTestScreen.startTest' => '开始测速',
			'SpeedTestScreen.stopTest' => '停止测速',
			'SpeedTestScreen.reTest' => '重新测速',
			'SpeedTestScreen.ready' => '准备就绪',
			'SpeedTestScreen.testingPing' => '正在测试延迟与抖动...',
			'SpeedTestScreen.testingDownload' => '正在测试下载带宽...',
			'SpeedTestScreen.testingUpload' => '正在测试上传带宽...',
			'SpeedTestScreen.completed' => '测速完成',
			'SpeedTestScreen.stopped' => '已停止',
			'SpeedTestScreen.ping' => '延迟',
			'SpeedTestScreen.jitter' => '抖动',
			'SpeedTestScreen.download' => '下载速度',
			'SpeedTestScreen.upload' => '上传速度',
			'SpeedTestScreen.currentProxy' => '当前代理',
			'SpeedTestScreen.directConnection' => '直连模式',
			'SpeedTestScreen.server' => '测速服务器',
			'SpeedTestScreen.serverLocation' => '服务器位置',
			'SpeedTestScreen.realtimeSpeed' => '实时带宽曲线',
			'SpeedTestScreen.peakSpeed' => '峰值速率',
			'SpeedTestScreen.avgSpeed' => '平均速率',
			'SpeedTestScreen.testHistory' => '测速历史',
			'SpeedTestScreen.clearHistory' => '清空历史',
			'SpeedTestScreen.proxyNotRunningTip' => '代理服务尚未启动，请先连接或切换为直连模式',
			'SpeedTestScreen.switchToDirect' => '切至直连',
			'SpeedTestScreen.testFailedNoData' => '测速失败：无法连通当前测速服务器，请检查网络或切换线路',
			'SpeedTestScreen.activeNode' => '当前出口节点',
			'SpeedTestScreen.serverRegionCloudflare' => '全球边缘加速 (Anycast)',
			'SpeedTestScreen.serverRegionFast' => '流媒体专属加速骨干',
			'SpeedTestScreen.serverRegionApple' => '全球高可用边缘节点',
			'SpeedTestScreen.serverRegionCachefly' => '国际骨干 CDN 节点',
			'SpeedTestScreen.gradeS' => 'S 级',
			'SpeedTestScreen.gradeSDesc' => '职业电竞级 / 极速丝滑',
			'SpeedTestScreen.gradeA' => 'A 级',
			'SpeedTestScreen.gradeADesc' => '稳定顺畅 / 主流竞技无压力',
			'SpeedTestScreen.gradeB' => 'B 级',
			'SpeedTestScreen.gradeBDesc' => '略有延迟 / 轻度休闲可用',
			'SpeedTestScreen.gradeC' => 'C 级',
			'SpeedTestScreen.gradeCDesc' => '延迟偏高 / 建议切换优质节点',
			'SpeedTestScreen.stream8k' => '8K 超清',
			'SpeedTestScreen.stream8kDesc' => '极速秒开 / 蓝光无损画质',
			'SpeedTestScreen.stream4k' => '4K 臻彩',
			'SpeedTestScreen.stream4kDesc' => '秒播无阻 / 杜比视界',
			'SpeedTestScreen.stream1080pDesc' => '高清流畅 / 无缝播放',
			'SpeedTestScreen.streamSd' => '标清',
			'SpeedTestScreen.streamSdDesc' => '轻微缓冲 / 适合基础网页',
			'SpeedTestScreen.meetingExcellent' => '极佳',
			'SpeedTestScreen.meetingExcellentDesc' => '高清多方视讯 / 桌面演示无延迟',
			'SpeedTestScreen.meetingGood' => '良好',
			'SpeedTestScreen.meetingGoodDesc' => '日常语音视频清晰连贯',
			'SpeedTestScreen.meetingFair' => '一般',
			'SpeedTestScreen.meetingFairDesc' => '上行较慢 / 建议优先音频',
			'SpeedTestScreen.reportTitle' => 'Wmimo 网络测速战报',
			'SpeedTestScreen.reportTestNode' => '测试节点',
			'SpeedTestScreen.reportModeProxy' => '代理加速',
			'SpeedTestScreen.reportModeDirect' => '本地直连',
			'SpeedTestScreen.reportGaming' => '电竞体验',
			'SpeedTestScreen.reportStreaming' => '超清流媒体',
			'SpeedTestScreen.reportMeeting' => '协同办公',
			'SpeedTestScreen.reportTestTime' => '测速时间',
			'VersionUpdateScreen.versionReady' => ({required Object p}) => '新版本[${p}]已就绪',
			'VersionUpdateScreen.update' => '重启更新',
			'VersionUpdateScreen.cancel' => '暂不更新',
			'VersionUpdateScreen.dpkgNotFoundError' => '当前系统未检测到 dpkg，无法安装 .deb 软件包。\n已清除不兼容的缓存文件，请重新检查更新以获取适用于当前系统的软件包（如 pacman / AppImage）。',
			'loginScreen.login' => '登录',
			'loginScreen.register' => '注册账号',
			'loginScreen.forgotPassword' => '忘记密码',
			'loginScreen.provider' => '服务商(机场)',
			'loginScreen.providerName' => '${_root.loginScreen.provider}编码/别名/URL',
			'loginScreen.providerNameRequired' => '请输入${_root.loginScreen.provider}编码/别名/URL',
			'loginScreen.account' => '账号',
			'loginScreen.accountRequired' => '请输入账号',
			'loginScreen.email' => '邮箱',
			'loginScreen.emailRequired' => '请输入邮箱地址',
			'loginScreen.password' => '密码',
			'loginScreen.passwordRequired' => '请输入密码',
			'loginScreen.validEmailRequired' => '请输入有效的邮箱地址',
			'loginScreen.passwordMinLength' => ({required Object minLength}) => '密码长度至少${minLength}位',
			'loginScreen.unsupportedProvider' => '不支持的${_root.loginScreen.provider}',
			'loginScreen.unsupportedProviderType' => '不支持的${_root.loginScreen.provider}类型',
			'loginScreen.unActivedProvider' => '登录功能未激活',
			'loginScreen.providerLoginSupportRequired' => ({required Object p}) => '编码/别名请找${_root.loginScreen.provider}索要\n${_root.loginScreen.provider}接入请参考:${p}',
			'loginScreen.providerDisclaimer' => '免责声明:${_root.loginScreen.provider}为三方服务,与本App无关',
			'loginScreen.createSessionFailed' => '创建会话失败，请检查服务商或账号密码',
			'main.tray.menuOpen' => '显示主窗口',
			'main.tray.menuExit' => '退出',
			'main.tray.coreDisconnected' => '未连接',
			'main.tray.coreRunning' => '已连接',
			'main.tray.startProxy' => '启动连接',
			'main.tray.stopProxy' => '断开连接',
			'main.tray.restartCore' => '重启核心',
			'main.tray.systemProxyItem' => '系统代理',
			'main.tray.tunModeItem' => 'TUN 模式',
			'main.tray.outboundMode' => '代理模式',
			'main.tray.modeRule' => '规则模式',
			'main.tray.modeGlobal' => '全局模式',
			'main.tray.modeDirect' => '直连模式',
			'main.tray.profilesMenu' => '订阅配置',
			'main.tray.updateAllProfiles' => '更新全部订阅',
			'main.tray.proxyNodes' => '代理节点',
			'main.tray.tools' => '实用工具',
			'main.tray.copyProxyCmd' => '复制代理命令',
			'main.tray.delayTestAll' => '全节点测速',
			'main.tray.openDashboard' => '打开控制面板',
			'main.tray.resetSystemProxy' => '修复网络/重置系统代理',
			'main.tray.copyCmdPowerShell' => 'PowerShell 代理命令',
			'main.tray.copyCmdCmd' => 'CMD 代理命令',
			'main.tray.copyCmdBash' => 'Bash/Zsh 代理命令',
			'meta.enable' => '启用',
			'meta.disable' => '禁用',
			'meta.open' => '打开',
			'meta.close' => '关闭',
			'meta.quit' => '退出',
			'meta.add' => '添加',
			'meta.addSuccess' => '添加成功',
			'meta.addFailed' => ({required Object p}) => '添加失败:${p}',
			'meta.remove' => '删除',
			'meta.removeConfirm' => '确认删除?',
			'meta.edit' => '编辑',
			'meta.view' => '查看',
			'meta.remark' => '备注',
			'meta.byDefault' => '默认',
			'meta.editRemark' => '修改备注',
			'meta.more' => '更多',
			'meta.tips' => '提示',
			'meta.selectAll' => '全选',
			'meta.copy' => '复制',
			'meta.paste' => '粘贴',
			'meta.cut' => '剪切',
			'meta.save' => '保存',
			'meta.ok' => '确定',
			'meta.cancel' => '取消',
			'meta.faq' => '常见问题',
			'meta.doc' => '文档',
			'meta.htmlTools' => 'HTML工具集',
			'meta.download' => '下载',
			'meta.loading' => '加载中...',
			'meta.days' => '天',
			'meta.hours' => '时',
			'meta.minutes' => '分',
			'meta.seconds' => '秒',
			'meta.milliseconds' => '毫秒',
			'meta.protocol' => '协议',
			'meta.search' => '搜索',
			'meta.custom' => '自定义',
			'meta.connect' => '连接',
			'meta.disconnect' => '断开',
			'meta.connected' => '已连接',
			'meta.disconnected' => '未连接',
			'meta.connecting' => '连接中',
			'meta.connectTimeout' => '连接超时',
			'meta.timeout' => '超时',
			'meta.timeoutDuration' => '超时时长',
			'meta.latency' => '延迟',
			'meta.latencyTest' => '延迟测速',
			'meta.networkCheck' => '网络检测',
			'meta.speedTest' => '网络测速',
			'meta.language' => '语言',
			'meta.next' => '下一步',
			'meta.done' => '完成',
			'meta.apply' => '应用',
			'meta.refresh' => '刷新',
			'meta.retry' => '是否重试?',
			'meta.update' => '更新',
			'meta.updateInterval' => '更新时间间隔',
			'meta.updateInterval5mTips' => '最小:5m',
			'meta.updateIntervalPreferByProfile' => '优先使用服务商(机场)设置',
			'meta.updateFailed' => ({required Object p}) => '更新失败:${p}',
			'meta.none' => '无',
			'meta.reset' => '重置',
			'meta.resetConfirm' => '确定重置所有应用设置吗？',
			'meta.resetSuccess' => '应用设置已重置为默认值',
			'meta.resetCoreConfirm' => '确定重置内核设置与覆写配置吗？',
			'meta.resetCoreSuccess' => '内核设置已重置为默认值',
			'meta.authentication' => '授权',
			'meta.submit' => '提交',
			'meta.user' => '用户',
			'meta.account' => '账号',
			'meta.password' => '密码',
			'meta.decryptPassword' => '解密密码',
			'meta.required' => '必填',
			'meta.go' => '继续',
			'meta.sudoPassword' => 'sudo 密码(TUN模式需要)',
			'meta.other' => '其他',
			'meta.dns' => 'DNS',
			'meta.url' => 'URL',
			'meta.urlInvalid' => 'URL无效',
			'meta.urlCannotEmpty' => 'URL不能为空',
			'meta.urlTooLong' => 'URL过长(>8182)',
			'meta.copyUrl' => '复制链接',
			'meta.openUrl' => '打开链接',
			'meta.shareUrl' => '分享链接',
			'meta.coreSettingTips' => '注意:修改配置后,需要重新连接才会生效',
			'meta.overwrite' => '覆写',
			'meta.overwriteCustom' => '自定义覆写',
			'meta.overwriteAppend' => '追加覆写',
			'meta.overwriteTips' => '原始配置<-自定义覆写<-App覆写',
			'meta.noOverwrite' => '不覆写',
			'meta.overwriteSettings' => '覆写设置',
			'meta.diversionTemplates' => '分流模板',
			'meta.ruleProviders' => '规则集 (RuleSet)',
			'meta.ruleTemplates' => '规则模板',
			'meta.proxyGroupsTemplates' => '策略组模板',
			'meta.proxyGroups' => '策略组',
			'meta.proxyNodeList' => '代理节点列表',
			'meta.proxyNodeFailure' => ({required Object p}) => '下列代理节点已失效,已自动移除:${p}',
			'meta.externalController' => '外部控制',
			'meta.secret' => 'Secret',
			'meta.tcpConcurrent' => 'TCP并发握手',
			'meta.globalClientFingerprint' => 'TLS全局指纹',
			'meta.allowLanAccess' => '局域网设备接入',
			'meta.mixedPort' => '混合代理端口',
			'meta.logLevel' => '日志等级',
			'meta.findProcessMode' => '进程匹配模式',
			'meta.tcpkeepAliveInterval' => 'TCP保活时间间隔',
			'meta.delayTestUrl' => '延迟测试URL',
			'meta.delayTestTimeout' => '延迟测试超时(ms)',
			'meta.tun' => 'TUN',
			'meta.ntp' => 'NTP',
			'meta.tls' => 'TLS',
			'meta.geo' => 'GEO',
			'meta.geoDownloadByProxy' => '使用代理下载Geo RuleSet',
			'meta.geoRulesetTips' => 'Geosite/Geoip 会被转换成 对应的RuleSet',
			'meta.asnNotSupportInIosTips' => '由于iOS系统内存限制,IP-ASN及SRC-IP-ASN规则在iOS上将被忽略',
			'meta.sniffer' => '嗅探',
			'meta.userAgent' => 'UserAgent',
			'meta.launchAtStartup' => '开机启动',
			'meta.launchAtStartupRunAsAdmin' => '请以管理员身份重新启动Wmimo',
			'meta.launchAtStartupMacTips' => '将写入用户登录代理 (~/Library/LaunchAgents)。在 macOS 13 及以上系统中，如未生效请前往「系统设置 → 通用 → 登录项」允许 Wmimo。',
			'meta.launchAtStartupLinuxTips' => '将写入 XDG 自启动项 (~/.config/autostart)。若使用 AppImage，请将其保存在固定路径后再开启。',
			'meta.launchAtStartupOpenSystemSettings' => '管理自启动配置',
			'meta.launchAtStartupMacTranslocationError' => '当前应用运行于 macOS 临时隔离路径，请先将 Wmimo.app 移动到「应用程序」目录后再开启开机启动。',
			'meta.tunModeRunAsAdmin' => 'TUN模式需要系统管理员权限,请以管理员身份重新启动应用',
			'meta.tunSwitchToSystemProxy' => '是否临时切换为【系统代理模式】继续连接？',
			'meta.tunCreateAdapterFailedAdmin' => 'TUN 虚拟网卡创建失败: Access is denied。\nTUN 模式需要管理员权限，请右键选择【以管理员身份运行】应用，或在主界面/内核设置中关闭 TUN 模式并使用系统代理连接。',
			'meta.portableMode' => '便携模式',
			'meta.portableModeDisableTips' => '如需退出便携模式,请退出[Wmimo]后,手动删除[wmimo.exe]同目录下的[portable]文件夹即可',
			'meta.systemProxy' => '系统代理',
			'meta.autoConnectAfterLaunch' => '启动后自动连接',
			'meta.autoConnectAtBoot' => '系统启动后自动连接',
			'meta.autoConnectAtBootTips' => '需要系统支持,部分系统可能还需要开启[自启动]',
			'meta.hideAfterLaunch' => '启动后隐藏窗口',
			'meta.autoSetSystemProxy' => '连接后自动设置系统代理',
			'meta.bypassSystemProxy' => '允许绕过系统代理的域名',
			'meta.excludeFromRecent' => '从[最近任务]中隐藏',
			'meta.wakeLock' => '唤醒锁',
			'meta.hideVpn' => '隐藏VPN图标',
			'meta.hideVpnTips' => '开启IPv6会导致此功能失效',
			'meta.hideDockIcon' => '隐藏Dock图标',
			'meta.showTrayTraffic' => '托盘上显示流量信息',
			'meta.website' => '官网',
			'meta.homePage' => '主页',
			'meta.rule' => '规则',
			'meta.global' => '全局',
			'meta.direct' => '直连',
			'meta.block' => '拦截',
			'meta.qrcode' => '二维码',
			'meta.qrcodeTooLong' => '文本过长,无法展示',
			'meta.qrcodeShare' => '分享二维码',
			'meta.textToQrcode' => '文本转二维码',
			'meta.qrcodeScan' => '扫描二维码',
			'meta.qrcodeScanResult' => '扫描结果',
			'meta.qrcodeScanFromImage' => '打开二维码图片',
			'meta.qrcodeScanFromClipboard' => '剪贴板识别',
			'meta.qrcodeRecognized' => '二维码识别成功',
			'meta.qrcodeDropHint' => '点击上方按钮截取屏幕或选择图片',
			'meta.confirmImport' => '确认导入',
			'meta.reScan' => '重新扫描',
			'meta.qrcodeScanResultFailed' => '解析图片失败,请确保截图为有效的二维码',
			'meta.qrcodeScanResultEmpty' => '扫描结果为空',
			'meta.screenshot' => '截图',
			'meta.backupAndSync' => '备份与同步',
			'meta.importSuccess' => '导入成功',
			'meta.rewriteConfirm' => '该文件将覆盖本地已有配置,是否继续?',
			'meta.importAndExport' => '导入/导出',
			'meta.import' => '导入',
			'meta.importFromUrl' => '从URL导入',
			'meta.export' => '导出',
			'meta.send' => '发送',
			'meta.receive' => '接收',
			'meta.sendConfirm' => '确认发送?',
			'meta.continueConnectConfirm' => '是否继续连接?',
			'meta.termOfUse' => '使用条款',
			'meta.privacyPolicy' => '隐私政策',
			'meta.log' => '日志',
			'meta.coreLog' => '内核日志',
			'meta.core' => '内核',
			'meta.help' => '帮助',
			'meta.tutorial' => '使用教程',
			'meta.board' => '面板',
			'meta.boardOnline' => '使用在线面板',
			'meta.boardOnlineUrl' => '在线面板URL',
			'meta.boardLocalPort' => '本地面板端口',
			'meta.connections' => '连接',
			'meta.closeAllConnections' => '关闭全部连接',
			'meta.searchConnections' => '搜索连接 (域名/IP/规则/进程)',
			'meta.noFilterResults' => '没有匹配的连接',
			'meta.searchRules' => '搜索规则 (类型/特征/目标代理)',
			'meta.searchProfiles' => '搜索配置 (名称/链接/备注)',
			'meta.searchProxies' => '搜索节点 (名称/地区/正则)',
			'meta.noMatchingProfiles' => '未找到匹配的订阅配置',
			'meta.rules' => '分流规则',
			'meta.clear' => '清除',
			'meta.copySuccess' => '复制成功',
			'meta.alwayOnVPN' => '始终开启连接',
			'meta.disableFontScaler' => '禁用字体缩放',
			'meta.autoOrientation' => '跟随屏幕旋转',
			'meta.restartTakesEffect' => '重启生效',
			'meta.reconnectTakesEffect' => '重新连接后生效',
			'meta.runtimeProfile' => '运行时配置',
			'meta.willCompleteAfterRebootInstall' => '请重启设备,以便完成系统扩展安装',
			'meta.willCompleteAfterRebootUninstall' => '请重启设备,以便完成系统扩展卸载',
			'meta.requestNeedsUserApproval' => '1. 请在[系统设置]-[隐私与安全性]里[允许] Wmimo安装系统扩展\n2. :[系统设置]-[通用]-[登录项与扩展-网络扩展]启用[wmimoServiceSE]\n完成后重新连接',
			'meta.FullDiskAccessPermissionRequired' => '请在[系统设置]-[隐私与安全性]-[完全磁盘访问权限]里开启wmimoServiceSE权限后,重新连接',
			'meta.proxy' => '代理',
			'meta.theme' => '主题',
			'meta.tvMode' => 'TV模式',
			'meta.autoUpdate' => '自动更新',
			'meta.updateChannel' => '自动更新通道',
			'meta.onlineCustomerService' => '在线客服',
			'meta.subscriptionChannel' => '订阅频道',
			'meta.hasNewVersion' => ({required Object p}) => '更新版本 ${p}',
			'meta.autoDownloadPkg' => '自动下载更新包',
			'meta.devOptions' => '开发者选项',
			'meta.joinUs' => '加入我们',
			'meta.about' => '关于',
			'meta.name' => '名称',
			'meta.version' => '版本',
			'meta.notice' => '通知',
			'meta.sort' => '排序',
			'meta.recommended' => '推荐',
			'meta.innerError' => ({required Object p}) => '内部错误:${p}',
			'meta.share' => '分享',
			'meta.importFromClipboard' => '从剪贴板导入',
			'meta.exportToClipboard' => '导出到剪贴板',
			'meta.server' => '服务器',
			'meta.port' => '端口',
			'meta.donate' => '捐助',
			'meta.setting' => '设置',
			'meta.settingCore' => '内核设置',
			'meta.settingApp' => '应用设置',
			'meta.coreOverwrite' => '内核覆写',
			'meta.iCloud' => 'iCloud',
			'meta.webdav' => 'Webdav',
			'meta.lanSync' => '局域网同步',
			'meta.lanSyncNotQuitTips' => '同步完成前请勿退出此界面',
			'meta.deviceNoSpace' => '磁盘空间不足',
			'meta.hideSystemApp' => '隐藏系统应用',
			'meta.hideAppIcon' => '隐藏应用图标',
			'meta.openDir' => '打开文件目录',
			'meta.type' => '类型',
			'meta.fileChoose' => '选择文件',
			'meta.filePathCannotEmpty' => '文件路径不能为空',
			'meta.fileNotExist' => ({required Object p}) => '文件不存在:${p}',
			_ => null,
		} ?? switch (path) {
			'meta.fileTypeInvalid' => ({required Object p}) => '无效的文件类型:${p}',
			'meta.uwpExemption' => 'UWP网络隔离豁免',
			'meta.getProfile' => '获取订阅',
			'meta.buyProfile' => '购买订阅',
			'meta.addProfile' => '添加订阅',
			'meta.myProfiles' => '订阅配置',
			'meta.profileEdit' => '编辑订阅配置',
			'meta.profileNeedActive' => '请先将本配置设置为当前配置,并开启连接/重新连接',
			'meta.profileDownloadBackupChannel' => '启用备用下载通道',
			'meta.profileDownloadBackupChannelTips' => 'Wmimo提供的代理下载通道(不存储任何信息)',
			'meta.profileEditReloadAfterProfileUpdate' => '配置更新后重新加载',
			'meta.profileRulesAppendApplePush' => '附加 Apple 推送通知规则',
			'meta.profileRulesAppendProxyTips' => '规则将自动设置为原始配置里[proxy-groups]中的第一个类型为[url-test]或[select]的代理',
			'meta.profileImport' => '导入配置文件',
			'meta.profileAddUrlOrContent' => '添加订阅链接',
			'meta.profileUrlOrContent' => '订阅链接 / 节点内容',
			'meta.profileUrlOrContentHit' => '订阅链接或配置内容 [必填]',
			'meta.profileUrlOrContentCannotEmpty' => '订阅链接或内容不能为空',
			'meta.overview' => '首页',
			'meta.trafficStats' => '流量统计',
			'meta.realtimeMonitor' => '实时监控',
			'meta.realtimeUpload' => '实时上传',
			'meta.realtimeDownload' => '实时下载',
			'meta.sessionUpload' => '本次上传',
			'meta.sessionDownload' => '本次下载',
			'meta.planUsage' => '套餐用量',
			'meta.memoryUsage' => '内存占用',
			'meta.remaining' => '剩余',
			'meta.expireTime' => '到期时间',
			'meta.tunMode' => 'TUN 模式',
			'meta.daysAgo' => ({required Object p}) => '${p}天前',
			'meta.hoursAgo' => ({required Object p}) => '${p}小时前',
			'meta.lessThanOneHourAgo' => '< 1小时前',
			'meta.inUse' => '使用中',
			'meta.remoteSubscription' => '远程订阅',
			'meta.noTrafficData' => '未提供用量统计',
			'meta.localProfile' => '本地文件',
			'meta.viewYamlConfig' => '查看 YAML 配置',
			'meta.editYamlConfig' => '编辑 YAML 配置',
			'meta.copySubscriptionUrl' => '复制订阅链接',
			'meta.qrCode' => '二维码',
			'meta.deleteProfile' => '删除配置',
			'meta.noProfilesYet' => '暂无订阅配置',
			'meta.addProfilePrompt' => '点击右上角 + 添加订阅链接或导入本地文件',
			'meta.subscriptionUrlCopied' => '订阅链接已复制到剪贴板',
			'meta.autoGroupTip' => ({required Object group, required Object type}) => '「${group}」属于 ${type} 自动策略组，由系统按延迟/可用性自动优选节点。如需自选节点，请在「节点选择」等手动策略组中切换。',
			'meta.switchNodeFailed' => ({required Object p}) => '切换节点失败: ${p}',
			'meta.nodeSelected' => ({required Object p}) => '已选择节点: ${p}',
			'meta.startingCoreAndTesting' => '正在启动代理内核并测速...',
			'meta.chartMinutes' => ({required Object p}) => '${p} 分钟',
			'meta.chartUpload' => '上传',
			'meta.chartDownload' => '下载',
			'meta.author' => '作者',
			'meta.githubRepo' => '开源代码仓库',
			'meta.openSourceLicense' => '开源许可证',
			'meta.submitFeedback' => '提交反馈与建议',
			'meta.copiedToClipboard' => '已复制到剪贴板',
			'meta.autoScrollEnabled' => '已开启自动滚动',
			'meta.autoScrollDisabled' => '已关闭自动滚动',
			'meta.pauseLogs' => '暂停实时日志',
			'meta.resumeLogs' => '恢复实时日志',
			'meta.scrollToLatest' => '滚至最新',
			'meta.scrollToBottom' => '滚至底部',
			'meta.newLogsCount' => ({required Object p}) => '(${p} 条新日志)',
			'meta.copiedLogContent' => '已复制日志内容',
			'meta.copyLog' => '复制日志',
			'meta.noLogsPrompt' => '暂无日志，启动代理后将实时捕获核心日志',
			'meta.searchLogsHint' => ' (IP, 域名, 规则, 错误...)',
			'meta.offlinePreviewPrompt' => '离线配置预览中，开启代理后可进行分流与节点测速',
			'meta.manualSelect' => '手动选择',
			'meta.autoSelect' => '自动选择',
			'meta.speedTestGroup' => '策略组测速',
			'meta.pause' => '暂停',
			'meta.resume' => '恢复',
			'meta.ipInfo' => 'IP 信息',
			'meta.ipFetching' => '正在获取 IP 信息...',
			'meta.ipCopied' => 'IP 地址已复制到剪贴板',
			'meta.ipLocation' => '位置',
			'meta.ipIsp' => '服务商',
			'meta.ipTapToFetch' => '点击获取 IP 信息',
			'meta.ipProxy' => '代理出口',
			'meta.ipDirect' => '本地直连',
			'meta.ipAsn' => '自治系统',
			'meta.ipOrg' => '归属组织',
			'meta.ipTimezone' => '时区',
			'meta.ipCoordinates' => '坐标',
			'meta.ipMoreDetails' => '更多详情',
			'meta.ipLessDetails' => '收起详情',
			'meta.collapseAll' => '折叠所有代理组',
			'meta.expandAll' => '展开所有代理组',
			'meta.donateTitle' => '支持 Wmimo',
			'meta.donateThankYou' => 'Wmimo 保持免费与开源。如果它让你的网络体验更顺畅，欢迎赞助支持项目的持续维护与迭代。',
			'meta.tokenCurrency' => '币种',
			'meta.networkChain' => '网络',
			'meta.depositAddress' => 'APTOS 收款地址',
			'meta.clickToCopy' => '点击复制',
			'meta.copyAddressBtn' => '复制收款地址',
			'meta.donateAddressCopied' => '收款地址已复制，感谢支持',
			'meta.donateTip' => '转账前请务必确认网络为 APTOS，支持 Bybit 及任意 Aptos 兼容钱包扫码或复制转账。',
			'meta.qrcodeParsing' => '正在解析...',
			'meta.qrcodeNotFound' => '未识别到二维码',
			'meta.qrcodeSupportHint' => '支持解析各类订阅、节点及配置二维码图片',
			'meta.qrcodeCameraHint' => '将二维码放入框内即可自动扫描',
			'meta.flashlight' => '闪光灯',
			'meta.screenshotDesc' => '截取屏幕',
			'meta.fromImageDesc' => '本地文件',
			'meta.fromClipboardDesc' => '读取链接',
			'meta.errorPrompt' => '错误提示',
			'meta.copied' => '已复制',
			'meta.sortAndFilterNodes' => '节点排序与筛选',
			'meta.sortOptions' => '排序方式',
			'meta.sortDefault' => '默认排序',
			'meta.sortLatency' => '延迟排序',
			'meta.sortName' => '按名称 A-Z',
			'meta.sortRegion' => '按地区分组',
			'meta.filterOptions' => '筛选选项',
			'meta.portableUpdateTip' => ({required Object version}) => '检测到当前为免安装便携模式：\n便携版本暂不支持应用内覆盖更新，请前往官网或仓库下载最新免安装压缩包覆盖解压。\n\n最新版本: v${version}',
			'meta.portableModeTipTitle' => '便携模式提示',
			'meta.noNodesToSpeedTest' => '无可用节点，无需测速',
			'meta.alreadyLatestVersion' => ({required Object version}) => '已是最新版本 (v${version})',
			'meta.checkUpdateFailed' => '检查更新失败，请检查网络连接',
			'meta.hideTimeoutNodes' => '隐藏超时与不可用节点',
			'meta.hideTimeoutNodesDesc' => '自动过滤测速失败或连接超时的节点',
			'meta.speedtestScenario' => '当前测速目标场景',
			'meta.speedtestScenarioSwitch' => '测速目标场景切换',
			'meta.speedtestScenarioDesc' => '选择不同服务测试节点的真实可用性与连通延迟',
			'meta.speedtestAllNodes' => '全量极速测速',
			'meta.retestTimeoutNodes' => '仅重测超时节点',
			'meta.switchedTargetScenario' => ({required Object target}) => '已切换测速目标场景: ${target}',
			'meta.notTested' => '未测速',
			'meta.timeoutOrFailed' => '超时 / 无法连接',
			'meta.identifiedRegion' => '识别地区',
			'meta.nodeProtocol' => '节点协议',
			'meta.currentLatency' => '当前延迟',
			'meta.testScenario' => '测速场景',
			'meta.belongsToGroup' => '所属分组',
			'meta.copyNodeName' => '复制名称',
			'meta.nodeNameCopied' => '已复制节点名称',
			'meta.testSingleNode' => '单独测速',
			'meta.selectThisNode' => '选择此节点',
			'meta.allNodesNormal' => '所有节点均正常可用，无需重测',
			'meta.customUrlPrompt' => '自定义 URL (如 http://...)',
			'meta.customTarget' => '自定义目标',
			'meta.downloadFailedTip' => '下载更新安装包失败，请检查网络或点击下方前往网页下载。',
			'meta.discoveredNewVersion' => ({required Object version}) => '发现新版本: v${version}',
			'meta.preparingUpdate' => '正在准备启动更新...',
			'meta.downloadingPackage' => '安装包正在下载中，请稍候...',
			'meta.downloadUpdateNow' => '立即下载更新',
			'meta.downloadFromWeb' => '前往网页下载安装包',
			'meta.switchSource' => '切换源',
			'meta.serverSwitch' => '测速服务器切换',
			'meta.autoDetectBest' => '自动探测最优',
			'meta.serverSwitchDesc' => '选择不同的测速 CDN 源或自定义节点进行多链路测速',
			'meta.autoSelectedBest' => ({required Object server, required Object ping}) => '已自动选择最优测速源: ${server} (${ping} ms)',
			'meta.networkGradeTitle' => '网络体质综合评分',
			'meta.copyReport' => '复制战报',
			'meta.reportCopied' => '战报已复制到剪贴板，可直接粘贴分享',
			'meta.gamingExperience' => '电竞体验',
			'meta.streamingExperience' => '超清流媒体',
			'meta.meetingExperience' => '远程视讯',
			'meta.customSpeedtestUrl' => '自定义测速下载 URL (https://...)',
			'meta.customSpeedtestSource' => '自定义测速源',
			'meta.userSpecifiedUrl' => '用户指定 URL',
			'meta.cannotBeEmpty' => ({required Object item}) => '${item}不能为空',
			'meta.alreadyExists' => ({required Object item}) => '${item}已存在',
			'meta.installFailedWithCode' => ({required Object installer, required Object code}) => '安装 ${installer} 失败，错误码: ${code}',
			'meta.resetSystemProxy' => '修复网络 / 重置系统代理',
			'meta.resetSystemProxyDesc' => '清理残留系统代理设置并刷新网络，解决异常退出后无法上网问题',
			'meta.resetSystemProxySuccess' => '系统代理已清理并重置，网络已恢复正常',
			'meta.networkDiagnostics' => '网络链路体检与智能诊断',
			'meta.networkDiagnosticsDesc' => '一键逐步诊断网卡、DNS、内核端口与代理健康状态并智能自愈',
			'meta.sortLatencyDesc' => '延迟由高到低',
			'meta.sortNameDesc' => '名称 Z-A',
			'meta.sortMultiplier' => '倍率由低到高',
			'meta.uwpLoopback' => 'UWP 回环代理免除工具',
			'meta.uwpLoopbackDesc' => '一键放行应用商店、Xbox、Minecraft 等 UWP 应用走本地代理',
			'meta.uwpExemptAllCommon' => '一键放行常用应用',
			'meta.uwpApplySuccess' => 'UWP 回环代理免除规则已生效',
			'meta.common' => '常用',
			'meta.exempted' => '已放行',
			'meta.notExempted' => '未放行',
			'meta.deselectAll' => '全不选',
			'meta.userApps' => '用户应用',
			'meta.systemApps' => '系统应用',
			'meta.selectedOnly' => '已选中',
			'meta.proxySelectedMode' => '仅代理选中的应用',
			'meta.proxySelectedModeDesc' => '已选应用走代理，其余应用直连',
			'meta.bypassSelectedMode' => '绕过选中的应用',
			'meta.bypassSelectedModeDesc' => '已选应用直连，其余应用走代理',
			'meta.invertSelection' => '反选',
			'meta.all' => '全部',
			'meta.showAppIcon' => '显示应用图标',
			'meta.proxySelection' => '节点选择',
			'meta.regionHk' => '🇭🇰 香港节点',
			'meta.regionJp' => '🇯🇵 日本节点',
			'meta.regionSg' => '🇸🇬 新加坡节点',
			'meta.regionTw' => '🇹🇼 台湾节点',
			'meta.regionUs' => '🇺🇸 美国节点',
			'meta.regionKr' => '🇰🇷 韩国节点',
			'meta.macMoveToApplications' => '请先将 Wmimo 拖入【应用程序】(Applications) 文件夹后再打开运行',
			'meta.notifCurrentNode' => '当前节点',
			'meta.notifMode' => '运行模式',
			'meta.notifPort' => '端口',
			'meta.notifProfile' => '配置订阅',
			'meta.notifDisconnect' => '断开连接',
			'meta.notifSwitchNode' => '切换节点',
			'meta.notifVpnConnected' => 'VPN 代理已连接',
			'meta.connectionDetails' => '连接详情',
			'meta.sourceAddress' => '源地址',
			'meta.destinationAddress' => '目标地址',
			'meta.host' => '域名',
			'meta.process' => '关联进程',
			'meta.processPath' => '进程完整路径',
			'meta.proxyChain' => '代理链路',
			'meta.networkProtocol' => '传输协议',
			'meta.trafficUpload' => '上传流量',
			'meta.trafficDownload' => '下载流量',
			'meta.connectionDuration' => '持续时间',
			'meta.connectionStart' => '发起时间',
			'meta.copyHost' => '复制域名',
			'meta.copyAllDetails' => '复制全部信息',
			'meta.closeThisConnection' => '断开此连接',
			'meta.sortByDownload' => '按下载流量',
			'meta.sortByUpload' => '按上传流量',
			'meta.sortBySpeed' => '按实时速率',
			'meta.sortByDuration' => '按连接时长',
			'meta.sortByHost' => '按目标域名',
			'meta.realtimeSpeed' => '实时速率',
			'meta.totalUpload' => '上传总量',
			'meta.totalDownload' => '下载总量',
			'meta.activeConnections' => '活跃连接',
			'meta.openInFolder' => '在文件夹中显示',
			'meta.openProfilesDir' => '打开配置目录',
			'meta.profilePatches' => '配置覆写',
			'meta.nodeCount' => ({required Object p}) => '${p} 个节点',
			'meta.copyFilePath' => '复制文件路径',
			'meta.duplicateProfile' => '创建副本',
			'meta.useThisProfile' => '使用此配置',
			'meta.websiteTest' => '网站测试',
			'meta.testAll' => '测试全部',
			'meta.addTestWebsite' => '添加测试网站',
			'meta.websiteName' => '网站名称',
			'meta.websiteUrl' => '测试 URL',
			'meta.websiteNameHint' => '网站名称 (如: Cloudflare)',
			'meta.websiteInputEmpty' => '请输入网站名称与 URL',
			'meta.autoRefresh' => '自动刷新',
			'meta.currentProfile' => '当前配置',
			'meta.quickActions' => '快捷工具',
			'meta.fastest' => '最低延迟',
			'meta.hideTimeout' => '隐藏超时',
			'meta.filteredTimeout' => '已过滤超时',
			'meta.tunDeviceCreateFailed' => 'TUN 虚拟网卡创建失败',
			'meta.test' => '测试',
			'meta.addWebsite' => '添加网站',
			'meta.maxWebsitesReached' => '最多支持添加 6 个测试网站',
			'meta.sideBySideLayout' => '并列排版',
			'meta.sideBySideLayoutTips' => '开启后首页卡片与订阅列表在宽屏下采用并列排版，关闭则保持单列垂直排版',
			'meta.uiAnimations' => '界面动画',
			'meta.uiAnimationsTips' => '开启后提供平滑的页面切换、状态指示与卡片折叠过渡动画',
			'meta.homeCardsManage' => '首页卡片管理',
			'meta.homeCardsManageTips' => '自定义首页显示的卡片模块与显隐状态',
			'meta.cardTrafficChart' => '流量统计图表',
			'meta.cardWebsiteTest' => '网站连通测试',
			'meta.cardIpInfo' => 'IP 与出口信息',
			'meta.cardSubscription' => '套餐与到期信息',
			'meta.cardQuickActions' => '快捷工具入口',
			'meta.resetDefaultCards' => '恢复默认',
			'meta.collapseAllCards' => '全部折叠',
			'meta.expandAllCards' => '全部展开',
			'meta.sectionGeneral' => '常规与内核',
			'meta.sectionRoutingTools' => '规则、链式与诊断',
			'meta.sectionData' => '数据与同步',
			'meta.sectionSupport' => '帮助与关于',
			'meta.sectionAppearance' => '外观与交互',
			'meta.sectionNetworkSub' => '测速与订阅请求',
			'meta.sectionDesktop' => '桌面端集成（启动、托盘与系统代理）',
			'meta.sectionMobile' => '移动端后台保活与系统权限',
			'meta.sectionLaunchConnect' => '启动与连接',
			'meta.sectionUpdates' => '版本更新',
			'meta.sectionReset' => '恢复默认',
			'meta.sectionCoreBasic' => '基础监听与鉴权',
			'meta.sectionCoreRouting' => '路由、TUN 与局域网接入',
			'meta.sectionCoreRules' => '规则模板与配置覆写',
			'meta.sectionCoreProtocol' => '传输连接与协议',
			'meta.sectionCoreServices' => '内置核心组件',
			'meta.batteryOptimization' => '后台电池优化豁免（防杀后台）',
			'meta.batteryOptimizationExempted' => '已豁免限制',
			'meta.batteryOptimizationRestricted' => '未豁免（点击授权）',
			'meta.appPermissionsSettings' => '系统应用权限设置',
			'meta.previewFinalConfig' => '预览最终生成的内核配置',
			'meta.filterCategory' => ({required Object p}) => '仅看 ${p}',
			'meta.directModeBannerTip' => '当前为「直连」模式，所有流量直接连接，不经过下方代理节点',
			'meta.iconUrlOptional' => '图标地址 (留空自动获取 Favicon)',
			'meta.schemeConnectConfirm' => '外部请求连接代理，是否允许？',
			'meta.schemeDisconnectConfirm' => '外部请求断开代理，是否允许？',
			'meta.schemeReconnectConfirm' => '外部请求重新连接代理，是否允许？',
			'meta.tvModeTips' => '专为 Android TV 与遥控器优化：方向键防卡焦点、确认键弹窗输入及高对比度焦点边框',
			'meta.tapQrToEnlarge' => '点击二维码放大预览',
			'meta.keepVpnOnTaskRemoved' => '移除后台任务时保持连接',
			'meta.keepVpnOnTaskRemovedTips' => '从最近任务划掉卡片后继续保持代理连接，可在系统通知栏点击“断开”关闭',
			'meta.tunMtuTips' => '建议 1280-1500（默认 1500），最高支持 9000 巨型帧；修改后需重连 TUN',
			'meta.mergeProfiles' => '合并多订阅',
			'meta.mergeProfilesDesc' => '将多个订阅的节点聚合成一个配置，支持同屏筛选与策略组分流',
			'meta.mergeProfilesBadge' => '聚合',
			'meta.mergeSelectSources' => '选择订阅源（至少 2 个）',
			'meta.mergeMinTwoError' => '请至少选择 2 个源订阅配置',
			'meta.mergeRuleSource' => '分流规则来源',
			'meta.mergeRuleDefault' => '内置默认规则',
			'meta.loadBalanceStrategy' => '负载均衡策略',
			'meta.loadBalanceRoundRobin' => '轮询切换 (round-robin)',
			'meta.loadBalanceConsistentHash' => '一致性哈希 (consistent-hashing)',
			'meta.loadBalanceRoundRobinTip' => '按顺序在可用节点间轮流分发请求；一致性哈希会使同一域名固定走同一节点',
			'meta.allSources' => '全部订阅',
			'permission.camera' => '摄像头',
			'permission.screen' => '屏幕录制',
			'permission.appQuery' => '获取应用列表',
			'permission.request' => ({required Object p}) => '开启[${p}]权限',
			'permission.requestNeed' => ({required Object p}) => '请开启[${p}]权限',
			'tls.insecure' => '跳过证书验证',
			'tls.certificate' => '证书',
			'tls.privateKey' => '私钥',
			'tls.customTrustCert' => '自定义证书',
			'tun.stack' => '网络栈',
			'tun.stackGvisor' => 'gVisor',
			'tun.stackGvisorDesc' => '用户空间网络栈，稳定性与兼容性极佳',
			'tun.stackSystem' => 'System',
			'tun.stackSystemDesc' => '使用系统原生网络栈，性能高但依赖系统实现',
			'tun.stackMixed' => 'Mixed',
			'tun.stackMixedDesc' => '混合网络栈模式，兼顾性能与兼容性',
			'tun.stackMips' => 'MIPS (Mihomo IP Stack)',
			'tun.stackMipsDesc' => 'Mihomo 自研高性能 IP 网络栈，高吞吐低延迟',
			'tun.inet4Address' => 'IPv4地址段',
			'tun.inet6Address' => 'IPv6地址段',
			'tun.dnsHijack' => 'DNS劫持',
			'tun.strictRoute' => '严格路由',
			'tun.tunDefaultRoute' => '默认路由',
			'tun.icmpForward' => 'ICMP 转发',
			'tun.allowBypass' => '允许应用绕过VPN',
			'tun.appendHttpProxy' => '附加HTTP代理到VPN',
			'tun.bypassHttpProxyDomain' => '允许绕过HTTP代理的域名',
			'dns.listen' => '监听地址',
			'dns.fakeIp' => 'fake-ip',
			'dns.fallback' => 'Fallback',
			'dns.preferH3' => 'DoH H3优先',
			'dns.useHosts' => '使用Hosts',
			'dns.useSystemHosts' => '使用系统Hosts',
			'dns.enhancedMode' => '增强模式',
			'dns.fakeIPFilterMode' => '${_root.dns.fakeIp} 过滤模式',
			'dns.fakeIPFilter' => '${_root.dns.fakeIp} 过滤',
			'dns.respectRules' => '遵守[rules]规则',
			'dns.nameServer' => '域名解析服务器',
			'dns.defaultNameServer' => '${_root.meta.byDefault} ${_root.dns.nameServer}',
			'dns.proxyNameServer' => '${_root.meta.proxy} ${_root.dns.nameServer}',
			'dns.directNameServer' => '${_root.meta.direct} ${_root.dns.nameServer}',
			'dns.fallbackNameServer' => '${_root.dns.fallback} ${_root.dns.nameServer}',
			'dns.fallbackGeoIp' => '${_root.dns.fallback} GeoIp',
			'dns.fallbackGeoIpCode' => '${_root.dns.fallback} GeoIp 代码',
			'dns.flushCache' => '清空 DNS 缓存',
			'dns.flushCacheSuccess' => 'DNS 与 Fake-IP 缓存已成功清空',
			'dns.presets' => '快速预设方案',
			'dns.presetSpeed' => '国内极速双栈',
			'dns.presetSpeedDesc' => '阿里 DoH3 + 腾讯 DoH，国内直连秒开，国外智能分流',
			'dns.presetSecure' => '安全防污染模式',
			'dns.presetSecureDesc' => 'Cloudflare DoH3 + Google DoH，杜绝劫持与审查',
			'dns.presetAdGuard' => '广告拦截与纯净模式',
			'dns.presetAdGuardDesc' => 'AdGuard DoQ + 阿里 DoH，深度净化网络请求与隐私追踪',
			'dns.overwriteDesc' => '覆盖机场配置文件中的 DNS 设置',
			'dns.enableDesc' => '启用自定义 DNS 解析器',
			'dns.resetFakeIpFilter' => '恢复推荐过滤',
			'dns.resetFakeIpFilterConfirm' => '确定恢复默认的 Fake-IP 过滤白名单列表吗？',
			'dns.dnsTester' => 'DNS 实时解析诊断',
			'dns.testQuery' => '测试解析',
			'dns.fakeIpDetected' => '命中 Fake-IP',
			'dns.realIpDetected' => '真实公网 IP',
			'dns.addServer' => '添加 DNS 服务器',
			'dns.geoAssetsTitle' => 'GEO 离线数据库',
			'dns.geoAssetsDesc' => '管理 GeoSite 域名分流库、GeoIP 与 ASN 地理信息库',
			'dns.cdnSource' => '下载加速镜像源',
			'dns.updateAll' => '全部更新',
			'dns.updateSuccess' => '更新成功',
			'dns.updateFailed' => '更新失败',
			'dns.addPresetServer' => '添加预设 DNS',
			'dns.manageFakeIpFilter' => ({required Object p}) => '管理过滤列表 (${p})',
			'dns.fakeIpFilterDesc' => ({required Object p}) => '${p} 条域名规则绕过 Fake-IP 解析，以避免网络隔离问题。',
			'dns.geoInstalled' => '已安装',
			'dns.geoNotInstalled' => '未安装',
			'dns.geoNeverUpdated' => '从未更新',
			'dns.geoDownloading' => '正在下载...',
			'dns.geoIntervalHours' => ({required Object p}) => '${p}小时',
			'dns.geoIntervalDays' => ({required Object p}) => '${p}天',
			'dns.cdnJsdelivrName' => 'jsDelivr 全球加速 CDN（推荐）',
			'dns.cdnJsdelivrDesc' => 'Cloudflare 边缘节点加速，适合中国大陆与亚太网络直连下载',
			'dns.cdnFastgitName' => 'GitHub 高速镜像源（国内直连）',
			'dns.cdnFastgitDesc' => '针对 GitHub Releases 的反向代理镜像，免代理直连下载',
			'dns.cdnGithubName' => 'GitHub 官方源（MetaCubeX）',
			'dns.cdnGithubDesc' => 'MetaCubeX 官方发布仓库，需具备国际网络或开启代理',
			'dns.assetGeositeName' => 'GeoSite 域名分流数据库',
			'dns.assetGeositeDesc' => '提供 GEOSITE 域名分类与国内外站点精准分流映射',
			'dns.assetGeoipName' => 'GeoIP 路由分流数据库',
			'dns.assetGeoipDesc' => '提供 GEOIP 规则匹配所需的全球 IP 地址段归属数据',
			'dns.assetCountryName' => 'GeoLite2 国家地理位置库 (MMDB)',
			'dns.assetCountryDesc' => 'Mihomo 核心内置 DNS 防污染与目标 IP 国家快速查询必用库',
			'dns.assetAsnName' => 'GeoLite2 ASN 自治系统数据库',
			'dns.assetAsnDesc' => '识别目标 IP 所属运营商与自治系统号（支持 IP-ASN 分流规则）',
			'sniffer.overrideDest' => '覆盖',
			'profilePatchMode.currentSelected' => '当前选择',
			'profilePatchMode.overwrite' => '内置-覆写',
			'profilePatchMode.noOverwrite' => '内置-不覆写',
			'protocolSniff' => '协议探测',
			'protocolSniffOverrideDestination' => '探测的域名覆盖连接目标地址',
			'edgeRuntimeNotInstalled' => '当前设备尚未安装Edge WebView2运行时,无法展示页面,请下载安装Edge WebView2运行时(x64)后,重启App再试',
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
			'hotkeys.title' => '快捷键设置',
			'hotkeys.enableGlobal' => '启用全局快捷键',
			'hotkeys.enableGlobalTip' => '在后台或非激活状态下也可响应快捷键',
			'hotkeys.shortcutsList' => '快捷键列表',
			'hotkeys.shortcutsDesc' => '配置系统级全局快捷键及开关',
			'hotkeys.toggleWindow' => '显示 / 隐藏主窗口',
			'hotkeys.toggleWindowTip' => '在桌面与系统托盘之间快速显隐',
			'hotkeys.toggleProxy' => '连接 / 断开代理',
			'hotkeys.toggleProxyTip' => '一键切换核心代理网络连接状态',
			'hotkeys.toggleSystemProxy' => '开启 / 关闭系统代理',
			'hotkeys.toggleSystemProxyTip' => '快速开关系统网络代理设置',
			'hotkeys.cycleMode' => '循环切换分流模式',
			'hotkeys.cycleModeTip' => '按序轮转：规则 ➔ 全局 ➔ 直连',
			'hotkeys.resetDefault' => '恢复默认设置',
			'hotkeys.toggleTun' => '切换 TUN 模式',
			'hotkeys.toggleTunTip' => '快速开启或关闭虚拟网卡全局接管',
			'hotkeys.pressShortcut' => '请按下组合键…',
			'hotkeys.recordHint' => '点击键帽可自定义录制，按 Esc 取消，按 Backspace 清空',
			'hotkeys.unbound' => '未设置',
			'hotkeys.conflictTip' => ({required Object action}) => '快捷键与「${action}」冲突',
			'hotkeys.modifierRequired' => '请至少包含一个修饰键（Ctrl / Alt / Shift / ⌘）',
			'hotkeys.registerFailed' => '注册失败，可能已被占用',
			'hotkeys.clearShortcut' => '清除快捷键',
			'chain_proxy.title' => '链式代理',
			'chain_proxy.desc' => '通过 dialer-proxy 将 2 跳及以上节点级联转发（前置入口 ➔ 中转 ➔ 落地出口），兼顾低延迟与原生 IP 解锁，开启后自动注入主选择策略组。',
			'chain_proxy.add' => '新建链式代理',
			'chain_proxy.edit' => '编辑链式代理',
			'chain_proxy.delete' => '删除',
			'chain_proxy.delete_confirm' => '确定要删除该链式代理吗？',
			'chain_proxy.name' => '链式代理名称',
			'chain_proxy.name_hint' => '例如：香港中转 ➔ 美国家宽',
			'chain_proxy.hop1' => '第一跳：前置跳板 (入口)',
			'chain_proxy.hop1_select_title' => '选择第一跳节点 (前置跳板)',
			'chain_proxy.hop1_placeholder' => '第一跳节点',
			'chain_proxy.hop2' => '第二跳：落地节点 (出口)',
			'chain_proxy.hop2_select_title' => '选择第二跳节点 (落地出口)',
			'chain_proxy.hop2_placeholder' => '第二跳节点',
			'chain_proxy.select_node' => '点击选择节点',
			'chain_proxy.preview' => '链路拓扑预览',
			'chain_proxy.local_device' => '我的设备',
			'chain_proxy.internet' => '目标网站',
			'chain_proxy.save_success' => '链式代理已保存并同步到策略组',
			'chain_proxy.empty_tip' => '暂无链式代理，点击上方按钮立即创建',
			'chain_proxy.test_latency' => '测速',
			'chain_proxy.node_missing_warning' => '部分节点在当前配置中不存在，已安全跳过注入以防内核报错',
			'chain_proxy.name_empty_warning' => '请输入链式代理名称',
			'chain_proxy.hop1_empty_warning' => '请选择前置入口节点',
			'chain_proxy.hop2_empty_warning' => '请选择落地出口节点',
			'chain_proxy.hop_same_warning' => '同一链路中不能重复选择相同的节点',
			'chain_proxy.active_count' => ({required Object active, required Object total}) => '已启用 ${active} / ${total} 条',
			'chain_proxy.hop_count_badge' => ({required Object count}) => '${count} 跳',
			'chain_proxy.hop_entry' => '第 1 跳：前置入口',
			'chain_proxy.hop_transit' => ({required Object index}) => '第 ${index} 跳：中转跳板',
			'chain_proxy.hop_exit' => ({required Object index}) => '第 ${index} 跳：落地出口',
			'chain_proxy.add_transit_hop' => '添加中转节点',
			'chain_proxy.swap_hops' => '互换相邻节点',
			'chain_proxy.remove_hop' => '移除此跳',
			'chain_proxy.reset_name' => '按节点自动命名',
			'chain_proxy.use_now' => '设为当前',
			'chain_proxy.switched_to_chain' => ({required Object group, required Object name}) => '已在「${group}」中切换至「${name}」',
			'chain_proxy.enable_before_use' => '请先开启该链式代理后再应用',
			'chain_proxy.enable_before_test' => '请先开启该链式代理后再测速',
			'chain_proxy.hop_duplicate_warning' => '同一链式代理中不能重复选择相同节点',
			'chain_proxy.hop_group_not_exit_warning' => '中转与落地节点必须为具体代理节点，不能使用策略组',
			'chain_proxy.picker_entry_hint' => '支持选择具体代理节点或策略组作为前置入口',
			'chain_proxy.picker_node_only_hint' => '中转与落地跳仅支持选择具体代理节点',
			'chain_proxy.hops_label' => '链路节点编排（支持拖拽调序 / 一键互换）',
			'chain_proxy.all_nodes' => '全部',
			'widget.statusTitle' => '节点状态',
			'widget.statusDesc' => '速览连接状态、当前节点延迟并一键开关 VPN',
			'widget.trafficTitle' => '实时流量',
			'widget.trafficDesc' => '实时查看上传下载速率、本次流量与套餐余量',
			'widget.quickSwitchTitle' => '快捷切换',
			'widget.quickSwitchDesc' => '桌面一键切换常用代理节点、分流模式与配置订阅',
			'widget.upload' => '上传',
			'widget.download' => '下载',
			'widget.sessionTotal' => '本次流量',
			'widget.quota' => '套餐余量',
			'widget.remaining' => '剩余',
			'widget.noProfile' => '暂无配置',
			'widget.noNodes' => '暂无节点',
			'widget.tapToConnect' => '点击连接',
			'widget.tapToDisconnect' => '点击断开',
			'widget.modeRule' => '规则',
			'widget.modeGlobal' => '全局',
			'widget.modeDirect' => '直连',
			'widget.refresh' => '刷新',
			'widget.switchNode' => '切换节点',
			'widget.switchProfile' => '切换配置',
			_ => null,
		};
	}
}
