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
class TranslationsAr with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsAr({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.ar,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <ar>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key);

	late final TranslationsAr _root = this; // ignore: unused_field

	@override 
	TranslationsAr $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsAr(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$WelcomeLanguageScreen$ar WelcomeLanguageScreen = _Translations$WelcomeLanguageScreen$ar._(_root);
	@override late final _Translations$BackupAndSyncWebdavScreen$ar BackupAndSyncWebdavScreen = _Translations$BackupAndSyncWebdavScreen$ar._(_root);
	@override late final _Translations$LaunchFailedScreen$ar LaunchFailedScreen = _Translations$LaunchFailedScreen$ar._(_root);
	@override late final _Translations$PerAppAndroidScreen$ar PerAppAndroidScreen = _Translations$PerAppAndroidScreen$ar._(_root);
	@override late final _Translations$UserAgreementScreen$ar UserAgreementScreen = _Translations$UserAgreementScreen$ar._(_root);
	@override late final _Translations$NetCheckScreen$ar NetCheckScreen = _Translations$NetCheckScreen$ar._(_root);
	@override late final _Translations$SpeedTestScreen$ar SpeedTestScreen = _Translations$SpeedTestScreen$ar._(_root);
	@override late final _Translations$VersionUpdateScreen$ar VersionUpdateScreen = _Translations$VersionUpdateScreen$ar._(_root);
	@override late final _Translations$loginScreen$ar loginScreen = _Translations$loginScreen$ar._(_root);
	@override late final _Translations$main$ar main = _Translations$main$ar._(_root);
	@override late final _Translations$meta$ar meta = _Translations$meta$ar._(_root);
	@override late final _Translations$permission$ar permission = _Translations$permission$ar._(_root);
	@override late final _Translations$tls$ar tls = _Translations$tls$ar._(_root);
	@override late final _Translations$tun$ar tun = _Translations$tun$ar._(_root);
	@override late final _Translations$dns$ar dns = _Translations$dns$ar._(_root);
	@override late final _Translations$sniffer$ar sniffer = _Translations$sniffer$ar._(_root);
	@override late final _Translations$profilePatchMode$ar profilePatchMode = _Translations$profilePatchMode$ar._(_root);
	@override String get protocolSniff => 'الكشف عن البروتوكول';
	@override String get protocolSniffOverrideDestination => 'يغطي اسم المجال المكتشف عنوان هدف الاتصال';
	@override String get edgeRuntimeNotInstalled => 'لم يتم تثبيت وقت تشغيل Edge WebView2 على الجهاز الحالي ولا يمكن عرض الصفحة، يرجى تنزيل وتثبيت وقت تشغيل Edge WebView2 (x64)، وإعادة تشغيل التطبيق والمحاولة مرة أخرى.';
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
	@override late final _Translations$hotkeys$ar hotkeys = _Translations$hotkeys$ar._(_root);
	@override late final _Translations$chain_proxy$ar chain_proxy = _Translations$chain_proxy$ar._(_root);
	@override late final _Translations$widget$ar widget = _Translations$widget$ar._(_root);
}

// Path: WelcomeLanguageScreen
class _Translations$WelcomeLanguageScreen$ar implements Translations$WelcomeLanguageScreen$en {
	_Translations$WelcomeLanguageScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get welcomeTitle => 'مرحبًا بك في Wmimo';
	@override String get selectLanguage => 'اختر اللغة';
	@override String get subtitle => 'يرجى اختيار لغتك المفضلة. يمكنك تغييرها في أي وقت من الإعدادات.';
	@override String get start => 'ابدأ الآن';
}

// Path: BackupAndSyncWebdavScreen
class _Translations$BackupAndSyncWebdavScreen$ar implements Translations$BackupAndSyncWebdavScreen$en {
	_Translations$BackupAndSyncWebdavScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get webdavServerUrl => 'عنوان URL الخادم';
	@override String get webdavRequired => 'لايمكن ان يكون فارغا';
	@override String get webdavLoginFailed => 'فشل تسجيل الدخول:';
	@override String get webdavListFailed => 'فشل في الحصول على قائمة الملفات:';
	@override String get noBackupsYet => 'لا توجد نسخ احتياطية سحابية بعد. اضغط على رفع أعلاه للإنشاء.';
	@override String deleteConfirm({required Object name}) => 'هل تريد حذف النسخة الاحتياطية [${name}] نهائياً؟';
	@override String get backupSuccess => 'تم رفع النسخة الاحتياطية بنجاح';
}

// Path: LaunchFailedScreen
class _Translations$LaunchFailedScreen$ar implements Translations$LaunchFailedScreen$en {
	_Translations$LaunchFailedScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get invalidProcess => 'فشل التطبيق في البدء [اسم عملية غير صالح] ، يرجى إعادة تثبيت التطبيق إلى دليل منفصل';
	@override String get invalidProfile => 'فشل التطبيق في البدء [فشل في الوصول إلى الملف الشخصي] ، يرجى إعادة تثبيت التطبيق';
	@override String get invalidVersion => 'فشل التطبيق في بدء [إصدار غير صالح] ، يرجى إعادة تثبيت التطبيق';
	@override String get systemVersionLow => 'فشل بدء تشغيل التطبيق [إصدار النظام منخفض جدًا]';
	@override String get invalidInstallPath => 'مسار التثبيت غير صالح ، يرجى إعادة تثبيته إلى مسار صالح';
}

// Path: PerAppAndroidScreen
class _Translations$PerAppAndroidScreen$ar implements Translations$PerAppAndroidScreen$en {
	_Translations$PerAppAndroidScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'لكل وكيل تطبيق';
	@override String get whiteListMode => 'وضع القائمة البيضاء';
	@override String get whiteListModeTip => 'عند التمكين: فقط التطبيقات التي تم فحصها هي وكلاء ؛عندما لا يتم تمكينها: فقط التطبيقات التي لم يتم فحصها هي وكلاء';
	@override String get manualAddPackage => 'إضافة اسم الحزمة يدويًا';
	@override String get manualAddPackageHint => 'أدخل أسماء الحزم المراد توجيهها عبر الوكيل (مفصولة بمسافات أو فواصل أو أسطر جديدة):';
	@override String get quickAddPresets => 'إضافة سريعة للتطبيقات الشائعة';
	@override String get saveSelected => 'حفظ المحدد';
	@override String get permissionRestrictedTip => 'يقيد النظام قراءة قائمة التطبيقات. يرجى فتح إعدادات الأذونات لتمكين الوصول إلى قائمة التطبيقات، أو استخدام التطبيقات المعدة مسبقًا بدون إذن.';
	@override String get openSystemPermission => 'الانتقال إلى إعدادات أذونات النظام';
	@override String get presetApps => 'إضافة سريعة للتطبيقات الشائعة (بدون إذن)';
	@override String get requestPermissionPopup => 'طلب الإذن (نافذة النظام)';
	@override String get rulesAppliedLive => 'تم تطبيق قواعد الوكيل لكل تطبيق بسلاسة';
	@override String get rulesChangedBanner => 'تغيرت قواعد التوجيه. طبّق لتفعيلها فوراً';
	@override String get applyNow => 'تطبيق الآن';
	@override String get partialPermissionBanner => 'إذن قراءة قائمة التطبيقات مقيد؛ يتم عرض التطبيقات المرئية جزئياً فقط';
	@override String get grantPermission => 'منح الإذن';
	@override String get searchHint => 'اسم التطبيق / الحزمة';
	@override String get emptyWhitelistWarning => 'القائمة البيضاء الفارغة لا تمرر أي تطبيق عبر الوكيل. يرجى تحديد تطبيق واحد على الأقل';
	@override String cleanupInvalidItems({required Object p}) => 'تنظيف ${p} عنصر غير صالح';
	@override String get uninstalledBadge => 'غير مثبت';
	@override String get systemGuideTitle => 'دليل تفعيل أذونات النظام';
	@override String get systemGuideBody => '• Xiaomi / HyperOS / MIUI: اضغط على [فتح إعدادات أذونات النظام] أدناه لتفعيل \'الحصول على قائمة التطبيقات\'.\n• Huawei / Honor: الإعدادات -> التطبيقات -> Wmimo -> الأذونات -> فعّل \'قراءة قائمة التطبيقات المثبتة\'.\n• OPPO / vivo: فعّل \'قراءة قائمة التطبيقات\' في أذونات التطبيق.\n• عُد إلى Wmimo بعد منح الإذن ليتم التحميل تلقائياً.';
	@override String configuredAppsCount({required Object p}) => 'تم تكوين ${p} تطبيق';
}

// Path: UserAgreementScreen
class _Translations$UserAgreementScreen$ar implements Translations$UserAgreementScreen$en {
	_Translations$UserAgreementScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get privacyFirst => 'شروط الخدمة وسياسة الخصوصية';
	@override String get subtitle => 'يرجى مراجعة الشروط التالية والموافقة عليها قبل استخدام Wmimo';
	@override String get agreeAndContinue => 'قبول ومتابعة';
	@override String get disagreeAndExit => 'رفض والخروج';
	@override String get zeroData => 'صفر جمع للبيانات';
	@override String get localExecution => 'تشغيل محلي فقط';
	@override String get zeroTelemetry => 'بدون قياس عن بعد تجاري';
	@override String get loading => 'جاري تحميل الاتفاقية...';
	@override String get privacySubtitle => 'سياسة الخصوصية: عدم جمع البيانات والتنفيذ المحلي';
	@override String get copied => 'تم النسخ إلى الحافظة';
}

// Path: NetCheckScreen
class _Translations$NetCheckScreen$ar implements Translations$NetCheckScreen$en {
	_Translations$NetCheckScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'فحص وتشخيص الشبكة';
	@override String get fullDiagnosticsTab => 'تشخيص كامل للمسار';
	@override String get advancedCheckTab => 'فحص متقدم للنطاق';
	@override String get startDiagnostics => 'بدء التشخيص الكامل';
	@override String get reDiagnostics => 'إعادة الفحص';
	@override String get diagnosing => 'جاري تشخيص مسار الشبكة بالكامل...';
	@override String get healthScore => 'مؤشر الصحة';
	@override String get scorePerfect => 'ممتاز';
	@override String get scoreGood => 'جيد';
	@override String get scoreWarning => 'تحذير';
	@override String get scoreCritical => 'محظور / معطل';
	@override String get oneClickRepair => 'إصلاح ذكي بنقرة واحدة';
	@override String get repairSuccess => 'نجح الإصلاح التلقائي، واستقرت الشبكة';
	@override String get repairFailed => 'تم تطبيق الإصلاح، قد يلزم التحقق اليدوي';
	@override String get repairing => 'جاري تنفيذ الإصلاح الذاتي...';
	@override String issueFound({required Object count}) => 'تم العثور على ${count} مشكلة';
	@override String get noIssue => 'جميع الفحوصات سليمة';
	@override String get details => 'التفاصيل التقنية';
	@override String get copyDetails => 'نسخ السجل';
	@override String get detailsCopied => 'تم نسخ سجل التشخيص إلى الحافظة';
	@override String get stepPhysical => 'محول الشبكة والبوابة';
	@override String get stepDns => 'DNS ومحرك Fake-IP';
	@override String get stepCore => 'عملية النواة والمنافذ';
	@override String get stepProxy => 'تكوين وكيل النظام';
	@override String get stepHandshake => 'المصافحة الشاملة مع الإنترنت';
	@override String get suggestedAction => 'اقتراح الحل';
	@override String get autoRepairAction => 'إصلاح الآن';
	@override String get enterDomain => 'يرجى إدخال اسم النطاق';
	@override String get checking => 'جاري الفحص...';
	@override String aQueryFailed({required Object p}) => 'فشل استعلام A: ${p}';
	@override String aaaaQueryFailed({required Object p}) => 'فشل استعلام AAAA: ${p}';
	@override String get success => 'نجح';
	@override String get failed => 'فشل';
	@override String get suspectedPollution => 'اشتباه في تلوث DNS';
	@override String get domainLabel => 'النطاق';
	@override String get checkButton => 'فحص';
	@override String get dnsSection => '1. استعلام DNS';
	@override String get directHttpSection => '2. HTTP (عبر TUN، يرجى تفعيل TUN أولاً)';
	@override String proxyHttpSection({required Object p}) => '3. HTTP (عبر الوكيل، المنفذ: ${p})';
	@override String get tunNotEnabled => 'TUN غير مفعل';
	@override String get routeTableSection => '4. جدول التوجيه';
	@override String get stepPhysicalDesc => 'فحص بطاقة الشبكة الفعلية وعنوان IP المحلي والاتصال بالبوابة';
	@override String get stepDnsDesc => 'التحقق من وقت استجابة DNS المحلي وحالة محرك DNS في النواة';
	@override String get stepCoreDesc => 'فحص حالة عملية Mihomo ومنافذ الاستماع Mixed-Port/API';
	@override String get stepProxyDesc => 'التحقق من إعدادات بروكسي النظام والبحث عن أي بقايا مسببة لانقطاع الشبكة';
	@override String get stepHandshakeDesc => 'قياس زمن الاستجابة والوصول الفعلي إلى CDN العالمي عبر العقدة النشطة';
	@override String get shortStepPhysical => 'الشبكة';
	@override String get shortStepDns => 'DNS';
	@override String get shortStepCore => 'النواة';
	@override String get shortStepProxy => 'الوكيل';
	@override String get shortStepHandshake => 'الإنترنت';
	@override String valNicNormal({required Object p}) => 'الشبكة متصلة (${p})';
	@override String get valNicNone => 'لم يتم العثور على واجهات شبكة متاحة';
	@override String get valNicGatewayTimeout => 'تم الحصول على IP المحلي ولكن انتهت مهلة البوابة الخارجية';
	@override String get valNicError => 'خطأ في فحص واجهة الشبكة';
	@override String valDnsNormal({required Object p}) => 'استجابة DNS طبيعية (${p})';
	@override String get valDnsEmpty => 'استعلام DNS أرجع قائمة فارغة';
	@override String get valDnsTimeout => 'انتهت مهلة استعلام DNS أو فشل';
	@override String valCoreNormal({required Object port, required Object mode}) => 'النواة تعمل بشكل ممتاز (المنفذ المختلط: ${port}، الوضع: ${mode})';
	@override String get valCoreNotRunning => 'خدمة النواة لا تعمل';
	@override String valCorePortConflict({required Object p}) => 'المنفذ ${p} مشغول بواسطة برنامج آخر';
	@override String get valCoreApiFailed => 'النواة لا تستجيب (فشل الاتصال بـ API)';
	@override String get valCoreError => 'خطأ في فحص النواة';
	@override String valProxyActive({required Object port}) => 'بروكسي النظام مفعّل (127.0.0.1:${port})';
	@override String get valProxyDisabled => 'بروكسي النظام غير مفعّل (وضع مباشر / TUN / يدوي)';
	@override String get valProxyZombie => 'تم اكتشاف بقايا بروكسي النظام (مما يقطع الإنترنت)';
	@override String get valProxyFailed => 'فشل تفعيل بروكسي النظام';
	@override String get valProxyWarning => 'تحذير بشأن قراءة حالة بروكسي النظام';
	@override String valHandshakeNormal({required Object node, required Object delay}) => 'الاتصال بالإنترنت سليم (${node} • ${delay} مللي ثانية)';
	@override String valHandshakeFailed({required Object node, required Object err}) => 'فشل اتصال العقدة الحالية [${node}] (${err})';
	@override String get valHandshakeSkipped => 'النواة لم تبدأ، تم تخطي اختبار الاتصال';
	@override String get valHandshakeError => 'خطأ في اتصال الإنترنت';
	@override String get issueNicDisconnected => 'بطاقة الشبكة غير متصلة بأي شبكة (السلك مفصول، الواي فاي مغلق، أو وضع الطيران)';
	@override String get suggestNicCheck => 'يرجى التحقق من كابل الشبكة أو اتصال Wi-Fi أو حالة محول الشبكة';
	@override String get suggestNicReset => 'جرب تعطيل محول الشبكة ثم إعادة تمكينه في إعدادات النظام';
	@override String get issueNicGatewayUnreachable => 'متصل بالشبكة المحلية ولكن لا يمكن الوصول للبوابة الخارجية (صفحة تسجيل دخول أو المودم غير متصل)';
	@override String get suggestNicGateway => 'يرجى التحقق من أضواء الراوتر أو فتح المتصفح للتأكد من الحاجة لتسجيل الدخول';
	@override String get issueDnsPollution => 'خدمة DNS المحلية لا تستجيب؛ قد يكون هناك تلوث في DNS أو اختطاف للبوابة';
	@override String get suggestDnsReset => 'يوصى بإعادة تعيين DNS النظام أو تمكين DNS المشفر الذكي (DoH/DoT) في Wmimo';
	@override String get actionFlushDns => 'تفريغ ذاكرة التخزين المؤقت لـ DNS';
	@override String get suggestDnsSlow => 'زمن استجابة DNS طويل، يوصى بتمكين DNS المشفر الذكي';
	@override String get issueDnsFailed => 'فشل تحليل DNS المحلي، يتعذر تحويل اسم النطاق إلى عنوان IP';
	@override String get suggestDnsFlush => 'انقر لتفريغ كاش DNS، أو قم بتمكين DNS المشفر في إعدادات Wmimo';
	@override String get issueCorePortConflict => 'تم اكتشاف تعارض في المنافذ! برنامج بروكسي آخر أو خدمة تشغل المنفذ';
	@override String get suggestCoreChangePort => 'يرجى إغلاق برامج البروكسي الأخرى بالكامل، أو تغيير المنفذ في إعدادات Wmimo';
	@override String get actionRestartCore => 'إعادة تشغيل النواة';
	@override String get issueCoreStopped => 'عملية نواة Wmimo متوقفة حاليًا';
	@override String get suggestCoreStart => 'انقر على زر الاتصال في الشاشة الرئيسية أو انقر على [بدء النواة] بالأسفل';
	@override String get actionStartCore => 'بدء عملية النواة';
	@override String get issueCoreFrozen => 'عملية النواة متجمدة أو تعذر التحقق من سر API';
	@override String get suggestCoreRestart => 'يوصى بالنقر على [إعادة تشغيل النواة] لاستعادة الخدمة';
	@override String get suggestCoreReinstall => 'حاول إعادة تشغيل النواة أو إعادة تثبيت برامج تشغيل الخدمة';
	@override String get issueProxyZombie => 'يقوم البروكسي المتبقي بإعادة توجيه البيانات لمنفذ غير نشط مما يقطع الإنترنت';
	@override String get suggestProxyReset => 'انقر على [تنظيف وإعادة تعيين بروكسي النظام] بالأسفل لاستعادة الإنترنت فوراً';
	@override String get actionResetProxy => 'تنظيف وإعادة تعيين البروكسي';
	@override String get issueProxyBlocked => 'لم يتم تطبيق بروكسي النظام، قد يكون محظوراً بواسطة برامج الحماية أو نقص الصلاحيات';
	@override String get suggestProxyReapply => 'انقر على الزر بالأسفل لمحاولة إعادة تسجيل وتطبيق بروكسي النظام بالقوة';
	@override String get actionReapplyProxy => 'إعادة تطبيق بروكسي النظام';
	@override String get issueProxyRead => 'حدث استثناء غير حرج أثناء قراءة إعدادات بروكسي النظام';
	@override String get issueHandshakeBlocked => 'عقدة البروكسي الحالية لا تستطيع الاتصال بالإنترنت، فشلت المصافحة أو حُظرت';
	@override String get suggestHandshakeSwitch => 'قد تكون العقدة تحت الصيانة أو غير متاحة، يرجى التبديل لعقدة أخرى';
	@override String suggestHandshakeSlow({required Object delay}) => 'زمن استجابة العقدة مرتفع (${delay} مللي ثانية)، يفضل اختيار عقدة أقرب';
	@override String get suggestHandshakeCheck => 'تحقق من إعدادات العقدة أو غيّر هدف الاختبار';
	@override String get conclusionPerfect => 'حالة الشبكة ممتازة! جميع العقد وإعدادات البروكسي تعمل بانسيابية تامة.';
	@override String get conclusionGood => 'الشبكة جيدة بشكل عام، تم اكتشاف بعض التأخير البسيط، يرجى مراجعة التفاصيل.';
	@override String get conclusionWarning => 'تم اكتشاف خلل في أجزاء من الشبكة أو البروكسي، يرجى استخدام [الإصلاح التلقائي] أدناه.';
	@override String get conclusionCritical => 'انقطاع حاد في الشبكة! الشبكة المحلية غير متصلة أو تم حظر نواة البروكسي.';
	@override String valProxyTunActive({required Object mode}) => 'محول TUN الافتراضي نشط (${mode})';
	@override String fakeIpActive({required Object ip}) => 'Fake-IP نشط (${ip})';
}

// Path: SpeedTestScreen
class _Translations$SpeedTestScreen$ar implements Translations$SpeedTestScreen$en {
	_Translations$SpeedTestScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'اختبار السرعة';
	@override String get startTest => 'بدء الاختبار';
	@override String get stopTest => 'إيقاف';
	@override String get reTest => 'إعادة الاختبار';
	@override String get ready => 'جاهز';
	@override String get testingPing => 'جاري اختبار الاستجابة والتذبذب...';
	@override String get testingDownload => 'جاري اختبار سرعة التنزيل...';
	@override String get testingUpload => 'جاري اختبار سرعة الرفع...';
	@override String get completed => 'اكتمل الاختبار';
	@override String get stopped => 'تم الإيقاف';
	@override String get ping => 'الاستجابة';
	@override String get jitter => 'التذبذب';
	@override String get download => 'التنزيل';
	@override String get upload => 'الرفع';
	@override String get currentProxy => 'الوكيل الحالي';
	@override String get directConnection => 'اتصال مباشر';
	@override String get server => 'خادم الاختبار';
	@override String get serverLocation => 'موقع الخادم';
	@override String get realtimeSpeed => 'مخطط السرعة الفعلي';
	@override String get peakSpeed => 'السرعة القصوى';
	@override String get avgSpeed => 'متوسط السرعة';
	@override String get testHistory => 'سجل الاختبارات';
	@override String get clearHistory => 'مسح السجل';
	@override String get proxyNotRunningTip => 'نواة الوكيل غير قيد التشغيل. اتصل أولاً أو بدّل إلى الوضع المباشر.';
	@override String get switchToDirect => 'اتصال مباشر';
	@override String get testFailedNoData => 'فشل اختبار السرعة: تعذر الوصول إلى الخادم.';
	@override String get activeNode => 'العقدة النشطة';
	@override String get serverRegionCloudflare => 'شبكة Anycast العالمية';
	@override String get serverRegionFast => 'عمود فقري مخصص للبث';
	@override String get serverRegionApple => 'عقد طرفية عالية التوافر';
	@override String get serverRegionCachefly => 'شبكة CDN دولية رئيسية';
	@override String get gradeS => 'الفئة S';
	@override String get gradeSDesc => 'مستوى احترافي / سلاسة فائقة';
	@override String get gradeA => 'الفئة A';
	@override String get gradeADesc => 'مستقر وسلس / مثالي للألعاب';
	@override String get gradeB => 'الفئة B';
	@override String get gradeBDesc => 'زمن استجابة بسيط / مناسب للألعاب الخفيفة';
	@override String get gradeC => 'الفئة C';
	@override String get gradeCDesc => 'تأخير مرتفع / يُنصح بتبديل العقدة';
	@override String get stream8k => '8K فائق الدقة';
	@override String get stream8kDesc => 'تشغيل فوري / جودة عالية دون فقد';
	@override String get stream4k => '4K UHD';
	@override String get stream4kDesc => 'تشغيل سلس / دعم Dolby Vision';
	@override String get stream1080pDesc => 'Full HD / تشغيل مستقر';
	@override String get streamSd => 'جودة قياسية';
	@override String get streamSdDesc => 'تخزين مؤقت بسيط / مناسب للتصفح الأساسي';
	@override String get meetingExcellent => 'ممتاز';
	@override String get meetingExcellentDesc => 'مكالمات فيديو HD ومشاركة شاشة دون تأخير';
	@override String get meetingGood => 'جيد';
	@override String get meetingGoodDesc => 'صوت وفيديو واضح ومستقر';
	@override String get meetingFair => 'مقبول';
	@override String get meetingFairDesc => 'رفع بطيء / يُفضل استخدام الصوت';
	@override String get reportTitle => 'تقرير اختبار سرعة Wmimo';
	@override String get reportTestNode => 'عقدة الاختبار';
	@override String get reportModeProxy => 'وكيل';
	@override String get reportModeDirect => 'مباشر';
	@override String get reportGaming => 'الألعاب';
	@override String get reportStreaming => 'البث المرئي';
	@override String get reportMeeting => 'اجتماعات الفيديو';
	@override String get reportTestTime => 'وقت الاختبار';
}

// Path: VersionUpdateScreen
class _Translations$VersionUpdateScreen$ar implements Translations$VersionUpdateScreen$en {
	_Translations$VersionUpdateScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String versionReady({required Object p}) => 'الإصدار الجديد [${p}] جاهز';
	@override String get update => 'أعد التشغيل للتحديث';
	@override String get cancel => 'ليس الآن';
	@override String get dpkgNotFoundError => 'لم يتم العثور على dpkg في هذا النظام، لذا لا يمكن تثبيت حزم .deb.\nتم مسح الملفات المؤقتة غير المتوافقة. يرجى التحقق من التحديثات مجدداً للحصول على حزمة متوافقة (مثل pacman / AppImage).';
}

// Path: loginScreen
class _Translations$loginScreen$ar implements Translations$loginScreen$en {
	_Translations$loginScreen$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get login => 'دخول';
	@override String get register => 'إنشاء حساب';
	@override String get forgotPassword => 'هل نسيت كلمة المرور';
	@override String get provider => 'مزود الخدمة';
	@override String get providerName => 'رمز/اسم مستعار/URL لـ ${_root.loginScreen.provider}';
	@override String get providerNameRequired => 'يرجى إدخال الرمز/الاسم المستعار/URL لـ ${_root.loginScreen.provider}';
	@override String get account => 'حساب';
	@override String get accountRequired => 'يرجى إدخال الحساب';
	@override String get email => 'البريد الإلكتروني';
	@override String get emailRequired => 'يرجى إدخال عنوان بريدك الإلكتروني';
	@override String get password => 'كلمة المرور';
	@override String get passwordRequired => 'يرجى إدخال كلمة المرور';
	@override String get validEmailRequired => 'يرجى إدخال عنوان بريد إلكتروني صحيح';
	@override String passwordMinLength({required Object minLength}) => 'يجب أن تكون كلمة المرور ${minLength} أحرف على الأقل';
	@override String get unsupportedProvider => '${_root.loginScreen.provider} غير مدعوم';
	@override String get unsupportedProviderType => 'نوع ${_root.loginScreen.provider} غير مدعوم';
	@override String get unActivedProvider => 'ميزة تسجيل الدخول غير مفعلة';
	@override String providerLoginSupportRequired({required Object p}) => 'يرجى طلب رمز/اسم مستعار المزوّد من ${_root.loginScreen.provider}.\nللاطلاع على تكامل ${_root.loginScreen.provider}، راجع: ${p}';
	@override String get providerDisclaimer => 'إخلاء المسؤولية: ${_root.loginScreen.provider} هي خدمة تابعة لطرف ثالث ولا علاقة لها بهذا التطبيق';
	@override String get createSessionFailed => 'فشل إنشاء الجلسة، تحقق من مزود الخدمة أو الحساب';
}

// Path: main
class _Translations$main$ar implements Translations$main$en {
	_Translations$main$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override late final _Translations$main$tray$ar tray = _Translations$main$tray$ar._(_root);
}

// Path: meta
class _Translations$meta$ar implements Translations$meta$en {
	_Translations$meta$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get enable => 'يُمكَِن';
	@override String get disable => 'إبطال';
	@override String get open => 'يفتح';
	@override String get close => 'إنهاء';
	@override String get quit => 'يترك';
	@override String get add => 'اضف إليه';
	@override String get addSuccess => 'اضيف بنجاح';
	@override String addFailed({required Object p}) => 'إضافة فشل:${p}';
	@override String get remove => 'يمسح';
	@override String get removeConfirm => 'هل انت متأكد من الحذف؟';
	@override String get edit => 'يحرر';
	@override String get view => 'يفحص';
	@override String get remark => 'ملاحظة';
	@override String get byDefault => 'تقصير';
	@override String get editRemark => 'ملاحظات التعديل';
	@override String get more => 'أكثر';
	@override String get tips => 'معلومات';
	@override String get selectAll => 'تحديد الكل';
	@override String get copy => 'ينسخ';
	@override String get paste => 'لصق';
	@override String get cut => 'يقطع';
	@override String get save => 'يحفظ';
	@override String get ok => 'نعم';
	@override String get cancel => 'يلغي';
	@override String get faq => 'أسئلة مكررة';
	@override String get doc => 'وثيقة';
	@override String get htmlTools => 'مجموعة أدوات HTML';
	@override String get download => 'تحميل';
	@override String get loading => 'تحميل...';
	@override String get days => 'أيام';
	@override String get hours => 'ساعات';
	@override String get minutes => 'دقائق';
	@override String get seconds => 'ثانية';
	@override String get milliseconds => 'ميلي ثانية';
	@override String get protocol => 'بروتوكول';
	@override String get search => 'يبحث';
	@override String get custom => 'مخصص';
	@override String get connect => 'يتصل';
	@override String get disconnect => 'قطع الاتصال';
	@override String get connected => 'متصل';
	@override String get disconnected => 'انقطع الاتصال';
	@override String get connecting => 'توصيل';
	@override String get connectTimeout => 'ربط مهلة';
	@override String get timeout => 'انتهت المهلة';
	@override String get timeoutDuration => 'مدة مهلة الانتظار';
	@override String get latency => 'الاستجابة';
	@override String get latencyTest => 'اختبار الاستجابة';
	@override String get networkCheck => 'فحص الشبكة';
	@override String get speedTest => 'اختبار السرعة';
	@override String get language => 'اللغة';
	@override String get next => 'التالي';
	@override String get done => 'منتهي';
	@override String get apply => 'يتقدم';
	@override String get refresh => 'ينعش';
	@override String get retry => 'إعادة المحاولة?';
	@override String get update => 'تجديد';
	@override String get updateInterval => 'الفاصل الزمني للتحديث';
	@override String get updateInterval5mTips => 'الحد الأدنى: 5 م';
	@override String get updateIntervalPreferByProfile => 'إعطاء الأولوية لإعدادات المزود';
	@override String updateFailed({required Object p}) => 'فشل التحديث:${p}';
	@override String get none => 'لا أحد';
	@override String get reset => 'إعادة ضبط';
	@override String get resetConfirm => 'هل أنت متأكد من رغبتك في إعادة ضبط جميع إعدادات التطبيق؟';
	@override String get resetSuccess => 'تمت إعادة ضبط إعدادات التطبيق إلى القيم الافتراضية';
	@override String get resetCoreConfirm => 'هل أنت متأكد من رغبتك في إعادة ضبط إعدادات النواة وتجاوز التكوينات؟';
	@override String get resetCoreSuccess => 'تمت إعادة ضبط إعدادات النواة إلى القيم الافتراضية';
	@override String get authentication => 'التفويض';
	@override String get submit => 'يُقدِّم';
	@override String get user => 'مستخدم';
	@override String get account => 'حساب';
	@override String get password => 'كلمة المرور';
	@override String get decryptPassword => 'فك تشفير كلمة المرور';
	@override String get required => 'مطلوب';
	@override String get go => 'متابعة';
	@override String get sudoPassword => 'كلمة مرور sudo (مطلوبة لوضع TUN)';
	@override String get other => 'آخر';
	@override String get dns => 'DNS';
	@override String get url => 'URL';
	@override String get urlInvalid => 'URL غير صالح';
	@override String get urlCannotEmpty => 'لا يمكن أن يكون الرابط فارغًا';
	@override String get urlTooLong => 'عنوان URL طويل جدًا (>8182)';
	@override String get copyUrl => 'نسخ الرابط';
	@override String get openUrl => 'فتح الرابط';
	@override String get shareUrl => 'شارك الرابط';
	@override String get coreSettingTips => 'ملاحظة: بعد تعديل التكوين، تحتاج إلى إعادة الاتصال حتى يسري مفعوله';
	@override String get overwrite => 'تجاوز';
	@override String get overwriteCustom => 'تجاوزات مخصصة';
	@override String get overwriteAppend => 'تجاوز إضافي';
	@override String get overwriteTips => 'التكوين الأصلي <- تجاوز مخصص <- تجاوز التطبيق';
	@override String get noOverwrite => 'لا تكتب فوق';
	@override String get overwriteSettings => 'تجاوز الإعدادات';
	@override String get diversionTemplates => 'قوالب التوجيه';
	@override String get ruleProviders => 'مجموعات القواعد (RuleSet)';
	@override String get ruleTemplates => 'نموذج القاعدة';
	@override String get proxyGroupsTemplates => 'قوالب المجموعات';
	@override String get proxyGroups => 'مجموعات البروكسي';
	@override String get proxyNodeList => 'قائمة عقد الوكيل';
	@override String proxyNodeFailure({required Object p}) => 'انتهت صلاحية عقد الوكيل التالية وتمت إزالتها تلقائيًا: ${p}';
	@override String get externalController => 'الرقابة الخارجية';
	@override String get secret => 'Secret';
	@override String get tcpConcurrent => 'مصافحة TCP المتزامنة';
	@override String get globalClientFingerprint => 'بصمة TLS العالمية';
	@override String get allowLanAccess => 'الوصول إلى جهاز LAN';
	@override String get mixedPort => 'منفذ الوكيل الهجين';
	@override String get logLevel => 'مستوى السجل';
	@override String get findProcessMode => 'وضع مطابقة العملية';
	@override String get tcpkeepAliveInterval => 'فترة الحفاظ على اتصال TCP';
	@override String get delayTestUrl => 'عنوان URL لاختبار زمن الوصول';
	@override String get delayTestTimeout => 'تأخير مهلة الاختبار (مللي ثانية)';
	@override String get tun => 'TUN';
	@override String get ntp => 'NTP';
	@override String get tls => 'TLS';
	@override String get geo => 'GEO';
	@override String get geoDownloadByProxy => 'تنزيل Geo RuleSet باستخدام وكيل';
	@override String get geoRulesetTips => 'سيتم تحويل Geosite/Geoip إلى مجموعة القواعد المقابلة';
	@override String get asnNotSupportInIosTips => 'بسبب قيود ذاكرة نظام iOS، سيتم تجاهل قواعد IP-ASN وSRC-IP-ASN على نظام iOS.';
	@override String get sniffer => 'شم';
	@override String get userAgent => 'UserAgent';
	@override String get launchAtStartup => 'إطلاق عند بدء التشغيل';
	@override String get launchAtStartupRunAsAdmin => 'يرجى إعادة تشغيل Wmimo كمسؤول';
	@override String get launchAtStartupMacTips => 'يتم تسجيل LaunchAgent للمستخدم (~/Library/LaunchAgents). على macOS 13 والأحدث، إذا لم يبدأ تلقائياً فاسمح لـ Wmimo من إعدادات النظام ← عام ← عناصر تسجيل الدخول.';
	@override String get launchAtStartupLinuxTips => 'يتم إنشاء إدخال بدء تشغيل XDG (~/.config/autostart). عند استخدام AppImage، احتفظ بالملف في مسار ثابت.';
	@override String get launchAtStartupOpenSystemSettings => 'إدارة إعدادات التشغيل التلقائي';
	@override String get launchAtStartupMacTranslocationError => 'يعمل Wmimo من مسار عزل مؤقت في macOS. يُرجى نقل Wmimo.app إلى مجلد التطبيقات قبل تفعيل التشغيل عند بدء النظام.';
	@override String get tunModeRunAsAdmin => 'يتطلب وضع TUN أذونات مسؤول النظام ، يرجى إعادة تشغيل التطبيق كمسؤول';
	@override String get tunSwitchToSystemProxy => 'هل ترغب في التبديل مؤقتًا إلى [وضع وكيل النظام] لمتابعة الاتصال؟';
	@override String get tunCreateAdapterFailedAdmin => 'فشل إنشاء محول الشبكة الظاهرية TUN: Access is denied.\nيتطلب وضع TUN أذونات المسؤول. يرجى النقر بزر الماوس الأيمن واختيار 【تشغيل كمسؤول】، أو إيقاف تشغيل وضع TUN في الشاشة الرئيسية/إعدادات النواة والاتصال باستخدام وكيل النظام.';
	@override String get portableMode => 'الوضع المحمول';
	@override String get portableModeDisableTips => 'إذا كنت بحاجة إلى الخروج من الوضع المحمول، فيرجى الخروج من [Wmimo] وحذف المجلد [portable] يدويًا في نفس الدليل مثل [wmimo.exe]';
	@override String get systemProxy => 'وكيل النظام';
	@override String get autoConnectAfterLaunch => 'اتصال السيارات بعد الإطلاق';
	@override String get autoConnectAtBoot => 'الاتصال التلقائي بعد بدء تشغيل النظام';
	@override String get autoConnectAtBootTips => 'يجب دعم النظام؛ وقد تتطلب بعض الأنظمة أيضًا تمكين [البدء التلقائي].';
	@override String get hideAfterLaunch => 'إخفاء النافذة بعد بدء التشغيل';
	@override String get autoSetSystemProxy => 'وكيل نظام تعيين تلقائي عند الاتصال';
	@override String get bypassSystemProxy => 'أسماء النطاقات المسموح لها بتجاوز وكيل النظام';
	@override String get excludeFromRecent => 'إخفاء من المهام الأخيرة';
	@override String get wakeLock => 'قفل الاستيقاظ';
	@override String get hideVpn => 'إخفاء أيقونة VPN';
	@override String get hideVpnTips => 'سيؤدي تمكين IPv6 إلى فشل هذه الوظيفة';
	@override String get hideDockIcon => 'إخفاء أيقونة Dock';
	@override String get showTrayTraffic => 'إظهار معلومات حركة المرور في شريط النظام';
	@override String get website => 'موقع إلكتروني';
	@override String get homePage => 'الصفحة الرئيسية';
	@override String get rule => 'قاعدة';
	@override String get global => 'عالمي';
	@override String get direct => 'مباشر';
	@override String get block => 'حاجز';
	@override String get qrcode => 'رمز الاستجابة السريعة';
	@override String get qrcodeTooLong => 'النص طويل جدًا لعرضه';
	@override String get qrcodeShare => 'شارك رمز الاستجابة السريعة';
	@override String get textToQrcode => 'رسالة نصية إلى رمز الاستجابة السريعة';
	@override String get qrcodeScan => 'مسح رمز الاستجابة السريعة';
	@override String get qrcodeScanResult => 'نتيجة المسح';
	@override String get qrcodeScanFromImage => 'مسح من الصورة';
	@override String get qrcodeScanFromClipboard => 'من الحافظة';
	@override String get qrcodeRecognized => 'تم التعرف على رمز الاستجابة السريعة';
	@override String get qrcodeDropHint => 'انقر فوق الأزرار أعلاه لالتقاط الشاشة أو تحديد صورة';
	@override String get confirmImport => 'تأكيد الاستيراد';
	@override String get reScan => 'إعادة المسح';
	@override String get qrcodeScanResultFailed => 'فشل في تحليل الصورة ، يرجى التأكد من أن لقطة الشاشة هي رمز QR صالح';
	@override String get qrcodeScanResultEmpty => 'نتيجة الفحص فارغة';
	@override String get screenshot => 'لقطة شاشة';
	@override String get backupAndSync => 'النسخ الاحتياطي والمزامنة';
	@override String get importSuccess => 'استيراد نجاح ';
	@override String get rewriteConfirm => 'سيقوم هذا الملف بكتابة التكوين المحلي الحالي.هل تريد الاستمرار؟';
	@override String get importAndExport => 'استيراد وتصدير';
	@override String get import => 'يستورد';
	@override String get importFromUrl => 'الاستيراد من عنوان URL';
	@override String get export => 'يصدّر';
	@override String get send => 'يرسل';
	@override String get receive => 'تولي';
	@override String get sendConfirm => 'تأكيد الإرسال؟';
	@override String get continueConnectConfirm => 'هل تريد متابعة الاتصال؟';
	@override String get termOfUse => 'شرط الخدمة';
	@override String get privacyPolicy => 'سياسة الخصوصية';
	@override String get log => 'سجل';
	@override String get coreLog => 'سجلات النواة';
	@override String get core => 'النواة';
	@override String get help => 'يساعد';
	@override String get tutorial => 'درس تعليمي';
	@override String get board => 'لوحة';
	@override String get boardOnline => 'استخدام اللوحة عبر الإنترنت';
	@override String get boardOnlineUrl => 'عنوان URL للوحة عبر الإنترنت';
	@override String get boardLocalPort => 'منفذ اللوحة المحلية';
	@override String get connections => 'الاتصالات النشطة';
	@override String get closeAllConnections => 'إغلاق جميع الاتصالات';
	@override String get searchConnections => 'بحث في الاتصالات (النطاق/IP/القاعدة/العملية)';
	@override String get noFilterResults => 'لا توجد اتصالات مطابقة';
	@override String get searchRules => 'بحث في القواعد (النوع/الحمولة/الوكيل)';
	@override String get searchProfiles => 'البحث في الملفات الشخصية (الاسم/الرابط/الملاحظة)';
	@override String get searchProxies => 'بحث في الوكلاء (الاسم/المنطقة/Regex)';
	@override String get noMatchingProfiles => 'لم يتم العثور على ملفات تعريف مطابقة';
	@override String get rules => 'قواعد التوجيه';
	@override String get clear => 'مسح';
	@override String get copySuccess => 'تم النسخ';
	@override String get alwayOnVPN => 'اتصال مفتوح دائمًا';
	@override String get disableFontScaler => 'تعطيل تحجيم الخط(يسري مفعوله بعد إعادة التشغيل)';
	@override String get autoOrientation => 'تدوير تلقائي مع الشاشة';
	@override String get restartTakesEffect => 'يسري بعد إعادة التشغيل';
	@override String get reconnectTakesEffect => 'سيتم تطبيقه بعد إعادة الاتصال.';
	@override String get runtimeProfile => 'تكوين وقت التشغيل';
	@override String get willCompleteAfterRebootInstall => 'يرجى إعادة تشغيل جهازك لإكمال تثبيت توسيع النظام';
	@override String get willCompleteAfterRebootUninstall => 'يرجى إعادة تشغيل جهازك لإكمال إلغاء تثبيت ملحق النظام';
	@override String get requestNeedsUserApproval => '١. يُرجى السماح لـ Wmimo بتثبيت ملحقات النظام من [إعدادات النظام] - [الخصوصية والأمان]. ٢. : [إعدادات النظام] - [عام] - [عناصر تسجيل الدخول والملحقات - ملحقات الشبكة] فعّل [wmimoServiceSE]. أعد الاتصال بعد الانتهاء.';
	@override String get FullDiskAccessPermissionRequired => 'يرجى تمكين إذن wmimoServiceSE في [إعدادات النظام]-[الخصوصية والأمان]-[الوصول الكامل للقرص] وإعادة الاتصال.';
	@override String get proxy => 'التمثيل';
	@override String get theme => 'سمة';
	@override String get tvMode => 'وضع التلفزيون';
	@override String get autoUpdate => 'التحديثات التلقائية';
	@override String get updateChannel => 'تحديث القنوات تلقائيا';
	@override String get onlineCustomerService => 'خدمة العملاء عبر الإنترنت';
	@override String get subscriptionChannel => 'قناة الاشتراك';
	@override String hasNewVersion({required Object p}) => 'تحديث الإصدار ${p}';
	@override String get autoDownloadPkg => 'تنزيل حزم التحديث تلقائيًا';
	@override String get devOptions => 'خيارات للمطور';
	@override String get joinUs => 'انضم إلينا';
	@override String get about => 'عن';
	@override String get name => 'اسم';
	@override String get version => 'إصدار';
	@override String get notice => 'يلاحظ';
	@override String get sort => 'إعادة ترتيب';
	@override String get recommended => 'يوصي';
	@override String innerError({required Object p}) => 'خطأ داخلي: ${p}';
	@override String get share => 'يشارك';
	@override String get importFromClipboard => 'استيراد من الحافظة';
	@override String get exportToClipboard => 'تصدير إلى الحافظة';
	@override String get server => 'الخادم';
	@override String get port => 'ميناء';
	@override String get donate => 'يتبرع';
	@override String get setting => 'إعدادات';
	@override String get settingCore => 'إعدادات النواة';
	@override String get settingApp => 'إعدادات التطبيق';
	@override String get coreOverwrite => 'تجاوز إعدادات النواة';
	@override String get iCloud => 'iCloud';
	@override String get webdav => 'Webdav';
	@override String get lanSync => 'LAN SYNC';
	@override String get lanSyncNotQuitTips => 'لا تخرج من هذه الواجهة قبل اكتمال التزامن';
	@override String get deviceNoSpace => 'مساحة غير كافيه في القرص';
	@override String get hideSystemApp => 'إخفاء تطبيقات النظام';
	@override String get hideAppIcon => 'إخفاء أيقونة التطبيق';
	@override String get openDir => 'فتح دليل الملف';
	@override String get type => 'النوع';
	@override String get fileChoose => 'حدد الملف';
	@override String get filePathCannotEmpty => 'لا يمكن أن يكون مسار الملف فارغًا';
	@override String fileNotExist({required Object p}) => 'الملف غير موجود: ${p}';
	@override String fileTypeInvalid({required Object p}) => 'نوع الملف غير صالح:${p}';
	@override String get uwpExemption => 'إعفاء عزل شبكة UWP';
	@override String get getProfile => 'الحصول على اشتراك';
	@override String get buyProfile => 'شراء اشتراك';
	@override String get addProfile => 'إضافة اشتراك';
	@override String get myProfiles => 'الاشتراكات';
	@override String get profileEdit => 'تعديل الاشتراك';
	@override String get profileNeedActive => 'يرجى أولاً تعيين هذا الملف كملف التعريف الحالي، ثم بدء الاتصال/إعادة الاتصال';
	@override String get profileDownloadBackupChannel => 'تمكين قناة التنزيل الاحتياطية';
	@override String get profileDownloadBackupChannelTips => 'قناة تنزيل عبر الوكيل توفرها Wmimo (لا يتم تخزين أي معلومات)';
	@override String get profileEditReloadAfterProfileUpdate => 'إعادة التحميل بعد تحديث الملف الشخصي';
	@override String get profileRulesAppendApplePush => 'إضافة قواعد إشعارات Apple Push';
	@override String get profileRulesAppendProxyTips => 'سيتم تعيين القواعد تلقائيًا إلى أول وكيل في [proxy-groups] من التكوين الأصلي يكون نوعه [url-test] أو [select]';
	@override String get profileImport => 'استيراد ملف الإعدادات';
	@override String get profileAddUrlOrContent => 'إضافة رابط الاشتراك';
	@override String get profileUrlOrContent => 'رابط الاشتراك / المحتوى';
	@override String get profileUrlOrContentHit => 'رابط الاشتراك أو المحتوى [مطلوب]';
	@override String get profileUrlOrContentCannotEmpty => 'لا يمكن أن يكون رابط الاشتراك فارغاً';
	@override String get overview => 'نظرة عامة';
	@override String get trafficStats => 'إحصائيات البيانات';
	@override String get realtimeMonitor => 'مراقبة في الوقت الفعلي';
	@override String get realtimeUpload => 'الرفع الفعلي';
	@override String get realtimeDownload => 'التحميل الفعلي';
	@override String get sessionUpload => 'رفع الجلسة';
	@override String get sessionDownload => 'تحميل الجلسة';
	@override String get planUsage => 'استهلاك الباقة';
	@override String get memoryUsage => 'الذاكرة';
	@override String get remaining => 'المتبقي';
	@override String get expireTime => 'تاريخ الانتهاء';
	@override String get tunMode => 'وضع TUN';
	@override String daysAgo({required Object p}) => 'منذ ${p} أيام';
	@override String hoursAgo({required Object p}) => 'منذ ${p} ساعات';
	@override String get lessThanOneHourAgo => 'أقل من ساعة';
	@override String get inUse => 'قيد الاستخدام';
	@override String get remoteSubscription => 'اشتراك عن بُعد';
	@override String get noTrafficData => 'لا توجد إحصائيات للاستخدام';
	@override String get localProfile => 'ملف محلي';
	@override String get viewYamlConfig => 'عرض تكوين YAML';
	@override String get editYamlConfig => 'تعديل تكوين YAML';
	@override String get copySubscriptionUrl => 'نسخ رابط الاشتراك';
	@override String get qrCode => 'رمز الاستجابة السريعة';
	@override String get deleteProfile => 'حذف الإعدادات';
	@override String get noProfilesYet => 'لا توجد اشتراكات مضافة بعد';
	@override String get addProfilePrompt => 'انقر على + في الأعلى لإضافة رابط أو استيراد ملف';
	@override String get subscriptionUrlCopied => 'تم نسخ رابط الاشتراك إلى الحافظة';
	@override String autoGroupTip({required Object group, required Object type}) => '«${group}» هي مجموعة سياسات تلقائية (${type}). لتحديد عقدة يدويًا، يُرجى التبديل في مجموعات السياسات اليدوية.';
	@override String switchNodeFailed({required Object p}) => 'فشل تبديل العقدة: ${p}';
	@override String nodeSelected({required Object p}) => 'العقدة المحددة: ${p}';
	@override String get startingCoreAndTesting => 'جارٍ تشغيل النواة واختبار السرعة...';
	@override String chartMinutes({required Object p}) => '${p} دقيقة';
	@override String get chartUpload => 'رفع';
	@override String get chartDownload => 'تنزيل';
	@override String get author => 'المؤلف';
	@override String get githubRepo => 'مستودع مفتوح المصدر';
	@override String get openSourceLicense => 'ترخيص مفتوح المصدر';
	@override String get submitFeedback => 'إرسال التعليقات والملاحظات';
	@override String get copiedToClipboard => 'تم النسخ إلى الحافظة';
	@override String get autoScrollEnabled => 'التمرير التلقائي مفعّل';
	@override String get autoScrollDisabled => 'التمرير التلقائي معطّل';
	@override String get pauseLogs => 'إيقاف السجلات مؤقتاً';
	@override String get resumeLogs => 'استئناف السجلات الحية';
	@override String get scrollToLatest => 'التمرير إلى الأحدث';
	@override String get scrollToBottom => 'التمرير إلى الأسفل';
	@override String newLogsCount({required Object p}) => '(${p} سجلات جديدة)';
	@override String get copiedLogContent => 'تم نسخ محتوى السجل';
	@override String get copyLog => 'نسخ السجل';
	@override String get noLogsPrompt => 'لا توجد سجلات بعد. ستظهر بعد بدء البروكسي.';
	@override String get searchLogsHint => ' (IP, النطاق, القاعدة, الخطأ...)';
	@override String get offlinePreviewPrompt => 'معاينة غير متصلة. ابدأ البروكسي لتفعيل التوجيه واختبار السرعة.';
	@override String get manualSelect => 'اختيار يدوي';
	@override String get autoSelect => 'اختيار تلقائي';
	@override String get speedTestGroup => 'اختبار سرعة المجموعة';
	@override String get pause => 'إيقاف مؤقت';
	@override String get resume => 'استئناف';
	@override String get ipInfo => 'معلومات IP';
	@override String get ipFetching => 'جارٍ جلب معلومات IP...';
	@override String get ipCopied => 'تم نسخ عنوان IP إلى الحافظة';
	@override String get ipLocation => 'الموقع';
	@override String get ipIsp => 'مزود الخدمة';
	@override String get ipTapToFetch => 'انقر لجلب معلومات IP';
	@override String get ipProxy => 'مخرج الوكيل';
	@override String get ipDirect => 'اتصال مباشر محلي';
	@override String get ipAsn => 'ASN';
	@override String get ipOrg => 'المنظمة';
	@override String get ipTimezone => 'المنطقة الزمنية';
	@override String get ipCoordinates => 'الإحداثيات';
	@override String get ipMoreDetails => 'مزيد من التفاصيل';
	@override String get ipLessDetails => 'طي التفاصيل';
	@override String get collapseAll => 'طي جميع المجموعات';
	@override String get expandAll => 'توسيع جميع المجموعات';
	@override String get donateTitle => 'دعم Wmimo';
	@override String get donateThankYou => 'Wmimo مجاني ومفتوح المصدر. إذا كان يجعل تجربتك على الشبكة أكثر سلاسة، فإن دعمك يساعد في استمرار تطويره وصيانته.';
	@override String get tokenCurrency => 'العملة';
	@override String get networkChain => 'الشبكة';
	@override String get depositAddress => 'عنوان إيداع APTOS';
	@override String get clickToCopy => 'انقر للنسخ';
	@override String get copyAddressBtn => 'نسخ العنوان';
	@override String get donateAddressCopied => 'تم نسخ العنوان. شكراً لدعمك.';
	@override String get donateTip => 'يرجى التأكد من اختيار شبكة APTOS قبل التحويل. متوافق مع Bybit وأي محفظة تدعم Aptos.';
	@override String get qrcodeParsing => 'جارٍ تحليل رمز الاستجابة السريعة...';
	@override String get qrcodeNotFound => 'لم يتم العثور على رمز الاستجابة السريعة';
	@override String get qrcodeSupportHint => 'يدعم تحليل رموز QR للاشتراكات والعقد والتكوينات';
	@override String get qrcodeCameraHint => 'وجّه رمز QR داخل الإطار للمسح تلقائيًا';
	@override String get flashlight => 'فلاش';
	@override String get screenshotDesc => 'التقاط الشاشة';
	@override String get fromImageDesc => 'صورة محلية';
	@override String get fromClipboardDesc => 'قراءة الحافظة';
	@override String get errorPrompt => 'خطأ';
	@override String get copied => 'تم النسخ';
	@override String get sortAndFilterNodes => 'فرز وتصفية العقد';
	@override String get sortOptions => 'خيارات الفرز';
	@override String get sortDefault => 'الافتراضي';
	@override String get sortLatency => 'ترتيب حسب التأخير';
	@override String get sortName => 'بالاسم (A-Z)';
	@override String get sortRegion => 'حسب المنطقة';
	@override String get filterOptions => 'خيارات التصفية';
	@override String portableUpdateTip({required Object version}) => 'تم اكتشاف الوضع المحمول:\nالتحديث التلقائي داخل التطبيق غير مدعوم في الوضع المحمول. يرجى تنزيل أحدث ملف ZIP محمول واستخراجه للاستبدال.\n\nأحدث إصدار: v${version}';
	@override String get portableModeTipTitle => 'إشعار الوضع المحمول';
	@override String get noNodesToSpeedTest => 'لا توجد عقد متاحة للاختبار';
	@override String alreadyLatestVersion({required Object version}) => 'أحدث إصدار بالفعل (v${version})';
	@override String get checkUpdateFailed => 'فشل التحقق من وجود تحديثات، يرجى التحقق من اتصالك بالشبكة';
	@override String get hideTimeoutNodes => 'إخفاء العقد المنتهية وغير المتاحة';
	@override String get hideTimeoutNodesDesc => 'تصفية العقد التي فشل اختبارها أو انتهت مهلتها تلقائيًا';
	@override String get speedtestScenario => 'سيناريو اختبار السرعة الحالي';
	@override String get speedtestScenarioSwitch => 'تبديل سيناريو اختبار السرعة';
	@override String get speedtestScenarioDesc => 'اختر أهدافًا مختلفة لاختبار الاستجابة والاتصال الفعلي';
	@override String get speedtestAllNodes => 'اختبار جميع العقد';
	@override String get retestTimeoutNodes => 'إعادة اختبار العقد المنتهية فقط';
	@override String switchedTargetScenario({required Object target}) => 'تم التبديل إلى السيناريو: ${target}';
	@override String get notTested => 'لم يتم الاختبار';
	@override String get timeoutOrFailed => 'مهلة منتهية / غير قابل للوصول';
	@override String get identifiedRegion => 'المنطقة';
	@override String get nodeProtocol => 'البروتوكول';
	@override String get currentLatency => 'الاستجابة';
	@override String get testScenario => 'سيناريو الاختبار';
	@override String get belongsToGroup => 'المجموعة';
	@override String get copyNodeName => 'نسخ الاسم';
	@override String get nodeNameCopied => 'تم نسخ اسم العقدة';
	@override String get testSingleNode => 'اختبار العقدة';
	@override String get selectThisNode => 'تحديد هذه العقدة';
	@override String get allNodesNormal => 'جميع العقد متاحة وتعمل بشكل طبيعي، لا حاجة لإعادة الاختبار';
	@override String get customUrlPrompt => 'عنوان URL مخصص (مثل http://...)';
	@override String get customTarget => 'هدف مخصص';
	@override String get downloadFailedTip => 'فشل تنزيل حزمة التحديث، يرجى التحقق من الشبكة أو التنزيل من موقع الويب.';
	@override String discoveredNewVersion({required Object version}) => 'تم اكتشاف إصدار جديد: v${version}';
	@override String get preparingUpdate => 'جارٍ التحضير لبدء التحديث...';
	@override String get downloadingPackage => 'جارٍ تنزيل حزمة التحديث، يرجى الانتظار...';
	@override String get downloadUpdateNow => 'تنزيل التحديث الآن';
	@override String get downloadFromWeb => 'التنزيل من موقع الويب';
	@override String get switchSource => 'تبديل';
	@override String get serverSwitch => 'خادم اختبار السرعة';
	@override String get autoDetectBest => 'اكتشاف الأفضل تلقائيًا';
	@override String get serverSwitchDesc => 'اختر شبكة CDN أو هدفًا مخصصًا لاختبار الاتصال';
	@override String autoSelectedBest({required Object server, required Object ping}) => 'تم اختيار أفضل خادم تلقائيًا: ${server} (${ping} ms)';
	@override String get networkGradeTitle => 'تقييم جودة الشبكة';
	@override String get copyReport => 'نسخ التقرير';
	@override String get reportCopied => 'تم نسخ التقرير إلى الحافظة، جاهز للمشاركة';
	@override String get gamingExperience => 'ألعاب الفيديو';
	@override String get streamingExperience => 'البث المرئي';
	@override String get meetingExperience => 'مكالمات الفيديو';
	@override String get customSpeedtestUrl => 'عنوان URL مخصص للتنزيل (https://...)';
	@override String get customSpeedtestSource => 'مصدر اختبار مخصص';
	@override String get userSpecifiedUrl => 'عنوان URL محدد من المستخدم';
	@override String cannotBeEmpty({required Object item}) => 'لا يمكن أن يكون ${item} فارغًا';
	@override String alreadyExists({required Object item}) => '${item} موجود بالفعل';
	@override String installFailedWithCode({required Object installer, required Object code}) => 'فشل تثبيت ${installer}، الرمز: ${code}';
	@override String get resetSystemProxy => 'إصلاح الشبكة / إعادة تعيين وكيل النظام';
	@override String get resetSystemProxyDesc => 'مسح إعدادات وكيل النظام المتبقية وتحديث الشبكة لحل مشاكل انقطاع الاتصال';
	@override String get resetSystemProxySuccess => 'تمت استعادة إعدادات الوكيل وعادت الشبكة للعمل';
	@override String get networkDiagnostics => 'فحص الشبكة والإصلاح الذاتي';
	@override String get networkDiagnosticsDesc => 'فحص محول الشبكة، DNS، منافذ النواة وحالة الوكيل بنقرة واحدة';
	@override String get sortLatencyDesc => 'أعلى زمن انتقال';
	@override String get sortNameDesc => 'الاسم Z-A';
	@override String get sortMultiplier => 'أقل مضاعف';
	@override String get uwpLoopback => 'أداة إعفاء الاسترجاع الداخلي UWP';
	@override String get uwpLoopbackDesc => 'السماح لتطبيقات UWP باستخدام الوكيل المحلي';
	@override String get uwpExemptAllCommon => 'إعفاء التطبيقات الموصى بها';
	@override String get uwpApplySuccess => 'تم تطبيق قواعد إعفاء UWP بنجاح';
	@override String get common => 'شائع';
	@override String get exempted => 'معفى';
	@override String get notExempted => 'غير معفى';
	@override String get deselectAll => 'إلغاء تحديد الكل';
	@override String get userApps => 'تطبيقات المستخدم';
	@override String get systemApps => 'تطبيقات النظام';
	@override String get selectedOnly => 'المحدد';
	@override String get proxySelectedMode => 'توكيل التطبيقات المحددة فقط';
	@override String get proxySelectedModeDesc => 'تمر التطبيقات المحددة عبر الوكيل، والباقي يتصل مباشرة';
	@override String get bypassSelectedMode => 'تجاوز التطبيقات المحددة';
	@override String get bypassSelectedModeDesc => 'تتصل التطبيقات المحددة مباشرة، والباقي يمر عبر الوكيل';
	@override String get invertSelection => 'عكس التحديد';
	@override String get all => 'الكل';
	@override String get showAppIcon => 'إظهار أيقونة التطبيق';
	@override String get proxySelection => 'اختيار البروكسي';
	@override String get regionHk => '🇭🇰 هونغ كونغ';
	@override String get regionJp => '🇯🇵 اليابان';
	@override String get regionSg => '🇸🇬 سنغافورة';
	@override String get regionTw => '🇹🇼 تايوان';
	@override String get regionUs => '🇺🇸 الولايات المتحدة';
	@override String get regionKr => '🇰🇷 كوريا الجنوبية';
	@override String get macMoveToApplications => 'يرجى نقل Wmimo إلى مجلد التطبيقات قبل التشغيل';
	@override String get notifCurrentNode => 'الخادم الحالي';
	@override String get notifMode => 'الوضع';
	@override String get notifPort => 'المنفذ';
	@override String get notifProfile => 'الملف الشخصي';
	@override String get notifDisconnect => 'قطع الاتصال';
	@override String get notifSwitchNode => 'تبديل الخادم';
	@override String get notifVpnConnected => 'بروكسي VPN متصل';
	@override String get connectionDetails => 'تفاصيل الاتصال';
	@override String get sourceAddress => 'عنوان المصدر';
	@override String get destinationAddress => 'عنوان الوجهة';
	@override String get host => 'المضيف';
	@override String get process => 'العملية';
	@override String get processPath => 'مسار العملية';
	@override String get proxyChain => 'سلسلة الوكيل';
	@override String get networkProtocol => 'البروتوكول';
	@override String get trafficUpload => 'حركة الرفع';
	@override String get trafficDownload => 'حركة التنزيل';
	@override String get connectionDuration => 'المدة';
	@override String get connectionStart => 'وقت البدء';
	@override String get copyHost => 'نسخ المضيف';
	@override String get copyAllDetails => 'نسخ جميع التفاصيل';
	@override String get closeThisConnection => 'إغلاق الاتصال';
	@override String get sortByDownload => 'حسب التنزيل';
	@override String get sortByUpload => 'حسب الرفع';
	@override String get sortBySpeed => 'حسب السرعة';
	@override String get sortByDuration => 'حسب المدة';
	@override String get sortByHost => 'حسب المضيف';
	@override String get realtimeSpeed => 'السرعة اللحظية';
	@override String get totalUpload => 'إجمالي الرفع';
	@override String get totalDownload => 'إجمالي التنزيل';
	@override String get activeConnections => 'نشط';
	@override String get openInFolder => 'إظهار في المجلد';
	@override String get openProfilesDir => 'فتح مجلد الملفات الشخصية';
	@override String get profilePatches => 'تجاوز الملف الشخصي';
	@override String nodeCount({required Object p}) => '${p} عقدة';
	@override String get copyFilePath => 'نسخ مسار الملف';
	@override String get duplicateProfile => 'تكرار الملف الشخصي';
	@override String get useThisProfile => 'استخدام هذا الملف الشخصي';
	@override String get websiteTest => 'اختبار المواقع';
	@override String get testAll => 'اختبار الكل';
	@override String get addTestWebsite => 'إضافة موقع للاختبار';
	@override String get websiteName => 'اسم الموقع';
	@override String get websiteUrl => 'رابط الاختبار';
	@override String get websiteNameHint => 'اسم الموقع (مثل Cloudflare)';
	@override String get websiteInputEmpty => 'يرجى إدخال اسم الموقع ورابط URL';
	@override String get autoRefresh => 'تحديث تلقائي';
	@override String get currentProfile => 'الملف الحالي';
	@override String get quickActions => 'إجراءات سريعة';
	@override String get fastest => 'الأسرع';
	@override String get hideTimeout => 'إخفاء المنتهية مهلتها';
	@override String get filteredTimeout => 'تمت تصفية المنتهية مهلتها';
	@override String get tunDeviceCreateFailed => 'فشل إنشاء محول الشبكة الافتراضي TUN';
	@override String get test => 'اختبار';
	@override String get addWebsite => 'إضافة موقع';
	@override String get maxWebsitesReached => 'يمكن إضافة ما يصل إلى 6 مواقع اختبار كحد أقصى';
	@override String get sideBySideLayout => 'تخطيط متوازي';
	@override String get sideBySideLayoutTips => 'عرض البطاقات والاشتراكات جنباً إلى جنب على الشاشات العريضة';
	@override String get uiAnimations => 'رسوميات الواجهة المتحركة';
	@override String get uiAnimationsTips => 'تفعيل الانتقالات السلسة عند تبديل الصفحات ومؤشرات الحالة وطي البطاقات';
	@override String get homeCardsManage => 'إدارة بطاقات الواجهة';
	@override String get homeCardsManageTips => 'تخصيص البطاقات المعروضة في الشاشة الرئيسية';
	@override String get cardTrafficChart => 'مخطط حركة المرور';
	@override String get cardWebsiteTest => 'اختبار استجابة المواقع';
	@override String get cardIpInfo => 'معلومات IP والمنفذ';
	@override String get cardSubscription => 'الاشتراك والحصة';
	@override String get cardQuickActions => 'أدوات سريعة';
	@override String get resetDefaultCards => 'استعادة الافتراضي';
	@override String get collapseAllCards => 'طي الكل';
	@override String get expandAllCards => 'توسيع الكل';
	@override String get sectionGeneral => 'عام والنواة';
	@override String get sectionRoutingTools => 'التوجيه والسلسلة والتشخيص';
	@override String get sectionData => 'البيانات والمزامنة';
	@override String get sectionSupport => 'المساعدة وحول التطبيق';
	@override String get sectionAppearance => 'المظهر والسلوك';
	@override String get sectionNetworkSub => 'اختبار السرعة والطلبات';
	@override String get sectionDesktop => 'تكامل سطح المكتب (بدء التشغيل وشريط المهام والوكيل)';
	@override String get sectionMobile => 'إبقاء العمل بالخلفية والأذونات';
	@override String get sectionLaunchConnect => 'التشغيل والاتصال';
	@override String get sectionUpdates => 'التحديثات';
	@override String get sectionReset => 'إعادة التعيين';
	@override String get sectionCoreBasic => 'الاستماع والتحكم';
	@override String get sectionCoreRouting => 'التوجيه وTUN والوصول';
	@override String get sectionCoreRules => 'القواعد والاستبدال';
	@override String get sectionCoreProtocol => 'النقل والبروتوكولات';
	@override String get sectionCoreServices => 'خدمات النواة';
	@override String get batteryOptimization => 'تحسين البطارية (العمل بالخلفية)';
	@override String get batteryOptimizationExempted => 'مستثنى';
	@override String get batteryOptimizationRestricted => 'مقيّد (اضغط للسماح)';
	@override String get appPermissionsSettings => 'أذونات التطبيق في النظام';
	@override String get previewFinalConfig => 'معاينة التكوين النهائي للنواة';
	@override String filterCategory({required Object p}) => 'تصفية ${p}';
	@override String get directModeBannerTip => 'وضع الاتصال المباشر نشط. تمر جميع حركة المرور مباشرة دون استخدام عقد الوكيل.';
	@override String get iconUrlOptional => 'رابط الأيقونة (اتركه فارغاً لجلب Favicon تلقائياً)';
	@override String get schemeConnectConfirm => 'طلب خارجي يريد الاتصال بالوكيل. هل تسمح؟';
	@override String get schemeDisconnectConfirm => 'طلب خارجي يريد قطع الاتصال بالوكيل. هل تسمح؟';
	@override String get schemeReconnectConfirm => 'طلب خارجي يريد إعادة الاتصال بالوكيل. هل تسمح؟';
	@override String get tvModeTips => 'محسّن لتلفزيون أندرويد وجهاز التحكم: تنقل سلس بالأسهم، إدخال منبثق بزر التأكيد وإطار تركيز واضح';
	@override String get tapQrToEnlarge => 'اضغط على رمز QR للتكبير';
	@override String get keepVpnOnTaskRemoved => 'إبقاء الاتصال عند إزالة المهمة بالخلفية';
	@override String get keepVpnOnTaskRemovedTips => 'يستمر اتصال VPN عند إزالة التطبيق من الأخيرة؛ أوقفه من زر القطع في شريط الإشعارات';
	@override String get tunMtuTips => 'الموصى به 1280-1500 (الافتراضي 1500) وحتى 9000 للإطارات الضخمة؛ أعد توصيل TUN بعد التغيير';
	@override String get mergeProfiles => 'دمج الاشتراكات';
	@override String get mergeProfilesDesc => 'تجميع عقد عدة اشتراكات في ملف واحد مع تصفية حسب المصدر';
	@override String get mergeProfilesBadge => 'مدمج';
	@override String get mergeSelectSources => 'اختر الاشتراكات المصدرية (2 على الأقل)';
	@override String get mergeMinTwoError => 'يرجى اختيار ملفين مصدريين على الأقل';
	@override String get mergeRuleSource => 'مصدر قواعد التوجيه';
	@override String get mergeRuleDefault => 'القواعد الافتراضية المدمجة';
	@override String get loadBalanceStrategy => 'استراتيجية توزيع الحمل';
	@override String get loadBalanceRoundRobin => 'تبديل دوري (round-robin)';
	@override String get loadBalanceConsistentHash => 'تجزئة متسقة (consistent-hashing)';
	@override String get loadBalanceRoundRobinTip => 'توزيع الطلبات بالتناوب بين العقد المتاحة بدلا من تثبيت الوجهة على عقدة واحدة';
	@override String get allSources => 'جميع المصادر';
}

// Path: permission
class _Translations$permission$ar implements Translations$permission$en {
	_Translations$permission$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get camera => 'الكاميرا';
	@override String get screen => 'تسجيل الشاشة';
	@override String get appQuery => 'الحصول على قائمة التطبيقات';
	@override String request({required Object p}) => 'تمكين أذونات [${p}]';
	@override String requestNeed({required Object p}) => 'الرجاء تفعيل إذن [${p}]';
}

// Path: tls
class _Translations$tls$ar implements Translations$tls$en {
	_Translations$tls$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get insecure => 'تخطي التحقق من الشهادة';
	@override String get certificate => 'شهادة';
	@override String get privateKey => 'المفتاح الخاص';
	@override String get customTrustCert => 'شهادات مخصصة';
}

// Path: tun
class _Translations$tun$ar implements Translations$tun$en {
	_Translations$tun$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get stack => 'مكدس الشبكة';
	@override String get stackGvisor => 'gVisor';
	@override String get stackGvisorDesc => 'مكدس شبكة مساحة المستخدم، استقرار وتوافق عاليان';
	@override String get stackSystem => 'System';
	@override String get stackSystemDesc => 'مكدس شبكة نظام التشغيل الأصلي، أداء عالي يعتمد على النظام';
	@override String get stackMixed => 'Mixed';
	@override String get stackMixedDesc => 'وضع مكدس الشبكة المختلط، توازن بين الأداء والتوافق';
	@override String get stackMips => 'MIPS (Mihomo IP Stack)';
	@override String get stackMipsDesc => 'مكدس IP عالي الأداء من Mihomo بإنتاجية عالية ووقت استجابة منخفض';
	@override String get inet4Address => 'نطاق عناوين IPv4';
	@override String get inet6Address => 'نطاق عناوين IPv6';
	@override String get dnsHijack => 'اختطاف DNS';
	@override String get strictRoute => 'التوجيه الصارم';
	@override String get tunDefaultRoute => 'المسار الافتراضي';
	@override String get icmpForward => 'توجيه رسائل ICMP';
	@override String get allowBypass => 'السماح للتطبيقات بتجاوز VPN';
	@override String get appendHttpProxy => 'إلحاق وكيل HTTP إلى VPN';
	@override String get bypassHttpProxyDomain => 'المجالات المسموح لها بتجاوز وكيل HTTP';
}

// Path: dns
class _Translations$dns$ar implements Translations$dns$en {
	_Translations$dns$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get listen => 'كلمة الاستماع';
	@override String get fakeIp => 'fake-ip';
	@override String get fallback => 'Fallback';
	@override String get preferH3 => 'أولوية DoH H3';
	@override String get useHosts => 'استخدام المضيفين';
	@override String get useSystemHosts => 'استخدام مضيفات النظام';
	@override String get enhancedMode => 'الوضع المحسّن';
	@override String get fakeIPFilterMode => 'وضع التصفية ${_root.dns.fakeIp}';
	@override String get fakeIPFilter => '${_root.dns.fakeIp} التصفية';
	@override String get respectRules => 'اتبع القواعد';
	@override String get nameServer => 'خادم DNS';
	@override String get defaultNameServer => '${_root.meta.byDefault} ${_root.dns.nameServer}';
	@override String get proxyNameServer => '${_root.meta.proxy} ${_root.dns.nameServer}';
	@override String get directNameServer => '${_root.meta.direct} ${_root.dns.nameServer}';
	@override String get fallbackNameServer => '${_root.dns.fallback} ${_root.dns.nameServer}';
	@override String get fallbackGeoIp => '${_root.dns.fallback} GeoIp';
	@override String get fallbackGeoIpCode => '${_root.dns.fallback} GeoIpCode';
	@override String get flushCache => 'مسح ذاكرة التخزين المؤقت لـ DNS';
	@override String get flushCacheSuccess => 'تم مسح ذاكرة التخزين المؤقت لـ DNS و Fake-IP بنجاح';
	@override String get presets => 'إعدادات DNS المسبقة السريعة';
	@override String get presetSpeed => 'مكدس مزدوج عالي السرعة';
	@override String get presetSpeedDesc => 'AliDNS DoH3 + DNSPod DoH: اتصال محلي فوري وتوجيه ذكي';
	@override String get presetSecure => 'مكافحة التلوث والخصوصية';
	@override String get presetSecureDesc => 'Cloudflare DoH3 + Google DoH: منع الاختطاف والرقابة';
	@override String get presetAdGuard => 'حظر الإعلانات مع AdGuard';
	@override String get presetAdGuardDesc => 'AdGuard DoQ + AliDNS DoH: تصفية الإعلانات وحماية الخصوصية';
	@override String get overwriteDesc => 'تجاوز إعدادات DNS من ملفات تعريف الاشتراك';
	@override String get enableDesc => 'تمكين محلل DNS المخصص';
	@override String get resetFakeIpFilter => 'استعادة الافتراضيات';
	@override String get resetFakeIpFilterConfirm => 'هل أنت متأكد أنك تريد استعادة قائمة تصفية Fake-IP الموصى بها؟';
	@override String get dnsTester => 'تشخيص استعلام DNS المباشر';
	@override String get testQuery => 'اختبار';
	@override String get fakeIpDetected => 'تمت مطابقة Fake-IP';
	@override String get realIpDetected => 'عنوان IP عام حقيقي';
	@override String get addServer => 'إضافة خادم DNS';
	@override String get geoAssetsTitle => 'قواعد بيانات GEO غير المتصلة';
	@override String get geoAssetsDesc => 'إدارة قواعد نطاق GeoSite وقواعد بيانات GeoIP و ASN';
	@override String get cdnSource => 'مرآة CDN للتنزيل';
	@override String get updateAll => 'تحديث الكل';
	@override String get updateSuccess => 'نجح التحديث';
	@override String get updateFailed => 'فشل التحديث';
	@override String get addPresetServer => 'إضافة DNS محدد مسبقًا';
	@override String manageFakeIpFilter({required Object p}) => 'إدارة قائمة التصفية (${p})';
	@override String fakeIpFilterDesc({required Object p}) => '${p} قواعد نطاق تتجاوز تحليل Fake-IP لتجنب مشكلات العزل في الشبكة.';
	@override String get geoInstalled => 'مُثبّت';
	@override String get geoNotInstalled => 'غير مُثبّت';
	@override String get geoNeverUpdated => 'أبداً';
	@override String get geoDownloading => 'جارٍ التنزيل...';
	@override String geoIntervalHours({required Object p}) => '${p} س';
	@override String geoIntervalDays({required Object p}) => '${p} ي';
	@override String get cdnJsdelivrName => 'شبكة jsDelivr العالمية (موصى به)';
	@override String get cdnJsdelivrDesc => 'تسريع عبر عقد Cloudflare الطرفية للتنزيل المباشر';
	@override String get cdnFastgitName => 'مرآة GitHub عالية السرعة (اتصال مباشر)';
	@override String get cdnFastgitDesc => 'مرآة وكيل عكسي لإصدارات GitHub للتنزيل بدون وكيل';
	@override String get cdnGithubName => 'مصدر GitHub الرسمي (MetaCubeX)';
	@override String get cdnGithubDesc => 'مستودع إصدارات MetaCubeX الرسمي';
	@override String get assetGeositeName => 'قاعدة بيانات توجيه النطاقات GeoSite';
	@override String get assetGeositeDesc => 'تصنيفات النطاقات لتوجيه قواعد GEOSITE بدقة';
	@override String get assetGeoipName => 'قاعدة بيانات توجيه GeoIP';
	@override String get assetGeoipDesc => 'بيانات نطاقات IP العالمية لمطابقة قواعد GEOIP';
	@override String get assetCountryName => 'قاعدة بيانات الدول GeoLite2 (MMDB)';
	@override String get assetCountryDesc => 'قاعدة بيانات أساسية للاستعلام السريع عن دولة IP وحماية DNS في النواة';
	@override String get assetAsnName => 'قاعدة بيانات الأنظمة المستقلة GeoLite2 ASN';
	@override String get assetAsnDesc => 'تحديد مزود الخدمة ورقم النظام المستقل لعنوان IP (يدعم قواعد IP-ASN)';
}

// Path: sniffer
class _Translations$sniffer$ar implements Translations$sniffer$en {
	_Translations$sniffer$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get overrideDest => 'غطاء';
}

// Path: profilePatchMode
class _Translations$profilePatchMode$ar implements Translations$profilePatchMode$en {
	_Translations$profilePatchMode$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get currentSelected => 'المحدد الحالي';
	@override String get overwrite => 'التجاوز المدمج';
	@override String get noOverwrite => 'مُدمج - غير قابل للكتابة فوقه';
}

// Path: hotkeys
class _Translations$hotkeys$ar implements Translations$hotkeys$en {
	_Translations$hotkeys$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'إعدادات مفاتيح الاختصار';
	@override String get enableGlobal => 'تمكين الاختصارات العامة';
	@override String get enableGlobalTip => 'الاستجابة للاختصارات حتى أثناء العمل في الخلفية';
	@override String get shortcutsList => 'قائمة الاختصارات';
	@override String get shortcutsDesc => 'تكوين اختصارات عامة على مستوى النظام';
	@override String get toggleWindow => 'إظهار / إخفاء النافذة الرئيسية';
	@override String get toggleWindowTip => 'التبديل السريع بين سطح المكتب وعلبة النظام';
	@override String get toggleProxy => 'اتصال / قطع اتصال الوكيل';
	@override String get toggleProxyTip => 'التبديل بنقرة واحدة لحالة اتصال الوكيل';
	@override String get toggleSystemProxy => 'تبديل وكيل النظام';
	@override String get toggleSystemProxyTip => 'تشغيل أو إيقاف وكيل النظام بسرعة';
	@override String get cycleMode => 'تبديل وضع التوجيه دورياً';
	@override String get cycleModeTip => 'التبديل بالترتيب: القواعد ➔ عام ➔ مباشر';
	@override String get resetDefault => 'استعادة الإعدادات الافتراضية';
	@override String get toggleTun => 'تبديل وضع TUN';
	@override String get toggleTunTip => 'تشغيل أو إيقاف محول TUN الافتراضي بسرعة';
	@override String get pressShortcut => 'اضغط الاختصار…';
	@override String get recordHint => 'انقر لتسجيل اختصار جديد (Esc للإلغاء، Backspace للمسح)';
	@override String get unbound => 'غير محدد';
	@override String conflictTip({required Object action}) => 'تعارض مع «${action}»';
	@override String get modifierRequired => 'يرجى تضمين مفتاح تعديل واحد على الأقل (Ctrl / Alt / Shift / ⌘)';
	@override String get registerFailed => 'فشل التسجيل (قد يكون مستخدماً)';
	@override String get clearShortcut => 'مسح الاختصار';
}

// Path: chain_proxy
class _Translations$chain_proxy$ar implements Translations$chain_proxy$en {
	_Translations$chain_proxy$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get title => 'بروكسي متسلسل';
	@override String get desc => 'ربط عقدتين متتاليتين (نقطة العبور ➔ نقطة الخروج) للجمع بين سرعة الاستجابة وفتح المحتوى الجغرافي.';
	@override String get add => 'إنشاء بروكسي متسلسل';
	@override String get edit => 'تعديل البروكسي المتسلسل';
	@override String get delete => 'حذف';
	@override String get delete_confirm => 'هل أنت متأكد من حذف هذا البروكسي المتسلسل؟';
	@override String get name => 'اسم البروكسي المتسلسل';
	@override String get name_hint => 'مثال: عبور هونغ كونغ ➔ أمريكا منزلي';
	@override String get hop1 => 'القفزة 1: نقطة العبور (المدخل)';
	@override String get hop1_select_title => 'اختر عقدة القفزة الأولى (المدخل)';
	@override String get hop1_placeholder => 'عقدة القفزة الأولى';
	@override String get hop2 => 'القفزة 2: نقطة الخروج (المخرج)';
	@override String get hop2_select_title => 'اختر عقدة القفزة الثانية (المخرج)';
	@override String get hop2_placeholder => 'عقدة القفزة الثانية';
	@override String get select_node => 'اضغط لاختيار عقدة';
	@override String get preview => 'معاينة المخطط';
	@override String get local_device => 'جهازي';
	@override String get internet => 'الإنترنت';
	@override String get save_success => 'تم حفظ البروكسي المتسلسل بنجاح';
	@override String get empty_tip => 'لا يوجد بروكسي متسلسل حالياً. اضغط بالأسفل لإنشاء واحد.';
	@override String get test_latency => 'فحص';
	@override String get node_missing_warning => 'بعض العقد غير موجودة في الملف الحالي. يُرجى التحديث.';
	@override String get name_empty_warning => 'يُرجى إدخال اسم للبروكسي المتسلسل';
	@override String get hop1_empty_warning => 'يُرجى اختيار عقدة القفزة الأولى';
	@override String get hop2_empty_warning => 'يُرجى اختيار عقدة القفزة الثانية';
	@override String get hop_same_warning => 'لا يمكن أن تكون القفزة الأولى والثانية نفس العقدة';
	@override String active_count({required Object active, required Object total}) => '${active} / ${total} نشط';
	@override String hop_count_badge({required Object count}) => '${count} قفزات';
	@override String get hop_entry => 'القفزة 1: مرحّل الدخول';
	@override String hop_transit({required Object index}) => 'القفزة ${index}: العبور';
	@override String hop_exit({required Object index}) => 'القفزة ${index}: مخرج الخروج';
	@override String get add_transit_hop => 'إضافة قفزة عبور';
	@override String get swap_hops => 'تبديل القفزات المتجاورة';
	@override String get remove_hop => 'إزالة قفزة';
	@override String get reset_name => 'تسمية تلقائية حسب القفزات';
	@override String get use_now => 'استخدام الآن';
	@override String switched_to_chain({required Object group, required Object name}) => 'تم تبديل "${group}" إلى "${name}"';
	@override String get enable_before_use => 'يرجى تفعيل هذا الوكيل المتسلسل أولاً';
	@override String get enable_before_test => 'يرجى تفعيل هذا الوكيل المتسلسل قبل اختبار زمن الوصول';
	@override String get hop_duplicate_warning => 'لا يمكن اختيار عقد مكررة في نفس السلسلة';
	@override String get hop_group_not_exit_warning => 'يجب أن تكون قفزات العبور والخروج عقداً فعلية وليس مجموعات سياسات';
	@override String get picker_entry_hint => 'تدعم قفزة الدخول العقد الفعلية ومجموعات السياسات';
	@override String get picker_node_only_hint => 'تدعم قفزات العبور والخروج العقد الفعلية فقط';
	@override String get hops_label => 'تسلسل القفزات (اسحب للترتيب / بدّل)';
	@override String get all_nodes => 'الكل';
}

// Path: widget
class _Translations$widget$ar implements Translations$widget$en {
	_Translations$widget$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get statusTitle => 'حالة الخادم';
	@override String get statusDesc => 'عرض حالة اتصال VPN وزمن استجابة الخادم والتشغيل بنقرة واحدة';
	@override String get trafficTitle => 'حركة المرور الحية';
	@override String get trafficDesc => 'مراقبة سرعة الرفع والتنزيل واستهلاك الجلسة والباقة';
	@override String get quickSwitchTitle => 'تبديل سريع';
	@override String get quickSwitchDesc => 'تبديل الخوادم وأوضاع التوجيه والملفات الشخصية من الشاشة الرئيسية';
	@override String get upload => 'رفع';
	@override String get download => 'تنزيل';
	@override String get sessionTotal => 'الجلسة';
	@override String get quota => 'حصة الباقة';
	@override String get remaining => 'المتبقي';
	@override String get noProfile => 'لا يوجد ملف';
	@override String get noNodes => 'لا توجد خوادم';
	@override String get tapToConnect => 'انقر للاتصال';
	@override String get tapToDisconnect => 'انقر لقطع الاتصال';
	@override String get modeRule => 'قواعد';
	@override String get modeGlobal => 'شامل';
	@override String get modeDirect => 'مباشر';
	@override String get refresh => 'تحديث';
	@override String get switchNode => 'تبديل الخادم';
	@override String get switchProfile => 'تبديل الملف';
}

// Path: main.tray
class _Translations$main$tray$ar implements Translations$main$tray$en {
	_Translations$main$tray$ar._(this._root);

	final TranslationsAr _root; // ignore: unused_field

	// Translations
	@override String get menuOpen => 'فتح';
	@override String get menuExit => 'خروج';
	@override String get coreDisconnected => 'Wmimo · النواة غير متصلة';
	@override String get coreRunning => 'Wmimo · النواة قيد التشغيل';
	@override String get startProxy => 'بدء اتصال البروكسي';
	@override String get stopProxy => 'قطع اتصال البروكسي';
	@override String get restartCore => 'إعادة تشغيل نواة البروكسي';
	@override String get systemProxyItem => 'وكيل النظام';
	@override String get tunModeItem => 'وضع TUN';
	@override String get outboundMode => 'وضع الإرسال';
	@override String get modeRule => 'توجيه القواعد';
	@override String get modeGlobal => 'وكيل شامل';
	@override String get modeDirect => 'اتصال مباشر';
	@override String get profilesMenu => 'الاشتراكات';
	@override String get updateAllProfiles => 'تحديث جميع الاشتراكات';
	@override String get proxyNodes => 'عقد الوكيل';
	@override String get tools => 'الأدوات';
	@override String get copyProxyCmd => 'نسخ أمر وكيل الطرفية (CMD / Bash)';
	@override String get delayTestAll => 'اختبار سرعة جميع العقد';
	@override String get openDashboard => 'فتح لوحة التحكم';
	@override String get resetSystemProxy => 'إصلاح الشبكة / إعادة تعيين وكيل النظام';
	@override String get copyCmdPowerShell => 'أمر PowerShell';
	@override String get copyCmdCmd => 'أمر CMD';
	@override String get copyCmdBash => 'أمر Bash/Zsh';
}

/// The flat map containing all translations for locale <ar>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsAr {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'WelcomeLanguageScreen.welcomeTitle' => 'مرحبًا بك في Wmimo',
			'WelcomeLanguageScreen.selectLanguage' => 'اختر اللغة',
			'WelcomeLanguageScreen.subtitle' => 'يرجى اختيار لغتك المفضلة. يمكنك تغييرها في أي وقت من الإعدادات.',
			'WelcomeLanguageScreen.start' => 'ابدأ الآن',
			'BackupAndSyncWebdavScreen.webdavServerUrl' => 'عنوان URL الخادم',
			'BackupAndSyncWebdavScreen.webdavRequired' => 'لايمكن ان يكون فارغا',
			'BackupAndSyncWebdavScreen.webdavLoginFailed' => 'فشل تسجيل الدخول:',
			'BackupAndSyncWebdavScreen.webdavListFailed' => 'فشل في الحصول على قائمة الملفات:',
			'BackupAndSyncWebdavScreen.noBackupsYet' => 'لا توجد نسخ احتياطية سحابية بعد. اضغط على رفع أعلاه للإنشاء.',
			'BackupAndSyncWebdavScreen.deleteConfirm' => ({required Object name}) => 'هل تريد حذف النسخة الاحتياطية [${name}] نهائياً؟',
			'BackupAndSyncWebdavScreen.backupSuccess' => 'تم رفع النسخة الاحتياطية بنجاح',
			'LaunchFailedScreen.invalidProcess' => 'فشل التطبيق في البدء [اسم عملية غير صالح] ، يرجى إعادة تثبيت التطبيق إلى دليل منفصل',
			'LaunchFailedScreen.invalidProfile' => 'فشل التطبيق في البدء [فشل في الوصول إلى الملف الشخصي] ، يرجى إعادة تثبيت التطبيق',
			'LaunchFailedScreen.invalidVersion' => 'فشل التطبيق في بدء [إصدار غير صالح] ، يرجى إعادة تثبيت التطبيق',
			'LaunchFailedScreen.systemVersionLow' => 'فشل بدء تشغيل التطبيق [إصدار النظام منخفض جدًا]',
			'LaunchFailedScreen.invalidInstallPath' => 'مسار التثبيت غير صالح ، يرجى إعادة تثبيته إلى مسار صالح',
			'PerAppAndroidScreen.title' => 'لكل وكيل تطبيق',
			'PerAppAndroidScreen.whiteListMode' => 'وضع القائمة البيضاء',
			'PerAppAndroidScreen.whiteListModeTip' => 'عند التمكين: فقط التطبيقات التي تم فحصها هي وكلاء ؛عندما لا يتم تمكينها: فقط التطبيقات التي لم يتم فحصها هي وكلاء',
			'PerAppAndroidScreen.manualAddPackage' => 'إضافة اسم الحزمة يدويًا',
			'PerAppAndroidScreen.manualAddPackageHint' => 'أدخل أسماء الحزم المراد توجيهها عبر الوكيل (مفصولة بمسافات أو فواصل أو أسطر جديدة):',
			'PerAppAndroidScreen.quickAddPresets' => 'إضافة سريعة للتطبيقات الشائعة',
			'PerAppAndroidScreen.saveSelected' => 'حفظ المحدد',
			'PerAppAndroidScreen.permissionRestrictedTip' => 'يقيد النظام قراءة قائمة التطبيقات. يرجى فتح إعدادات الأذونات لتمكين الوصول إلى قائمة التطبيقات، أو استخدام التطبيقات المعدة مسبقًا بدون إذن.',
			'PerAppAndroidScreen.openSystemPermission' => 'الانتقال إلى إعدادات أذونات النظام',
			'PerAppAndroidScreen.presetApps' => 'إضافة سريعة للتطبيقات الشائعة (بدون إذن)',
			'PerAppAndroidScreen.requestPermissionPopup' => 'طلب الإذن (نافذة النظام)',
			'PerAppAndroidScreen.rulesAppliedLive' => 'تم تطبيق قواعد الوكيل لكل تطبيق بسلاسة',
			'PerAppAndroidScreen.rulesChangedBanner' => 'تغيرت قواعد التوجيه. طبّق لتفعيلها فوراً',
			'PerAppAndroidScreen.applyNow' => 'تطبيق الآن',
			'PerAppAndroidScreen.partialPermissionBanner' => 'إذن قراءة قائمة التطبيقات مقيد؛ يتم عرض التطبيقات المرئية جزئياً فقط',
			'PerAppAndroidScreen.grantPermission' => 'منح الإذن',
			'PerAppAndroidScreen.searchHint' => 'اسم التطبيق / الحزمة',
			'PerAppAndroidScreen.emptyWhitelistWarning' => 'القائمة البيضاء الفارغة لا تمرر أي تطبيق عبر الوكيل. يرجى تحديد تطبيق واحد على الأقل',
			'PerAppAndroidScreen.cleanupInvalidItems' => ({required Object p}) => 'تنظيف ${p} عنصر غير صالح',
			'PerAppAndroidScreen.uninstalledBadge' => 'غير مثبت',
			'PerAppAndroidScreen.systemGuideTitle' => 'دليل تفعيل أذونات النظام',
			'PerAppAndroidScreen.systemGuideBody' => '• Xiaomi / HyperOS / MIUI: اضغط على [فتح إعدادات أذونات النظام] أدناه لتفعيل \'الحصول على قائمة التطبيقات\'.\n• Huawei / Honor: الإعدادات -> التطبيقات -> Wmimo -> الأذونات -> فعّل \'قراءة قائمة التطبيقات المثبتة\'.\n• OPPO / vivo: فعّل \'قراءة قائمة التطبيقات\' في أذونات التطبيق.\n• عُد إلى Wmimo بعد منح الإذن ليتم التحميل تلقائياً.',
			'PerAppAndroidScreen.configuredAppsCount' => ({required Object p}) => 'تم تكوين ${p} تطبيق',
			'UserAgreementScreen.privacyFirst' => 'شروط الخدمة وسياسة الخصوصية',
			'UserAgreementScreen.subtitle' => 'يرجى مراجعة الشروط التالية والموافقة عليها قبل استخدام Wmimo',
			'UserAgreementScreen.agreeAndContinue' => 'قبول ومتابعة',
			'UserAgreementScreen.disagreeAndExit' => 'رفض والخروج',
			'UserAgreementScreen.zeroData' => 'صفر جمع للبيانات',
			'UserAgreementScreen.localExecution' => 'تشغيل محلي فقط',
			'UserAgreementScreen.zeroTelemetry' => 'بدون قياس عن بعد تجاري',
			'UserAgreementScreen.loading' => 'جاري تحميل الاتفاقية...',
			'UserAgreementScreen.privacySubtitle' => 'سياسة الخصوصية: عدم جمع البيانات والتنفيذ المحلي',
			'UserAgreementScreen.copied' => 'تم النسخ إلى الحافظة',
			'NetCheckScreen.title' => 'فحص وتشخيص الشبكة',
			'NetCheckScreen.fullDiagnosticsTab' => 'تشخيص كامل للمسار',
			'NetCheckScreen.advancedCheckTab' => 'فحص متقدم للنطاق',
			'NetCheckScreen.startDiagnostics' => 'بدء التشخيص الكامل',
			'NetCheckScreen.reDiagnostics' => 'إعادة الفحص',
			'NetCheckScreen.diagnosing' => 'جاري تشخيص مسار الشبكة بالكامل...',
			'NetCheckScreen.healthScore' => 'مؤشر الصحة',
			'NetCheckScreen.scorePerfect' => 'ممتاز',
			'NetCheckScreen.scoreGood' => 'جيد',
			'NetCheckScreen.scoreWarning' => 'تحذير',
			'NetCheckScreen.scoreCritical' => 'محظور / معطل',
			'NetCheckScreen.oneClickRepair' => 'إصلاح ذكي بنقرة واحدة',
			'NetCheckScreen.repairSuccess' => 'نجح الإصلاح التلقائي، واستقرت الشبكة',
			'NetCheckScreen.repairFailed' => 'تم تطبيق الإصلاح، قد يلزم التحقق اليدوي',
			'NetCheckScreen.repairing' => 'جاري تنفيذ الإصلاح الذاتي...',
			'NetCheckScreen.issueFound' => ({required Object count}) => 'تم العثور على ${count} مشكلة',
			'NetCheckScreen.noIssue' => 'جميع الفحوصات سليمة',
			'NetCheckScreen.details' => 'التفاصيل التقنية',
			'NetCheckScreen.copyDetails' => 'نسخ السجل',
			'NetCheckScreen.detailsCopied' => 'تم نسخ سجل التشخيص إلى الحافظة',
			'NetCheckScreen.stepPhysical' => 'محول الشبكة والبوابة',
			'NetCheckScreen.stepDns' => 'DNS ومحرك Fake-IP',
			'NetCheckScreen.stepCore' => 'عملية النواة والمنافذ',
			'NetCheckScreen.stepProxy' => 'تكوين وكيل النظام',
			'NetCheckScreen.stepHandshake' => 'المصافحة الشاملة مع الإنترنت',
			'NetCheckScreen.suggestedAction' => 'اقتراح الحل',
			'NetCheckScreen.autoRepairAction' => 'إصلاح الآن',
			'NetCheckScreen.enterDomain' => 'يرجى إدخال اسم النطاق',
			'NetCheckScreen.checking' => 'جاري الفحص...',
			'NetCheckScreen.aQueryFailed' => ({required Object p}) => 'فشل استعلام A: ${p}',
			'NetCheckScreen.aaaaQueryFailed' => ({required Object p}) => 'فشل استعلام AAAA: ${p}',
			'NetCheckScreen.success' => 'نجح',
			'NetCheckScreen.failed' => 'فشل',
			'NetCheckScreen.suspectedPollution' => 'اشتباه في تلوث DNS',
			'NetCheckScreen.domainLabel' => 'النطاق',
			'NetCheckScreen.checkButton' => 'فحص',
			'NetCheckScreen.dnsSection' => '1. استعلام DNS',
			'NetCheckScreen.directHttpSection' => '2. HTTP (عبر TUN، يرجى تفعيل TUN أولاً)',
			'NetCheckScreen.proxyHttpSection' => ({required Object p}) => '3. HTTP (عبر الوكيل، المنفذ: ${p})',
			'NetCheckScreen.tunNotEnabled' => 'TUN غير مفعل',
			'NetCheckScreen.routeTableSection' => '4. جدول التوجيه',
			'NetCheckScreen.stepPhysicalDesc' => 'فحص بطاقة الشبكة الفعلية وعنوان IP المحلي والاتصال بالبوابة',
			'NetCheckScreen.stepDnsDesc' => 'التحقق من وقت استجابة DNS المحلي وحالة محرك DNS في النواة',
			'NetCheckScreen.stepCoreDesc' => 'فحص حالة عملية Mihomo ومنافذ الاستماع Mixed-Port/API',
			'NetCheckScreen.stepProxyDesc' => 'التحقق من إعدادات بروكسي النظام والبحث عن أي بقايا مسببة لانقطاع الشبكة',
			'NetCheckScreen.stepHandshakeDesc' => 'قياس زمن الاستجابة والوصول الفعلي إلى CDN العالمي عبر العقدة النشطة',
			'NetCheckScreen.shortStepPhysical' => 'الشبكة',
			'NetCheckScreen.shortStepDns' => 'DNS',
			'NetCheckScreen.shortStepCore' => 'النواة',
			'NetCheckScreen.shortStepProxy' => 'الوكيل',
			'NetCheckScreen.shortStepHandshake' => 'الإنترنت',
			'NetCheckScreen.valNicNormal' => ({required Object p}) => 'الشبكة متصلة (${p})',
			'NetCheckScreen.valNicNone' => 'لم يتم العثور على واجهات شبكة متاحة',
			'NetCheckScreen.valNicGatewayTimeout' => 'تم الحصول على IP المحلي ولكن انتهت مهلة البوابة الخارجية',
			'NetCheckScreen.valNicError' => 'خطأ في فحص واجهة الشبكة',
			'NetCheckScreen.valDnsNormal' => ({required Object p}) => 'استجابة DNS طبيعية (${p})',
			'NetCheckScreen.valDnsEmpty' => 'استعلام DNS أرجع قائمة فارغة',
			'NetCheckScreen.valDnsTimeout' => 'انتهت مهلة استعلام DNS أو فشل',
			'NetCheckScreen.valCoreNormal' => ({required Object port, required Object mode}) => 'النواة تعمل بشكل ممتاز (المنفذ المختلط: ${port}، الوضع: ${mode})',
			'NetCheckScreen.valCoreNotRunning' => 'خدمة النواة لا تعمل',
			'NetCheckScreen.valCorePortConflict' => ({required Object p}) => 'المنفذ ${p} مشغول بواسطة برنامج آخر',
			'NetCheckScreen.valCoreApiFailed' => 'النواة لا تستجيب (فشل الاتصال بـ API)',
			'NetCheckScreen.valCoreError' => 'خطأ في فحص النواة',
			'NetCheckScreen.valProxyActive' => ({required Object port}) => 'بروكسي النظام مفعّل (127.0.0.1:${port})',
			'NetCheckScreen.valProxyDisabled' => 'بروكسي النظام غير مفعّل (وضع مباشر / TUN / يدوي)',
			'NetCheckScreen.valProxyZombie' => 'تم اكتشاف بقايا بروكسي النظام (مما يقطع الإنترنت)',
			'NetCheckScreen.valProxyFailed' => 'فشل تفعيل بروكسي النظام',
			'NetCheckScreen.valProxyWarning' => 'تحذير بشأن قراءة حالة بروكسي النظام',
			'NetCheckScreen.valHandshakeNormal' => ({required Object node, required Object delay}) => 'الاتصال بالإنترنت سليم (${node} • ${delay} مللي ثانية)',
			'NetCheckScreen.valHandshakeFailed' => ({required Object node, required Object err}) => 'فشل اتصال العقدة الحالية [${node}] (${err})',
			'NetCheckScreen.valHandshakeSkipped' => 'النواة لم تبدأ، تم تخطي اختبار الاتصال',
			'NetCheckScreen.valHandshakeError' => 'خطأ في اتصال الإنترنت',
			'NetCheckScreen.issueNicDisconnected' => 'بطاقة الشبكة غير متصلة بأي شبكة (السلك مفصول، الواي فاي مغلق، أو وضع الطيران)',
			'NetCheckScreen.suggestNicCheck' => 'يرجى التحقق من كابل الشبكة أو اتصال Wi-Fi أو حالة محول الشبكة',
			'NetCheckScreen.suggestNicReset' => 'جرب تعطيل محول الشبكة ثم إعادة تمكينه في إعدادات النظام',
			'NetCheckScreen.issueNicGatewayUnreachable' => 'متصل بالشبكة المحلية ولكن لا يمكن الوصول للبوابة الخارجية (صفحة تسجيل دخول أو المودم غير متصل)',
			'NetCheckScreen.suggestNicGateway' => 'يرجى التحقق من أضواء الراوتر أو فتح المتصفح للتأكد من الحاجة لتسجيل الدخول',
			'NetCheckScreen.issueDnsPollution' => 'خدمة DNS المحلية لا تستجيب؛ قد يكون هناك تلوث في DNS أو اختطاف للبوابة',
			'NetCheckScreen.suggestDnsReset' => 'يوصى بإعادة تعيين DNS النظام أو تمكين DNS المشفر الذكي (DoH/DoT) في Wmimo',
			'NetCheckScreen.actionFlushDns' => 'تفريغ ذاكرة التخزين المؤقت لـ DNS',
			'NetCheckScreen.suggestDnsSlow' => 'زمن استجابة DNS طويل، يوصى بتمكين DNS المشفر الذكي',
			'NetCheckScreen.issueDnsFailed' => 'فشل تحليل DNS المحلي، يتعذر تحويل اسم النطاق إلى عنوان IP',
			'NetCheckScreen.suggestDnsFlush' => 'انقر لتفريغ كاش DNS، أو قم بتمكين DNS المشفر في إعدادات Wmimo',
			'NetCheckScreen.issueCorePortConflict' => 'تم اكتشاف تعارض في المنافذ! برنامج بروكسي آخر أو خدمة تشغل المنفذ',
			'NetCheckScreen.suggestCoreChangePort' => 'يرجى إغلاق برامج البروكسي الأخرى بالكامل، أو تغيير المنفذ في إعدادات Wmimo',
			'NetCheckScreen.actionRestartCore' => 'إعادة تشغيل النواة',
			'NetCheckScreen.issueCoreStopped' => 'عملية نواة Wmimo متوقفة حاليًا',
			'NetCheckScreen.suggestCoreStart' => 'انقر على زر الاتصال في الشاشة الرئيسية أو انقر على [بدء النواة] بالأسفل',
			'NetCheckScreen.actionStartCore' => 'بدء عملية النواة',
			'NetCheckScreen.issueCoreFrozen' => 'عملية النواة متجمدة أو تعذر التحقق من سر API',
			'NetCheckScreen.suggestCoreRestart' => 'يوصى بالنقر على [إعادة تشغيل النواة] لاستعادة الخدمة',
			'NetCheckScreen.suggestCoreReinstall' => 'حاول إعادة تشغيل النواة أو إعادة تثبيت برامج تشغيل الخدمة',
			'NetCheckScreen.issueProxyZombie' => 'يقوم البروكسي المتبقي بإعادة توجيه البيانات لمنفذ غير نشط مما يقطع الإنترنت',
			'NetCheckScreen.suggestProxyReset' => 'انقر على [تنظيف وإعادة تعيين بروكسي النظام] بالأسفل لاستعادة الإنترنت فوراً',
			'NetCheckScreen.actionResetProxy' => 'تنظيف وإعادة تعيين البروكسي',
			'NetCheckScreen.issueProxyBlocked' => 'لم يتم تطبيق بروكسي النظام، قد يكون محظوراً بواسطة برامج الحماية أو نقص الصلاحيات',
			'NetCheckScreen.suggestProxyReapply' => 'انقر على الزر بالأسفل لمحاولة إعادة تسجيل وتطبيق بروكسي النظام بالقوة',
			'NetCheckScreen.actionReapplyProxy' => 'إعادة تطبيق بروكسي النظام',
			'NetCheckScreen.issueProxyRead' => 'حدث استثناء غير حرج أثناء قراءة إعدادات بروكسي النظام',
			'NetCheckScreen.issueHandshakeBlocked' => 'عقدة البروكسي الحالية لا تستطيع الاتصال بالإنترنت، فشلت المصافحة أو حُظرت',
			'NetCheckScreen.suggestHandshakeSwitch' => 'قد تكون العقدة تحت الصيانة أو غير متاحة، يرجى التبديل لعقدة أخرى',
			'NetCheckScreen.suggestHandshakeSlow' => ({required Object delay}) => 'زمن استجابة العقدة مرتفع (${delay} مللي ثانية)، يفضل اختيار عقدة أقرب',
			'NetCheckScreen.suggestHandshakeCheck' => 'تحقق من إعدادات العقدة أو غيّر هدف الاختبار',
			'NetCheckScreen.conclusionPerfect' => 'حالة الشبكة ممتازة! جميع العقد وإعدادات البروكسي تعمل بانسيابية تامة.',
			'NetCheckScreen.conclusionGood' => 'الشبكة جيدة بشكل عام، تم اكتشاف بعض التأخير البسيط، يرجى مراجعة التفاصيل.',
			'NetCheckScreen.conclusionWarning' => 'تم اكتشاف خلل في أجزاء من الشبكة أو البروكسي، يرجى استخدام [الإصلاح التلقائي] أدناه.',
			'NetCheckScreen.conclusionCritical' => 'انقطاع حاد في الشبكة! الشبكة المحلية غير متصلة أو تم حظر نواة البروكسي.',
			'NetCheckScreen.valProxyTunActive' => ({required Object mode}) => 'محول TUN الافتراضي نشط (${mode})',
			'NetCheckScreen.fakeIpActive' => ({required Object ip}) => 'Fake-IP نشط (${ip})',
			'SpeedTestScreen.title' => 'اختبار السرعة',
			'SpeedTestScreen.startTest' => 'بدء الاختبار',
			'SpeedTestScreen.stopTest' => 'إيقاف',
			'SpeedTestScreen.reTest' => 'إعادة الاختبار',
			'SpeedTestScreen.ready' => 'جاهز',
			'SpeedTestScreen.testingPing' => 'جاري اختبار الاستجابة والتذبذب...',
			'SpeedTestScreen.testingDownload' => 'جاري اختبار سرعة التنزيل...',
			'SpeedTestScreen.testingUpload' => 'جاري اختبار سرعة الرفع...',
			'SpeedTestScreen.completed' => 'اكتمل الاختبار',
			'SpeedTestScreen.stopped' => 'تم الإيقاف',
			'SpeedTestScreen.ping' => 'الاستجابة',
			'SpeedTestScreen.jitter' => 'التذبذب',
			'SpeedTestScreen.download' => 'التنزيل',
			'SpeedTestScreen.upload' => 'الرفع',
			'SpeedTestScreen.currentProxy' => 'الوكيل الحالي',
			'SpeedTestScreen.directConnection' => 'اتصال مباشر',
			'SpeedTestScreen.server' => 'خادم الاختبار',
			'SpeedTestScreen.serverLocation' => 'موقع الخادم',
			'SpeedTestScreen.realtimeSpeed' => 'مخطط السرعة الفعلي',
			'SpeedTestScreen.peakSpeed' => 'السرعة القصوى',
			'SpeedTestScreen.avgSpeed' => 'متوسط السرعة',
			'SpeedTestScreen.testHistory' => 'سجل الاختبارات',
			'SpeedTestScreen.clearHistory' => 'مسح السجل',
			'SpeedTestScreen.proxyNotRunningTip' => 'نواة الوكيل غير قيد التشغيل. اتصل أولاً أو بدّل إلى الوضع المباشر.',
			'SpeedTestScreen.switchToDirect' => 'اتصال مباشر',
			'SpeedTestScreen.testFailedNoData' => 'فشل اختبار السرعة: تعذر الوصول إلى الخادم.',
			'SpeedTestScreen.activeNode' => 'العقدة النشطة',
			'SpeedTestScreen.serverRegionCloudflare' => 'شبكة Anycast العالمية',
			'SpeedTestScreen.serverRegionFast' => 'عمود فقري مخصص للبث',
			'SpeedTestScreen.serverRegionApple' => 'عقد طرفية عالية التوافر',
			'SpeedTestScreen.serverRegionCachefly' => 'شبكة CDN دولية رئيسية',
			'SpeedTestScreen.gradeS' => 'الفئة S',
			'SpeedTestScreen.gradeSDesc' => 'مستوى احترافي / سلاسة فائقة',
			'SpeedTestScreen.gradeA' => 'الفئة A',
			'SpeedTestScreen.gradeADesc' => 'مستقر وسلس / مثالي للألعاب',
			'SpeedTestScreen.gradeB' => 'الفئة B',
			'SpeedTestScreen.gradeBDesc' => 'زمن استجابة بسيط / مناسب للألعاب الخفيفة',
			'SpeedTestScreen.gradeC' => 'الفئة C',
			'SpeedTestScreen.gradeCDesc' => 'تأخير مرتفع / يُنصح بتبديل العقدة',
			'SpeedTestScreen.stream8k' => '8K فائق الدقة',
			'SpeedTestScreen.stream8kDesc' => 'تشغيل فوري / جودة عالية دون فقد',
			'SpeedTestScreen.stream4k' => '4K UHD',
			'SpeedTestScreen.stream4kDesc' => 'تشغيل سلس / دعم Dolby Vision',
			'SpeedTestScreen.stream1080pDesc' => 'Full HD / تشغيل مستقر',
			'SpeedTestScreen.streamSd' => 'جودة قياسية',
			'SpeedTestScreen.streamSdDesc' => 'تخزين مؤقت بسيط / مناسب للتصفح الأساسي',
			'SpeedTestScreen.meetingExcellent' => 'ممتاز',
			'SpeedTestScreen.meetingExcellentDesc' => 'مكالمات فيديو HD ومشاركة شاشة دون تأخير',
			'SpeedTestScreen.meetingGood' => 'جيد',
			'SpeedTestScreen.meetingGoodDesc' => 'صوت وفيديو واضح ومستقر',
			'SpeedTestScreen.meetingFair' => 'مقبول',
			'SpeedTestScreen.meetingFairDesc' => 'رفع بطيء / يُفضل استخدام الصوت',
			'SpeedTestScreen.reportTitle' => 'تقرير اختبار سرعة Wmimo',
			'SpeedTestScreen.reportTestNode' => 'عقدة الاختبار',
			'SpeedTestScreen.reportModeProxy' => 'وكيل',
			'SpeedTestScreen.reportModeDirect' => 'مباشر',
			'SpeedTestScreen.reportGaming' => 'الألعاب',
			'SpeedTestScreen.reportStreaming' => 'البث المرئي',
			'SpeedTestScreen.reportMeeting' => 'اجتماعات الفيديو',
			'SpeedTestScreen.reportTestTime' => 'وقت الاختبار',
			'VersionUpdateScreen.versionReady' => ({required Object p}) => 'الإصدار الجديد [${p}] جاهز',
			'VersionUpdateScreen.update' => 'أعد التشغيل للتحديث',
			'VersionUpdateScreen.cancel' => 'ليس الآن',
			'VersionUpdateScreen.dpkgNotFoundError' => 'لم يتم العثور على dpkg في هذا النظام، لذا لا يمكن تثبيت حزم .deb.\nتم مسح الملفات المؤقتة غير المتوافقة. يرجى التحقق من التحديثات مجدداً للحصول على حزمة متوافقة (مثل pacman / AppImage).',
			'loginScreen.login' => 'دخول',
			'loginScreen.register' => 'إنشاء حساب',
			'loginScreen.forgotPassword' => 'هل نسيت كلمة المرور',
			'loginScreen.provider' => 'مزود الخدمة',
			'loginScreen.providerName' => 'رمز/اسم مستعار/URL لـ ${_root.loginScreen.provider}',
			'loginScreen.providerNameRequired' => 'يرجى إدخال الرمز/الاسم المستعار/URL لـ ${_root.loginScreen.provider}',
			'loginScreen.account' => 'حساب',
			'loginScreen.accountRequired' => 'يرجى إدخال الحساب',
			'loginScreen.email' => 'البريد الإلكتروني',
			'loginScreen.emailRequired' => 'يرجى إدخال عنوان بريدك الإلكتروني',
			'loginScreen.password' => 'كلمة المرور',
			'loginScreen.passwordRequired' => 'يرجى إدخال كلمة المرور',
			'loginScreen.validEmailRequired' => 'يرجى إدخال عنوان بريد إلكتروني صحيح',
			'loginScreen.passwordMinLength' => ({required Object minLength}) => 'يجب أن تكون كلمة المرور ${minLength} أحرف على الأقل',
			'loginScreen.unsupportedProvider' => '${_root.loginScreen.provider} غير مدعوم',
			'loginScreen.unsupportedProviderType' => 'نوع ${_root.loginScreen.provider} غير مدعوم',
			'loginScreen.unActivedProvider' => 'ميزة تسجيل الدخول غير مفعلة',
			'loginScreen.providerLoginSupportRequired' => ({required Object p}) => 'يرجى طلب رمز/اسم مستعار المزوّد من ${_root.loginScreen.provider}.\nللاطلاع على تكامل ${_root.loginScreen.provider}، راجع: ${p}',
			'loginScreen.providerDisclaimer' => 'إخلاء المسؤولية: ${_root.loginScreen.provider} هي خدمة تابعة لطرف ثالث ولا علاقة لها بهذا التطبيق',
			'loginScreen.createSessionFailed' => 'فشل إنشاء الجلسة، تحقق من مزود الخدمة أو الحساب',
			'main.tray.menuOpen' => 'فتح',
			'main.tray.menuExit' => 'خروج',
			'main.tray.coreDisconnected' => 'Wmimo · النواة غير متصلة',
			'main.tray.coreRunning' => 'Wmimo · النواة قيد التشغيل',
			'main.tray.startProxy' => 'بدء اتصال البروكسي',
			'main.tray.stopProxy' => 'قطع اتصال البروكسي',
			'main.tray.restartCore' => 'إعادة تشغيل نواة البروكسي',
			'main.tray.systemProxyItem' => 'وكيل النظام',
			'main.tray.tunModeItem' => 'وضع TUN',
			'main.tray.outboundMode' => 'وضع الإرسال',
			'main.tray.modeRule' => 'توجيه القواعد',
			'main.tray.modeGlobal' => 'وكيل شامل',
			'main.tray.modeDirect' => 'اتصال مباشر',
			'main.tray.profilesMenu' => 'الاشتراكات',
			'main.tray.updateAllProfiles' => 'تحديث جميع الاشتراكات',
			'main.tray.proxyNodes' => 'عقد الوكيل',
			'main.tray.tools' => 'الأدوات',
			'main.tray.copyProxyCmd' => 'نسخ أمر وكيل الطرفية (CMD / Bash)',
			'main.tray.delayTestAll' => 'اختبار سرعة جميع العقد',
			'main.tray.openDashboard' => 'فتح لوحة التحكم',
			'main.tray.resetSystemProxy' => 'إصلاح الشبكة / إعادة تعيين وكيل النظام',
			'main.tray.copyCmdPowerShell' => 'أمر PowerShell',
			'main.tray.copyCmdCmd' => 'أمر CMD',
			'main.tray.copyCmdBash' => 'أمر Bash/Zsh',
			'meta.enable' => 'يُمكَِن',
			'meta.disable' => 'إبطال',
			'meta.open' => 'يفتح',
			'meta.close' => 'إنهاء',
			'meta.quit' => 'يترك',
			'meta.add' => 'اضف إليه',
			'meta.addSuccess' => 'اضيف بنجاح',
			'meta.addFailed' => ({required Object p}) => 'إضافة فشل:${p}',
			'meta.remove' => 'يمسح',
			'meta.removeConfirm' => 'هل انت متأكد من الحذف؟',
			'meta.edit' => 'يحرر',
			'meta.view' => 'يفحص',
			'meta.remark' => 'ملاحظة',
			'meta.byDefault' => 'تقصير',
			'meta.editRemark' => 'ملاحظات التعديل',
			'meta.more' => 'أكثر',
			'meta.tips' => 'معلومات',
			'meta.selectAll' => 'تحديد الكل',
			'meta.copy' => 'ينسخ',
			'meta.paste' => 'لصق',
			'meta.cut' => 'يقطع',
			'meta.save' => 'يحفظ',
			'meta.ok' => 'نعم',
			'meta.cancel' => 'يلغي',
			'meta.faq' => 'أسئلة مكررة',
			'meta.doc' => 'وثيقة',
			'meta.htmlTools' => 'مجموعة أدوات HTML',
			'meta.download' => 'تحميل',
			'meta.loading' => 'تحميل...',
			'meta.days' => 'أيام',
			'meta.hours' => 'ساعات',
			'meta.minutes' => 'دقائق',
			'meta.seconds' => 'ثانية',
			'meta.milliseconds' => 'ميلي ثانية',
			'meta.protocol' => 'بروتوكول',
			'meta.search' => 'يبحث',
			'meta.custom' => 'مخصص',
			'meta.connect' => 'يتصل',
			'meta.disconnect' => 'قطع الاتصال',
			'meta.connected' => 'متصل',
			'meta.disconnected' => 'انقطع الاتصال',
			'meta.connecting' => 'توصيل',
			'meta.connectTimeout' => 'ربط مهلة',
			'meta.timeout' => 'انتهت المهلة',
			'meta.timeoutDuration' => 'مدة مهلة الانتظار',
			'meta.latency' => 'الاستجابة',
			'meta.latencyTest' => 'اختبار الاستجابة',
			'meta.networkCheck' => 'فحص الشبكة',
			'meta.speedTest' => 'اختبار السرعة',
			'meta.language' => 'اللغة',
			'meta.next' => 'التالي',
			'meta.done' => 'منتهي',
			'meta.apply' => 'يتقدم',
			'meta.refresh' => 'ينعش',
			'meta.retry' => 'إعادة المحاولة?',
			'meta.update' => 'تجديد',
			'meta.updateInterval' => 'الفاصل الزمني للتحديث',
			'meta.updateInterval5mTips' => 'الحد الأدنى: 5 م',
			'meta.updateIntervalPreferByProfile' => 'إعطاء الأولوية لإعدادات المزود',
			'meta.updateFailed' => ({required Object p}) => 'فشل التحديث:${p}',
			'meta.none' => 'لا أحد',
			'meta.reset' => 'إعادة ضبط',
			'meta.resetConfirm' => 'هل أنت متأكد من رغبتك في إعادة ضبط جميع إعدادات التطبيق؟',
			'meta.resetSuccess' => 'تمت إعادة ضبط إعدادات التطبيق إلى القيم الافتراضية',
			'meta.resetCoreConfirm' => 'هل أنت متأكد من رغبتك في إعادة ضبط إعدادات النواة وتجاوز التكوينات؟',
			'meta.resetCoreSuccess' => 'تمت إعادة ضبط إعدادات النواة إلى القيم الافتراضية',
			'meta.authentication' => 'التفويض',
			'meta.submit' => 'يُقدِّم',
			'meta.user' => 'مستخدم',
			'meta.account' => 'حساب',
			'meta.password' => 'كلمة المرور',
			'meta.decryptPassword' => 'فك تشفير كلمة المرور',
			'meta.required' => 'مطلوب',
			'meta.go' => 'متابعة',
			'meta.sudoPassword' => 'كلمة مرور sudo (مطلوبة لوضع TUN)',
			'meta.other' => 'آخر',
			'meta.dns' => 'DNS',
			'meta.url' => 'URL',
			'meta.urlInvalid' => 'URL غير صالح',
			'meta.urlCannotEmpty' => 'لا يمكن أن يكون الرابط فارغًا',
			'meta.urlTooLong' => 'عنوان URL طويل جدًا (>8182)',
			'meta.copyUrl' => 'نسخ الرابط',
			'meta.openUrl' => 'فتح الرابط',
			'meta.shareUrl' => 'شارك الرابط',
			'meta.coreSettingTips' => 'ملاحظة: بعد تعديل التكوين، تحتاج إلى إعادة الاتصال حتى يسري مفعوله',
			'meta.overwrite' => 'تجاوز',
			'meta.overwriteCustom' => 'تجاوزات مخصصة',
			'meta.overwriteAppend' => 'تجاوز إضافي',
			'meta.overwriteTips' => 'التكوين الأصلي <- تجاوز مخصص <- تجاوز التطبيق',
			'meta.noOverwrite' => 'لا تكتب فوق',
			'meta.overwriteSettings' => 'تجاوز الإعدادات',
			'meta.diversionTemplates' => 'قوالب التوجيه',
			'meta.ruleProviders' => 'مجموعات القواعد (RuleSet)',
			'meta.ruleTemplates' => 'نموذج القاعدة',
			'meta.proxyGroupsTemplates' => 'قوالب المجموعات',
			'meta.proxyGroups' => 'مجموعات البروكسي',
			'meta.proxyNodeList' => 'قائمة عقد الوكيل',
			'meta.proxyNodeFailure' => ({required Object p}) => 'انتهت صلاحية عقد الوكيل التالية وتمت إزالتها تلقائيًا: ${p}',
			'meta.externalController' => 'الرقابة الخارجية',
			'meta.secret' => 'Secret',
			'meta.tcpConcurrent' => 'مصافحة TCP المتزامنة',
			'meta.globalClientFingerprint' => 'بصمة TLS العالمية',
			'meta.allowLanAccess' => 'الوصول إلى جهاز LAN',
			'meta.mixedPort' => 'منفذ الوكيل الهجين',
			'meta.logLevel' => 'مستوى السجل',
			'meta.findProcessMode' => 'وضع مطابقة العملية',
			'meta.tcpkeepAliveInterval' => 'فترة الحفاظ على اتصال TCP',
			'meta.delayTestUrl' => 'عنوان URL لاختبار زمن الوصول',
			'meta.delayTestTimeout' => 'تأخير مهلة الاختبار (مللي ثانية)',
			'meta.tun' => 'TUN',
			'meta.ntp' => 'NTP',
			'meta.tls' => 'TLS',
			'meta.geo' => 'GEO',
			'meta.geoDownloadByProxy' => 'تنزيل Geo RuleSet باستخدام وكيل',
			'meta.geoRulesetTips' => 'سيتم تحويل Geosite/Geoip إلى مجموعة القواعد المقابلة',
			'meta.asnNotSupportInIosTips' => 'بسبب قيود ذاكرة نظام iOS، سيتم تجاهل قواعد IP-ASN وSRC-IP-ASN على نظام iOS.',
			'meta.sniffer' => 'شم',
			'meta.userAgent' => 'UserAgent',
			'meta.launchAtStartup' => 'إطلاق عند بدء التشغيل',
			'meta.launchAtStartupRunAsAdmin' => 'يرجى إعادة تشغيل Wmimo كمسؤول',
			'meta.launchAtStartupMacTips' => 'يتم تسجيل LaunchAgent للمستخدم (~/Library/LaunchAgents). على macOS 13 والأحدث، إذا لم يبدأ تلقائياً فاسمح لـ Wmimo من إعدادات النظام ← عام ← عناصر تسجيل الدخول.',
			'meta.launchAtStartupLinuxTips' => 'يتم إنشاء إدخال بدء تشغيل XDG (~/.config/autostart). عند استخدام AppImage، احتفظ بالملف في مسار ثابت.',
			'meta.launchAtStartupOpenSystemSettings' => 'إدارة إعدادات التشغيل التلقائي',
			'meta.launchAtStartupMacTranslocationError' => 'يعمل Wmimo من مسار عزل مؤقت في macOS. يُرجى نقل Wmimo.app إلى مجلد التطبيقات قبل تفعيل التشغيل عند بدء النظام.',
			'meta.tunModeRunAsAdmin' => 'يتطلب وضع TUN أذونات مسؤول النظام ، يرجى إعادة تشغيل التطبيق كمسؤول',
			'meta.tunSwitchToSystemProxy' => 'هل ترغب في التبديل مؤقتًا إلى [وضع وكيل النظام] لمتابعة الاتصال؟',
			'meta.tunCreateAdapterFailedAdmin' => 'فشل إنشاء محول الشبكة الظاهرية TUN: Access is denied.\nيتطلب وضع TUN أذونات المسؤول. يرجى النقر بزر الماوس الأيمن واختيار 【تشغيل كمسؤول】، أو إيقاف تشغيل وضع TUN في الشاشة الرئيسية/إعدادات النواة والاتصال باستخدام وكيل النظام.',
			'meta.portableMode' => 'الوضع المحمول',
			'meta.portableModeDisableTips' => 'إذا كنت بحاجة إلى الخروج من الوضع المحمول، فيرجى الخروج من [Wmimo] وحذف المجلد [portable] يدويًا في نفس الدليل مثل [wmimo.exe]',
			'meta.systemProxy' => 'وكيل النظام',
			'meta.autoConnectAfterLaunch' => 'اتصال السيارات بعد الإطلاق',
			'meta.autoConnectAtBoot' => 'الاتصال التلقائي بعد بدء تشغيل النظام',
			'meta.autoConnectAtBootTips' => 'يجب دعم النظام؛ وقد تتطلب بعض الأنظمة أيضًا تمكين [البدء التلقائي].',
			'meta.hideAfterLaunch' => 'إخفاء النافذة بعد بدء التشغيل',
			'meta.autoSetSystemProxy' => 'وكيل نظام تعيين تلقائي عند الاتصال',
			'meta.bypassSystemProxy' => 'أسماء النطاقات المسموح لها بتجاوز وكيل النظام',
			'meta.excludeFromRecent' => 'إخفاء من المهام الأخيرة',
			'meta.wakeLock' => 'قفل الاستيقاظ',
			'meta.hideVpn' => 'إخفاء أيقونة VPN',
			'meta.hideVpnTips' => 'سيؤدي تمكين IPv6 إلى فشل هذه الوظيفة',
			'meta.hideDockIcon' => 'إخفاء أيقونة Dock',
			'meta.showTrayTraffic' => 'إظهار معلومات حركة المرور في شريط النظام',
			'meta.website' => 'موقع إلكتروني',
			'meta.homePage' => 'الصفحة الرئيسية',
			'meta.rule' => 'قاعدة',
			'meta.global' => 'عالمي',
			'meta.direct' => 'مباشر',
			'meta.block' => 'حاجز',
			'meta.qrcode' => 'رمز الاستجابة السريعة',
			'meta.qrcodeTooLong' => 'النص طويل جدًا لعرضه',
			'meta.qrcodeShare' => 'شارك رمز الاستجابة السريعة',
			'meta.textToQrcode' => 'رسالة نصية إلى رمز الاستجابة السريعة',
			'meta.qrcodeScan' => 'مسح رمز الاستجابة السريعة',
			'meta.qrcodeScanResult' => 'نتيجة المسح',
			'meta.qrcodeScanFromImage' => 'مسح من الصورة',
			'meta.qrcodeScanFromClipboard' => 'من الحافظة',
			'meta.qrcodeRecognized' => 'تم التعرف على رمز الاستجابة السريعة',
			'meta.qrcodeDropHint' => 'انقر فوق الأزرار أعلاه لالتقاط الشاشة أو تحديد صورة',
			'meta.confirmImport' => 'تأكيد الاستيراد',
			'meta.reScan' => 'إعادة المسح',
			'meta.qrcodeScanResultFailed' => 'فشل في تحليل الصورة ، يرجى التأكد من أن لقطة الشاشة هي رمز QR صالح',
			'meta.qrcodeScanResultEmpty' => 'نتيجة الفحص فارغة',
			'meta.screenshot' => 'لقطة شاشة',
			'meta.backupAndSync' => 'النسخ الاحتياطي والمزامنة',
			'meta.importSuccess' => 'استيراد نجاح ',
			'meta.rewriteConfirm' => 'سيقوم هذا الملف بكتابة التكوين المحلي الحالي.هل تريد الاستمرار؟',
			'meta.importAndExport' => 'استيراد وتصدير',
			'meta.import' => 'يستورد',
			'meta.importFromUrl' => 'الاستيراد من عنوان URL',
			'meta.export' => 'يصدّر',
			'meta.send' => 'يرسل',
			'meta.receive' => 'تولي',
			'meta.sendConfirm' => 'تأكيد الإرسال؟',
			'meta.continueConnectConfirm' => 'هل تريد متابعة الاتصال؟',
			'meta.termOfUse' => 'شرط الخدمة',
			'meta.privacyPolicy' => 'سياسة الخصوصية',
			'meta.log' => 'سجل',
			'meta.coreLog' => 'سجلات النواة',
			'meta.core' => 'النواة',
			'meta.help' => 'يساعد',
			'meta.tutorial' => 'درس تعليمي',
			'meta.board' => 'لوحة',
			'meta.boardOnline' => 'استخدام اللوحة عبر الإنترنت',
			'meta.boardOnlineUrl' => 'عنوان URL للوحة عبر الإنترنت',
			'meta.boardLocalPort' => 'منفذ اللوحة المحلية',
			'meta.connections' => 'الاتصالات النشطة',
			'meta.closeAllConnections' => 'إغلاق جميع الاتصالات',
			'meta.searchConnections' => 'بحث في الاتصالات (النطاق/IP/القاعدة/العملية)',
			'meta.noFilterResults' => 'لا توجد اتصالات مطابقة',
			'meta.searchRules' => 'بحث في القواعد (النوع/الحمولة/الوكيل)',
			'meta.searchProfiles' => 'البحث في الملفات الشخصية (الاسم/الرابط/الملاحظة)',
			'meta.searchProxies' => 'بحث في الوكلاء (الاسم/المنطقة/Regex)',
			'meta.noMatchingProfiles' => 'لم يتم العثور على ملفات تعريف مطابقة',
			'meta.rules' => 'قواعد التوجيه',
			'meta.clear' => 'مسح',
			'meta.copySuccess' => 'تم النسخ',
			'meta.alwayOnVPN' => 'اتصال مفتوح دائمًا',
			'meta.disableFontScaler' => 'تعطيل تحجيم الخط(يسري مفعوله بعد إعادة التشغيل)',
			'meta.autoOrientation' => 'تدوير تلقائي مع الشاشة',
			'meta.restartTakesEffect' => 'يسري بعد إعادة التشغيل',
			'meta.reconnectTakesEffect' => 'سيتم تطبيقه بعد إعادة الاتصال.',
			'meta.runtimeProfile' => 'تكوين وقت التشغيل',
			'meta.willCompleteAfterRebootInstall' => 'يرجى إعادة تشغيل جهازك لإكمال تثبيت توسيع النظام',
			'meta.willCompleteAfterRebootUninstall' => 'يرجى إعادة تشغيل جهازك لإكمال إلغاء تثبيت ملحق النظام',
			'meta.requestNeedsUserApproval' => '١. يُرجى السماح لـ Wmimo بتثبيت ملحقات النظام من [إعدادات النظام] - [الخصوصية والأمان]. ٢. : [إعدادات النظام] - [عام] - [عناصر تسجيل الدخول والملحقات - ملحقات الشبكة] فعّل [wmimoServiceSE]. أعد الاتصال بعد الانتهاء.',
			'meta.FullDiskAccessPermissionRequired' => 'يرجى تمكين إذن wmimoServiceSE في [إعدادات النظام]-[الخصوصية والأمان]-[الوصول الكامل للقرص] وإعادة الاتصال.',
			'meta.proxy' => 'التمثيل',
			'meta.theme' => 'سمة',
			'meta.tvMode' => 'وضع التلفزيون',
			'meta.autoUpdate' => 'التحديثات التلقائية',
			'meta.updateChannel' => 'تحديث القنوات تلقائيا',
			'meta.onlineCustomerService' => 'خدمة العملاء عبر الإنترنت',
			'meta.subscriptionChannel' => 'قناة الاشتراك',
			'meta.hasNewVersion' => ({required Object p}) => 'تحديث الإصدار ${p}',
			'meta.autoDownloadPkg' => 'تنزيل حزم التحديث تلقائيًا',
			'meta.devOptions' => 'خيارات للمطور',
			'meta.joinUs' => 'انضم إلينا',
			'meta.about' => 'عن',
			'meta.name' => 'اسم',
			'meta.version' => 'إصدار',
			'meta.notice' => 'يلاحظ',
			'meta.sort' => 'إعادة ترتيب',
			'meta.recommended' => 'يوصي',
			'meta.innerError' => ({required Object p}) => 'خطأ داخلي: ${p}',
			'meta.share' => 'يشارك',
			'meta.importFromClipboard' => 'استيراد من الحافظة',
			'meta.exportToClipboard' => 'تصدير إلى الحافظة',
			'meta.server' => 'الخادم',
			'meta.port' => 'ميناء',
			'meta.donate' => 'يتبرع',
			'meta.setting' => 'إعدادات',
			'meta.settingCore' => 'إعدادات النواة',
			'meta.settingApp' => 'إعدادات التطبيق',
			'meta.coreOverwrite' => 'تجاوز إعدادات النواة',
			'meta.iCloud' => 'iCloud',
			'meta.webdav' => 'Webdav',
			'meta.lanSync' => 'LAN SYNC',
			'meta.lanSyncNotQuitTips' => 'لا تخرج من هذه الواجهة قبل اكتمال التزامن',
			'meta.deviceNoSpace' => 'مساحة غير كافيه في القرص',
			'meta.hideSystemApp' => 'إخفاء تطبيقات النظام',
			'meta.hideAppIcon' => 'إخفاء أيقونة التطبيق',
			'meta.openDir' => 'فتح دليل الملف',
			'meta.type' => 'النوع',
			'meta.fileChoose' => 'حدد الملف',
			'meta.filePathCannotEmpty' => 'لا يمكن أن يكون مسار الملف فارغًا',
			'meta.fileNotExist' => ({required Object p}) => 'الملف غير موجود: ${p}',
			_ => null,
		} ?? switch (path) {
			'meta.fileTypeInvalid' => ({required Object p}) => 'نوع الملف غير صالح:${p}',
			'meta.uwpExemption' => 'إعفاء عزل شبكة UWP',
			'meta.getProfile' => 'الحصول على اشتراك',
			'meta.buyProfile' => 'شراء اشتراك',
			'meta.addProfile' => 'إضافة اشتراك',
			'meta.myProfiles' => 'الاشتراكات',
			'meta.profileEdit' => 'تعديل الاشتراك',
			'meta.profileNeedActive' => 'يرجى أولاً تعيين هذا الملف كملف التعريف الحالي، ثم بدء الاتصال/إعادة الاتصال',
			'meta.profileDownloadBackupChannel' => 'تمكين قناة التنزيل الاحتياطية',
			'meta.profileDownloadBackupChannelTips' => 'قناة تنزيل عبر الوكيل توفرها Wmimo (لا يتم تخزين أي معلومات)',
			'meta.profileEditReloadAfterProfileUpdate' => 'إعادة التحميل بعد تحديث الملف الشخصي',
			'meta.profileRulesAppendApplePush' => 'إضافة قواعد إشعارات Apple Push',
			'meta.profileRulesAppendProxyTips' => 'سيتم تعيين القواعد تلقائيًا إلى أول وكيل في [proxy-groups] من التكوين الأصلي يكون نوعه [url-test] أو [select]',
			'meta.profileImport' => 'استيراد ملف الإعدادات',
			'meta.profileAddUrlOrContent' => 'إضافة رابط الاشتراك',
			'meta.profileUrlOrContent' => 'رابط الاشتراك / المحتوى',
			'meta.profileUrlOrContentHit' => 'رابط الاشتراك أو المحتوى [مطلوب]',
			'meta.profileUrlOrContentCannotEmpty' => 'لا يمكن أن يكون رابط الاشتراك فارغاً',
			'meta.overview' => 'نظرة عامة',
			'meta.trafficStats' => 'إحصائيات البيانات',
			'meta.realtimeMonitor' => 'مراقبة في الوقت الفعلي',
			'meta.realtimeUpload' => 'الرفع الفعلي',
			'meta.realtimeDownload' => 'التحميل الفعلي',
			'meta.sessionUpload' => 'رفع الجلسة',
			'meta.sessionDownload' => 'تحميل الجلسة',
			'meta.planUsage' => 'استهلاك الباقة',
			'meta.memoryUsage' => 'الذاكرة',
			'meta.remaining' => 'المتبقي',
			'meta.expireTime' => 'تاريخ الانتهاء',
			'meta.tunMode' => 'وضع TUN',
			'meta.daysAgo' => ({required Object p}) => 'منذ ${p} أيام',
			'meta.hoursAgo' => ({required Object p}) => 'منذ ${p} ساعات',
			'meta.lessThanOneHourAgo' => 'أقل من ساعة',
			'meta.inUse' => 'قيد الاستخدام',
			'meta.remoteSubscription' => 'اشتراك عن بُعد',
			'meta.noTrafficData' => 'لا توجد إحصائيات للاستخدام',
			'meta.localProfile' => 'ملف محلي',
			'meta.viewYamlConfig' => 'عرض تكوين YAML',
			'meta.editYamlConfig' => 'تعديل تكوين YAML',
			'meta.copySubscriptionUrl' => 'نسخ رابط الاشتراك',
			'meta.qrCode' => 'رمز الاستجابة السريعة',
			'meta.deleteProfile' => 'حذف الإعدادات',
			'meta.noProfilesYet' => 'لا توجد اشتراكات مضافة بعد',
			'meta.addProfilePrompt' => 'انقر على + في الأعلى لإضافة رابط أو استيراد ملف',
			'meta.subscriptionUrlCopied' => 'تم نسخ رابط الاشتراك إلى الحافظة',
			'meta.autoGroupTip' => ({required Object group, required Object type}) => '«${group}» هي مجموعة سياسات تلقائية (${type}). لتحديد عقدة يدويًا، يُرجى التبديل في مجموعات السياسات اليدوية.',
			'meta.switchNodeFailed' => ({required Object p}) => 'فشل تبديل العقدة: ${p}',
			'meta.nodeSelected' => ({required Object p}) => 'العقدة المحددة: ${p}',
			'meta.startingCoreAndTesting' => 'جارٍ تشغيل النواة واختبار السرعة...',
			'meta.chartMinutes' => ({required Object p}) => '${p} دقيقة',
			'meta.chartUpload' => 'رفع',
			'meta.chartDownload' => 'تنزيل',
			'meta.author' => 'المؤلف',
			'meta.githubRepo' => 'مستودع مفتوح المصدر',
			'meta.openSourceLicense' => 'ترخيص مفتوح المصدر',
			'meta.submitFeedback' => 'إرسال التعليقات والملاحظات',
			'meta.copiedToClipboard' => 'تم النسخ إلى الحافظة',
			'meta.autoScrollEnabled' => 'التمرير التلقائي مفعّل',
			'meta.autoScrollDisabled' => 'التمرير التلقائي معطّل',
			'meta.pauseLogs' => 'إيقاف السجلات مؤقتاً',
			'meta.resumeLogs' => 'استئناف السجلات الحية',
			'meta.scrollToLatest' => 'التمرير إلى الأحدث',
			'meta.scrollToBottom' => 'التمرير إلى الأسفل',
			'meta.newLogsCount' => ({required Object p}) => '(${p} سجلات جديدة)',
			'meta.copiedLogContent' => 'تم نسخ محتوى السجل',
			'meta.copyLog' => 'نسخ السجل',
			'meta.noLogsPrompt' => 'لا توجد سجلات بعد. ستظهر بعد بدء البروكسي.',
			'meta.searchLogsHint' => ' (IP, النطاق, القاعدة, الخطأ...)',
			'meta.offlinePreviewPrompt' => 'معاينة غير متصلة. ابدأ البروكسي لتفعيل التوجيه واختبار السرعة.',
			'meta.manualSelect' => 'اختيار يدوي',
			'meta.autoSelect' => 'اختيار تلقائي',
			'meta.speedTestGroup' => 'اختبار سرعة المجموعة',
			'meta.pause' => 'إيقاف مؤقت',
			'meta.resume' => 'استئناف',
			'meta.ipInfo' => 'معلومات IP',
			'meta.ipFetching' => 'جارٍ جلب معلومات IP...',
			'meta.ipCopied' => 'تم نسخ عنوان IP إلى الحافظة',
			'meta.ipLocation' => 'الموقع',
			'meta.ipIsp' => 'مزود الخدمة',
			'meta.ipTapToFetch' => 'انقر لجلب معلومات IP',
			'meta.ipProxy' => 'مخرج الوكيل',
			'meta.ipDirect' => 'اتصال مباشر محلي',
			'meta.ipAsn' => 'ASN',
			'meta.ipOrg' => 'المنظمة',
			'meta.ipTimezone' => 'المنطقة الزمنية',
			'meta.ipCoordinates' => 'الإحداثيات',
			'meta.ipMoreDetails' => 'مزيد من التفاصيل',
			'meta.ipLessDetails' => 'طي التفاصيل',
			'meta.collapseAll' => 'طي جميع المجموعات',
			'meta.expandAll' => 'توسيع جميع المجموعات',
			'meta.donateTitle' => 'دعم Wmimo',
			'meta.donateThankYou' => 'Wmimo مجاني ومفتوح المصدر. إذا كان يجعل تجربتك على الشبكة أكثر سلاسة، فإن دعمك يساعد في استمرار تطويره وصيانته.',
			'meta.tokenCurrency' => 'العملة',
			'meta.networkChain' => 'الشبكة',
			'meta.depositAddress' => 'عنوان إيداع APTOS',
			'meta.clickToCopy' => 'انقر للنسخ',
			'meta.copyAddressBtn' => 'نسخ العنوان',
			'meta.donateAddressCopied' => 'تم نسخ العنوان. شكراً لدعمك.',
			'meta.donateTip' => 'يرجى التأكد من اختيار شبكة APTOS قبل التحويل. متوافق مع Bybit وأي محفظة تدعم Aptos.',
			'meta.qrcodeParsing' => 'جارٍ تحليل رمز الاستجابة السريعة...',
			'meta.qrcodeNotFound' => 'لم يتم العثور على رمز الاستجابة السريعة',
			'meta.qrcodeSupportHint' => 'يدعم تحليل رموز QR للاشتراكات والعقد والتكوينات',
			'meta.qrcodeCameraHint' => 'وجّه رمز QR داخل الإطار للمسح تلقائيًا',
			'meta.flashlight' => 'فلاش',
			'meta.screenshotDesc' => 'التقاط الشاشة',
			'meta.fromImageDesc' => 'صورة محلية',
			'meta.fromClipboardDesc' => 'قراءة الحافظة',
			'meta.errorPrompt' => 'خطأ',
			'meta.copied' => 'تم النسخ',
			'meta.sortAndFilterNodes' => 'فرز وتصفية العقد',
			'meta.sortOptions' => 'خيارات الفرز',
			'meta.sortDefault' => 'الافتراضي',
			'meta.sortLatency' => 'ترتيب حسب التأخير',
			'meta.sortName' => 'بالاسم (A-Z)',
			'meta.sortRegion' => 'حسب المنطقة',
			'meta.filterOptions' => 'خيارات التصفية',
			'meta.portableUpdateTip' => ({required Object version}) => 'تم اكتشاف الوضع المحمول:\nالتحديث التلقائي داخل التطبيق غير مدعوم في الوضع المحمول. يرجى تنزيل أحدث ملف ZIP محمول واستخراجه للاستبدال.\n\nأحدث إصدار: v${version}',
			'meta.portableModeTipTitle' => 'إشعار الوضع المحمول',
			'meta.noNodesToSpeedTest' => 'لا توجد عقد متاحة للاختبار',
			'meta.alreadyLatestVersion' => ({required Object version}) => 'أحدث إصدار بالفعل (v${version})',
			'meta.checkUpdateFailed' => 'فشل التحقق من وجود تحديثات، يرجى التحقق من اتصالك بالشبكة',
			'meta.hideTimeoutNodes' => 'إخفاء العقد المنتهية وغير المتاحة',
			'meta.hideTimeoutNodesDesc' => 'تصفية العقد التي فشل اختبارها أو انتهت مهلتها تلقائيًا',
			'meta.speedtestScenario' => 'سيناريو اختبار السرعة الحالي',
			'meta.speedtestScenarioSwitch' => 'تبديل سيناريو اختبار السرعة',
			'meta.speedtestScenarioDesc' => 'اختر أهدافًا مختلفة لاختبار الاستجابة والاتصال الفعلي',
			'meta.speedtestAllNodes' => 'اختبار جميع العقد',
			'meta.retestTimeoutNodes' => 'إعادة اختبار العقد المنتهية فقط',
			'meta.switchedTargetScenario' => ({required Object target}) => 'تم التبديل إلى السيناريو: ${target}',
			'meta.notTested' => 'لم يتم الاختبار',
			'meta.timeoutOrFailed' => 'مهلة منتهية / غير قابل للوصول',
			'meta.identifiedRegion' => 'المنطقة',
			'meta.nodeProtocol' => 'البروتوكول',
			'meta.currentLatency' => 'الاستجابة',
			'meta.testScenario' => 'سيناريو الاختبار',
			'meta.belongsToGroup' => 'المجموعة',
			'meta.copyNodeName' => 'نسخ الاسم',
			'meta.nodeNameCopied' => 'تم نسخ اسم العقدة',
			'meta.testSingleNode' => 'اختبار العقدة',
			'meta.selectThisNode' => 'تحديد هذه العقدة',
			'meta.allNodesNormal' => 'جميع العقد متاحة وتعمل بشكل طبيعي، لا حاجة لإعادة الاختبار',
			'meta.customUrlPrompt' => 'عنوان URL مخصص (مثل http://...)',
			'meta.customTarget' => 'هدف مخصص',
			'meta.downloadFailedTip' => 'فشل تنزيل حزمة التحديث، يرجى التحقق من الشبكة أو التنزيل من موقع الويب.',
			'meta.discoveredNewVersion' => ({required Object version}) => 'تم اكتشاف إصدار جديد: v${version}',
			'meta.preparingUpdate' => 'جارٍ التحضير لبدء التحديث...',
			'meta.downloadingPackage' => 'جارٍ تنزيل حزمة التحديث، يرجى الانتظار...',
			'meta.downloadUpdateNow' => 'تنزيل التحديث الآن',
			'meta.downloadFromWeb' => 'التنزيل من موقع الويب',
			'meta.switchSource' => 'تبديل',
			'meta.serverSwitch' => 'خادم اختبار السرعة',
			'meta.autoDetectBest' => 'اكتشاف الأفضل تلقائيًا',
			'meta.serverSwitchDesc' => 'اختر شبكة CDN أو هدفًا مخصصًا لاختبار الاتصال',
			'meta.autoSelectedBest' => ({required Object server, required Object ping}) => 'تم اختيار أفضل خادم تلقائيًا: ${server} (${ping} ms)',
			'meta.networkGradeTitle' => 'تقييم جودة الشبكة',
			'meta.copyReport' => 'نسخ التقرير',
			'meta.reportCopied' => 'تم نسخ التقرير إلى الحافظة، جاهز للمشاركة',
			'meta.gamingExperience' => 'ألعاب الفيديو',
			'meta.streamingExperience' => 'البث المرئي',
			'meta.meetingExperience' => 'مكالمات الفيديو',
			'meta.customSpeedtestUrl' => 'عنوان URL مخصص للتنزيل (https://...)',
			'meta.customSpeedtestSource' => 'مصدر اختبار مخصص',
			'meta.userSpecifiedUrl' => 'عنوان URL محدد من المستخدم',
			'meta.cannotBeEmpty' => ({required Object item}) => 'لا يمكن أن يكون ${item} فارغًا',
			'meta.alreadyExists' => ({required Object item}) => '${item} موجود بالفعل',
			'meta.installFailedWithCode' => ({required Object installer, required Object code}) => 'فشل تثبيت ${installer}، الرمز: ${code}',
			'meta.resetSystemProxy' => 'إصلاح الشبكة / إعادة تعيين وكيل النظام',
			'meta.resetSystemProxyDesc' => 'مسح إعدادات وكيل النظام المتبقية وتحديث الشبكة لحل مشاكل انقطاع الاتصال',
			'meta.resetSystemProxySuccess' => 'تمت استعادة إعدادات الوكيل وعادت الشبكة للعمل',
			'meta.networkDiagnostics' => 'فحص الشبكة والإصلاح الذاتي',
			'meta.networkDiagnosticsDesc' => 'فحص محول الشبكة، DNS، منافذ النواة وحالة الوكيل بنقرة واحدة',
			'meta.sortLatencyDesc' => 'أعلى زمن انتقال',
			'meta.sortNameDesc' => 'الاسم Z-A',
			'meta.sortMultiplier' => 'أقل مضاعف',
			'meta.uwpLoopback' => 'أداة إعفاء الاسترجاع الداخلي UWP',
			'meta.uwpLoopbackDesc' => 'السماح لتطبيقات UWP باستخدام الوكيل المحلي',
			'meta.uwpExemptAllCommon' => 'إعفاء التطبيقات الموصى بها',
			'meta.uwpApplySuccess' => 'تم تطبيق قواعد إعفاء UWP بنجاح',
			'meta.common' => 'شائع',
			'meta.exempted' => 'معفى',
			'meta.notExempted' => 'غير معفى',
			'meta.deselectAll' => 'إلغاء تحديد الكل',
			'meta.userApps' => 'تطبيقات المستخدم',
			'meta.systemApps' => 'تطبيقات النظام',
			'meta.selectedOnly' => 'المحدد',
			'meta.proxySelectedMode' => 'توكيل التطبيقات المحددة فقط',
			'meta.proxySelectedModeDesc' => 'تمر التطبيقات المحددة عبر الوكيل، والباقي يتصل مباشرة',
			'meta.bypassSelectedMode' => 'تجاوز التطبيقات المحددة',
			'meta.bypassSelectedModeDesc' => 'تتصل التطبيقات المحددة مباشرة، والباقي يمر عبر الوكيل',
			'meta.invertSelection' => 'عكس التحديد',
			'meta.all' => 'الكل',
			'meta.showAppIcon' => 'إظهار أيقونة التطبيق',
			'meta.proxySelection' => 'اختيار البروكسي',
			'meta.regionHk' => '🇭🇰 هونغ كونغ',
			'meta.regionJp' => '🇯🇵 اليابان',
			'meta.regionSg' => '🇸🇬 سنغافورة',
			'meta.regionTw' => '🇹🇼 تايوان',
			'meta.regionUs' => '🇺🇸 الولايات المتحدة',
			'meta.regionKr' => '🇰🇷 كوريا الجنوبية',
			'meta.macMoveToApplications' => 'يرجى نقل Wmimo إلى مجلد التطبيقات قبل التشغيل',
			'meta.notifCurrentNode' => 'الخادم الحالي',
			'meta.notifMode' => 'الوضع',
			'meta.notifPort' => 'المنفذ',
			'meta.notifProfile' => 'الملف الشخصي',
			'meta.notifDisconnect' => 'قطع الاتصال',
			'meta.notifSwitchNode' => 'تبديل الخادم',
			'meta.notifVpnConnected' => 'بروكسي VPN متصل',
			'meta.connectionDetails' => 'تفاصيل الاتصال',
			'meta.sourceAddress' => 'عنوان المصدر',
			'meta.destinationAddress' => 'عنوان الوجهة',
			'meta.host' => 'المضيف',
			'meta.process' => 'العملية',
			'meta.processPath' => 'مسار العملية',
			'meta.proxyChain' => 'سلسلة الوكيل',
			'meta.networkProtocol' => 'البروتوكول',
			'meta.trafficUpload' => 'حركة الرفع',
			'meta.trafficDownload' => 'حركة التنزيل',
			'meta.connectionDuration' => 'المدة',
			'meta.connectionStart' => 'وقت البدء',
			'meta.copyHost' => 'نسخ المضيف',
			'meta.copyAllDetails' => 'نسخ جميع التفاصيل',
			'meta.closeThisConnection' => 'إغلاق الاتصال',
			'meta.sortByDownload' => 'حسب التنزيل',
			'meta.sortByUpload' => 'حسب الرفع',
			'meta.sortBySpeed' => 'حسب السرعة',
			'meta.sortByDuration' => 'حسب المدة',
			'meta.sortByHost' => 'حسب المضيف',
			'meta.realtimeSpeed' => 'السرعة اللحظية',
			'meta.totalUpload' => 'إجمالي الرفع',
			'meta.totalDownload' => 'إجمالي التنزيل',
			'meta.activeConnections' => 'نشط',
			'meta.openInFolder' => 'إظهار في المجلد',
			'meta.openProfilesDir' => 'فتح مجلد الملفات الشخصية',
			'meta.profilePatches' => 'تجاوز الملف الشخصي',
			'meta.nodeCount' => ({required Object p}) => '${p} عقدة',
			'meta.copyFilePath' => 'نسخ مسار الملف',
			'meta.duplicateProfile' => 'تكرار الملف الشخصي',
			'meta.useThisProfile' => 'استخدام هذا الملف الشخصي',
			'meta.websiteTest' => 'اختبار المواقع',
			'meta.testAll' => 'اختبار الكل',
			'meta.addTestWebsite' => 'إضافة موقع للاختبار',
			'meta.websiteName' => 'اسم الموقع',
			'meta.websiteUrl' => 'رابط الاختبار',
			'meta.websiteNameHint' => 'اسم الموقع (مثل Cloudflare)',
			'meta.websiteInputEmpty' => 'يرجى إدخال اسم الموقع ورابط URL',
			'meta.autoRefresh' => 'تحديث تلقائي',
			'meta.currentProfile' => 'الملف الحالي',
			'meta.quickActions' => 'إجراءات سريعة',
			'meta.fastest' => 'الأسرع',
			'meta.hideTimeout' => 'إخفاء المنتهية مهلتها',
			'meta.filteredTimeout' => 'تمت تصفية المنتهية مهلتها',
			'meta.tunDeviceCreateFailed' => 'فشل إنشاء محول الشبكة الافتراضي TUN',
			'meta.test' => 'اختبار',
			'meta.addWebsite' => 'إضافة موقع',
			'meta.maxWebsitesReached' => 'يمكن إضافة ما يصل إلى 6 مواقع اختبار كحد أقصى',
			'meta.sideBySideLayout' => 'تخطيط متوازي',
			'meta.sideBySideLayoutTips' => 'عرض البطاقات والاشتراكات جنباً إلى جنب على الشاشات العريضة',
			'meta.uiAnimations' => 'رسوميات الواجهة المتحركة',
			'meta.uiAnimationsTips' => 'تفعيل الانتقالات السلسة عند تبديل الصفحات ومؤشرات الحالة وطي البطاقات',
			'meta.homeCardsManage' => 'إدارة بطاقات الواجهة',
			'meta.homeCardsManageTips' => 'تخصيص البطاقات المعروضة في الشاشة الرئيسية',
			'meta.cardTrafficChart' => 'مخطط حركة المرور',
			'meta.cardWebsiteTest' => 'اختبار استجابة المواقع',
			'meta.cardIpInfo' => 'معلومات IP والمنفذ',
			'meta.cardSubscription' => 'الاشتراك والحصة',
			'meta.cardQuickActions' => 'أدوات سريعة',
			'meta.resetDefaultCards' => 'استعادة الافتراضي',
			'meta.collapseAllCards' => 'طي الكل',
			'meta.expandAllCards' => 'توسيع الكل',
			'meta.sectionGeneral' => 'عام والنواة',
			'meta.sectionRoutingTools' => 'التوجيه والسلسلة والتشخيص',
			'meta.sectionData' => 'البيانات والمزامنة',
			'meta.sectionSupport' => 'المساعدة وحول التطبيق',
			'meta.sectionAppearance' => 'المظهر والسلوك',
			'meta.sectionNetworkSub' => 'اختبار السرعة والطلبات',
			'meta.sectionDesktop' => 'تكامل سطح المكتب (بدء التشغيل وشريط المهام والوكيل)',
			'meta.sectionMobile' => 'إبقاء العمل بالخلفية والأذونات',
			'meta.sectionLaunchConnect' => 'التشغيل والاتصال',
			'meta.sectionUpdates' => 'التحديثات',
			'meta.sectionReset' => 'إعادة التعيين',
			'meta.sectionCoreBasic' => 'الاستماع والتحكم',
			'meta.sectionCoreRouting' => 'التوجيه وTUN والوصول',
			'meta.sectionCoreRules' => 'القواعد والاستبدال',
			'meta.sectionCoreProtocol' => 'النقل والبروتوكولات',
			'meta.sectionCoreServices' => 'خدمات النواة',
			'meta.batteryOptimization' => 'تحسين البطارية (العمل بالخلفية)',
			'meta.batteryOptimizationExempted' => 'مستثنى',
			'meta.batteryOptimizationRestricted' => 'مقيّد (اضغط للسماح)',
			'meta.appPermissionsSettings' => 'أذونات التطبيق في النظام',
			'meta.previewFinalConfig' => 'معاينة التكوين النهائي للنواة',
			'meta.filterCategory' => ({required Object p}) => 'تصفية ${p}',
			'meta.directModeBannerTip' => 'وضع الاتصال المباشر نشط. تمر جميع حركة المرور مباشرة دون استخدام عقد الوكيل.',
			'meta.iconUrlOptional' => 'رابط الأيقونة (اتركه فارغاً لجلب Favicon تلقائياً)',
			'meta.schemeConnectConfirm' => 'طلب خارجي يريد الاتصال بالوكيل. هل تسمح؟',
			'meta.schemeDisconnectConfirm' => 'طلب خارجي يريد قطع الاتصال بالوكيل. هل تسمح؟',
			'meta.schemeReconnectConfirm' => 'طلب خارجي يريد إعادة الاتصال بالوكيل. هل تسمح؟',
			'meta.tvModeTips' => 'محسّن لتلفزيون أندرويد وجهاز التحكم: تنقل سلس بالأسهم، إدخال منبثق بزر التأكيد وإطار تركيز واضح',
			'meta.tapQrToEnlarge' => 'اضغط على رمز QR للتكبير',
			'meta.keepVpnOnTaskRemoved' => 'إبقاء الاتصال عند إزالة المهمة بالخلفية',
			'meta.keepVpnOnTaskRemovedTips' => 'يستمر اتصال VPN عند إزالة التطبيق من الأخيرة؛ أوقفه من زر القطع في شريط الإشعارات',
			'meta.tunMtuTips' => 'الموصى به 1280-1500 (الافتراضي 1500) وحتى 9000 للإطارات الضخمة؛ أعد توصيل TUN بعد التغيير',
			'meta.mergeProfiles' => 'دمج الاشتراكات',
			'meta.mergeProfilesDesc' => 'تجميع عقد عدة اشتراكات في ملف واحد مع تصفية حسب المصدر',
			'meta.mergeProfilesBadge' => 'مدمج',
			'meta.mergeSelectSources' => 'اختر الاشتراكات المصدرية (2 على الأقل)',
			'meta.mergeMinTwoError' => 'يرجى اختيار ملفين مصدريين على الأقل',
			'meta.mergeRuleSource' => 'مصدر قواعد التوجيه',
			'meta.mergeRuleDefault' => 'القواعد الافتراضية المدمجة',
			'meta.loadBalanceStrategy' => 'استراتيجية توزيع الحمل',
			'meta.loadBalanceRoundRobin' => 'تبديل دوري (round-robin)',
			'meta.loadBalanceConsistentHash' => 'تجزئة متسقة (consistent-hashing)',
			'meta.loadBalanceRoundRobinTip' => 'توزيع الطلبات بالتناوب بين العقد المتاحة بدلا من تثبيت الوجهة على عقدة واحدة',
			'meta.allSources' => 'جميع المصادر',
			'permission.camera' => 'الكاميرا',
			'permission.screen' => 'تسجيل الشاشة',
			'permission.appQuery' => 'الحصول على قائمة التطبيقات',
			'permission.request' => ({required Object p}) => 'تمكين أذونات [${p}]',
			'permission.requestNeed' => ({required Object p}) => 'الرجاء تفعيل إذن [${p}]',
			'tls.insecure' => 'تخطي التحقق من الشهادة',
			'tls.certificate' => 'شهادة',
			'tls.privateKey' => 'المفتاح الخاص',
			'tls.customTrustCert' => 'شهادات مخصصة',
			'tun.stack' => 'مكدس الشبكة',
			'tun.stackGvisor' => 'gVisor',
			'tun.stackGvisorDesc' => 'مكدس شبكة مساحة المستخدم، استقرار وتوافق عاليان',
			'tun.stackSystem' => 'System',
			'tun.stackSystemDesc' => 'مكدس شبكة نظام التشغيل الأصلي، أداء عالي يعتمد على النظام',
			'tun.stackMixed' => 'Mixed',
			'tun.stackMixedDesc' => 'وضع مكدس الشبكة المختلط، توازن بين الأداء والتوافق',
			'tun.stackMips' => 'MIPS (Mihomo IP Stack)',
			'tun.stackMipsDesc' => 'مكدس IP عالي الأداء من Mihomo بإنتاجية عالية ووقت استجابة منخفض',
			'tun.inet4Address' => 'نطاق عناوين IPv4',
			'tun.inet6Address' => 'نطاق عناوين IPv6',
			'tun.dnsHijack' => 'اختطاف DNS',
			'tun.strictRoute' => 'التوجيه الصارم',
			'tun.tunDefaultRoute' => 'المسار الافتراضي',
			'tun.icmpForward' => 'توجيه رسائل ICMP',
			'tun.allowBypass' => 'السماح للتطبيقات بتجاوز VPN',
			'tun.appendHttpProxy' => 'إلحاق وكيل HTTP إلى VPN',
			'tun.bypassHttpProxyDomain' => 'المجالات المسموح لها بتجاوز وكيل HTTP',
			'dns.listen' => 'كلمة الاستماع',
			'dns.fakeIp' => 'fake-ip',
			'dns.fallback' => 'Fallback',
			'dns.preferH3' => 'أولوية DoH H3',
			'dns.useHosts' => 'استخدام المضيفين',
			'dns.useSystemHosts' => 'استخدام مضيفات النظام',
			'dns.enhancedMode' => 'الوضع المحسّن',
			'dns.fakeIPFilterMode' => 'وضع التصفية ${_root.dns.fakeIp}',
			'dns.fakeIPFilter' => '${_root.dns.fakeIp} التصفية',
			'dns.respectRules' => 'اتبع القواعد',
			'dns.nameServer' => 'خادم DNS',
			'dns.defaultNameServer' => '${_root.meta.byDefault} ${_root.dns.nameServer}',
			'dns.proxyNameServer' => '${_root.meta.proxy} ${_root.dns.nameServer}',
			'dns.directNameServer' => '${_root.meta.direct} ${_root.dns.nameServer}',
			'dns.fallbackNameServer' => '${_root.dns.fallback} ${_root.dns.nameServer}',
			'dns.fallbackGeoIp' => '${_root.dns.fallback} GeoIp',
			'dns.fallbackGeoIpCode' => '${_root.dns.fallback} GeoIpCode',
			'dns.flushCache' => 'مسح ذاكرة التخزين المؤقت لـ DNS',
			'dns.flushCacheSuccess' => 'تم مسح ذاكرة التخزين المؤقت لـ DNS و Fake-IP بنجاح',
			'dns.presets' => 'إعدادات DNS المسبقة السريعة',
			'dns.presetSpeed' => 'مكدس مزدوج عالي السرعة',
			'dns.presetSpeedDesc' => 'AliDNS DoH3 + DNSPod DoH: اتصال محلي فوري وتوجيه ذكي',
			'dns.presetSecure' => 'مكافحة التلوث والخصوصية',
			'dns.presetSecureDesc' => 'Cloudflare DoH3 + Google DoH: منع الاختطاف والرقابة',
			'dns.presetAdGuard' => 'حظر الإعلانات مع AdGuard',
			'dns.presetAdGuardDesc' => 'AdGuard DoQ + AliDNS DoH: تصفية الإعلانات وحماية الخصوصية',
			'dns.overwriteDesc' => 'تجاوز إعدادات DNS من ملفات تعريف الاشتراك',
			'dns.enableDesc' => 'تمكين محلل DNS المخصص',
			'dns.resetFakeIpFilter' => 'استعادة الافتراضيات',
			'dns.resetFakeIpFilterConfirm' => 'هل أنت متأكد أنك تريد استعادة قائمة تصفية Fake-IP الموصى بها؟',
			'dns.dnsTester' => 'تشخيص استعلام DNS المباشر',
			'dns.testQuery' => 'اختبار',
			'dns.fakeIpDetected' => 'تمت مطابقة Fake-IP',
			'dns.realIpDetected' => 'عنوان IP عام حقيقي',
			'dns.addServer' => 'إضافة خادم DNS',
			'dns.geoAssetsTitle' => 'قواعد بيانات GEO غير المتصلة',
			'dns.geoAssetsDesc' => 'إدارة قواعد نطاق GeoSite وقواعد بيانات GeoIP و ASN',
			'dns.cdnSource' => 'مرآة CDN للتنزيل',
			'dns.updateAll' => 'تحديث الكل',
			'dns.updateSuccess' => 'نجح التحديث',
			'dns.updateFailed' => 'فشل التحديث',
			'dns.addPresetServer' => 'إضافة DNS محدد مسبقًا',
			'dns.manageFakeIpFilter' => ({required Object p}) => 'إدارة قائمة التصفية (${p})',
			'dns.fakeIpFilterDesc' => ({required Object p}) => '${p} قواعد نطاق تتجاوز تحليل Fake-IP لتجنب مشكلات العزل في الشبكة.',
			'dns.geoInstalled' => 'مُثبّت',
			'dns.geoNotInstalled' => 'غير مُثبّت',
			'dns.geoNeverUpdated' => 'أبداً',
			'dns.geoDownloading' => 'جارٍ التنزيل...',
			'dns.geoIntervalHours' => ({required Object p}) => '${p} س',
			'dns.geoIntervalDays' => ({required Object p}) => '${p} ي',
			'dns.cdnJsdelivrName' => 'شبكة jsDelivr العالمية (موصى به)',
			'dns.cdnJsdelivrDesc' => 'تسريع عبر عقد Cloudflare الطرفية للتنزيل المباشر',
			'dns.cdnFastgitName' => 'مرآة GitHub عالية السرعة (اتصال مباشر)',
			'dns.cdnFastgitDesc' => 'مرآة وكيل عكسي لإصدارات GitHub للتنزيل بدون وكيل',
			'dns.cdnGithubName' => 'مصدر GitHub الرسمي (MetaCubeX)',
			'dns.cdnGithubDesc' => 'مستودع إصدارات MetaCubeX الرسمي',
			'dns.assetGeositeName' => 'قاعدة بيانات توجيه النطاقات GeoSite',
			'dns.assetGeositeDesc' => 'تصنيفات النطاقات لتوجيه قواعد GEOSITE بدقة',
			'dns.assetGeoipName' => 'قاعدة بيانات توجيه GeoIP',
			'dns.assetGeoipDesc' => 'بيانات نطاقات IP العالمية لمطابقة قواعد GEOIP',
			'dns.assetCountryName' => 'قاعدة بيانات الدول GeoLite2 (MMDB)',
			'dns.assetCountryDesc' => 'قاعدة بيانات أساسية للاستعلام السريع عن دولة IP وحماية DNS في النواة',
			'dns.assetAsnName' => 'قاعدة بيانات الأنظمة المستقلة GeoLite2 ASN',
			'dns.assetAsnDesc' => 'تحديد مزود الخدمة ورقم النظام المستقل لعنوان IP (يدعم قواعد IP-ASN)',
			'sniffer.overrideDest' => 'غطاء',
			'profilePatchMode.currentSelected' => 'المحدد الحالي',
			'profilePatchMode.overwrite' => 'التجاوز المدمج',
			'profilePatchMode.noOverwrite' => 'مُدمج - غير قابل للكتابة فوقه',
			'protocolSniff' => 'الكشف عن البروتوكول',
			'protocolSniffOverrideDestination' => 'يغطي اسم المجال المكتشف عنوان هدف الاتصال',
			'edgeRuntimeNotInstalled' => 'لم يتم تثبيت وقت تشغيل Edge WebView2 على الجهاز الحالي ولا يمكن عرض الصفحة، يرجى تنزيل وتثبيت وقت تشغيل Edge WebView2 (x64)، وإعادة تشغيل التطبيق والمحاولة مرة أخرى.',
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
			'hotkeys.title' => 'إعدادات مفاتيح الاختصار',
			'hotkeys.enableGlobal' => 'تمكين الاختصارات العامة',
			'hotkeys.enableGlobalTip' => 'الاستجابة للاختصارات حتى أثناء العمل في الخلفية',
			'hotkeys.shortcutsList' => 'قائمة الاختصارات',
			'hotkeys.shortcutsDesc' => 'تكوين اختصارات عامة على مستوى النظام',
			'hotkeys.toggleWindow' => 'إظهار / إخفاء النافذة الرئيسية',
			'hotkeys.toggleWindowTip' => 'التبديل السريع بين سطح المكتب وعلبة النظام',
			'hotkeys.toggleProxy' => 'اتصال / قطع اتصال الوكيل',
			'hotkeys.toggleProxyTip' => 'التبديل بنقرة واحدة لحالة اتصال الوكيل',
			'hotkeys.toggleSystemProxy' => 'تبديل وكيل النظام',
			'hotkeys.toggleSystemProxyTip' => 'تشغيل أو إيقاف وكيل النظام بسرعة',
			'hotkeys.cycleMode' => 'تبديل وضع التوجيه دورياً',
			'hotkeys.cycleModeTip' => 'التبديل بالترتيب: القواعد ➔ عام ➔ مباشر',
			'hotkeys.resetDefault' => 'استعادة الإعدادات الافتراضية',
			'hotkeys.toggleTun' => 'تبديل وضع TUN',
			'hotkeys.toggleTunTip' => 'تشغيل أو إيقاف محول TUN الافتراضي بسرعة',
			'hotkeys.pressShortcut' => 'اضغط الاختصار…',
			'hotkeys.recordHint' => 'انقر لتسجيل اختصار جديد (Esc للإلغاء، Backspace للمسح)',
			'hotkeys.unbound' => 'غير محدد',
			'hotkeys.conflictTip' => ({required Object action}) => 'تعارض مع «${action}»',
			'hotkeys.modifierRequired' => 'يرجى تضمين مفتاح تعديل واحد على الأقل (Ctrl / Alt / Shift / ⌘)',
			'hotkeys.registerFailed' => 'فشل التسجيل (قد يكون مستخدماً)',
			'hotkeys.clearShortcut' => 'مسح الاختصار',
			'chain_proxy.title' => 'بروكسي متسلسل',
			'chain_proxy.desc' => 'ربط عقدتين متتاليتين (نقطة العبور ➔ نقطة الخروج) للجمع بين سرعة الاستجابة وفتح المحتوى الجغرافي.',
			'chain_proxy.add' => 'إنشاء بروكسي متسلسل',
			'chain_proxy.edit' => 'تعديل البروكسي المتسلسل',
			'chain_proxy.delete' => 'حذف',
			'chain_proxy.delete_confirm' => 'هل أنت متأكد من حذف هذا البروكسي المتسلسل؟',
			'chain_proxy.name' => 'اسم البروكسي المتسلسل',
			'chain_proxy.name_hint' => 'مثال: عبور هونغ كونغ ➔ أمريكا منزلي',
			'chain_proxy.hop1' => 'القفزة 1: نقطة العبور (المدخل)',
			'chain_proxy.hop1_select_title' => 'اختر عقدة القفزة الأولى (المدخل)',
			'chain_proxy.hop1_placeholder' => 'عقدة القفزة الأولى',
			'chain_proxy.hop2' => 'القفزة 2: نقطة الخروج (المخرج)',
			'chain_proxy.hop2_select_title' => 'اختر عقدة القفزة الثانية (المخرج)',
			'chain_proxy.hop2_placeholder' => 'عقدة القفزة الثانية',
			'chain_proxy.select_node' => 'اضغط لاختيار عقدة',
			'chain_proxy.preview' => 'معاينة المخطط',
			'chain_proxy.local_device' => 'جهازي',
			'chain_proxy.internet' => 'الإنترنت',
			'chain_proxy.save_success' => 'تم حفظ البروكسي المتسلسل بنجاح',
			'chain_proxy.empty_tip' => 'لا يوجد بروكسي متسلسل حالياً. اضغط بالأسفل لإنشاء واحد.',
			'chain_proxy.test_latency' => 'فحص',
			'chain_proxy.node_missing_warning' => 'بعض العقد غير موجودة في الملف الحالي. يُرجى التحديث.',
			'chain_proxy.name_empty_warning' => 'يُرجى إدخال اسم للبروكسي المتسلسل',
			'chain_proxy.hop1_empty_warning' => 'يُرجى اختيار عقدة القفزة الأولى',
			'chain_proxy.hop2_empty_warning' => 'يُرجى اختيار عقدة القفزة الثانية',
			'chain_proxy.hop_same_warning' => 'لا يمكن أن تكون القفزة الأولى والثانية نفس العقدة',
			'chain_proxy.active_count' => ({required Object active, required Object total}) => '${active} / ${total} نشط',
			'chain_proxy.hop_count_badge' => ({required Object count}) => '${count} قفزات',
			'chain_proxy.hop_entry' => 'القفزة 1: مرحّل الدخول',
			'chain_proxy.hop_transit' => ({required Object index}) => 'القفزة ${index}: العبور',
			'chain_proxy.hop_exit' => ({required Object index}) => 'القفزة ${index}: مخرج الخروج',
			'chain_proxy.add_transit_hop' => 'إضافة قفزة عبور',
			'chain_proxy.swap_hops' => 'تبديل القفزات المتجاورة',
			'chain_proxy.remove_hop' => 'إزالة قفزة',
			'chain_proxy.reset_name' => 'تسمية تلقائية حسب القفزات',
			'chain_proxy.use_now' => 'استخدام الآن',
			'chain_proxy.switched_to_chain' => ({required Object group, required Object name}) => 'تم تبديل "${group}" إلى "${name}"',
			'chain_proxy.enable_before_use' => 'يرجى تفعيل هذا الوكيل المتسلسل أولاً',
			'chain_proxy.enable_before_test' => 'يرجى تفعيل هذا الوكيل المتسلسل قبل اختبار زمن الوصول',
			'chain_proxy.hop_duplicate_warning' => 'لا يمكن اختيار عقد مكررة في نفس السلسلة',
			'chain_proxy.hop_group_not_exit_warning' => 'يجب أن تكون قفزات العبور والخروج عقداً فعلية وليس مجموعات سياسات',
			'chain_proxy.picker_entry_hint' => 'تدعم قفزة الدخول العقد الفعلية ومجموعات السياسات',
			'chain_proxy.picker_node_only_hint' => 'تدعم قفزات العبور والخروج العقد الفعلية فقط',
			'chain_proxy.hops_label' => 'تسلسل القفزات (اسحب للترتيب / بدّل)',
			'chain_proxy.all_nodes' => 'الكل',
			'widget.statusTitle' => 'حالة الخادم',
			'widget.statusDesc' => 'عرض حالة اتصال VPN وزمن استجابة الخادم والتشغيل بنقرة واحدة',
			'widget.trafficTitle' => 'حركة المرور الحية',
			'widget.trafficDesc' => 'مراقبة سرعة الرفع والتنزيل واستهلاك الجلسة والباقة',
			'widget.quickSwitchTitle' => 'تبديل سريع',
			'widget.quickSwitchDesc' => 'تبديل الخوادم وأوضاع التوجيه والملفات الشخصية من الشاشة الرئيسية',
			'widget.upload' => 'رفع',
			'widget.download' => 'تنزيل',
			'widget.sessionTotal' => 'الجلسة',
			'widget.quota' => 'حصة الباقة',
			'widget.remaining' => 'المتبقي',
			'widget.noProfile' => 'لا يوجد ملف',
			'widget.noNodes' => 'لا توجد خوادم',
			'widget.tapToConnect' => 'انقر للاتصال',
			'widget.tapToDisconnect' => 'انقر لقطع الاتصال',
			'widget.modeRule' => 'قواعد',
			'widget.modeGlobal' => 'شامل',
			'widget.modeDirect' => 'مباشر',
			'widget.refresh' => 'تحديث',
			'widget.switchNode' => 'تبديل الخادم',
			'widget.switchProfile' => 'تبديل الملف',
			_ => null,
		};
	}
}
