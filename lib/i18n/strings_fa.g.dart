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
class TranslationsFa with BaseTranslations<AppLocale, Translations> implements Translations {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsFa({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  $meta = meta ?? TranslationMetadata(
		    locale: AppLocale.fa,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		$meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <fa>.
	@override final TranslationMetadata<AppLocale, Translations> $meta;

	/// Access flat map
	@override dynamic operator[](String key) => $meta.getTranslation(key);

	late final TranslationsFa _root = this; // ignore: unused_field

	@override 
	TranslationsFa $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsFa(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$WelcomeLanguageScreen$fa WelcomeLanguageScreen = _Translations$WelcomeLanguageScreen$fa._(_root);
	@override late final _Translations$BackupAndSyncWebdavScreen$fa BackupAndSyncWebdavScreen = _Translations$BackupAndSyncWebdavScreen$fa._(_root);
	@override late final _Translations$LaunchFailedScreen$fa LaunchFailedScreen = _Translations$LaunchFailedScreen$fa._(_root);
	@override late final _Translations$PerAppAndroidScreen$fa PerAppAndroidScreen = _Translations$PerAppAndroidScreen$fa._(_root);
	@override late final _Translations$UserAgreementScreen$fa UserAgreementScreen = _Translations$UserAgreementScreen$fa._(_root);
	@override late final _Translations$NetCheckScreen$fa NetCheckScreen = _Translations$NetCheckScreen$fa._(_root);
	@override late final _Translations$SpeedTestScreen$fa SpeedTestScreen = _Translations$SpeedTestScreen$fa._(_root);
	@override late final _Translations$VersionUpdateScreen$fa VersionUpdateScreen = _Translations$VersionUpdateScreen$fa._(_root);
	@override late final _Translations$loginScreen$fa loginScreen = _Translations$loginScreen$fa._(_root);
	@override late final _Translations$main$fa main = _Translations$main$fa._(_root);
	@override late final _Translations$meta$fa meta = _Translations$meta$fa._(_root);
	@override late final _Translations$permission$fa permission = _Translations$permission$fa._(_root);
	@override late final _Translations$tls$fa tls = _Translations$tls$fa._(_root);
	@override late final _Translations$tun$fa tun = _Translations$tun$fa._(_root);
	@override late final _Translations$dns$fa dns = _Translations$dns$fa._(_root);
	@override late final _Translations$sniffer$fa sniffer = _Translations$sniffer$fa._(_root);
	@override late final _Translations$profilePatchMode$fa profilePatchMode = _Translations$profilePatchMode$fa._(_root);
	@override String get protocolSniff => 'تشخیص پروتکل';
	@override String get protocolSniffOverrideDestination => 'نام دامنه شناسایی شده آدرس هدف اتصال را پوشش می دهد';
	@override String get edgeRuntimeNotInstalled => 'زمان اجرا Edge WebView2 روی دستگاه فعلی نصب نشده است و صفحه قابل نمایش نیست لطفاً زمان اجرا Edge WebView2 (x64) را بارگیری و نصب کنید، برنامه را مجدداً راه اندازی کنید و دوباره امتحان کنید.';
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
	@override late final _Translations$hotkeys$fa hotkeys = _Translations$hotkeys$fa._(_root);
	@override late final _Translations$chain_proxy$fa chain_proxy = _Translations$chain_proxy$fa._(_root);
	@override late final _Translations$widget$fa widget = _Translations$widget$fa._(_root);
}

// Path: WelcomeLanguageScreen
class _Translations$WelcomeLanguageScreen$fa implements Translations$WelcomeLanguageScreen$en {
	_Translations$WelcomeLanguageScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get welcomeTitle => 'به Wmimo خوش آمدید';
	@override String get selectLanguage => 'انتخاب زبان';
	@override String get subtitle => 'لطفاً زبان مورد نظر خود را انتخاب کنید. می‌توانید در هر زمان در تنظیمات آن را تغییر دهید.';
	@override String get start => 'شروع کنید';
}

// Path: BackupAndSyncWebdavScreen
class _Translations$BackupAndSyncWebdavScreen$fa implements Translations$BackupAndSyncWebdavScreen$en {
	_Translations$BackupAndSyncWebdavScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get webdavServerUrl => 'آدرس URL سرور';
	@override String get webdavRequired => 'نمی‌تواند خالی باشد';
	@override String get webdavLoginFailed => 'ورود ناموفق بود:';
	@override String get webdavListFailed => 'دریافت لیست فایل ناموفق بود:';
	@override String get noBackupsYet => 'هنوز نسخه پشتیبان ابری وجود ندارد. برای ساخت، نماد بارگذاری را بزنید.';
	@override String deleteConfirm({required Object name}) => 'آیا نسخه پشتیبان ابری [${name}] برای همیشه حذف شود؟';
	@override String get backupSuccess => 'نسخه پشتیبان با موفقیت بارگذاری شد';
}

// Path: LaunchFailedScreen
class _Translations$LaunchFailedScreen$fa implements Translations$LaunchFailedScreen$en {
	_Translations$LaunchFailedScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get invalidProcess => 'اجرای نرم‌افزار ناموفق بود [نام‌ اجرایی پروسه نامعتبر]، لطفا مجدد نرم‌افزار را در دایرکتوری دیگری نصب کنید';
	@override String get invalidProfile => 'اجرای نرم‌افزار ناموفق بود [دسترسی به پروفایل ناموفق بود]، لطفا مجدد نرم افزار را نصب کنید';
	@override String get invalidVersion => 'اجرای نرم‌افزار ناموفق بود [ورژن نامعتبر]، لطفا مجدد نرم‌افزار را نصب کنید';
	@override String get systemVersionLow => 'راه اندازی برنامه ناموفق بود [نسخه سیستم خیلی کم است]';
	@override String get invalidInstallPath => 'مسیر نصب نامعتبر است، لطفا مجدد در مسیر معتبر نصب کنید';
}

// Path: PerAppAndroidScreen
class _Translations$PerAppAndroidScreen$fa implements Translations$PerAppAndroidScreen$en {
	_Translations$PerAppAndroidScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get title => 'پروکسی به‌تفکیک برنامه';
	@override String get whiteListMode => 'حالت لیست سفید';
	@override String get whiteListModeTip => 'وقتی فعال باشد: فقط برنامه‌هایی که انتخاب شده‌اند پروکسی می‌شوند؛ وقتی فعال نباشد: فقط برنامه‌هایی که انتخاب نشده‌اند پروکسی می‌شوند';
	@override String get manualAddPackage => 'افزودن نام بسته به صورت دستی';
	@override String get manualAddPackageHint => 'نام بسته‌های مورد نظر برای پروکسی را وارد کنید (با فاصله، ویرگول یا خط جدید جدا کنید):';
	@override String get quickAddPresets => 'افزودن سریع برنامه‌های پراستفاده';
	@override String get saveSelected => 'ذخیره انتخاب‌شده‌ها';
	@override String get permissionRestrictedTip => 'سیستم دسترسی به لیست برنامه‌ها را محدود کرده است. لطفاً برای فعال‌سازی دسترسی به تنظیمات بروید یا از الگوهای آماده استفاده کنید.';
	@override String get openSystemPermission => 'رفتن به تنظیمات مجوزهای سیستم';
	@override String get presetApps => 'افزودن سریع برنامه‌ها (بدون نیاز به مجوز)';
	@override String get requestPermissionPopup => 'درخواست مجوز (پاپ‌آپ سیستم)';
	@override String get rulesAppliedLive => 'قوانین پروکسی تفکیک برنامه بدون وقفه اعمال شد';
	@override String get rulesChangedBanner => 'قوانین مسیریابی تغییر کرد. برای اعمال فوری تایید کنید';
	@override String get applyNow => 'اعمال فوری';
	@override String get partialPermissionBanner => 'مجوز خواندن فهرست برنامه‌ها محدود است؛ فقط بخشی از برنامه‌ها نمایش داده می‌شود';
	@override String get grantPermission => 'اعطای مجوز';
	@override String get searchHint => 'نام برنامه / شناسه بسته';
	@override String get emptyWhitelistWarning => 'لیست سفید خالی هیچ برنامه‌ای را پروکسی نمی‌کند. لطفاً حداقل ۱ برنامه را انتخاب کنید';
	@override String cleanupInvalidItems({required Object p}) => 'پاکسازی ${p} مورد نامعتبر';
	@override String get uninstalledBadge => 'حذف شده';
	@override String get systemGuideTitle => 'راهنمای فعال‌سازی مجوز سیستم';
	@override String get systemGuideBody => '• Xiaomi / HyperOS / MIUI: روی [باز کردن تنظیمات مجوز سیستم] در پایین بزنید و مجوز دریافت فهرست برنامه‌ها را فعال کنید.\n• Huawei / Honor: تنظیمات -> برنامه‌ها -> Wmimo -> مجوزها -> خواندن فهرست برنامه‌های نصب‌شده را فعال کنید.\n• OPPO / vivo: در مجوزهای برنامه، خواندن فهرست برنامه‌ها را فعال کنید.\n• پس از اعطای مجوز به Wmimo برگردید تا به طور خودکار بارگذاری شود.';
	@override String configuredAppsCount({required Object p}) => '${p} برنامه پیکربندی شده';
}

// Path: UserAgreementScreen
class _Translations$UserAgreementScreen$fa implements Translations$UserAgreementScreen$en {
	_Translations$UserAgreementScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get privacyFirst => 'شرایط استفاده و حریم خصوصی';
	@override String get subtitle => 'لطفاً قبل از استفاده از Wmimo شرایط زیر را مطالعه و با آن موافقت کنید';
	@override String get agreeAndContinue => 'پذیرفتن و ادامه';
	@override String get disagreeAndExit => 'عدم موافقت و خروج';
	@override String get zeroData => 'بدون جمع‌آوری داده';
	@override String get localExecution => 'اجرای کاملاً محلی';
	@override String get zeroTelemetry => 'بدون تله‌متری تجاری';
	@override String get loading => 'در حال بارگیری توافق‌نامه...';
	@override String get privacySubtitle => 'سیاست حریم خصوصی: عدم جمع‌آوری داده و اجرای محلی';
	@override String get copied => 'در کلیپ‌بورد کپی شد';
}

// Path: NetCheckScreen
class _Translations$NetCheckScreen$fa implements Translations$NetCheckScreen$en {
	_Translations$NetCheckScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get title => 'عیب‌یابی و تشخیص شبکه';
	@override String get fullDiagnosticsTab => 'عیب‌یابی کامل لینک';
	@override String get advancedCheckTab => 'بررسی پیشرفته دامنه';
	@override String get startDiagnostics => 'شروع عیب‌یابی کامل';
	@override String get reDiagnostics => 'تست مجدد';
	@override String get diagnosing => 'در حال بررسی و عیب‌یابی شبکه...';
	@override String get healthScore => 'امتیاز سلامت';
	@override String get scorePerfect => 'عالی';
	@override String get scoreGood => 'خوب';
	@override String get scoreWarning => 'هشدار';
	@override String get scoreCritical => 'مسدود شده';
	@override String get oneClickRepair => 'خودترمیم هوشمند';
	@override String get repairSuccess => 'ترمیم خودکار موفقیت‌آمیز بود، اتصال بازیابی شد';
	@override String get repairFailed => 'ترمیم انجام شد، ممکن است نیاز به بررسی دستی باشد';
	@override String get repairing => 'در حال اجرای خودترمیم...';
	@override String issueFound({required Object count}) => '${count} مشکل پیدا شد';
	@override String get noIssue => 'تمام بررسی‌ها با موفقیت انجام شد';
	@override String get details => 'جزئیات فنی';
	@override String get copyDetails => 'کپی لاگ';
	@override String get detailsCopied => 'گزارش عیب‌یابی در کلیپ‌بورد کپی شد';
	@override String get stepPhysical => 'کارت شبکه و درگاه ارتباطی';
	@override String get stepDns => 'DNS و موتور Fake-IP';
	@override String get stepCore => 'فرایند هسته و پورت‌ها';
	@override String get stepProxy => 'پیکربندی پروکسی سیستم';
	@override String get stepHandshake => 'دست‌تکانی سرتاسری اینترنت';
	@override String get suggestedAction => 'پیشنهاد رفع مشکل';
	@override String get autoRepairAction => 'ترمیم فوری';
	@override String get enterDomain => 'لطفا یک دامنه وارد کنید';
	@override String get checking => 'در حال بررسی...';
	@override String aQueryFailed({required Object p}) => 'خطای استعلام رکورد A: ${p}';
	@override String aaaaQueryFailed({required Object p}) => 'خطای استعلام رکورد AAAA: ${p}';
	@override String get success => 'موفقیت‌آمیز';
	@override String get failed => 'ناموفق';
	@override String get suspectedPollution => 'مشکوک به مسمومیت DNS';
	@override String get domainLabel => 'دامنه';
	@override String get checkButton => 'بررسی';
	@override String get dnsSection => '۱. استعلام DNS';
	@override String get directHttpSection => '۲. HTTP (از طریق TUN، ابتدا TUN را فعال کنید)';
	@override String proxyHttpSection({required Object p}) => '۳. HTTP (از طریق پروکسی، پورت: ${p})';
	@override String get tunNotEnabled => 'TUN فعال نیست';
	@override String get routeTableSection => '۴. جدول مسیریابی';
	@override String get stepPhysicalDesc => 'بررسی وضعیت آداپتور شبکه فیزیکی، IP محلی و اتصال گیت‌وی';
	@override String get stepDnsDesc => 'بررسی تأخیر وضوح DNS محلی و وضعیت پاسخ DNS هسته';
	@override String get stepCoreDesc => 'بررسی وضعیت فرآیند Mihomo و پورت‌های شنود Mixed-Port/API';
	@override String get stepProxyDesc => 'بررسی تنظیمات پروکسی سیستم و عیب‌یابی پروکسی‌های باقیمانده قطعی شبکه';
	@override String get stepHandshakeDesc => 'سنجش تأخیر سرتاسری و دردسترس‌بودن CDN جهانی از طریق نود فعال';
	@override String get shortStepPhysical => 'کارت شبکه';
	@override String get shortStepDns => 'DNS';
	@override String get shortStepCore => 'هسته';
	@override String get shortStepProxy => 'پروکسی';
	@override String get shortStepHandshake => 'اینترنت';
	@override String valNicNormal({required Object p}) => 'شبکه متصل است (${p})';
	@override String get valNicNone => 'هیچ رابط شبکه فعالی یافت نشد';
	@override String get valNicGatewayTimeout => 'IP محلی دریافت شد اما اتصال به گیت‌وی خارجی منقضی شد';
	@override String get valNicError => 'خطا در بررسی رابط شبکه';
	@override String valDnsNormal({required Object p}) => 'پاسخ DNS نرمال (${p})';
	@override String get valDnsEmpty => 'درخواست DNS لیست خالی برگرداند';
	@override String get valDnsTimeout => 'درخواست DNS منقضی شد یا با خطا مواجه شد';
	@override String valCoreNormal({required Object port, required Object mode}) => 'هسته سالم است (پورت ترکیبی: ${port}، حالت: ${mode})';
	@override String get valCoreNotRunning => 'سرویس هسته در حال اجرا نیست';
	@override String valCorePortConflict({required Object p}) => 'پورت ${p} توسط برنامه دیگری اشغال شده است';
	@override String get valCoreApiFailed => 'هسته پاسخگو نیست (خطای ارتباط با API)';
	@override String get valCoreError => 'خطا در بررسی هسته';
	@override String valProxyActive({required Object port}) => 'پروکسی سیستم فعال است (127.0.0.1:${port})';
	@override String get valProxyDisabled => 'پروکسی سیستم غیرفعال است (حالت مستقیم / TUN / دستی)';
	@override String get valProxyZombie => 'پروکسی باقیمانده سیستم شناسایی شد (باعث قطعی اینترنت)';
	@override String get valProxyFailed => 'فعال‌سازی پروکسی سیستم ناموفق بود';
	@override String get valProxyWarning => 'هشدار وضعیت پروکسی سیستم';
	@override String valHandshakeNormal({required Object node, required Object delay}) => 'اتصال به اینترنت نرمال (${node} • ${delay} ms)';
	@override String valHandshakeFailed({required Object node, required Object err}) => 'خطای اتصال نود فعلی [${node}] (${err})';
	@override String get valHandshakeSkipped => 'هسته شروع نشده، تست اتصال انجام نشد';
	@override String get valHandshakeError => 'خطا در اتصال به اینترنت';
	@override String get issueNicDisconnected => 'کارت شبکه به هیچ شبکه‌ای متصل نیست (کابل جدا شده، وای‌فای خاموش یا حالت هواپیما)';
	@override String get suggestNicCheck => 'لطفاً کابل شبکه، اتصال وای‌فای یا وضعیت آداپتور شبکه را بررسی کنید';
	@override String get suggestNicReset => 'غیرفعال کردن و فعال‌سازی مجدد آداپتور شبکه را در تنظیمات سیستم امتحان کنید';
	@override String get issueNicGatewayUnreachable => 'به شبکه محلی متصل است، اما گیت‌وی خارجی دردسترس نیست (پرتال ورود یا قطعی روتر)';
	@override String get suggestNicGateway => 'چراغ‌های روتر را بررسی کنید یا مرورگر را برای ورود به سیستم باز کنید';
	@override String get issueDnsPollution => 'سرویس DNS محلی پاسخ نمی‌دهد؛ احتمال آلودگی DNS یا ربایش گیت‌وی وجود دارد';
	@override String get suggestDnsReset => 'DNS سیستم را بازنشانی کنید یا DNS رمزگذاری‌شده هوشمند (DoH/DoT) را در Wmimo فعال نمایید';
	@override String get actionFlushDns => 'پاکسازی کش DNS سیستم';
	@override String get suggestDnsSlow => 'تأخیر DNS طولانی است، پیشنهاد می‌شود DNS رمزگذاری‌شده فعال گردد';
	@override String get issueDnsFailed => 'تجزیه DNS محلی با شکست مواجه شد؛ تبدیل دامنه به IP امکان‌پذیر نیست';
	@override String get suggestDnsFlush => 'برای پاکسازی کش DNS کلیک کنید یا در تنظیمات Wmimo دی‌ان‌اس رمزگذاری‌شده را فعال کنید';
	@override String get issueCorePortConflict => 'تداخل پورت شناسایی شد! نرم‌افزار پروکسی یا سرویس دیگری پورت را اشغال کرده است';
	@override String get suggestCoreChangePort => 'سایر برنامه‌های پروکسی را ببندید یا در تنظیمات Wmimo شماره پورت را تغییر دهید';
	@override String get actionRestartCore => 'راه‌اندازی مجدد هسته';
	@override String get issueCoreStopped => 'فرآیند هسته Wmimo در حال حاضر متوقف است';
	@override String get suggestCoreStart => 'کلید اتصال در صفحه اصلی یا دکمه [شروع هسته] در زیر را بزنید';
	@override String get actionStartCore => 'شروع فرآیند هسته';
	@override String get issueCoreFrozen => 'فرآیند هسته متوقف شده یا رمز عبور API همخوانی ندارد';
	@override String get suggestCoreRestart => 'پیشنهاد می‌شود دکمه [راه‌اندازی مجدد هسته] را برای بازیابی سرویس بزنید';
	@override String get suggestCoreReinstall => 'راه‌اندازی مجدد هسته یا نصب مجدد درایور را امتحان کنید';
	@override String get issueProxyZombie => 'پروکسی باقیمانده ترافیک را به پورت غیرفعال هدایت می‌کند و باعث قطعی شبکه می‌شود';
	@override String get suggestProxyReset => 'روی [پاکسازی و بازنشانی پروکسی سیستم] در زیر کلیک کنید تا اینترنت فوراً وصل شود';
	@override String get actionResetProxy => 'پاکسازی و بازنشانی پروکسی';
	@override String get issueProxyBlocked => 'پروکسی سیستم اعمال نشد؛ ممکن است توسط آنتی‌ویروس مسدود شده باشد';
	@override String get suggestProxyReapply => 'برای ثبت مجدد و اعمال اجباری پروکسی روی دکمه زیر کلیک کنید';
	@override String get actionReapplyProxy => 'اعمال مجدد پروکسی سیستم';
	@override String get issueProxyRead => 'خطای غیربحرانی در خواندن تنظیمات پروکسی سیستم رخ داد';
	@override String get issueHandshakeBlocked => 'نود پروکسی انتخابی نمی‌تواند به اینترنت متصل شود؛ ارتباط مسدود شده است';
	@override String get suggestHandshakeSwitch => 'نود ممکن است در دست تعمیر یا غیرقابل دسترس باشد؛ لطفاً نود دیگری را انتخاب کنید';
	@override String suggestHandshakeSlow({required Object delay}) => 'تأخیر نود بالاست (${delay} ms)، پیشنهاد می‌شود نود نزدیک‌تری را انتخاب نمایید';
	@override String get suggestHandshakeCheck => 'تنظیمات نود را بررسی کرده یا هدف تست را تغییر دهید';
	@override String get conclusionPerfect => 'مسیر شبکه عالی است! تمامی نودها و تنظیمات پروکسی کاملاً فعال و روان هستند.';
	@override String get conclusionGood => 'مسیر نسبتاً طبیعی است، تأخیرهای جزئی یا هشدارهایی شناسایی شده است.';
	@override String get conclusionWarning => 'اشکالاتی در مسیر شبکه یا پروکسی شناسایی شد؛ لطفاً از دکمه [تعمیر هوشمند] زیر استفاده کنید.';
	@override String get conclusionCritical => 'انسداد شدید شبکه! شبکه محلی متصل نیست یا هسته پروکسی مسدود شده است.';
	@override String valProxyTunActive({required Object mode}) => 'آداپتور مجازی TUN فعال است (${mode})';
	@override String fakeIpActive({required Object ip}) => 'Fake-IP فعال است (${ip})';
}

// Path: SpeedTestScreen
class _Translations$SpeedTestScreen$fa implements Translations$SpeedTestScreen$en {
	_Translations$SpeedTestScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get title => 'تست سرعت';
	@override String get startTest => 'شروع تست';
	@override String get stopTest => 'توقف';
	@override String get reTest => 'تست مجدد';
	@override String get ready => 'آماده';
	@override String get testingPing => 'در حال تست پینگ و نوسان...';
	@override String get testingDownload => 'در حال تست سرعت دانلود...';
	@override String get testingUpload => 'در حال تست سرعت آپلود...';
	@override String get completed => 'تست تکمیل شد';
	@override String get stopped => 'متوقف شد';
	@override String get ping => 'پینگ';
	@override String get jitter => 'نوسان (Jitter)';
	@override String get download => 'دانلود';
	@override String get upload => 'آپلود';
	@override String get currentProxy => 'پروکسی فعلی';
	@override String get directConnection => 'اتصال مستقیم';
	@override String get server => 'سرور تست';
	@override String get serverLocation => 'موقعیت سرور';
	@override String get realtimeSpeed => 'نمودار لحظه‌ای سرعت';
	@override String get peakSpeed => 'اوج سرعت';
	@override String get avgSpeed => 'میانگین سرعت';
	@override String get testHistory => 'تاریخچه تست';
	@override String get clearHistory => 'پاک کردن تاریخچه';
	@override String get proxyNotRunningTip => 'هسته پروکسی در حال اجرا نیست. ابتدا متصل شوید یا حالت مستقیم را انتخاب کنید.';
	@override String get switchToDirect => 'حالت مستقیم';
	@override String get testFailedNoData => 'آزمایش سرعت ناموفق بود: اتصال به سرور برقرار نشد.';
	@override String get activeNode => 'گره خروجی فعال';
	@override String get serverRegionCloudflare => 'شبکه Anycast جهانی';
	@override String get serverRegionFast => 'زیرساخت اختصاصی استریم';
	@override String get serverRegionApple => 'نودهای لبه با دسترس‌پذیری بالا';
	@override String get serverRegionCachefly => 'شبکه CDN بین‌المللی';
	@override String get gradeS => 'سطح S';
	@override String get gradeSDesc => 'سطح حرفه‌ای / فوق‌العاده روان';
	@override String get gradeA => 'سطح A';
	@override String get gradeADesc => 'پایدار و روان / مناسب بازی‌های آنلاین';
	@override String get gradeB => 'سطح B';
	@override String get gradeBDesc => 'تاخیر جزئی / مناسب بازی‌های سبک';
	@override String get gradeC => 'سطح C';
	@override String get gradeCDesc => 'تاخیر بالا / تغییر نود پیشنهاد می‌شود';
	@override String get stream8k => '8K فوق‌شفاف';
	@override String get stream8kDesc => 'بارگذاری آنی / کیفیت بدون افت';
	@override String get stream4k => '4K UHD';
	@override String get stream4kDesc => 'پخش روان / پشتیبانی از Dolby Vision';
	@override String get stream1080pDesc => 'Full HD / پخش بدون وقفه';
	@override String get streamSd => 'کیفیت استاندارد';
	@override String get streamSdDesc => 'بافر جزئی / مناسب وب‌گردی عادی';
	@override String get meetingExcellent => 'عالی';
	@override String get meetingExcellentDesc => 'تماس تصویری HD و اشتراک صفحه بدون تاخیر';
	@override String get meetingGood => 'خوب';
	@override String get meetingGoodDesc => 'صدا و تصویر شفاف و پایدار';
	@override String get meetingFair => 'متوسط';
	@override String get meetingFairDesc => 'آپلود کند / تماس صوتی پیشنهاد می‌شود';
	@override String get reportTitle => 'گزارش تست سرعت Wmimo';
	@override String get reportTestNode => 'نود تست';
	@override String get reportModeProxy => 'پروکسی';
	@override String get reportModeDirect => 'مستقیم';
	@override String get reportGaming => 'بازی آنلاین';
	@override String get reportStreaming => 'استریم ویدیو';
	@override String get reportMeeting => 'تماس تصویری';
	@override String get reportTestTime => 'زمان تست';
}

// Path: VersionUpdateScreen
class _Translations$VersionUpdateScreen$fa implements Translations$VersionUpdateScreen$en {
	_Translations$VersionUpdateScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String versionReady({required Object p}) => 'نسخه جدید [${p}] آماده است';
	@override String get update => 'راه‌اندازی مجدد برای به‌روزرسانی';
	@override String get cancel => 'الان‌ نه';
	@override String get dpkgNotFoundError => 'در سیستم فعلی dpkg شناسایی نشد و امکان نصب بسته .deb وجود ندارد.\nفایل‌های کش ناسازگار پاک شدند. لطفاً دوباره بروزرسانی را بررسی کنید تا بسته سازگار (مانند pacman / AppImage) دریافت شود.';
}

// Path: loginScreen
class _Translations$loginScreen$fa implements Translations$loginScreen$en {
	_Translations$loginScreen$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get login => 'ورود';
	@override String get register => 'ایجاد حساب';
	@override String get forgotPassword => 'فراموشی رمز عبور';
	@override String get provider => 'ارائه دهنده خدمات';
	@override String get providerName => 'کد/نام مستعار/URL ${_root.loginScreen.provider}';
	@override String get providerNameRequired => 'لطفا کد/نام مستعار/URL ${_root.loginScreen.provider} را وارد کنید';
	@override String get account => 'حساب';
	@override String get accountRequired => 'لطفا حساب را وارد کنید';
	@override String get email => 'ایمیل';
	@override String get emailRequired => 'لطفا آدرس ایمیل را وارد کنید';
	@override String get password => 'رمز عبور';
	@override String get passwordRequired => 'لطفا رمز عبور را وارد کنید';
	@override String get validEmailRequired => 'لطفا یک آدرس ایمیل معتبر وارد کنید';
	@override String passwordMinLength({required Object minLength}) => 'طول رمز عبور باید حداقل ${minLength} کاراکتر باشد';
	@override String get unsupportedProvider => '${_root.loginScreen.provider} پشتیبانی نمی شود';
	@override String get unsupportedProviderType => 'نوع ${_root.loginScreen.provider} پشتیبانی نمی شود';
	@override String get unActivedProvider => 'قابلیت ورود فعال نشده است';
	@override String providerLoginSupportRequired({required Object p}) => 'لطفاً کد/نام مستعار ارائه‌دهنده را از ${_root.loginScreen.provider} دریافت کنید.\nبرای راهنمای اتصال ${_root.loginScreen.provider} به این لینک مراجعه کنید: ${p}';
	@override String get providerDisclaimer => 'سلب مسئولیت: ${_root.loginScreen.provider} یک سرویس شخص ثالث است و ارتباطی با این برنامه ندارد';
	@override String get createSessionFailed => 'ایجاد نشست با خطا مواجه شد، ارائه‌دهنده یا حساب را بررسی کنید';
}

// Path: main
class _Translations$main$fa implements Translations$main$en {
	_Translations$main$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override late final _Translations$main$tray$fa tray = _Translations$main$tray$fa._(_root);
}

// Path: meta
class _Translations$meta$fa implements Translations$meta$en {
	_Translations$meta$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get enable => 'فعال‌سازی';
	@override String get disable => 'غیرفعال';
	@override String get open => 'باز کن';
	@override String get close => 'بسته';
	@override String get quit => 'خروج';
	@override String get add => 'افزودن';
	@override String get addSuccess => 'با‌موفقیت اضافه شد';
	@override String addFailed({required Object p}) => 'افزودن ناموفق بود:${p}';
	@override String get remove => 'حذف';
	@override String get removeConfirm => 'آیا از حذف اطمینان دارین؟';
	@override String get edit => 'ویرایش کنید';
	@override String get view => 'بررسی';
	@override String get remark => 'ملاحضات';
	@override String get byDefault => 'پیش‌فرض';
	@override String get editRemark => 'یادداشت های اصلاحی';
	@override String get more => 'بیشتر';
	@override String get tips => 'اطلاعات';
	@override String get selectAll => 'انتخاب همه';
	@override String get copy => 'کپی';
	@override String get paste => 'چسباندن';
	@override String get cut => 'برش';
	@override String get save => 'ذخیره کنید';
	@override String get ok => 'خُب';
	@override String get cancel => 'لغو';
	@override String get faq => 'سوالات متداول';
	@override String get doc => 'سند';
	@override String get htmlTools => 'مجموعه ابزارهای HTML';
	@override String get download => 'دانلود';
	@override String get loading => 'درحال بارگذاری…';
	@override String get days => 'روز';
	@override String get hours => 'ساعت';
	@override String get minutes => 'دقیقه';
	@override String get seconds => 'دومین';
	@override String get milliseconds => 'میلی‌ثانیه';
	@override String get protocol => 'پروتکل';
	@override String get search => 'جستجو';
	@override String get custom => 'سفارشی';
	@override String get connect => 'اتصال';
	@override String get disconnect => 'قطع‌ اتصال';
	@override String get connected => 'وصل شد';
	@override String get disconnected => 'قطع شد';
	@override String get connecting => 'درحال اتصال';
	@override String get connectTimeout => 'اتمام مهلت اتصال';
	@override String get timeout => 'مهلت تمام شد';
	@override String get timeoutDuration => 'مدت زمان وقفه';
	@override String get latency => 'پینگ';
	@override String get latencyTest => 'تست پینگ';
	@override String get networkCheck => 'بررسی شبکه';
	@override String get speedTest => 'تست سرعت';
	@override String get language => 'زبان';
	@override String get next => 'بعدی';
	@override String get done => 'انجام‌شد';
	@override String get apply => 'درخواست دادن';
	@override String get refresh => 'بارگذاری مجدد';
	@override String get retry => 'دوباره امتحان کنید؟';
	@override String get update => 'تجدید';
	@override String get updateInterval => 'فاصله‌ی به‌روزرسانی';
	@override String get updateInterval5mTips => 'حداقل: 5 متر';
	@override String get updateIntervalPreferByProfile => 'اولویت با تنظیمات ارائه‌دهنده';
	@override String updateFailed({required Object p}) => 'به‌روزرسانی ناموفق بود:${p}';
	@override String get none => 'هیچ‌کدام';
	@override String get reset => 'بازنشانی';
	@override String get resetConfirm => 'آیا مطمئن هستید که می‌خواهید تمام تنظیمات برنامه را بازنشانی کنید؟';
	@override String get resetSuccess => 'تنظیمات برنامه به مقادیر پیش‌فرض بازنشانی شد';
	@override String get resetCoreConfirm => 'آیا مطمئن هستید که می‌خواهید تنظیمات هسته و بازنویسی‌ها را بازنشانی کنید؟';
	@override String get resetCoreSuccess => 'تنظیمات هسته به مقادیر پیش‌فرض بازنشانی شد';
	@override String get authentication => 'مجوز';
	@override String get submit => 'ارسال';
	@override String get user => 'کاربر';
	@override String get account => 'نام‌کاربری';
	@override String get password => 'رمز‌عبور';
	@override String get decryptPassword => 'دکريپت رمز‌عبور';
	@override String get required => 'الزامی';
	@override String get go => 'ادامه';
	@override String get sudoPassword => 'رمز عبور sudo (برای حالت TUN لازم است)';
	@override String get other => 'دیگر';
	@override String get dns => 'DNS';
	@override String get url => 'URL';
	@override String get urlInvalid => 'URL نامعتبر';
	@override String get urlCannotEmpty => 'لینک نمی‌تواند خالی باشد';
	@override String get urlTooLong => 'URL خیلی طولانی است (>8182)';
	@override String get copyUrl => 'کپی‌کردن لینک';
	@override String get openUrl => 'بازکردن لینک';
	@override String get shareUrl => 'اشتراک لینک';
	@override String get coreSettingTips => 'توجه: پس از تغییر پیکربندی، باید دوباره وصل شوید تا اعمال شود';
	@override String get overwrite => 'لغو';
	@override String get overwriteCustom => 'لغوهای سفارشی';
	@override String get overwriteAppend => 'لغو الحاقی';
	@override String get overwriteTips => 'پیکربندی اصلی <- لغو سفارشی <- لغو برنامه';
	@override String get noOverwrite => 'رونویسی نکنید';
	@override String get overwriteSettings => 'لغو تنظیمات';
	@override String get diversionTemplates => 'الگوهای مسیریابی';
	@override String get ruleProviders => 'مجموعه قوانین (RuleSet)';
	@override String get ruleTemplates => 'الگوی قانون';
	@override String get proxyGroupsTemplates => 'الگوهای گروه‌ها';
	@override String get proxyGroups => 'گروه‌های پروکسی';
	@override String get proxyNodeList => 'فهرست گره‌های پروکسی';
	@override String proxyNodeFailure({required Object p}) => 'گره‌های پروکسی زیر منقضی شده و به طور خودکار حذف شده‌اند: ${p}';
	@override String get externalController => 'کنترل خارجی';
	@override String get secret => 'Secret';
	@override String get tcpConcurrent => 'دست دادن همزمان TCP';
	@override String get globalClientFingerprint => 'اثر انگشت جهانی TLS';
	@override String get allowLanAccess => 'دسترسی به دستگاه LAN';
	@override String get mixedPort => 'پورت پروکسی هیبریدی';
	@override String get logLevel => 'سطح ورود به سیستم';
	@override String get findProcessMode => 'حالت تطابق فرآیند';
	@override String get tcpkeepAliveInterval => 'فاصله حفظ زنده TCP';
	@override String get delayTestUrl => 'URL تست تأخیر';
	@override String get delayTestTimeout => 'مهلت زمانی تست تاخیری (میلی‌ثانیه)';
	@override String get tun => 'TUN';
	@override String get ntp => 'NTP';
	@override String get tls => 'TLS';
	@override String get geo => 'GEO';
	@override String get geoDownloadByProxy => 'دانلود Geo RuleSet با استفاده از یک پروکسی';
	@override String get geoRulesetTips => 'Geosite/Geoip به RuleSet مربوطه تبدیل می شود';
	@override String get asnNotSupportInIosTips => 'با توجه به محدودیت‌های حافظه سیستم iOS، قوانین IP-ASN و SRC-IP-ASN در iOS نادیده گرفته می‌شوند.';
	@override String get sniffer => 'بو کشیدن';
	@override String get userAgent => 'UserAgent';
	@override String get launchAtStartup => 'اجرا در راه‌اندازی';
	@override String get launchAtStartupRunAsAdmin => 'لطفاً Wmimo را به عنوان مدیر راه اندازی مجدد کنید';
	@override String get launchAtStartupMacTips => 'یک LaunchAgent کاربری در (~/Library/LaunchAgents) ثبت می‌شود. در macOS 13 و جدیدتر، در صورت عدم اجرای خودکار، Wmimo را در System Settings → General → Login Items مجاز کنید.';
	@override String get launchAtStartupLinuxTips => 'یک ورودی اجرای خودکار XDG در (~/.config/autostart) ثبت می‌شود. در صورت استفاده از AppImage، فایل را در مسیر ثابتی نگه دارید.';
	@override String get launchAtStartupOpenSystemSettings => 'مدیریت اجرای خودکار';
	@override String get launchAtStartupMacTranslocationError => 'Wmimo از مسیر موقت App Translocation در macOS اجرا شده است. لطفاً پیش از فعال‌سازی، Wmimo.app را به پوشه Applications منتقل کنید.';
	@override String get tunModeRunAsAdmin => 'حالت TUN نیازمند مجوز مدیر سیستم می‌باشد لطفا نرم‌افزار را مجدد با حالت مدیر (administrator) راه‌اندازی کنید';
	@override String get tunSwitchToSystemProxy => 'آیا مایلید برای ادامه اتصال، موقتاً به [حالت پروکسی سیستم] تغییر وضعیت دهید؟';
	@override String get tunCreateAdapterFailedAdmin => 'ایجاد آداپتور شبکه مجازی TUN ناموفق بود: Access is denied.\nحالت TUN نیازمند دسترسی سرپرست (Administrator) است. لطفاً کلیک راست کرده و 【اجرا به عنوان مدیر (Run as administrator)】 را انتخاب کنید، یا در صفحه اصلی/تنظیمات هسته، حالت TUN را غیرفعال کرده و با پروکسی سیستم متصل شوید.';
	@override String get portableMode => 'حالت قابل‌حمل';
	@override String get portableModeDisableTips => 'اگر نیاز دارین از حالت قابل‌حمل خارج شوید لطفا از [Wmimo] خارج شده و به‌صورت دستی پوشه [portable] هم مسیر با فایل [wmimo.exe] را حذف کنید';
	@override String get systemProxy => 'پروکسی سیستم';
	@override String get autoConnectAfterLaunch => 'اتصال خودکار پس‌از راه‌اندازی';
	@override String get autoConnectAtBoot => 'اتصال خودکار پس از روشن شدن سیستم';
	@override String get autoConnectAtBootTips => 'پشتیبانی سیستم مورد نیاز است؛ برخی سیستم‌ها ممکن است نیاز به فعال بودن [شروع خودکار] نیز داشته باشند.';
	@override String get hideAfterLaunch => 'پنهان کردن پنجره پس از راه اندازی';
	@override String get autoSetSystemProxy => 'تنظیم خودکار حالت پروکسی سیستم پس‌از اتصال';
	@override String get bypassSystemProxy => 'نام های دامنه ای که مجاز به دور زدن پراکسی سیستم هستند';
	@override String get excludeFromRecent => 'پنهان شدن از وظایف اخیر';
	@override String get hideDockIcon => 'پنهان کردن آیکون داک';
	@override String get showTrayTraffic => 'نمایش اطلاعات ترافیک در سینی سیستم';
	@override String get wakeLock => 'قفل بیدارباش';
	@override String get hideVpn => 'مخفی کردن آیکون VPN';
	@override String get hideVpnTips => 'فعال کردن IPv6 باعث از کار افتادن این عملکرد خواهد شد.';
	@override String get website => 'وبسایت';
	@override String get homePage => 'صفحه اصلی';
	@override String get rule => 'قانون';
	@override String get global => 'عمومی';
	@override String get direct => 'مستقیم';
	@override String get block => 'مسدود';
	@override String get qrcode => 'کد QR';
	@override String get qrcodeTooLong => 'متن برای نمایش خیلی طولانی است';
	@override String get qrcodeShare => 'اشتراک کدQR';
	@override String get textToQrcode => 'متن به کد QR';
	@override String get qrcodeScan => 'اسکن QRکد';
	@override String get qrcodeScanResult => 'نتایج اسکن';
	@override String get qrcodeScanFromImage => 'اسکن از عکس';
	@override String get qrcodeScanFromClipboard => 'از کلیپ‌بورد';
	@override String get qrcodeRecognized => 'کد QR با موفقیت شناسایی شد';
	@override String get qrcodeDropHint => 'برای عکس‌برداری یا انتخاب تصویر، دکمه‌های بالا را کلیک کنید';
	@override String get confirmImport => 'تأیید واردسازی';
	@override String get reScan => 'اسکن مجدد';
	@override String get qrcodeScanResultFailed => 'تجزیه عکس ناموفق بود، لطفا مطمعن شوید اسکرین‌شات یک کدQR معتبر است';
	@override String get qrcodeScanResultEmpty => 'نتیجه اسکن خالی است';
	@override String get screenshot => 'اسکرین‌شات';
	@override String get backupAndSync => 'پشتیبان‌گیری و همگام‌سازی';
	@override String get importSuccess => 'افزودن موفق بود';
	@override String get rewriteConfirm => 'این فایل کانفیگ‌های محلی موجود را بازنویسی می‌کند. آیا می‌خواهید ادامه بدین؟';
	@override String get importAndExport => 'وارد‌کردن و خروجی‌گرفتن';
	@override String get import => 'وارد‌کردن';
	@override String get importFromUrl => 'وارد کردن از URL';
	@override String get export => 'خروجی‌گرفتن';
	@override String get send => 'ارسال کنید';
	@override String get receive => 'تصاحب';
	@override String get sendConfirm => 'ارسال را تایید کرد؟';
	@override String get continueConnectConfirm => 'آیا اتصال ادامه یابد؟';
	@override String get termOfUse => 'شرایط استفاده';
	@override String get privacyPolicy => 'سیاست حریم خصوصی';
	@override String get log => 'ورود به سیستم';
	@override String get coreLog => 'لاگ‌های هسته';
	@override String get core => 'هسته';
	@override String get help => 'کمک کند';
	@override String get tutorial => 'آموزش';
	@override String get board => 'پانل';
	@override String get boardOnline => 'استفاده از پانل آنلاین';
	@override String get boardOnlineUrl => 'URL پانل آنلاین';
	@override String get boardLocalPort => 'پورت پانل محلی';
	@override String get connections => 'اتصال‌های فعال';
	@override String get closeAllConnections => 'بستن همه اتصال‌ها';
	@override String get searchConnections => 'جستجوی اتصال‌ها (دامنه/IP/قاعده/پردازش)';
	@override String get noFilterResults => 'اتصالی یافت نشد';
	@override String get searchRules => 'جستجوی قوانین (نوع/محتوا/پروکسی)';
	@override String get searchProfiles => 'جستجوی پروفایل‌ها (نام/لینک/یادداشت)';
	@override String get searchProxies => 'جستجوی پروکسی‌ها (نام/منطقه/Regex)';
	@override String get noMatchingProfiles => 'هیچ پروفایل متطابقی یافت نشد';
	@override String get rules => 'قوانین مسیریابی';
	@override String get clear => 'پاک کردن';
	@override String get copySuccess => 'کپی شد';
	@override String get alwayOnVPN => 'اتصال همیشه باز';
	@override String get disableFontScaler => 'غیرفعال‌سازی مقیاس‌بندی فونت(با راه‌اندازی مجدد اعمال می‌شود)';
	@override String get autoOrientation => 'چرخش صفحه را دنبال کنید';
	@override String get restartTakesEffect => 'با راه‌اندازی مجدد اعمال می‌شود';
	@override String get reconnectTakesEffect => 'پس از اتصال مجدد، اعمال خواهد شد.';
	@override String get runtimeProfile => 'پیکربندی زمان اجرا';
	@override String get willCompleteAfterRebootInstall => 'لطفاً دستگاه خود را مجدداً راه اندازی کنید تا نصب افزونه سیستم تکمیل شود.';
	@override String get willCompleteAfterRebootUninstall => 'لطفاً دستگاه خود را مجدداً راه‌اندازی کنید تا حذف نصب افزونه سیستم تکمیل شود';
	@override String get requestNeedsUserApproval => '۱. لطفاً به Wmimo اجازه دهید افزونه‌های سیستمی را در [تنظیمات سیستم] - [حریم خصوصی و امنیت] نصب کند. ۲. : [تنظیمات سیستم] - [عمومی] - [موارد ورود و افزونه‌ها - افزونه‌های شبکه] [wmimoServiceSE] را فعال کنید. پس از اتمام، دوباره متصل شوید.';
	@override String get FullDiskAccessPermissionRequired => 'لطفاً مجوز wmimoServiceSE را در [تنظیمات سیستم]-[حریم خصوصی و امنیت]-[دسترسی کامل به دیسک] فعال کنید و دوباره متصل شوید.';
	@override String get proxy => 'بازیگری';
	@override String get theme => 'موضوع';
	@override String get tvMode => 'حالت تلویزیون';
	@override String get autoUpdate => 'به روز رسانی خودکار';
	@override String get updateChannel => 'کانال به‌روزرسانی خودکار';
	@override String get onlineCustomerService => 'پشتیبانی آنلاین';
	@override String get subscriptionChannel => 'کانال اشتراک';
	@override String hasNewVersion({required Object p}) => 'به‌روزرسانی نسخه ${p} ';
	@override String get autoDownloadPkg => 'دانلود خودکار بسته‌های به‌روزرسانی';
	@override String get devOptions => 'تنظیمات توسعه‌دهندگان';
	@override String get joinUs => 'به ما بپیوندید';
	@override String get about => 'درباره';
	@override String get name => 'نام';
	@override String get version => 'نسخه';
	@override String get notice => 'اطلاعیه';
	@override String get sort => 'مرتب‌سازی';
	@override String get recommended => 'پیشنهادی';
	@override String innerError({required Object p}) => 'خطای داخلی: ${p}';
	@override String get share => 'اشتراک گذاری';
	@override String get importFromClipboard => 'افزودن از کلیپ‌برد';
	@override String get exportToClipboard => 'صادرات به کلیپ بورد';
	@override String get server => 'سرور';
	@override String get port => 'بندر';
	@override String get donate => 'اهدا کنید';
	@override String get setting => 'تنظیمات';
	@override String get settingCore => 'تنظیمات هسته';
	@override String get settingApp => 'تنظیمات برنامه';
	@override String get coreOverwrite => 'بازنویسی هسته';
	@override String get iCloud => 'iCloud';
	@override String get webdav => 'Webdav';
	@override String get lanSync => 'همگام‌سازی شبکه محلی';
	@override String get lanSyncNotQuitTips => 'قبل از تکمیل همگام‌سازی از این قسمت خارج نشوید';
	@override String get deviceNoSpace => 'فضای خالی کافی ندارید';
	@override String get hideSystemApp => 'برنامه های سیستم را مخفی کنید';
	@override String get hideAppIcon => 'پنهان کردن نماد برنامه';
	@override String get openDir => 'بازکردن دایرکتوری فایل';
	@override String get type => 'نوع';
	@override String get fileChoose => 'انتخاب فایل';
	@override String get filePathCannotEmpty => 'مسیر فایل نمی‌تواند خالی باشد';
	@override String fileNotExist({required Object p}) => 'فایل وجود ندارد:${p}';
	@override String fileTypeInvalid({required Object p}) => 'نوع فایل نامعتبر:${p}';
	@override String get uwpExemption => 'معافیت جداسازی شبکه UWP';
	@override String get getProfile => 'دریافت اشتراک';
	@override String get buyProfile => 'خرید اشتراک';
	@override String get addProfile => 'افزودن اشتراک';
	@override String get myProfiles => 'اشتراک‌ها';
	@override String get profileEdit => 'ویرایش اشتراک';
	@override String get profileNeedActive => 'ابتدا این پروفایل را به‌عنوان پروفایل فعلی تنظیم کنید، سپس اتصال را فعال/دوباره متصل کنید';
	@override String get profileDownloadBackupChannel => 'فعال‌سازی کانال دانلود پشتیبان';
	@override String get profileDownloadBackupChannelTips => 'کانال دانلود پراکسی ارائه‌شده توسط Wmimo (هیچ اطلاعاتی ذخیره نمی‌شود)';
	@override String get profileEditReloadAfterProfileUpdate => 'بارگذاری مجدد پس‌از به‌روزرسانی پروفایل';
	@override String get profileRulesAppendApplePush => 'افزودن قوانین اعلان‌های Push اپل';
	@override String get profileRulesAppendProxyTips => 'قوانین به‌صورت خودکار روی نخستین پراکسی با نوع [url-test] یا [select] در [proxy-groups] پیکربندی اصلی تنظیم می‌شوند';
	@override String get profileImport => 'وارد کردن فایل پیکربندی';
	@override String get profileAddUrlOrContent => 'افزودن لینک اشتراک';
	@override String get profileUrlOrContent => 'لینک اشتراک / محتوا';
	@override String get profileUrlOrContentHit => 'لینک اشتراک یا محتوا [الزامی]';
	@override String get profileUrlOrContentCannotEmpty => 'لینک اشتراک نمی‌تواند خالی باشد';
	@override String get overview => 'نمای کلی';
	@override String get trafficStats => 'آمار ترافیک';
	@override String get realtimeMonitor => 'نظارت زنده';
	@override String get realtimeUpload => 'آپلود لحظه‌ای';
	@override String get realtimeDownload => 'دانلود لحظه‌ای';
	@override String get sessionUpload => 'آپلود نشست';
	@override String get sessionDownload => 'دانلود نشست';
	@override String get planUsage => 'مصرف بسته';
	@override String get memoryUsage => 'حافظه';
	@override String get remaining => 'باقیمانده';
	@override String get expireTime => 'زمان انقضا';
	@override String get tunMode => 'حالت TUN';
	@override String daysAgo({required Object p}) => '${p} روز پیش';
	@override String hoursAgo({required Object p}) => '${p} ساعت پیش';
	@override String get lessThanOneHourAgo => 'کمتر از ۱ ساعت پیش';
	@override String get inUse => 'در حال استفاده';
	@override String get remoteSubscription => 'اشتراک از راه دور';
	@override String get noTrafficData => 'آمار مصرف ارائه نشده است';
	@override String get localProfile => 'فایل محلی';
	@override String get viewYamlConfig => 'مشاهده پیکربندی YAML';
	@override String get editYamlConfig => 'ویرایش پیکربندی YAML';
	@override String get copySubscriptionUrl => 'کپی پیوند اشتراک';
	@override String get qrCode => 'کد QR';
	@override String get deleteProfile => 'حذف پیکربندی';
	@override String get noProfilesYet => 'هنوز اشتراکی وجود ندارد';
	@override String get addProfilePrompt => 'برای افزودن لینک یا وارد کردن فایل، روی + در بالا ضربه بزنید';
	@override String get subscriptionUrlCopied => 'پیوند اشتراک در کلیپ‌بورد کپی شد';
	@override String autoGroupTip({required Object group, required Object type}) => '«${group}» یک گروه سیاست خودکار (${type}) است. برای انتخاب دستی گره، لطفاً در گروه‌های دستی جابه‌جا شوید.';
	@override String switchNodeFailed({required Object p}) => 'تغییر گره ناموفق بود: ${p}';
	@override String nodeSelected({required Object p}) => 'گره انتخاب شده: ${p}';
	@override String get startingCoreAndTesting => 'در حال شروع هسته و تست سرعت...';
	@override String chartMinutes({required Object p}) => '${p} دقیقه';
	@override String get chartUpload => 'آپلود';
	@override String get chartDownload => 'دانلود';
	@override String get author => 'سازنده';
	@override String get githubRepo => 'مخزن متن باز';
	@override String get openSourceLicense => 'مجوز متن باز';
	@override String get submitFeedback => 'ارسال بازخورد و پیشنهادات';
	@override String get copiedToClipboard => 'در کلیپ‌بورد کپی شد';
	@override String get autoScrollEnabled => 'پیمایش خودکار فعال است';
	@override String get autoScrollDisabled => 'پیمایش خودکار غیرفعال است';
	@override String get pauseLogs => 'توقف موقت لاگ‌های زنده';
	@override String get resumeLogs => 'ادامه لاگ‌های زنده';
	@override String get scrollToLatest => 'پیمایش به جدیدترین';
	@override String get scrollToBottom => 'پیمایش به پایین';
	@override String newLogsCount({required Object p}) => '(${p} لاگ جدید)';
	@override String get copiedLogContent => 'محتوای لاگ کپی شد';
	@override String get copyLog => 'کپی لاگ';
	@override String get noLogsPrompt => 'هنوز لاگی وجود ندارد. پس از شروع پروکسی نمایش داده می‌شود.';
	@override String get searchLogsHint => ' (IP, دامنه, قانون, خطا...)';
	@override String get offlinePreviewPrompt => 'حالت پیش‌نمایش آفلاین. برای مسیریابی و تست تأخیر پروکسی را فعال کنید.';
	@override String get manualSelect => 'انتخاب دستی';
	@override String get autoSelect => 'انتخاب خودکار';
	@override String get speedTestGroup => 'تست سرعت گروه';
	@override String get pause => 'توقف موقت';
	@override String get resume => 'ادامه';
	@override String get ipInfo => 'اطلاعات IP';
	@override String get ipFetching => 'در حال دریافت اطلاعات IP...';
	@override String get ipCopied => 'آدرس IP در کلیپ‌بورد کپی شد';
	@override String get ipLocation => 'مکان';
	@override String get ipIsp => 'ارائه‌دهنده';
	@override String get ipTapToFetch => 'برای دریافت اطلاعات IP ضربه بزنید';
	@override String get ipProxy => 'خروجی پروکسی';
	@override String get ipDirect => 'اتصال مستقیم محلی';
	@override String get ipAsn => 'ASN';
	@override String get ipOrg => 'سازمان';
	@override String get ipTimezone => 'منطقه زمانی';
	@override String get ipCoordinates => 'مختصات';
	@override String get ipMoreDetails => 'جزئیات بیشتر';
	@override String get ipLessDetails => 'بستن جزئیات';
	@override String get collapseAll => 'بستن همه گروه‌ها';
	@override String get expandAll => 'باز کردن همه گروه‌ها';
	@override String get donateTitle => 'حمایت از Wmimo';
	@override String get donateThankYou => 'Wmimo رایگان و متن‌باز است. اگر تجربه شبکه شما را روان‌تر کرده است، حمایت شما به تداوم توسعه و نگهداری آن کمک می‌کند.';
	@override String get tokenCurrency => 'ارز';
	@override String get networkChain => 'شبکه';
	@override String get depositAddress => 'آدرس واریز APTOS';
	@override String get clickToCopy => 'کلیک برای کپی';
	@override String get copyAddressBtn => 'کپی آدرس';
	@override String get donateAddressCopied => 'آدرس کپی شد. از حمایت شما سپاسگزاریم.';
	@override String get donateTip => 'پیش از انتقال حتماً مطمئن شوید شبکه APTOS انتخاب شده است. سازگار با Bybit و هر کیف پول سازگار با Aptos.';
	@override String get qrcodeParsing => 'در حال پردازش کد QR...';
	@override String get qrcodeNotFound => 'هیچ کد QR شناسایی نشد';
	@override String get qrcodeSupportHint => 'پشتیبانی از کدهای QR اشتراک، نود و پیکربندی';
	@override String get qrcodeCameraHint => 'کد QR را درون کادر قرار دهید تا به طور خودکار اسکن شود';
	@override String get flashlight => 'چراغ قوه';
	@override String get screenshotDesc => 'تصویربرداری صفحه';
	@override String get fromImageDesc => 'تصویر محلی';
	@override String get fromClipboardDesc => 'خواندن از کلیپ‌بورد';
	@override String get errorPrompt => 'خطا';
	@override String get copied => 'کپی شد';
	@override String get sortAndFilterNodes => 'مرتب‌سازی و فیلتر نودها';
	@override String get sortOptions => 'گزینه‌های مرتب‌سازی';
	@override String get sortDefault => 'پیش‌فرض';
	@override String get sortLatency => 'مرتب‌سازی بر اساس تأخیر';
	@override String get sortName => 'بر اساس نام (A-Z)';
	@override String get sortRegion => 'بر اساس منطقه';
	@override String get filterOptions => 'گزینه‌های فیلتر';
	@override String portableUpdateTip({required Object version}) => 'حالت پرتابل شناسایی شد:\nبه‌روزرسانی درون‌برنامه‌ای در حالت پرتابل پشتیبانی نمی‌شود. لطفاً آخرین نسخه فشرده پرتابل را دانلود و جایگزین کنید.\n\nآخرین نسخه: v${version}';
	@override String get portableModeTipTitle => 'اعلان حالت پرتابل';
	@override String get noNodesToSpeedTest => 'هیچ نودی برای آزمایش در دسترس نیست';
	@override String alreadyLatestVersion({required Object version}) => 'در حال حاضر آخرین نسخه است (v${version})';
	@override String get checkUpdateFailed => 'بررسی به‌روزرسانی با خطا مواجه شد، لطفاً اتصال شبکه را بررسی کنید';
	@override String get hideTimeoutNodes => 'پنهان کردن گره‌های ناموفق و آفلاین';
	@override String get hideTimeoutNodesDesc => 'فیلتر خودکار گره‌های غیرقابل دسترس';
	@override String get speedtestScenario => 'سناریوی تست سرعت فعلی';
	@override String get speedtestScenarioSwitch => 'تغییر سناریوی تست سرعت';
	@override String get speedtestScenarioDesc => 'انتخاب اهداف برای تست تأخیر و در دسترس بودن واقعی';
	@override String get speedtestAllNodes => 'تست همه گره‌ها';
	@override String get retestTimeoutNodes => 'تست مجدد گره‌های تایم‌اوت شده';
	@override String switchedTargetScenario({required Object target}) => 'تغییر سناریوی تست به: ${target}';
	@override String get notTested => 'تست نشده';
	@override String get timeoutOrFailed => 'تایم‌اوت / غیرقابل دسترس';
	@override String get identifiedRegion => 'منطقه';
	@override String get nodeProtocol => 'پروتکل';
	@override String get currentLatency => 'تأخیر';
	@override String get testScenario => 'سناریوی تست';
	@override String get belongsToGroup => 'گروه';
	@override String get copyNodeName => 'کپی نام';
	@override String get nodeNameCopied => 'نام گره کپی شد';
	@override String get testSingleNode => 'تست این گره';
	@override String get selectThisNode => 'انتخاب این گره';
	@override String get allNodesNormal => 'همه گره‌ها در دسترس هستند و نیازی به تست مجدد نیست';
	@override String get customUrlPrompt => 'آدرس سفارشی (مانند http://...)';
	@override String get customTarget => 'هدف سفارشی';
	@override String get downloadFailedTip => 'دانلود بسته به‌روزرسانی ناموفق بود، لطفاً شبکه را بررسی کنید یا از وب‌سایت دانلود کنید.';
	@override String discoveredNewVersion({required Object version}) => 'نسخه جدید یافت شد: v${version}';
	@override String get preparingUpdate => 'در حال آماده‌سازی برای به‌روزرسانی...';
	@override String get downloadingPackage => 'در حال دانلود بسته به‌روزرسانی، لطفاً صبر کنید...';
	@override String get downloadUpdateNow => 'اکنون به‌روزرسانی را دانلود کنید';
	@override String get downloadFromWeb => 'دانلود از وب‌سایت';
	@override String get switchSource => 'تغییر';
	@override String get serverSwitch => 'سرور تست سرعت';
	@override String get autoDetectBest => 'شناسایی خودکار بهترین سرور';
	@override String get serverSwitchDesc => 'انتخاب CDN یا هدف سفارشی برای تست اتصال';
	@override String autoSelectedBest({required Object server, required Object ping}) => 'بهترین سرور به طور خودکار انتخاب شد: ${server} (${ping} ms)';
	@override String get networkGradeTitle => 'امتیاز کیفیت شبکه';
	@override String get copyReport => 'کپی گزارش';
	@override String get reportCopied => 'گزارش در کلیپ‌بورد کپی شد، آماده برای اشتراک‌گذاری';
	@override String get gamingExperience => 'بازی آنلاین';
	@override String get streamingExperience => 'استریم ویدیو';
	@override String get meetingExperience => 'ویدیو کنفرانس';
	@override String get customSpeedtestUrl => 'آدرس سفارشی دانلود (https://...)';
	@override String get customSpeedtestSource => 'منبع تست سفارشی';
	@override String get userSpecifiedUrl => 'آدرس مشخص‌شده توسط کاربر';
	@override String cannotBeEmpty({required Object item}) => '${item} نمی‌تواند خالی باشد';
	@override String alreadyExists({required Object item}) => '${item} از قبل وجود دارد';
	@override String installFailedWithCode({required Object installer, required Object code}) => 'نصب ${installer} با خطا مواجه شد، کد: ${code}';
	@override String get resetSystemProxy => 'تعمیر شبکه / بازنشانی پروکسی سیستم';
	@override String get resetSystemProxyDesc => 'پاکسازی تنظیمات باقیمانده پروکسی سیستم و تازه‌سازی شبکه برای رفع مشکلات قطعی اینترنت';
	@override String get resetSystemProxySuccess => 'پروکسی سیستم پاکسازی شد و شبکه به حالت عادی بازگشت';
	@override String get networkDiagnostics => 'عیب‌یابی شبکه و خودترمیم هوشمند';
	@override String get networkDiagnosticsDesc => 'عیب‌یابی کارت شبکه، DNS، پورت‌های هسته و وضعیت پروکسی با ترمیم با یک کلیک';
	@override String get sortLatencyDesc => 'بیشترین تأخیر';
	@override String get sortNameDesc => 'نام Z-A';
	@override String get sortMultiplier => 'کمترین ضریب';
	@override String get uwpLoopback => 'ابزار معافیت لوپ‌بک UWP';
	@override String get uwpLoopbackDesc => 'اجازه به برنامه‌های UWP برای استفاده از پروکسی محلی';
	@override String get uwpExemptAllCommon => 'معافیت برنامه‌های پیشنهادی';
	@override String get uwpApplySuccess => 'قوانین معافیت لوپ‌بک UWP با موفقیت اعمال شد';
	@override String get common => 'رایج';
	@override String get exempted => 'معاف شده';
	@override String get notExempted => 'معاف نشده';
	@override String get deselectAll => 'لغو انتخاب همه';
	@override String get userApps => 'برنامه‌های کاربر';
	@override String get systemApps => 'برنامه‌های سیستم';
	@override String get selectedOnly => 'انتخاب شده';
	@override String get proxySelectedMode => 'فقط پروکسی برنامه‌های انتخاب شده';
	@override String get proxySelectedModeDesc => 'برنامه‌های انتخاب شده از پروکسی عبور می‌کنند و بقیه مستقیم متصل می‌شوند';
	@override String get bypassSelectedMode => 'دور زدن برنامه‌های انتخاب شده';
	@override String get bypassSelectedModeDesc => 'برنامه‌های انتخاب شده مستقیم متصل می‌شوند و بقیه از پروکسی عبور می‌کنند';
	@override String get invertSelection => 'معکوس کردن انتخاب';
	@override String get all => 'همه';
	@override String get showAppIcon => 'نمایش آیکون برنامه';
	@override String get proxySelection => 'انتخاب پروکسی';
	@override String get regionHk => '🇭🇰 هنگ کنگ';
	@override String get regionJp => '🇯🇵 ژاپن';
	@override String get regionSg => '🇸🇬 سنگاپور';
	@override String get regionTw => '🇹🇼 تایوان';
	@override String get regionUs => '🇺🇸 ایالات متحده';
	@override String get regionKr => '🇰🇷 کره جنوبی';
	@override String get macMoveToApplications => 'لطفاً قبل از اجرا، Wmimo را به پوشه Applications منتقل کنید';
	@override String get notifCurrentNode => 'سرور فعلی';
	@override String get notifMode => 'حالت';
	@override String get notifPort => 'پورت';
	@override String get notifProfile => 'اشتراک';
	@override String get notifDisconnect => 'قطع اتصال';
	@override String get notifSwitchNode => 'تغییر سرور';
	@override String get notifVpnConnected => 'پروکسی VPN متصل است';
	@override String get connectionDetails => 'جزئیات اتصال';
	@override String get sourceAddress => 'آدرس مبدا';
	@override String get destinationAddress => 'آدرس مقصد';
	@override String get host => 'هاست';
	@override String get process => 'فرآیند';
	@override String get processPath => 'مسیر فرآیند';
	@override String get proxyChain => 'زنجیره پروکسی';
	@override String get networkProtocol => 'پروتکل';
	@override String get trafficUpload => 'ترافیک آپلود';
	@override String get trafficDownload => 'دانلود ترافیک';
	@override String get connectionDuration => 'مدت زمان';
	@override String get connectionStart => 'زمان شروع';
	@override String get copyHost => 'کپی هاست';
	@override String get copyAllDetails => 'کپی همه جزئیات';
	@override String get closeThisConnection => 'بستن این اتصال';
	@override String get sortByDownload => 'بر اساس دانلود';
	@override String get sortByUpload => 'بر اساس آپلود';
	@override String get sortBySpeed => 'بر اساس سرعت';
	@override String get sortByDuration => 'بر اساس مدت';
	@override String get sortByHost => 'بر اساس هاست';
	@override String get realtimeSpeed => 'سرعت لحظه‌ای';
	@override String get totalUpload => 'کل آپلود';
	@override String get totalDownload => 'کل دانلود';
	@override String get activeConnections => 'اتصال‌های فعال';
	@override String get openInFolder => 'نمایش در پوشه';
	@override String get openProfilesDir => 'باز کردن پوشه پروفایل‌ها';
	@override String get profilePatches => 'بازنویسی پروفایل';
	@override String nodeCount({required Object p}) => '${p} گره';
	@override String get copyFilePath => 'کپی مسیر فایل';
	@override String get duplicateProfile => 'ایجاد رونوشت';
	@override String get useThisProfile => 'استفاده از این پروفایل';
	@override String get websiteTest => 'تست وب‌سایت';
	@override String get testAll => 'تست همه';
	@override String get addTestWebsite => 'افزودن وب‌سایت تست';
	@override String get websiteName => 'نام وب‌سایت';
	@override String get websiteUrl => 'URL تست';
	@override String get websiteNameHint => 'نام وب‌سایت (مانند Cloudflare)';
	@override String get websiteInputEmpty => 'لطفاً نام وب‌سایت و URL را وارد کنید';
	@override String get autoRefresh => 'به‌روزرسانی خودکار';
	@override String get currentProfile => 'پروفایل فعلی';
	@override String get quickActions => 'ابزارهای سریع';
	@override String get fastest => 'سریع‌ترین';
	@override String get hideTimeout => 'پنهان‌سازی مهلت‌های تمام شده';
	@override String get filteredTimeout => 'مهلت‌های تمام شده فیلتر شدند';
	@override String get tunDeviceCreateFailed => 'ایجاد آداپتور شبکه مجازی TUN انجام نشد';
	@override String get test => 'تست';
	@override String get addWebsite => 'افزودن وب‌سایت';
	@override String get maxWebsitesReached => 'حداکثر ۶ وب‌سایت آزمایشی قابل افزودن است';
	@override String get sideBySideLayout => 'طرح‌بندی موازی';
	@override String get sideBySideLayoutTips => 'نمایش کارت‌ها و اشتراک‌ها در کنار هم در صفحه‌های عریض';
	@override String get uiAnimations => 'انیمیشن‌های رابط کاربری';
	@override String get uiAnimationsTips => 'فعال‌سازی انتقال‌های روان هنگام جابجایی صفحات، نشانگرهای وضعیت و جمع‌شدن کارت‌ها';
	@override String get homeCardsManage => 'مدیریت کارت‌های صفحه اصلی';
	@override String get homeCardsManageTips => 'سفارشی‌سازی نمایش کارت‌ها در صفحه اصلی';
	@override String get cardTrafficChart => 'نمودار ترافیک';
	@override String get cardWebsiteTest => 'تست تأخیر وب‌سایت‌ها';
	@override String get cardIpInfo => 'اطلاعات IP و خروجی';
	@override String get cardSubscription => 'اشتراک و سهمیه';
	@override String get cardQuickActions => 'ابزارهای سریع';
	@override String get resetDefaultCards => 'بازنشانی پیش‌فرض';
	@override String get collapseAllCards => 'بستن همه';
	@override String get expandAllCards => 'باز کردن همه';
	@override String get sectionGeneral => 'عمومی و هسته';
	@override String get sectionRoutingTools => 'مسیریابی، زنجیره و عیب‌یابی';
	@override String get sectionData => 'داده‌ها و همگام‌سازی';
	@override String get sectionSupport => 'راهنما و درباره ما';
	@override String get sectionAppearance => 'ظاهر و رفتار';
	@override String get sectionNetworkSub => 'تست سرعت و درخواست‌ها';
	@override String get sectionDesktop => 'یکپارچه‌سازی دسکتاپ (اجرای خودکار، سینی و پروکسی)';
	@override String get sectionMobile => 'اجرای پس‌زمینه و مجوزهای موبایل';
	@override String get sectionLaunchConnect => 'شروع و اتصال';
	@override String get sectionUpdates => 'به‌روزرسانی‌ها';
	@override String get sectionReset => 'بازنشانی';
	@override String get sectionCoreBasic => 'پورت‌ها و کنترل';
	@override String get sectionCoreRouting => 'مسیریابی، TUN و دسترسی';
	@override String get sectionCoreRules => 'قوانین و بازنویسی';
	@override String get sectionCoreProtocol => 'انتقال و پروتکل‌ها';
	@override String get sectionCoreServices => 'سرویس‌های هسته';
	@override String get batteryOptimization => 'بهینه‌سازی باتری (اجرای پس‌زمینه)';
	@override String get batteryOptimizationExempted => 'معاف شده';
	@override String get batteryOptimizationRestricted => 'محدود شده (برای مجوز لمس کنید)';
	@override String get appPermissionsSettings => 'مجوزهای سیستمی برنامه';
	@override String get previewFinalConfig => 'پیش‌نمایش پیکربندی نهایی هسته';
	@override String filterCategory({required Object p}) => 'فیلتر ${p}';
	@override String get directModeBannerTip => 'حالت اتصال مستقیم فعال است. تمام ترافیک بدون استفاده از گره‌های پروکسی مستقیماً متصل می‌شود.';
	@override String get iconUrlOptional => 'آدرس آیکون (برای دریافت خودکار Favicon خالی بگذارید)';
	@override String get schemeConnectConfirm => 'یک درخواست خارجی می‌خواهد به پروکسی متصل شود. اجازه می‌دهید؟';
	@override String get schemeDisconnectConfirm => 'یک درخواست خارجی می‌خواهد اتصال پروکسی را قطع کند. اجازه می‌دهید؟';
	@override String get schemeReconnectConfirm => 'یک درخواست خارجی می‌خواهد دوباره به پروکسی متصل شود. اجازه می‌دهید؟';
	@override String get tvModeTips => 'بهینه‌شده برای تلویزیون اندروید و ریموت کنترل: پیمایش روان با دکمه‌های جهت‌نما، پنجره ورودی متن و کادر تمرکز واضح';
	@override String get tapQrToEnlarge => 'برای بزرگ‌نمایی روی کد QR ضربه بزنید';
	@override String get keepVpnOnTaskRemoved => 'حفظ اتصال هنگام حذف از وظایف پس‌زمینه';
	@override String get keepVpnOnTaskRemovedTips => 'با بستن برنامه از فهرست اخیر، VPN قطع نمی‌شود؛ برای توقف از اعلان گزینه قطع را بزنید';
	@override String get tunMtuTips => 'پیشنهادی 1280 تا 1500 (پیش‌فرض 1500) و پشتیبانی تا 9000؛ پس از تغییر TUN را دوباره متصل کنید';
	@override String get mergeProfiles => 'ادغام اشتراک‌ها';
	@override String get mergeProfilesDesc => 'ترکیب نودهای چند اشتراک در یک پروفایل یکپارچه با فیلتر بر اساس منبع';
	@override String get mergeProfilesBadge => 'ادغامی';
	@override String get mergeSelectSources => 'انتخاب اشتراک‌های مبدا (حداقل 2 مورد)';
	@override String get mergeMinTwoError => 'لطفاً حداقل 2 پروفایل مبدا انتخاب کنید';
	@override String get mergeRuleSource => 'منبع قوانین مسیریابی';
	@override String get mergeRuleDefault => 'قوانین پیش‌فرض داخلی';
	@override String get loadBalanceStrategy => 'استراتژی توزیع بار';
	@override String get loadBalanceRoundRobin => 'گردشی (round-robin)';
	@override String get loadBalanceConsistentHash => 'هش پایدار (consistent-hashing)';
	@override String get loadBalanceRoundRobinTip => 'توزیع نوبتی درخواست‌ها بین نودهای سالم به‌جای ثابت نگه‌داشتن مقصد روی یک نود';
	@override String get allSources => 'همه منابع';
}

// Path: permission
class _Translations$permission$fa implements Translations$permission$en {
	_Translations$permission$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get camera => 'دوربین';
	@override String get screen => 'ضبط صفحه';
	@override String get appQuery => 'دریافت فهرست برنامه‌ها';
	@override String request({required Object p}) => 'مجوزهای [${p}] را فعال کنید';
	@override String requestNeed({required Object p}) => 'لطفاً مجوز [${p}] را فعال کنید';
}

// Path: tls
class _Translations$tls$fa implements Translations$tls$en {
	_Translations$tls$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get insecure => 'رد شدن از تأیید گواهی';
	@override String get certificate => 'گواهی';
	@override String get privateKey => 'کلید خصوصی';
	@override String get customTrustCert => 'گواهی های سفارشی';
}

// Path: tun
class _Translations$tun$fa implements Translations$tun$en {
	_Translations$tun$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get stack => 'پشته شبکه';
	@override String get stackGvisor => 'gVisor';
	@override String get stackGvisorDesc => 'پشته شبکه فضای کاربر، پایداری و سازگاری بالا';
	@override String get stackSystem => 'System';
	@override String get stackSystemDesc => 'پشته شبکه بومی سیستم‌عامل، عملکرد بالا وابسته به سیستم';
	@override String get stackMixed => 'Mixed';
	@override String get stackMixedDesc => 'حالت پشته شبکه ترکیبی، تعادل میان عملکرد و سازگاری';
	@override String get stackMips => 'MIPS (Mihomo IP Stack)';
	@override String get stackMipsDesc => 'پشته IP با عملکرد بالا ساخته Mihomo با توان بالا و تاخیر کم';
	@override String get inet4Address => 'محدوده آدرس IPv4';
	@override String get inet6Address => 'محدوده آدرس IPv6';
	@override String get dnsHijack => 'ربودن DNS';
	@override String get strictRoute => 'مسیریابی دقیق';
	@override String get tunDefaultRoute => 'مسیر پیش‌فرض';
	@override String get icmpForward => 'ارسال ICMP';
	@override String get allowBypass => 'به برنامه‌ها اجازه دهید VPN را دور بزنند';
	@override String get appendHttpProxy => 'پیوست دادن پروکسی HTTP به وی‌پی‌ان';
	@override String get bypassHttpProxyDomain => 'دامنه ها مجاز به دور زدن پروکسی HTTP هستند';
}

// Path: dns
class _Translations$dns$fa implements Translations$dns$en {
	_Translations$dns$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get listen => 'آدرس گوش دادن';
	@override String get fakeIp => 'fake-ip';
	@override String get fallback => 'Fallback';
	@override String get preferH3 => 'اولویت DoH H3';
	@override String get useHosts => 'استفاده از هاست ها';
	@override String get useSystemHosts => 'استفاده از هاست های سیستم';
	@override String get enhancedMode => 'حالت پیشرفته';
	@override String get fakeIPFilterMode => 'حالت فیلتر ${_root.dns.fakeIp}';
	@override String get fakeIPFilter => 'فیلتر ${_root.dns.fakeIp}';
	@override String get respectRules => 'رعایت قوانین';
	@override String get nameServer => 'سرور DNS';
	@override String get defaultNameServer => '${_root.meta.byDefault} ${_root.dns.nameServer}';
	@override String get proxyNameServer => '${_root.meta.proxy} ${_root.dns.nameServer}';
	@override String get directNameServer => '${_root.meta.direct} ${_root.dns.nameServer}';
	@override String get fallbackNameServer => '${_root.dns.fallback} ${_root.dns.nameServer}';
	@override String get fallbackGeoIp => '${_root.dns.fallback} GeoIp';
	@override String get fallbackGeoIpCode => '${_root.dns.fallback} GeoIpCode';
	@override String get flushCache => 'پاک کردن حافظه پنهان DNS';
	@override String get flushCacheSuccess => 'حافظه پنهان DNS و Fake-IP با موفقیت پاک شد';
	@override String get presets => 'پیش‌تنظیم‌های سریع DNS';
	@override String get presetSpeed => 'دو پشته پرسرعت';
	@override String get presetSpeedDesc => 'AliDNS DoH3 + DNSPod DoH: اتصال داخلی فوری و مسیریابی هوشمند';
	@override String get presetSecure => 'ضد آلودگی و حفظ حریم خصوصی';
	@override String get presetSecureDesc => 'Cloudflare DoH3 + Google DoH: جلوگیری از سرقت و سانسور';
	@override String get presetAdGuard => 'مسدودسازی تبلیغات با AdGuard';
	@override String get presetAdGuardDesc => 'AdGuard DoQ + AliDNS DoH: فیلتر درخواست‌ها و حفاظت از حریم خصوصی';
	@override String get overwriteDesc => 'بازنویسی تنظیمات DNS از پروفایل‌های اشتراک';
	@override String get enableDesc => 'فعال‌سازی تحلیل‌کننده DNS سفارشی';
	@override String get resetFakeIpFilter => 'بازیابی پیش‌فرض‌ها';
	@override String get resetFakeIpFilterConfirm => 'آیا مطمئن هستید که می‌خواهید لیست فیلتر Fake-IP پیشنهادی را بازیابی کنید؟';
	@override String get dnsTester => 'تشخیص زنده DNS';
	@override String get testQuery => 'آزمایش';
	@override String get fakeIpDetected => 'Fake-IP منطبق شد';
	@override String get realIpDetected => 'IP عمومی واقعی';
	@override String get addServer => 'افزودن سرور DNS';
	@override String get geoAssetsTitle => 'پایگاه‌های داده آفلاین GEO';
	@override String get geoAssetsDesc => 'مدیریت قوانین دامنه GeoSite، پایگاه‌های داده GeoIP و ASN';
	@override String get cdnSource => 'آینه CDN دانلود';
	@override String get updateAll => 'به‌روزرسانی همه';
	@override String get updateSuccess => 'به‌روزرسانی با موفقیت انجام شد';
	@override String get updateFailed => 'به‌روزرسانی ناموفق بود';
	@override String get addPresetServer => 'افزودن DNS پیش‌فرض';
	@override String manageFakeIpFilter({required Object p}) => 'مدیریت فهرست فیلترها (${p})';
	@override String fakeIpFilterDesc({required Object p}) => '${p} قانون دامنه برای جلوگیری از مشکلات انزوای شبکه، تفکیک Fake-IP را دور می‌زنند.';
	@override String get geoInstalled => 'نصب شده';
	@override String get geoNotInstalled => 'نصب نشده';
	@override String get geoNeverUpdated => 'هرگز';
	@override String get geoDownloading => 'در حال دانلود...';
	@override String geoIntervalHours({required Object p}) => '${p} ساعت';
	@override String geoIntervalDays({required Object p}) => '${p} روز';
	@override String get cdnJsdelivrName => 'شبکه جهانی jsDelivr (پیشنهادی)';
	@override String get cdnJsdelivrDesc => 'شتاب‌دهی با گره‌های Cloudflare، مناسب برای دانلود مستقیم';
	@override String get cdnFastgitName => 'آینه پرسرعت GitHub (اتصال مستقیم)';
	@override String get cdnFastgitDesc => 'آینه پروکسی معکوس برای انتشارهای GitHub بدون نیاز به پروکسی';
	@override String get cdnGithubName => 'منبع رسمی GitHub (MetaCubeX)';
	@override String get cdnGithubDesc => 'مخزن رسمی انتشارهای MetaCubeX';
	@override String get assetGeositeName => 'پایگاه داده مسیریابی دامنه GeoSite';
	@override String get assetGeositeDesc => 'دسته‌بندی دامنه‌ها برای مسیریابی دقیق قوانین GEOSITE';
	@override String get assetGeoipName => 'پایگاه داده مسیریابی GeoIP';
	@override String get assetGeoipDesc => 'داده‌های زیرشبکه IP جهانی برای تطبیق قوانین GEOIP';
	@override String get assetCountryName => 'پایگاه داده کشورها GeoLite2 (MMDB)';
	@override String get assetCountryDesc => 'پایگاه داده ضروری MaxMind برای استعلام سریع کشور IP و محافظت DNS هسته';
	@override String get assetAsnName => 'پایگاه داده سیستم‌های مستقل GeoLite2 ASN';
	@override String get assetAsnDesc => 'شناسایی اپراتور و شماره سیستم مستقل IP مقصد (پشتیبانی از قوانین IP-ASN)';
}

// Path: sniffer
class _Translations$sniffer$fa implements Translations$sniffer$en {
	_Translations$sniffer$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get overrideDest => 'پوشش';
}

// Path: profilePatchMode
class _Translations$profilePatchMode$fa implements Translations$profilePatchMode$en {
	_Translations$profilePatchMode$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get currentSelected => 'فعلی انتخاب شده';
	@override String get overwrite => 'Overwrite داخلی';
	@override String get noOverwrite => 'داخلی - رونویسی نشده است';
}

// Path: hotkeys
class _Translations$hotkeys$fa implements Translations$hotkeys$en {
	_Translations$hotkeys$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get title => 'تنظیمات کلیدهای میانبر';
	@override String get enableGlobal => 'فعال‌سازی کلیدهای میانبر سراسری';
	@override String get enableGlobalTip => 'پاسخ به کلیدهای میانبر حتی در پس‌زمینه';
	@override String get shortcutsList => 'فهرست کلیدهای میانبر';
	@override String get shortcutsDesc => 'پیکربندی میانبرهای سراسری در سطح سیستم';
	@override String get toggleWindow => 'نمایش / پنهان کردن پنجره اصلی';
	@override String get toggleWindowTip => 'تغییر سریع بین دسکتاپ و سینی سیستم';
	@override String get toggleProxy => 'اتصال / قطع اتصال پروکسی';
	@override String get toggleProxyTip => 'تغییر وضعیت اتصال پروکسی با یک کلید';
	@override String get toggleSystemProxy => 'روشن / خاموش کردن پروکسی سیستم';
	@override String get toggleSystemProxyTip => 'تغییر سریع تنظیمات پروکسی شبکه سیستم';
	@override String get cycleMode => 'تغییر دوره‌ای حالت مسیریابی';
	@override String get cycleModeTip => 'به ترتیب: قوانین ➔ سراسری ➔ مستقیم';
	@override String get resetDefault => 'بازنشانی به پیش‌فرض';
	@override String get toggleTun => 'تغییر وضعیت حالت TUN';
	@override String get toggleTunTip => 'روشن یا خاموش کردن سریع رابط مجازی TUN';
	@override String get pressShortcut => 'کلید میانبر را بزنید…';
	@override String get recordHint => 'برای ثبت کلیک کنید (Esc لغو، Backspace پاک‌سازی)';
	@override String get unbound => 'تنظیم نشده';
	@override String conflictTip({required Object action}) => 'تداخل با «${action}»';
	@override String get modifierRequired => 'حداقل یک کلید ترکیبی (Ctrl / Alt / Shift / ⌘) وارد کنید';
	@override String get registerFailed => 'ثبت ناموفق بود (ممکن است اشغال باشد)';
	@override String get clearShortcut => 'پاک کردن میانبر';
}

// Path: chain_proxy
class _Translations$chain_proxy$fa implements Translations$chain_proxy$en {
	_Translations$chain_proxy$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get title => 'پروکسی زنجیره‌ای';
	@override String get desc => 'متصل کردن دو گره به صورت متوالی (گره ورودی ➔ گره خروجی) برای دسترسی به تاخیر کم و رفع مسدودیت محتوا.';
	@override String get add => 'افزودن پروکسی زنجیره‌ای';
	@override String get edit => 'ویرایش پروکسی زنجیره‌ای';
	@override String get delete => 'حذف';
	@override String get delete_confirm => 'آیا از حذف این پروکسی زنجیره‌ای اطمینان دارید؟';
	@override String get name => 'نام پروکسی زنجیره‌ای';
	@override String get name_hint => 'مثال: ترانزیت هنگ‌کنگ ➔ مسکونی آمریکا';
	@override String get hop1 => 'گام ۱: گره ترانزیت (ورودی)';
	@override String get hop1_select_title => 'انتخاب گره گام اول (ورودی)';
	@override String get hop1_placeholder => 'گره گام اول';
	@override String get hop2 => 'گام ۲: گره خروجی';
	@override String get hop2_select_title => 'انتخاب گره گام دوم (خروجی)';
	@override String get hop2_placeholder => 'گره گام دوم';
	@override String get select_node => 'برای انتخاب گره لمس کنید';
	@override String get preview => 'پیش‌نمایش توپولوژی';
	@override String get local_device => 'دستگاه من';
	@override String get internet => 'اینترنت';
	@override String get save_success => 'پروکسی زنجیره‌ای با موفقیت ذخیره شد';
	@override String get empty_tip => 'هنوز پروکسی زنجیره‌ای وجود ندارد. برای افزودن دکمه زیر را بزنید.';
	@override String get test_latency => 'تست پینگ';
	@override String get node_missing_warning => 'برخی از گره‌ها در پروفایل فعلی یافت نشدند. لطفاً بررسی کنید.';
	@override String get name_empty_warning => 'لطفاً نام پروکسی زنجیره‌ای را وارد کنید';
	@override String get hop1_empty_warning => 'لطفاً گره اول (ورودی) را انتخاب کنید';
	@override String get hop2_empty_warning => 'لطفاً گره دوم (خروجی) را انتخاب کنید';
	@override String get hop_same_warning => 'گره اول و دوم نمی‌توانند یکسان باشند';
	@override String active_count({required Object active, required Object total}) => '${active} / ${total} فعال';
	@override String hop_count_badge({required Object count}) => '${count} گام';
	@override String get hop_entry => 'گام ۱: رله ورودی';
	@override String hop_transit({required Object index}) => 'گام ${index}: میانی';
	@override String hop_exit({required Object index}) => 'گام ${index}: گره خروجی';
	@override String get add_transit_hop => 'افزودن گام میانی';
	@override String get swap_hops => 'جابه‌جایی گام‌های مجاور';
	@override String get remove_hop => 'حذف گام';
	@override String get reset_name => 'نام‌گذاری خودکار از گام‌ها';
	@override String get use_now => 'استفاده فوری';
	@override String switched_to_chain({required Object group, required Object name}) => '«${group}» به «${name}» تغییر یافت';
	@override String get enable_before_use => 'لطفاً ابتدا این پروکسی زنجیره‌ای را فعال کنید';
	@override String get enable_before_test => 'لطفاً پیش از تست تأخیر، این پروکسی زنجیره‌ای را فعال کنید';
	@override String get hop_duplicate_warning => 'امکان انتخاب گره‌های تکراری در یک زنجیره وجود ندارد';
	@override String get hop_group_not_exit_warning => 'گام‌های میانی و خروجی باید گره واقعی باشند نه گروه سیاست';
	@override String get picker_entry_hint => 'گام ورودی از گره‌ها و گروه‌های سیاست پشتیبانی می‌کند';
	@override String get picker_node_only_hint => 'گام‌های میانی و خروجی فقط از گره‌های واقعی پشتیبانی می‌کنند';
	@override String get hops_label => 'ترتیب گام‌ها (بکشید یا جابه‌جا کنید)';
	@override String get all_nodes => 'همه';
}

// Path: widget
class _Translations$widget$fa implements Translations$widget$en {
	_Translations$widget$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get statusTitle => 'وضعیت سرور';
	@override String get statusDesc => 'مشاهده وضعیت اتصال VPN، پینگ سرور و اتصال با یک لمس';
	@override String get trafficTitle => 'ترافیک لحظه‌ای';
	@override String get trafficDesc => 'بررسی سرعت آپلود و دانلود، مصرف نشست و حجم باقی‌مانده';
	@override String get quickSwitchTitle => 'تغییر سریع';
	@override String get quickSwitchDesc => 'تغییر سریع سرورها، حالت مسیریابی و اشتراک از صفحه اصلی';
	@override String get upload => 'آپلود';
	@override String get download => 'دانلود';
	@override String get sessionTotal => 'ترافیک نشست';
	@override String get quota => 'حجم اشتراک';
	@override String get remaining => 'باقی‌مانده';
	@override String get noProfile => 'بدون اشتراک';
	@override String get noNodes => 'بدون سرور';
	@override String get tapToConnect => 'لمس برای اتصال';
	@override String get tapToDisconnect => 'لمس برای قطع';
	@override String get modeRule => 'قانون';
	@override String get modeGlobal => 'سراسری';
	@override String get modeDirect => 'مستقیم';
	@override String get refresh => 'بروزرسانی';
	@override String get switchNode => 'تغییر سرور';
	@override String get switchProfile => 'تغییر اشتراک';
}

// Path: main.tray
class _Translations$main$tray$fa implements Translations$main$tray$en {
	_Translations$main$tray$fa._(this._root);

	final TranslationsFa _root; // ignore: unused_field

	// Translations
	@override String get menuOpen => 'باز کردن';
	@override String get menuExit => 'خروج';
	@override String get coreDisconnected => 'Wmimo · هسته متصل نیست';
	@override String get coreRunning => 'Wmimo · هسته در حال اجرا است';
	@override String get startProxy => 'شروع اتصال پروکسی';
	@override String get stopProxy => 'قطع اتصال پروکسی';
	@override String get restartCore => 'راه‌اندازی مجدد هسته پروکسی';
	@override String get systemProxyItem => 'پروکسی سیستم';
	@override String get tunModeItem => 'حالت TUN';
	@override String get outboundMode => 'حالت خروجی';
	@override String get modeRule => 'مسیریابی بر اساس قانون';
	@override String get modeGlobal => 'پروکسی سرتاسری';
	@override String get modeDirect => 'اتصال مستقیم';
	@override String get profilesMenu => 'اشتراک‌ها';
	@override String get updateAllProfiles => 'به‌روزرسانی همه اشتراک‌ها';
	@override String get proxyNodes => 'گره‌های پروکسی';
	@override String get tools => 'ابزارها';
	@override String get copyProxyCmd => 'کپی دستور پروکسی ترمینال (CMD / Bash)';
	@override String get delayTestAll => 'تست سرعت همه سرورها';
	@override String get openDashboard => 'باز کردن کنترل پنل';
	@override String get resetSystemProxy => 'تعمیر شبکه / بازنشانی پروکسی سیستم';
	@override String get copyCmdPowerShell => 'دستور PowerShell';
	@override String get copyCmdCmd => 'دستور CMD';
	@override String get copyCmdBash => 'دستور Bash/Zsh';
}

/// The flat map containing all translations for locale <fa>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsFa {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'WelcomeLanguageScreen.welcomeTitle' => 'به Wmimo خوش آمدید',
			'WelcomeLanguageScreen.selectLanguage' => 'انتخاب زبان',
			'WelcomeLanguageScreen.subtitle' => 'لطفاً زبان مورد نظر خود را انتخاب کنید. می‌توانید در هر زمان در تنظیمات آن را تغییر دهید.',
			'WelcomeLanguageScreen.start' => 'شروع کنید',
			'BackupAndSyncWebdavScreen.webdavServerUrl' => 'آدرس URL سرور',
			'BackupAndSyncWebdavScreen.webdavRequired' => 'نمی‌تواند خالی باشد',
			'BackupAndSyncWebdavScreen.webdavLoginFailed' => 'ورود ناموفق بود:',
			'BackupAndSyncWebdavScreen.webdavListFailed' => 'دریافت لیست فایل ناموفق بود:',
			'BackupAndSyncWebdavScreen.noBackupsYet' => 'هنوز نسخه پشتیبان ابری وجود ندارد. برای ساخت، نماد بارگذاری را بزنید.',
			'BackupAndSyncWebdavScreen.deleteConfirm' => ({required Object name}) => 'آیا نسخه پشتیبان ابری [${name}] برای همیشه حذف شود؟',
			'BackupAndSyncWebdavScreen.backupSuccess' => 'نسخه پشتیبان با موفقیت بارگذاری شد',
			'LaunchFailedScreen.invalidProcess' => 'اجرای نرم‌افزار ناموفق بود [نام‌ اجرایی پروسه نامعتبر]، لطفا مجدد نرم‌افزار را در دایرکتوری دیگری نصب کنید',
			'LaunchFailedScreen.invalidProfile' => 'اجرای نرم‌افزار ناموفق بود [دسترسی به پروفایل ناموفق بود]، لطفا مجدد نرم افزار را نصب کنید',
			'LaunchFailedScreen.invalidVersion' => 'اجرای نرم‌افزار ناموفق بود [ورژن نامعتبر]، لطفا مجدد نرم‌افزار را نصب کنید',
			'LaunchFailedScreen.systemVersionLow' => 'راه اندازی برنامه ناموفق بود [نسخه سیستم خیلی کم است]',
			'LaunchFailedScreen.invalidInstallPath' => 'مسیر نصب نامعتبر است، لطفا مجدد در مسیر معتبر نصب کنید',
			'PerAppAndroidScreen.title' => 'پروکسی به‌تفکیک برنامه',
			'PerAppAndroidScreen.whiteListMode' => 'حالت لیست سفید',
			'PerAppAndroidScreen.whiteListModeTip' => 'وقتی فعال باشد: فقط برنامه‌هایی که انتخاب شده‌اند پروکسی می‌شوند؛ وقتی فعال نباشد: فقط برنامه‌هایی که انتخاب نشده‌اند پروکسی می‌شوند',
			'PerAppAndroidScreen.manualAddPackage' => 'افزودن نام بسته به صورت دستی',
			'PerAppAndroidScreen.manualAddPackageHint' => 'نام بسته‌های مورد نظر برای پروکسی را وارد کنید (با فاصله، ویرگول یا خط جدید جدا کنید):',
			'PerAppAndroidScreen.quickAddPresets' => 'افزودن سریع برنامه‌های پراستفاده',
			'PerAppAndroidScreen.saveSelected' => 'ذخیره انتخاب‌شده‌ها',
			'PerAppAndroidScreen.permissionRestrictedTip' => 'سیستم دسترسی به لیست برنامه‌ها را محدود کرده است. لطفاً برای فعال‌سازی دسترسی به تنظیمات بروید یا از الگوهای آماده استفاده کنید.',
			'PerAppAndroidScreen.openSystemPermission' => 'رفتن به تنظیمات مجوزهای سیستم',
			'PerAppAndroidScreen.presetApps' => 'افزودن سریع برنامه‌ها (بدون نیاز به مجوز)',
			'PerAppAndroidScreen.requestPermissionPopup' => 'درخواست مجوز (پاپ‌آپ سیستم)',
			'PerAppAndroidScreen.rulesAppliedLive' => 'قوانین پروکسی تفکیک برنامه بدون وقفه اعمال شد',
			'PerAppAndroidScreen.rulesChangedBanner' => 'قوانین مسیریابی تغییر کرد. برای اعمال فوری تایید کنید',
			'PerAppAndroidScreen.applyNow' => 'اعمال فوری',
			'PerAppAndroidScreen.partialPermissionBanner' => 'مجوز خواندن فهرست برنامه‌ها محدود است؛ فقط بخشی از برنامه‌ها نمایش داده می‌شود',
			'PerAppAndroidScreen.grantPermission' => 'اعطای مجوز',
			'PerAppAndroidScreen.searchHint' => 'نام برنامه / شناسه بسته',
			'PerAppAndroidScreen.emptyWhitelistWarning' => 'لیست سفید خالی هیچ برنامه‌ای را پروکسی نمی‌کند. لطفاً حداقل ۱ برنامه را انتخاب کنید',
			'PerAppAndroidScreen.cleanupInvalidItems' => ({required Object p}) => 'پاکسازی ${p} مورد نامعتبر',
			'PerAppAndroidScreen.uninstalledBadge' => 'حذف شده',
			'PerAppAndroidScreen.systemGuideTitle' => 'راهنمای فعال‌سازی مجوز سیستم',
			'PerAppAndroidScreen.systemGuideBody' => '• Xiaomi / HyperOS / MIUI: روی [باز کردن تنظیمات مجوز سیستم] در پایین بزنید و مجوز دریافت فهرست برنامه‌ها را فعال کنید.\n• Huawei / Honor: تنظیمات -> برنامه‌ها -> Wmimo -> مجوزها -> خواندن فهرست برنامه‌های نصب‌شده را فعال کنید.\n• OPPO / vivo: در مجوزهای برنامه، خواندن فهرست برنامه‌ها را فعال کنید.\n• پس از اعطای مجوز به Wmimo برگردید تا به طور خودکار بارگذاری شود.',
			'PerAppAndroidScreen.configuredAppsCount' => ({required Object p}) => '${p} برنامه پیکربندی شده',
			'UserAgreementScreen.privacyFirst' => 'شرایط استفاده و حریم خصوصی',
			'UserAgreementScreen.subtitle' => 'لطفاً قبل از استفاده از Wmimo شرایط زیر را مطالعه و با آن موافقت کنید',
			'UserAgreementScreen.agreeAndContinue' => 'پذیرفتن و ادامه',
			'UserAgreementScreen.disagreeAndExit' => 'عدم موافقت و خروج',
			'UserAgreementScreen.zeroData' => 'بدون جمع‌آوری داده',
			'UserAgreementScreen.localExecution' => 'اجرای کاملاً محلی',
			'UserAgreementScreen.zeroTelemetry' => 'بدون تله‌متری تجاری',
			'UserAgreementScreen.loading' => 'در حال بارگیری توافق‌نامه...',
			'UserAgreementScreen.privacySubtitle' => 'سیاست حریم خصوصی: عدم جمع‌آوری داده و اجرای محلی',
			'UserAgreementScreen.copied' => 'در کلیپ‌بورد کپی شد',
			'NetCheckScreen.title' => 'عیب‌یابی و تشخیص شبکه',
			'NetCheckScreen.fullDiagnosticsTab' => 'عیب‌یابی کامل لینک',
			'NetCheckScreen.advancedCheckTab' => 'بررسی پیشرفته دامنه',
			'NetCheckScreen.startDiagnostics' => 'شروع عیب‌یابی کامل',
			'NetCheckScreen.reDiagnostics' => 'تست مجدد',
			'NetCheckScreen.diagnosing' => 'در حال بررسی و عیب‌یابی شبکه...',
			'NetCheckScreen.healthScore' => 'امتیاز سلامت',
			'NetCheckScreen.scorePerfect' => 'عالی',
			'NetCheckScreen.scoreGood' => 'خوب',
			'NetCheckScreen.scoreWarning' => 'هشدار',
			'NetCheckScreen.scoreCritical' => 'مسدود شده',
			'NetCheckScreen.oneClickRepair' => 'خودترمیم هوشمند',
			'NetCheckScreen.repairSuccess' => 'ترمیم خودکار موفقیت‌آمیز بود، اتصال بازیابی شد',
			'NetCheckScreen.repairFailed' => 'ترمیم انجام شد، ممکن است نیاز به بررسی دستی باشد',
			'NetCheckScreen.repairing' => 'در حال اجرای خودترمیم...',
			'NetCheckScreen.issueFound' => ({required Object count}) => '${count} مشکل پیدا شد',
			'NetCheckScreen.noIssue' => 'تمام بررسی‌ها با موفقیت انجام شد',
			'NetCheckScreen.details' => 'جزئیات فنی',
			'NetCheckScreen.copyDetails' => 'کپی لاگ',
			'NetCheckScreen.detailsCopied' => 'گزارش عیب‌یابی در کلیپ‌بورد کپی شد',
			'NetCheckScreen.stepPhysical' => 'کارت شبکه و درگاه ارتباطی',
			'NetCheckScreen.stepDns' => 'DNS و موتور Fake-IP',
			'NetCheckScreen.stepCore' => 'فرایند هسته و پورت‌ها',
			'NetCheckScreen.stepProxy' => 'پیکربندی پروکسی سیستم',
			'NetCheckScreen.stepHandshake' => 'دست‌تکانی سرتاسری اینترنت',
			'NetCheckScreen.suggestedAction' => 'پیشنهاد رفع مشکل',
			'NetCheckScreen.autoRepairAction' => 'ترمیم فوری',
			'NetCheckScreen.enterDomain' => 'لطفا یک دامنه وارد کنید',
			'NetCheckScreen.checking' => 'در حال بررسی...',
			'NetCheckScreen.aQueryFailed' => ({required Object p}) => 'خطای استعلام رکورد A: ${p}',
			'NetCheckScreen.aaaaQueryFailed' => ({required Object p}) => 'خطای استعلام رکورد AAAA: ${p}',
			'NetCheckScreen.success' => 'موفقیت‌آمیز',
			'NetCheckScreen.failed' => 'ناموفق',
			'NetCheckScreen.suspectedPollution' => 'مشکوک به مسمومیت DNS',
			'NetCheckScreen.domainLabel' => 'دامنه',
			'NetCheckScreen.checkButton' => 'بررسی',
			'NetCheckScreen.dnsSection' => '۱. استعلام DNS',
			'NetCheckScreen.directHttpSection' => '۲. HTTP (از طریق TUN، ابتدا TUN را فعال کنید)',
			'NetCheckScreen.proxyHttpSection' => ({required Object p}) => '۳. HTTP (از طریق پروکسی، پورت: ${p})',
			'NetCheckScreen.tunNotEnabled' => 'TUN فعال نیست',
			'NetCheckScreen.routeTableSection' => '۴. جدول مسیریابی',
			'NetCheckScreen.stepPhysicalDesc' => 'بررسی وضعیت آداپتور شبکه فیزیکی، IP محلی و اتصال گیت‌وی',
			'NetCheckScreen.stepDnsDesc' => 'بررسی تأخیر وضوح DNS محلی و وضعیت پاسخ DNS هسته',
			'NetCheckScreen.stepCoreDesc' => 'بررسی وضعیت فرآیند Mihomo و پورت‌های شنود Mixed-Port/API',
			'NetCheckScreen.stepProxyDesc' => 'بررسی تنظیمات پروکسی سیستم و عیب‌یابی پروکسی‌های باقیمانده قطعی شبکه',
			'NetCheckScreen.stepHandshakeDesc' => 'سنجش تأخیر سرتاسری و دردسترس‌بودن CDN جهانی از طریق نود فعال',
			'NetCheckScreen.shortStepPhysical' => 'کارت شبکه',
			'NetCheckScreen.shortStepDns' => 'DNS',
			'NetCheckScreen.shortStepCore' => 'هسته',
			'NetCheckScreen.shortStepProxy' => 'پروکسی',
			'NetCheckScreen.shortStepHandshake' => 'اینترنت',
			'NetCheckScreen.valNicNormal' => ({required Object p}) => 'شبکه متصل است (${p})',
			'NetCheckScreen.valNicNone' => 'هیچ رابط شبکه فعالی یافت نشد',
			'NetCheckScreen.valNicGatewayTimeout' => 'IP محلی دریافت شد اما اتصال به گیت‌وی خارجی منقضی شد',
			'NetCheckScreen.valNicError' => 'خطا در بررسی رابط شبکه',
			'NetCheckScreen.valDnsNormal' => ({required Object p}) => 'پاسخ DNS نرمال (${p})',
			'NetCheckScreen.valDnsEmpty' => 'درخواست DNS لیست خالی برگرداند',
			'NetCheckScreen.valDnsTimeout' => 'درخواست DNS منقضی شد یا با خطا مواجه شد',
			'NetCheckScreen.valCoreNormal' => ({required Object port, required Object mode}) => 'هسته سالم است (پورت ترکیبی: ${port}، حالت: ${mode})',
			'NetCheckScreen.valCoreNotRunning' => 'سرویس هسته در حال اجرا نیست',
			'NetCheckScreen.valCorePortConflict' => ({required Object p}) => 'پورت ${p} توسط برنامه دیگری اشغال شده است',
			'NetCheckScreen.valCoreApiFailed' => 'هسته پاسخگو نیست (خطای ارتباط با API)',
			'NetCheckScreen.valCoreError' => 'خطا در بررسی هسته',
			'NetCheckScreen.valProxyActive' => ({required Object port}) => 'پروکسی سیستم فعال است (127.0.0.1:${port})',
			'NetCheckScreen.valProxyDisabled' => 'پروکسی سیستم غیرفعال است (حالت مستقیم / TUN / دستی)',
			'NetCheckScreen.valProxyZombie' => 'پروکسی باقیمانده سیستم شناسایی شد (باعث قطعی اینترنت)',
			'NetCheckScreen.valProxyFailed' => 'فعال‌سازی پروکسی سیستم ناموفق بود',
			'NetCheckScreen.valProxyWarning' => 'هشدار وضعیت پروکسی سیستم',
			'NetCheckScreen.valHandshakeNormal' => ({required Object node, required Object delay}) => 'اتصال به اینترنت نرمال (${node} • ${delay} ms)',
			'NetCheckScreen.valHandshakeFailed' => ({required Object node, required Object err}) => 'خطای اتصال نود فعلی [${node}] (${err})',
			'NetCheckScreen.valHandshakeSkipped' => 'هسته شروع نشده، تست اتصال انجام نشد',
			'NetCheckScreen.valHandshakeError' => 'خطا در اتصال به اینترنت',
			'NetCheckScreen.issueNicDisconnected' => 'کارت شبکه به هیچ شبکه‌ای متصل نیست (کابل جدا شده، وای‌فای خاموش یا حالت هواپیما)',
			'NetCheckScreen.suggestNicCheck' => 'لطفاً کابل شبکه، اتصال وای‌فای یا وضعیت آداپتور شبکه را بررسی کنید',
			'NetCheckScreen.suggestNicReset' => 'غیرفعال کردن و فعال‌سازی مجدد آداپتور شبکه را در تنظیمات سیستم امتحان کنید',
			'NetCheckScreen.issueNicGatewayUnreachable' => 'به شبکه محلی متصل است، اما گیت‌وی خارجی دردسترس نیست (پرتال ورود یا قطعی روتر)',
			'NetCheckScreen.suggestNicGateway' => 'چراغ‌های روتر را بررسی کنید یا مرورگر را برای ورود به سیستم باز کنید',
			'NetCheckScreen.issueDnsPollution' => 'سرویس DNS محلی پاسخ نمی‌دهد؛ احتمال آلودگی DNS یا ربایش گیت‌وی وجود دارد',
			'NetCheckScreen.suggestDnsReset' => 'DNS سیستم را بازنشانی کنید یا DNS رمزگذاری‌شده هوشمند (DoH/DoT) را در Wmimo فعال نمایید',
			'NetCheckScreen.actionFlushDns' => 'پاکسازی کش DNS سیستم',
			'NetCheckScreen.suggestDnsSlow' => 'تأخیر DNS طولانی است، پیشنهاد می‌شود DNS رمزگذاری‌شده فعال گردد',
			'NetCheckScreen.issueDnsFailed' => 'تجزیه DNS محلی با شکست مواجه شد؛ تبدیل دامنه به IP امکان‌پذیر نیست',
			'NetCheckScreen.suggestDnsFlush' => 'برای پاکسازی کش DNS کلیک کنید یا در تنظیمات Wmimo دی‌ان‌اس رمزگذاری‌شده را فعال کنید',
			'NetCheckScreen.issueCorePortConflict' => 'تداخل پورت شناسایی شد! نرم‌افزار پروکسی یا سرویس دیگری پورت را اشغال کرده است',
			'NetCheckScreen.suggestCoreChangePort' => 'سایر برنامه‌های پروکسی را ببندید یا در تنظیمات Wmimo شماره پورت را تغییر دهید',
			'NetCheckScreen.actionRestartCore' => 'راه‌اندازی مجدد هسته',
			'NetCheckScreen.issueCoreStopped' => 'فرآیند هسته Wmimo در حال حاضر متوقف است',
			'NetCheckScreen.suggestCoreStart' => 'کلید اتصال در صفحه اصلی یا دکمه [شروع هسته] در زیر را بزنید',
			'NetCheckScreen.actionStartCore' => 'شروع فرآیند هسته',
			'NetCheckScreen.issueCoreFrozen' => 'فرآیند هسته متوقف شده یا رمز عبور API همخوانی ندارد',
			'NetCheckScreen.suggestCoreRestart' => 'پیشنهاد می‌شود دکمه [راه‌اندازی مجدد هسته] را برای بازیابی سرویس بزنید',
			'NetCheckScreen.suggestCoreReinstall' => 'راه‌اندازی مجدد هسته یا نصب مجدد درایور را امتحان کنید',
			'NetCheckScreen.issueProxyZombie' => 'پروکسی باقیمانده ترافیک را به پورت غیرفعال هدایت می‌کند و باعث قطعی شبکه می‌شود',
			'NetCheckScreen.suggestProxyReset' => 'روی [پاکسازی و بازنشانی پروکسی سیستم] در زیر کلیک کنید تا اینترنت فوراً وصل شود',
			'NetCheckScreen.actionResetProxy' => 'پاکسازی و بازنشانی پروکسی',
			'NetCheckScreen.issueProxyBlocked' => 'پروکسی سیستم اعمال نشد؛ ممکن است توسط آنتی‌ویروس مسدود شده باشد',
			'NetCheckScreen.suggestProxyReapply' => 'برای ثبت مجدد و اعمال اجباری پروکسی روی دکمه زیر کلیک کنید',
			'NetCheckScreen.actionReapplyProxy' => 'اعمال مجدد پروکسی سیستم',
			'NetCheckScreen.issueProxyRead' => 'خطای غیربحرانی در خواندن تنظیمات پروکسی سیستم رخ داد',
			'NetCheckScreen.issueHandshakeBlocked' => 'نود پروکسی انتخابی نمی‌تواند به اینترنت متصل شود؛ ارتباط مسدود شده است',
			'NetCheckScreen.suggestHandshakeSwitch' => 'نود ممکن است در دست تعمیر یا غیرقابل دسترس باشد؛ لطفاً نود دیگری را انتخاب کنید',
			'NetCheckScreen.suggestHandshakeSlow' => ({required Object delay}) => 'تأخیر نود بالاست (${delay} ms)، پیشنهاد می‌شود نود نزدیک‌تری را انتخاب نمایید',
			'NetCheckScreen.suggestHandshakeCheck' => 'تنظیمات نود را بررسی کرده یا هدف تست را تغییر دهید',
			'NetCheckScreen.conclusionPerfect' => 'مسیر شبکه عالی است! تمامی نودها و تنظیمات پروکسی کاملاً فعال و روان هستند.',
			'NetCheckScreen.conclusionGood' => 'مسیر نسبتاً طبیعی است، تأخیرهای جزئی یا هشدارهایی شناسایی شده است.',
			'NetCheckScreen.conclusionWarning' => 'اشکالاتی در مسیر شبکه یا پروکسی شناسایی شد؛ لطفاً از دکمه [تعمیر هوشمند] زیر استفاده کنید.',
			'NetCheckScreen.conclusionCritical' => 'انسداد شدید شبکه! شبکه محلی متصل نیست یا هسته پروکسی مسدود شده است.',
			'NetCheckScreen.valProxyTunActive' => ({required Object mode}) => 'آداپتور مجازی TUN فعال است (${mode})',
			'NetCheckScreen.fakeIpActive' => ({required Object ip}) => 'Fake-IP فعال است (${ip})',
			'SpeedTestScreen.title' => 'تست سرعت',
			'SpeedTestScreen.startTest' => 'شروع تست',
			'SpeedTestScreen.stopTest' => 'توقف',
			'SpeedTestScreen.reTest' => 'تست مجدد',
			'SpeedTestScreen.ready' => 'آماده',
			'SpeedTestScreen.testingPing' => 'در حال تست پینگ و نوسان...',
			'SpeedTestScreen.testingDownload' => 'در حال تست سرعت دانلود...',
			'SpeedTestScreen.testingUpload' => 'در حال تست سرعت آپلود...',
			'SpeedTestScreen.completed' => 'تست تکمیل شد',
			'SpeedTestScreen.stopped' => 'متوقف شد',
			'SpeedTestScreen.ping' => 'پینگ',
			'SpeedTestScreen.jitter' => 'نوسان (Jitter)',
			'SpeedTestScreen.download' => 'دانلود',
			'SpeedTestScreen.upload' => 'آپلود',
			'SpeedTestScreen.currentProxy' => 'پروکسی فعلی',
			'SpeedTestScreen.directConnection' => 'اتصال مستقیم',
			'SpeedTestScreen.server' => 'سرور تست',
			'SpeedTestScreen.serverLocation' => 'موقعیت سرور',
			'SpeedTestScreen.realtimeSpeed' => 'نمودار لحظه‌ای سرعت',
			'SpeedTestScreen.peakSpeed' => 'اوج سرعت',
			'SpeedTestScreen.avgSpeed' => 'میانگین سرعت',
			'SpeedTestScreen.testHistory' => 'تاریخچه تست',
			'SpeedTestScreen.clearHistory' => 'پاک کردن تاریخچه',
			'SpeedTestScreen.proxyNotRunningTip' => 'هسته پروکسی در حال اجرا نیست. ابتدا متصل شوید یا حالت مستقیم را انتخاب کنید.',
			'SpeedTestScreen.switchToDirect' => 'حالت مستقیم',
			'SpeedTestScreen.testFailedNoData' => 'آزمایش سرعت ناموفق بود: اتصال به سرور برقرار نشد.',
			'SpeedTestScreen.activeNode' => 'گره خروجی فعال',
			'SpeedTestScreen.serverRegionCloudflare' => 'شبکه Anycast جهانی',
			'SpeedTestScreen.serverRegionFast' => 'زیرساخت اختصاصی استریم',
			'SpeedTestScreen.serverRegionApple' => 'نودهای لبه با دسترس‌پذیری بالا',
			'SpeedTestScreen.serverRegionCachefly' => 'شبکه CDN بین‌المللی',
			'SpeedTestScreen.gradeS' => 'سطح S',
			'SpeedTestScreen.gradeSDesc' => 'سطح حرفه‌ای / فوق‌العاده روان',
			'SpeedTestScreen.gradeA' => 'سطح A',
			'SpeedTestScreen.gradeADesc' => 'پایدار و روان / مناسب بازی‌های آنلاین',
			'SpeedTestScreen.gradeB' => 'سطح B',
			'SpeedTestScreen.gradeBDesc' => 'تاخیر جزئی / مناسب بازی‌های سبک',
			'SpeedTestScreen.gradeC' => 'سطح C',
			'SpeedTestScreen.gradeCDesc' => 'تاخیر بالا / تغییر نود پیشنهاد می‌شود',
			'SpeedTestScreen.stream8k' => '8K فوق‌شفاف',
			'SpeedTestScreen.stream8kDesc' => 'بارگذاری آنی / کیفیت بدون افت',
			'SpeedTestScreen.stream4k' => '4K UHD',
			'SpeedTestScreen.stream4kDesc' => 'پخش روان / پشتیبانی از Dolby Vision',
			'SpeedTestScreen.stream1080pDesc' => 'Full HD / پخش بدون وقفه',
			'SpeedTestScreen.streamSd' => 'کیفیت استاندارد',
			'SpeedTestScreen.streamSdDesc' => 'بافر جزئی / مناسب وب‌گردی عادی',
			'SpeedTestScreen.meetingExcellent' => 'عالی',
			'SpeedTestScreen.meetingExcellentDesc' => 'تماس تصویری HD و اشتراک صفحه بدون تاخیر',
			'SpeedTestScreen.meetingGood' => 'خوب',
			'SpeedTestScreen.meetingGoodDesc' => 'صدا و تصویر شفاف و پایدار',
			'SpeedTestScreen.meetingFair' => 'متوسط',
			'SpeedTestScreen.meetingFairDesc' => 'آپلود کند / تماس صوتی پیشنهاد می‌شود',
			'SpeedTestScreen.reportTitle' => 'گزارش تست سرعت Wmimo',
			'SpeedTestScreen.reportTestNode' => 'نود تست',
			'SpeedTestScreen.reportModeProxy' => 'پروکسی',
			'SpeedTestScreen.reportModeDirect' => 'مستقیم',
			'SpeedTestScreen.reportGaming' => 'بازی آنلاین',
			'SpeedTestScreen.reportStreaming' => 'استریم ویدیو',
			'SpeedTestScreen.reportMeeting' => 'تماس تصویری',
			'SpeedTestScreen.reportTestTime' => 'زمان تست',
			'VersionUpdateScreen.versionReady' => ({required Object p}) => 'نسخه جدید [${p}] آماده است',
			'VersionUpdateScreen.update' => 'راه‌اندازی مجدد برای به‌روزرسانی',
			'VersionUpdateScreen.cancel' => 'الان‌ نه',
			'VersionUpdateScreen.dpkgNotFoundError' => 'در سیستم فعلی dpkg شناسایی نشد و امکان نصب بسته .deb وجود ندارد.\nفایل‌های کش ناسازگار پاک شدند. لطفاً دوباره بروزرسانی را بررسی کنید تا بسته سازگار (مانند pacman / AppImage) دریافت شود.',
			'loginScreen.login' => 'ورود',
			'loginScreen.register' => 'ایجاد حساب',
			'loginScreen.forgotPassword' => 'فراموشی رمز عبور',
			'loginScreen.provider' => 'ارائه دهنده خدمات',
			'loginScreen.providerName' => 'کد/نام مستعار/URL ${_root.loginScreen.provider}',
			'loginScreen.providerNameRequired' => 'لطفا کد/نام مستعار/URL ${_root.loginScreen.provider} را وارد کنید',
			'loginScreen.account' => 'حساب',
			'loginScreen.accountRequired' => 'لطفا حساب را وارد کنید',
			'loginScreen.email' => 'ایمیل',
			'loginScreen.emailRequired' => 'لطفا آدرس ایمیل را وارد کنید',
			'loginScreen.password' => 'رمز عبور',
			'loginScreen.passwordRequired' => 'لطفا رمز عبور را وارد کنید',
			'loginScreen.validEmailRequired' => 'لطفا یک آدرس ایمیل معتبر وارد کنید',
			'loginScreen.passwordMinLength' => ({required Object minLength}) => 'طول رمز عبور باید حداقل ${minLength} کاراکتر باشد',
			'loginScreen.unsupportedProvider' => '${_root.loginScreen.provider} پشتیبانی نمی شود',
			'loginScreen.unsupportedProviderType' => 'نوع ${_root.loginScreen.provider} پشتیبانی نمی شود',
			'loginScreen.unActivedProvider' => 'قابلیت ورود فعال نشده است',
			'loginScreen.providerLoginSupportRequired' => ({required Object p}) => 'لطفاً کد/نام مستعار ارائه‌دهنده را از ${_root.loginScreen.provider} دریافت کنید.\nبرای راهنمای اتصال ${_root.loginScreen.provider} به این لینک مراجعه کنید: ${p}',
			'loginScreen.providerDisclaimer' => 'سلب مسئولیت: ${_root.loginScreen.provider} یک سرویس شخص ثالث است و ارتباطی با این برنامه ندارد',
			'loginScreen.createSessionFailed' => 'ایجاد نشست با خطا مواجه شد، ارائه‌دهنده یا حساب را بررسی کنید',
			'main.tray.menuOpen' => 'باز کردن',
			'main.tray.menuExit' => 'خروج',
			'main.tray.coreDisconnected' => 'Wmimo · هسته متصل نیست',
			'main.tray.coreRunning' => 'Wmimo · هسته در حال اجرا است',
			'main.tray.startProxy' => 'شروع اتصال پروکسی',
			'main.tray.stopProxy' => 'قطع اتصال پروکسی',
			'main.tray.restartCore' => 'راه‌اندازی مجدد هسته پروکسی',
			'main.tray.systemProxyItem' => 'پروکسی سیستم',
			'main.tray.tunModeItem' => 'حالت TUN',
			'main.tray.outboundMode' => 'حالت خروجی',
			'main.tray.modeRule' => 'مسیریابی بر اساس قانون',
			'main.tray.modeGlobal' => 'پروکسی سرتاسری',
			'main.tray.modeDirect' => 'اتصال مستقیم',
			'main.tray.profilesMenu' => 'اشتراک‌ها',
			'main.tray.updateAllProfiles' => 'به‌روزرسانی همه اشتراک‌ها',
			'main.tray.proxyNodes' => 'گره‌های پروکسی',
			'main.tray.tools' => 'ابزارها',
			'main.tray.copyProxyCmd' => 'کپی دستور پروکسی ترمینال (CMD / Bash)',
			'main.tray.delayTestAll' => 'تست سرعت همه سرورها',
			'main.tray.openDashboard' => 'باز کردن کنترل پنل',
			'main.tray.resetSystemProxy' => 'تعمیر شبکه / بازنشانی پروکسی سیستم',
			'main.tray.copyCmdPowerShell' => 'دستور PowerShell',
			'main.tray.copyCmdCmd' => 'دستور CMD',
			'main.tray.copyCmdBash' => 'دستور Bash/Zsh',
			'meta.enable' => 'فعال‌سازی',
			'meta.disable' => 'غیرفعال',
			'meta.open' => 'باز کن',
			'meta.close' => 'بسته',
			'meta.quit' => 'خروج',
			'meta.add' => 'افزودن',
			'meta.addSuccess' => 'با‌موفقیت اضافه شد',
			'meta.addFailed' => ({required Object p}) => 'افزودن ناموفق بود:${p}',
			'meta.remove' => 'حذف',
			'meta.removeConfirm' => 'آیا از حذف اطمینان دارین؟',
			'meta.edit' => 'ویرایش کنید',
			'meta.view' => 'بررسی',
			'meta.remark' => 'ملاحضات',
			'meta.byDefault' => 'پیش‌فرض',
			'meta.editRemark' => 'یادداشت های اصلاحی',
			'meta.more' => 'بیشتر',
			'meta.tips' => 'اطلاعات',
			'meta.selectAll' => 'انتخاب همه',
			'meta.copy' => 'کپی',
			'meta.paste' => 'چسباندن',
			'meta.cut' => 'برش',
			'meta.save' => 'ذخیره کنید',
			'meta.ok' => 'خُب',
			'meta.cancel' => 'لغو',
			'meta.faq' => 'سوالات متداول',
			'meta.doc' => 'سند',
			'meta.htmlTools' => 'مجموعه ابزارهای HTML',
			'meta.download' => 'دانلود',
			'meta.loading' => 'درحال بارگذاری…',
			'meta.days' => 'روز',
			'meta.hours' => 'ساعت',
			'meta.minutes' => 'دقیقه',
			'meta.seconds' => 'دومین',
			'meta.milliseconds' => 'میلی‌ثانیه',
			'meta.protocol' => 'پروتکل',
			'meta.search' => 'جستجو',
			'meta.custom' => 'سفارشی',
			'meta.connect' => 'اتصال',
			'meta.disconnect' => 'قطع‌ اتصال',
			'meta.connected' => 'وصل شد',
			'meta.disconnected' => 'قطع شد',
			'meta.connecting' => 'درحال اتصال',
			'meta.connectTimeout' => 'اتمام مهلت اتصال',
			'meta.timeout' => 'مهلت تمام شد',
			'meta.timeoutDuration' => 'مدت زمان وقفه',
			'meta.latency' => 'پینگ',
			'meta.latencyTest' => 'تست پینگ',
			'meta.networkCheck' => 'بررسی شبکه',
			'meta.speedTest' => 'تست سرعت',
			'meta.language' => 'زبان',
			'meta.next' => 'بعدی',
			'meta.done' => 'انجام‌شد',
			'meta.apply' => 'درخواست دادن',
			'meta.refresh' => 'بارگذاری مجدد',
			'meta.retry' => 'دوباره امتحان کنید؟',
			'meta.update' => 'تجدید',
			'meta.updateInterval' => 'فاصله‌ی به‌روزرسانی',
			'meta.updateInterval5mTips' => 'حداقل: 5 متر',
			'meta.updateIntervalPreferByProfile' => 'اولویت با تنظیمات ارائه‌دهنده',
			'meta.updateFailed' => ({required Object p}) => 'به‌روزرسانی ناموفق بود:${p}',
			'meta.none' => 'هیچ‌کدام',
			'meta.reset' => 'بازنشانی',
			'meta.resetConfirm' => 'آیا مطمئن هستید که می‌خواهید تمام تنظیمات برنامه را بازنشانی کنید؟',
			'meta.resetSuccess' => 'تنظیمات برنامه به مقادیر پیش‌فرض بازنشانی شد',
			'meta.resetCoreConfirm' => 'آیا مطمئن هستید که می‌خواهید تنظیمات هسته و بازنویسی‌ها را بازنشانی کنید؟',
			'meta.resetCoreSuccess' => 'تنظیمات هسته به مقادیر پیش‌فرض بازنشانی شد',
			'meta.authentication' => 'مجوز',
			'meta.submit' => 'ارسال',
			'meta.user' => 'کاربر',
			'meta.account' => 'نام‌کاربری',
			'meta.password' => 'رمز‌عبور',
			'meta.decryptPassword' => 'دکريپت رمز‌عبور',
			'meta.required' => 'الزامی',
			'meta.go' => 'ادامه',
			'meta.sudoPassword' => 'رمز عبور sudo (برای حالت TUN لازم است)',
			'meta.other' => 'دیگر',
			'meta.dns' => 'DNS',
			'meta.url' => 'URL',
			'meta.urlInvalid' => 'URL نامعتبر',
			'meta.urlCannotEmpty' => 'لینک نمی‌تواند خالی باشد',
			'meta.urlTooLong' => 'URL خیلی طولانی است (>8182)',
			'meta.copyUrl' => 'کپی‌کردن لینک',
			'meta.openUrl' => 'بازکردن لینک',
			'meta.shareUrl' => 'اشتراک لینک',
			'meta.coreSettingTips' => 'توجه: پس از تغییر پیکربندی، باید دوباره وصل شوید تا اعمال شود',
			'meta.overwrite' => 'لغو',
			'meta.overwriteCustom' => 'لغوهای سفارشی',
			'meta.overwriteAppend' => 'لغو الحاقی',
			'meta.overwriteTips' => 'پیکربندی اصلی <- لغو سفارشی <- لغو برنامه',
			'meta.noOverwrite' => 'رونویسی نکنید',
			'meta.overwriteSettings' => 'لغو تنظیمات',
			'meta.diversionTemplates' => 'الگوهای مسیریابی',
			'meta.ruleProviders' => 'مجموعه قوانین (RuleSet)',
			'meta.ruleTemplates' => 'الگوی قانون',
			'meta.proxyGroupsTemplates' => 'الگوهای گروه‌ها',
			'meta.proxyGroups' => 'گروه‌های پروکسی',
			'meta.proxyNodeList' => 'فهرست گره‌های پروکسی',
			'meta.proxyNodeFailure' => ({required Object p}) => 'گره‌های پروکسی زیر منقضی شده و به طور خودکار حذف شده‌اند: ${p}',
			'meta.externalController' => 'کنترل خارجی',
			'meta.secret' => 'Secret',
			'meta.tcpConcurrent' => 'دست دادن همزمان TCP',
			'meta.globalClientFingerprint' => 'اثر انگشت جهانی TLS',
			'meta.allowLanAccess' => 'دسترسی به دستگاه LAN',
			'meta.mixedPort' => 'پورت پروکسی هیبریدی',
			'meta.logLevel' => 'سطح ورود به سیستم',
			'meta.findProcessMode' => 'حالت تطابق فرآیند',
			'meta.tcpkeepAliveInterval' => 'فاصله حفظ زنده TCP',
			'meta.delayTestUrl' => 'URL تست تأخیر',
			'meta.delayTestTimeout' => 'مهلت زمانی تست تاخیری (میلی‌ثانیه)',
			'meta.tun' => 'TUN',
			'meta.ntp' => 'NTP',
			'meta.tls' => 'TLS',
			'meta.geo' => 'GEO',
			'meta.geoDownloadByProxy' => 'دانلود Geo RuleSet با استفاده از یک پروکسی',
			'meta.geoRulesetTips' => 'Geosite/Geoip به RuleSet مربوطه تبدیل می شود',
			'meta.asnNotSupportInIosTips' => 'با توجه به محدودیت‌های حافظه سیستم iOS، قوانین IP-ASN و SRC-IP-ASN در iOS نادیده گرفته می‌شوند.',
			'meta.sniffer' => 'بو کشیدن',
			'meta.userAgent' => 'UserAgent',
			'meta.launchAtStartup' => 'اجرا در راه‌اندازی',
			'meta.launchAtStartupRunAsAdmin' => 'لطفاً Wmimo را به عنوان مدیر راه اندازی مجدد کنید',
			'meta.launchAtStartupMacTips' => 'یک LaunchAgent کاربری در (~/Library/LaunchAgents) ثبت می‌شود. در macOS 13 و جدیدتر، در صورت عدم اجرای خودکار، Wmimo را در System Settings → General → Login Items مجاز کنید.',
			'meta.launchAtStartupLinuxTips' => 'یک ورودی اجرای خودکار XDG در (~/.config/autostart) ثبت می‌شود. در صورت استفاده از AppImage، فایل را در مسیر ثابتی نگه دارید.',
			'meta.launchAtStartupOpenSystemSettings' => 'مدیریت اجرای خودکار',
			'meta.launchAtStartupMacTranslocationError' => 'Wmimo از مسیر موقت App Translocation در macOS اجرا شده است. لطفاً پیش از فعال‌سازی، Wmimo.app را به پوشه Applications منتقل کنید.',
			'meta.tunModeRunAsAdmin' => 'حالت TUN نیازمند مجوز مدیر سیستم می‌باشد لطفا نرم‌افزار را مجدد با حالت مدیر (administrator) راه‌اندازی کنید',
			'meta.tunSwitchToSystemProxy' => 'آیا مایلید برای ادامه اتصال، موقتاً به [حالت پروکسی سیستم] تغییر وضعیت دهید؟',
			'meta.tunCreateAdapterFailedAdmin' => 'ایجاد آداپتور شبکه مجازی TUN ناموفق بود: Access is denied.\nحالت TUN نیازمند دسترسی سرپرست (Administrator) است. لطفاً کلیک راست کرده و 【اجرا به عنوان مدیر (Run as administrator)】 را انتخاب کنید، یا در صفحه اصلی/تنظیمات هسته، حالت TUN را غیرفعال کرده و با پروکسی سیستم متصل شوید.',
			'meta.portableMode' => 'حالت قابل‌حمل',
			'meta.portableModeDisableTips' => 'اگر نیاز دارین از حالت قابل‌حمل خارج شوید لطفا از [Wmimo] خارج شده و به‌صورت دستی پوشه [portable] هم مسیر با فایل [wmimo.exe] را حذف کنید',
			'meta.systemProxy' => 'پروکسی سیستم',
			'meta.autoConnectAfterLaunch' => 'اتصال خودکار پس‌از راه‌اندازی',
			'meta.autoConnectAtBoot' => 'اتصال خودکار پس از روشن شدن سیستم',
			'meta.autoConnectAtBootTips' => 'پشتیبانی سیستم مورد نیاز است؛ برخی سیستم‌ها ممکن است نیاز به فعال بودن [شروع خودکار] نیز داشته باشند.',
			'meta.hideAfterLaunch' => 'پنهان کردن پنجره پس از راه اندازی',
			'meta.autoSetSystemProxy' => 'تنظیم خودکار حالت پروکسی سیستم پس‌از اتصال',
			'meta.bypassSystemProxy' => 'نام های دامنه ای که مجاز به دور زدن پراکسی سیستم هستند',
			'meta.excludeFromRecent' => 'پنهان شدن از وظایف اخیر',
			'meta.hideDockIcon' => 'پنهان کردن آیکون داک',
			'meta.showTrayTraffic' => 'نمایش اطلاعات ترافیک در سینی سیستم',
			'meta.wakeLock' => 'قفل بیدارباش',
			'meta.hideVpn' => 'مخفی کردن آیکون VPN',
			'meta.hideVpnTips' => 'فعال کردن IPv6 باعث از کار افتادن این عملکرد خواهد شد.',
			'meta.website' => 'وبسایت',
			'meta.homePage' => 'صفحه اصلی',
			'meta.rule' => 'قانون',
			'meta.global' => 'عمومی',
			'meta.direct' => 'مستقیم',
			'meta.block' => 'مسدود',
			'meta.qrcode' => 'کد QR',
			'meta.qrcodeTooLong' => 'متن برای نمایش خیلی طولانی است',
			'meta.qrcodeShare' => 'اشتراک کدQR',
			'meta.textToQrcode' => 'متن به کد QR',
			'meta.qrcodeScan' => 'اسکن QRکد',
			'meta.qrcodeScanResult' => 'نتایج اسکن',
			'meta.qrcodeScanFromImage' => 'اسکن از عکس',
			'meta.qrcodeScanFromClipboard' => 'از کلیپ‌بورد',
			'meta.qrcodeRecognized' => 'کد QR با موفقیت شناسایی شد',
			'meta.qrcodeDropHint' => 'برای عکس‌برداری یا انتخاب تصویر، دکمه‌های بالا را کلیک کنید',
			'meta.confirmImport' => 'تأیید واردسازی',
			'meta.reScan' => 'اسکن مجدد',
			'meta.qrcodeScanResultFailed' => 'تجزیه عکس ناموفق بود، لطفا مطمعن شوید اسکرین‌شات یک کدQR معتبر است',
			'meta.qrcodeScanResultEmpty' => 'نتیجه اسکن خالی است',
			'meta.screenshot' => 'اسکرین‌شات',
			'meta.backupAndSync' => 'پشتیبان‌گیری و همگام‌سازی',
			'meta.importSuccess' => 'افزودن موفق بود',
			'meta.rewriteConfirm' => 'این فایل کانفیگ‌های محلی موجود را بازنویسی می‌کند. آیا می‌خواهید ادامه بدین؟',
			'meta.importAndExport' => 'وارد‌کردن و خروجی‌گرفتن',
			'meta.import' => 'وارد‌کردن',
			'meta.importFromUrl' => 'وارد کردن از URL',
			'meta.export' => 'خروجی‌گرفتن',
			'meta.send' => 'ارسال کنید',
			'meta.receive' => 'تصاحب',
			'meta.sendConfirm' => 'ارسال را تایید کرد؟',
			'meta.continueConnectConfirm' => 'آیا اتصال ادامه یابد؟',
			'meta.termOfUse' => 'شرایط استفاده',
			'meta.privacyPolicy' => 'سیاست حریم خصوصی',
			'meta.log' => 'ورود به سیستم',
			'meta.coreLog' => 'لاگ‌های هسته',
			'meta.core' => 'هسته',
			'meta.help' => 'کمک کند',
			'meta.tutorial' => 'آموزش',
			'meta.board' => 'پانل',
			'meta.boardOnline' => 'استفاده از پانل آنلاین',
			'meta.boardOnlineUrl' => 'URL پانل آنلاین',
			'meta.boardLocalPort' => 'پورت پانل محلی',
			'meta.connections' => 'اتصال‌های فعال',
			'meta.closeAllConnections' => 'بستن همه اتصال‌ها',
			'meta.searchConnections' => 'جستجوی اتصال‌ها (دامنه/IP/قاعده/پردازش)',
			'meta.noFilterResults' => 'اتصالی یافت نشد',
			'meta.searchRules' => 'جستجوی قوانین (نوع/محتوا/پروکسی)',
			'meta.searchProfiles' => 'جستجوی پروفایل‌ها (نام/لینک/یادداشت)',
			'meta.searchProxies' => 'جستجوی پروکسی‌ها (نام/منطقه/Regex)',
			'meta.noMatchingProfiles' => 'هیچ پروفایل متطابقی یافت نشد',
			'meta.rules' => 'قوانین مسیریابی',
			'meta.clear' => 'پاک کردن',
			'meta.copySuccess' => 'کپی شد',
			'meta.alwayOnVPN' => 'اتصال همیشه باز',
			'meta.disableFontScaler' => 'غیرفعال‌سازی مقیاس‌بندی فونت(با راه‌اندازی مجدد اعمال می‌شود)',
			'meta.autoOrientation' => 'چرخش صفحه را دنبال کنید',
			'meta.restartTakesEffect' => 'با راه‌اندازی مجدد اعمال می‌شود',
			'meta.reconnectTakesEffect' => 'پس از اتصال مجدد، اعمال خواهد شد.',
			'meta.runtimeProfile' => 'پیکربندی زمان اجرا',
			'meta.willCompleteAfterRebootInstall' => 'لطفاً دستگاه خود را مجدداً راه اندازی کنید تا نصب افزونه سیستم تکمیل شود.',
			'meta.willCompleteAfterRebootUninstall' => 'لطفاً دستگاه خود را مجدداً راه‌اندازی کنید تا حذف نصب افزونه سیستم تکمیل شود',
			'meta.requestNeedsUserApproval' => '۱. لطفاً به Wmimo اجازه دهید افزونه‌های سیستمی را در [تنظیمات سیستم] - [حریم خصوصی و امنیت] نصب کند. ۲. : [تنظیمات سیستم] - [عمومی] - [موارد ورود و افزونه‌ها - افزونه‌های شبکه] [wmimoServiceSE] را فعال کنید. پس از اتمام، دوباره متصل شوید.',
			'meta.FullDiskAccessPermissionRequired' => 'لطفاً مجوز wmimoServiceSE را در [تنظیمات سیستم]-[حریم خصوصی و امنیت]-[دسترسی کامل به دیسک] فعال کنید و دوباره متصل شوید.',
			'meta.proxy' => 'بازیگری',
			'meta.theme' => 'موضوع',
			'meta.tvMode' => 'حالت تلویزیون',
			'meta.autoUpdate' => 'به روز رسانی خودکار',
			'meta.updateChannel' => 'کانال به‌روزرسانی خودکار',
			'meta.onlineCustomerService' => 'پشتیبانی آنلاین',
			'meta.subscriptionChannel' => 'کانال اشتراک',
			'meta.hasNewVersion' => ({required Object p}) => 'به‌روزرسانی نسخه ${p} ',
			'meta.autoDownloadPkg' => 'دانلود خودکار بسته‌های به‌روزرسانی',
			'meta.devOptions' => 'تنظیمات توسعه‌دهندگان',
			'meta.joinUs' => 'به ما بپیوندید',
			'meta.about' => 'درباره',
			'meta.name' => 'نام',
			'meta.version' => 'نسخه',
			'meta.notice' => 'اطلاعیه',
			'meta.sort' => 'مرتب‌سازی',
			'meta.recommended' => 'پیشنهادی',
			'meta.innerError' => ({required Object p}) => 'خطای داخلی: ${p}',
			'meta.share' => 'اشتراک گذاری',
			'meta.importFromClipboard' => 'افزودن از کلیپ‌برد',
			'meta.exportToClipboard' => 'صادرات به کلیپ بورد',
			'meta.server' => 'سرور',
			'meta.port' => 'بندر',
			'meta.donate' => 'اهدا کنید',
			'meta.setting' => 'تنظیمات',
			'meta.settingCore' => 'تنظیمات هسته',
			'meta.settingApp' => 'تنظیمات برنامه',
			'meta.coreOverwrite' => 'بازنویسی هسته',
			'meta.iCloud' => 'iCloud',
			'meta.webdav' => 'Webdav',
			'meta.lanSync' => 'همگام‌سازی شبکه محلی',
			'meta.lanSyncNotQuitTips' => 'قبل از تکمیل همگام‌سازی از این قسمت خارج نشوید',
			'meta.deviceNoSpace' => 'فضای خالی کافی ندارید',
			'meta.hideSystemApp' => 'برنامه های سیستم را مخفی کنید',
			'meta.hideAppIcon' => 'پنهان کردن نماد برنامه',
			'meta.openDir' => 'بازکردن دایرکتوری فایل',
			'meta.type' => 'نوع',
			'meta.fileChoose' => 'انتخاب فایل',
			'meta.filePathCannotEmpty' => 'مسیر فایل نمی‌تواند خالی باشد',
			'meta.fileNotExist' => ({required Object p}) => 'فایل وجود ندارد:${p}',
			_ => null,
		} ?? switch (path) {
			'meta.fileTypeInvalid' => ({required Object p}) => 'نوع فایل نامعتبر:${p}',
			'meta.uwpExemption' => 'معافیت جداسازی شبکه UWP',
			'meta.getProfile' => 'دریافت اشتراک',
			'meta.buyProfile' => 'خرید اشتراک',
			'meta.addProfile' => 'افزودن اشتراک',
			'meta.myProfiles' => 'اشتراک‌ها',
			'meta.profileEdit' => 'ویرایش اشتراک',
			'meta.profileNeedActive' => 'ابتدا این پروفایل را به‌عنوان پروفایل فعلی تنظیم کنید، سپس اتصال را فعال/دوباره متصل کنید',
			'meta.profileDownloadBackupChannel' => 'فعال‌سازی کانال دانلود پشتیبان',
			'meta.profileDownloadBackupChannelTips' => 'کانال دانلود پراکسی ارائه‌شده توسط Wmimo (هیچ اطلاعاتی ذخیره نمی‌شود)',
			'meta.profileEditReloadAfterProfileUpdate' => 'بارگذاری مجدد پس‌از به‌روزرسانی پروفایل',
			'meta.profileRulesAppendApplePush' => 'افزودن قوانین اعلان‌های Push اپل',
			'meta.profileRulesAppendProxyTips' => 'قوانین به‌صورت خودکار روی نخستین پراکسی با نوع [url-test] یا [select] در [proxy-groups] پیکربندی اصلی تنظیم می‌شوند',
			'meta.profileImport' => 'وارد کردن فایل پیکربندی',
			'meta.profileAddUrlOrContent' => 'افزودن لینک اشتراک',
			'meta.profileUrlOrContent' => 'لینک اشتراک / محتوا',
			'meta.profileUrlOrContentHit' => 'لینک اشتراک یا محتوا [الزامی]',
			'meta.profileUrlOrContentCannotEmpty' => 'لینک اشتراک نمی‌تواند خالی باشد',
			'meta.overview' => 'نمای کلی',
			'meta.trafficStats' => 'آمار ترافیک',
			'meta.realtimeMonitor' => 'نظارت زنده',
			'meta.realtimeUpload' => 'آپلود لحظه‌ای',
			'meta.realtimeDownload' => 'دانلود لحظه‌ای',
			'meta.sessionUpload' => 'آپلود نشست',
			'meta.sessionDownload' => 'دانلود نشست',
			'meta.planUsage' => 'مصرف بسته',
			'meta.memoryUsage' => 'حافظه',
			'meta.remaining' => 'باقیمانده',
			'meta.expireTime' => 'زمان انقضا',
			'meta.tunMode' => 'حالت TUN',
			'meta.daysAgo' => ({required Object p}) => '${p} روز پیش',
			'meta.hoursAgo' => ({required Object p}) => '${p} ساعت پیش',
			'meta.lessThanOneHourAgo' => 'کمتر از ۱ ساعت پیش',
			'meta.inUse' => 'در حال استفاده',
			'meta.remoteSubscription' => 'اشتراک از راه دور',
			'meta.noTrafficData' => 'آمار مصرف ارائه نشده است',
			'meta.localProfile' => 'فایل محلی',
			'meta.viewYamlConfig' => 'مشاهده پیکربندی YAML',
			'meta.editYamlConfig' => 'ویرایش پیکربندی YAML',
			'meta.copySubscriptionUrl' => 'کپی پیوند اشتراک',
			'meta.qrCode' => 'کد QR',
			'meta.deleteProfile' => 'حذف پیکربندی',
			'meta.noProfilesYet' => 'هنوز اشتراکی وجود ندارد',
			'meta.addProfilePrompt' => 'برای افزودن لینک یا وارد کردن فایل، روی + در بالا ضربه بزنید',
			'meta.subscriptionUrlCopied' => 'پیوند اشتراک در کلیپ‌بورد کپی شد',
			'meta.autoGroupTip' => ({required Object group, required Object type}) => '«${group}» یک گروه سیاست خودکار (${type}) است. برای انتخاب دستی گره، لطفاً در گروه‌های دستی جابه‌جا شوید.',
			'meta.switchNodeFailed' => ({required Object p}) => 'تغییر گره ناموفق بود: ${p}',
			'meta.nodeSelected' => ({required Object p}) => 'گره انتخاب شده: ${p}',
			'meta.startingCoreAndTesting' => 'در حال شروع هسته و تست سرعت...',
			'meta.chartMinutes' => ({required Object p}) => '${p} دقیقه',
			'meta.chartUpload' => 'آپلود',
			'meta.chartDownload' => 'دانلود',
			'meta.author' => 'سازنده',
			'meta.githubRepo' => 'مخزن متن باز',
			'meta.openSourceLicense' => 'مجوز متن باز',
			'meta.submitFeedback' => 'ارسال بازخورد و پیشنهادات',
			'meta.copiedToClipboard' => 'در کلیپ‌بورد کپی شد',
			'meta.autoScrollEnabled' => 'پیمایش خودکار فعال است',
			'meta.autoScrollDisabled' => 'پیمایش خودکار غیرفعال است',
			'meta.pauseLogs' => 'توقف موقت لاگ‌های زنده',
			'meta.resumeLogs' => 'ادامه لاگ‌های زنده',
			'meta.scrollToLatest' => 'پیمایش به جدیدترین',
			'meta.scrollToBottom' => 'پیمایش به پایین',
			'meta.newLogsCount' => ({required Object p}) => '(${p} لاگ جدید)',
			'meta.copiedLogContent' => 'محتوای لاگ کپی شد',
			'meta.copyLog' => 'کپی لاگ',
			'meta.noLogsPrompt' => 'هنوز لاگی وجود ندارد. پس از شروع پروکسی نمایش داده می‌شود.',
			'meta.searchLogsHint' => ' (IP, دامنه, قانون, خطا...)',
			'meta.offlinePreviewPrompt' => 'حالت پیش‌نمایش آفلاین. برای مسیریابی و تست تأخیر پروکسی را فعال کنید.',
			'meta.manualSelect' => 'انتخاب دستی',
			'meta.autoSelect' => 'انتخاب خودکار',
			'meta.speedTestGroup' => 'تست سرعت گروه',
			'meta.pause' => 'توقف موقت',
			'meta.resume' => 'ادامه',
			'meta.ipInfo' => 'اطلاعات IP',
			'meta.ipFetching' => 'در حال دریافت اطلاعات IP...',
			'meta.ipCopied' => 'آدرس IP در کلیپ‌بورد کپی شد',
			'meta.ipLocation' => 'مکان',
			'meta.ipIsp' => 'ارائه‌دهنده',
			'meta.ipTapToFetch' => 'برای دریافت اطلاعات IP ضربه بزنید',
			'meta.ipProxy' => 'خروجی پروکسی',
			'meta.ipDirect' => 'اتصال مستقیم محلی',
			'meta.ipAsn' => 'ASN',
			'meta.ipOrg' => 'سازمان',
			'meta.ipTimezone' => 'منطقه زمانی',
			'meta.ipCoordinates' => 'مختصات',
			'meta.ipMoreDetails' => 'جزئیات بیشتر',
			'meta.ipLessDetails' => 'بستن جزئیات',
			'meta.collapseAll' => 'بستن همه گروه‌ها',
			'meta.expandAll' => 'باز کردن همه گروه‌ها',
			'meta.donateTitle' => 'حمایت از Wmimo',
			'meta.donateThankYou' => 'Wmimo رایگان و متن‌باز است. اگر تجربه شبکه شما را روان‌تر کرده است، حمایت شما به تداوم توسعه و نگهداری آن کمک می‌کند.',
			'meta.tokenCurrency' => 'ارز',
			'meta.networkChain' => 'شبکه',
			'meta.depositAddress' => 'آدرس واریز APTOS',
			'meta.clickToCopy' => 'کلیک برای کپی',
			'meta.copyAddressBtn' => 'کپی آدرس',
			'meta.donateAddressCopied' => 'آدرس کپی شد. از حمایت شما سپاسگزاریم.',
			'meta.donateTip' => 'پیش از انتقال حتماً مطمئن شوید شبکه APTOS انتخاب شده است. سازگار با Bybit و هر کیف پول سازگار با Aptos.',
			'meta.qrcodeParsing' => 'در حال پردازش کد QR...',
			'meta.qrcodeNotFound' => 'هیچ کد QR شناسایی نشد',
			'meta.qrcodeSupportHint' => 'پشتیبانی از کدهای QR اشتراک، نود و پیکربندی',
			'meta.qrcodeCameraHint' => 'کد QR را درون کادر قرار دهید تا به طور خودکار اسکن شود',
			'meta.flashlight' => 'چراغ قوه',
			'meta.screenshotDesc' => 'تصویربرداری صفحه',
			'meta.fromImageDesc' => 'تصویر محلی',
			'meta.fromClipboardDesc' => 'خواندن از کلیپ‌بورد',
			'meta.errorPrompt' => 'خطا',
			'meta.copied' => 'کپی شد',
			'meta.sortAndFilterNodes' => 'مرتب‌سازی و فیلتر نودها',
			'meta.sortOptions' => 'گزینه‌های مرتب‌سازی',
			'meta.sortDefault' => 'پیش‌فرض',
			'meta.sortLatency' => 'مرتب‌سازی بر اساس تأخیر',
			'meta.sortName' => 'بر اساس نام (A-Z)',
			'meta.sortRegion' => 'بر اساس منطقه',
			'meta.filterOptions' => 'گزینه‌های فیلتر',
			'meta.portableUpdateTip' => ({required Object version}) => 'حالت پرتابل شناسایی شد:\nبه‌روزرسانی درون‌برنامه‌ای در حالت پرتابل پشتیبانی نمی‌شود. لطفاً آخرین نسخه فشرده پرتابل را دانلود و جایگزین کنید.\n\nآخرین نسخه: v${version}',
			'meta.portableModeTipTitle' => 'اعلان حالت پرتابل',
			'meta.noNodesToSpeedTest' => 'هیچ نودی برای آزمایش در دسترس نیست',
			'meta.alreadyLatestVersion' => ({required Object version}) => 'در حال حاضر آخرین نسخه است (v${version})',
			'meta.checkUpdateFailed' => 'بررسی به‌روزرسانی با خطا مواجه شد، لطفاً اتصال شبکه را بررسی کنید',
			'meta.hideTimeoutNodes' => 'پنهان کردن گره‌های ناموفق و آفلاین',
			'meta.hideTimeoutNodesDesc' => 'فیلتر خودکار گره‌های غیرقابل دسترس',
			'meta.speedtestScenario' => 'سناریوی تست سرعت فعلی',
			'meta.speedtestScenarioSwitch' => 'تغییر سناریوی تست سرعت',
			'meta.speedtestScenarioDesc' => 'انتخاب اهداف برای تست تأخیر و در دسترس بودن واقعی',
			'meta.speedtestAllNodes' => 'تست همه گره‌ها',
			'meta.retestTimeoutNodes' => 'تست مجدد گره‌های تایم‌اوت شده',
			'meta.switchedTargetScenario' => ({required Object target}) => 'تغییر سناریوی تست به: ${target}',
			'meta.notTested' => 'تست نشده',
			'meta.timeoutOrFailed' => 'تایم‌اوت / غیرقابل دسترس',
			'meta.identifiedRegion' => 'منطقه',
			'meta.nodeProtocol' => 'پروتکل',
			'meta.currentLatency' => 'تأخیر',
			'meta.testScenario' => 'سناریوی تست',
			'meta.belongsToGroup' => 'گروه',
			'meta.copyNodeName' => 'کپی نام',
			'meta.nodeNameCopied' => 'نام گره کپی شد',
			'meta.testSingleNode' => 'تست این گره',
			'meta.selectThisNode' => 'انتخاب این گره',
			'meta.allNodesNormal' => 'همه گره‌ها در دسترس هستند و نیازی به تست مجدد نیست',
			'meta.customUrlPrompt' => 'آدرس سفارشی (مانند http://...)',
			'meta.customTarget' => 'هدف سفارشی',
			'meta.downloadFailedTip' => 'دانلود بسته به‌روزرسانی ناموفق بود، لطفاً شبکه را بررسی کنید یا از وب‌سایت دانلود کنید.',
			'meta.discoveredNewVersion' => ({required Object version}) => 'نسخه جدید یافت شد: v${version}',
			'meta.preparingUpdate' => 'در حال آماده‌سازی برای به‌روزرسانی...',
			'meta.downloadingPackage' => 'در حال دانلود بسته به‌روزرسانی، لطفاً صبر کنید...',
			'meta.downloadUpdateNow' => 'اکنون به‌روزرسانی را دانلود کنید',
			'meta.downloadFromWeb' => 'دانلود از وب‌سایت',
			'meta.switchSource' => 'تغییر',
			'meta.serverSwitch' => 'سرور تست سرعت',
			'meta.autoDetectBest' => 'شناسایی خودکار بهترین سرور',
			'meta.serverSwitchDesc' => 'انتخاب CDN یا هدف سفارشی برای تست اتصال',
			'meta.autoSelectedBest' => ({required Object server, required Object ping}) => 'بهترین سرور به طور خودکار انتخاب شد: ${server} (${ping} ms)',
			'meta.networkGradeTitle' => 'امتیاز کیفیت شبکه',
			'meta.copyReport' => 'کپی گزارش',
			'meta.reportCopied' => 'گزارش در کلیپ‌بورد کپی شد، آماده برای اشتراک‌گذاری',
			'meta.gamingExperience' => 'بازی آنلاین',
			'meta.streamingExperience' => 'استریم ویدیو',
			'meta.meetingExperience' => 'ویدیو کنفرانس',
			'meta.customSpeedtestUrl' => 'آدرس سفارشی دانلود (https://...)',
			'meta.customSpeedtestSource' => 'منبع تست سفارشی',
			'meta.userSpecifiedUrl' => 'آدرس مشخص‌شده توسط کاربر',
			'meta.cannotBeEmpty' => ({required Object item}) => '${item} نمی‌تواند خالی باشد',
			'meta.alreadyExists' => ({required Object item}) => '${item} از قبل وجود دارد',
			'meta.installFailedWithCode' => ({required Object installer, required Object code}) => 'نصب ${installer} با خطا مواجه شد، کد: ${code}',
			'meta.resetSystemProxy' => 'تعمیر شبکه / بازنشانی پروکسی سیستم',
			'meta.resetSystemProxyDesc' => 'پاکسازی تنظیمات باقیمانده پروکسی سیستم و تازه‌سازی شبکه برای رفع مشکلات قطعی اینترنت',
			'meta.resetSystemProxySuccess' => 'پروکسی سیستم پاکسازی شد و شبکه به حالت عادی بازگشت',
			'meta.networkDiagnostics' => 'عیب‌یابی شبکه و خودترمیم هوشمند',
			'meta.networkDiagnosticsDesc' => 'عیب‌یابی کارت شبکه، DNS، پورت‌های هسته و وضعیت پروکسی با ترمیم با یک کلیک',
			'meta.sortLatencyDesc' => 'بیشترین تأخیر',
			'meta.sortNameDesc' => 'نام Z-A',
			'meta.sortMultiplier' => 'کمترین ضریب',
			'meta.uwpLoopback' => 'ابزار معافیت لوپ‌بک UWP',
			'meta.uwpLoopbackDesc' => 'اجازه به برنامه‌های UWP برای استفاده از پروکسی محلی',
			'meta.uwpExemptAllCommon' => 'معافیت برنامه‌های پیشنهادی',
			'meta.uwpApplySuccess' => 'قوانین معافیت لوپ‌بک UWP با موفقیت اعمال شد',
			'meta.common' => 'رایج',
			'meta.exempted' => 'معاف شده',
			'meta.notExempted' => 'معاف نشده',
			'meta.deselectAll' => 'لغو انتخاب همه',
			'meta.userApps' => 'برنامه‌های کاربر',
			'meta.systemApps' => 'برنامه‌های سیستم',
			'meta.selectedOnly' => 'انتخاب شده',
			'meta.proxySelectedMode' => 'فقط پروکسی برنامه‌های انتخاب شده',
			'meta.proxySelectedModeDesc' => 'برنامه‌های انتخاب شده از پروکسی عبور می‌کنند و بقیه مستقیم متصل می‌شوند',
			'meta.bypassSelectedMode' => 'دور زدن برنامه‌های انتخاب شده',
			'meta.bypassSelectedModeDesc' => 'برنامه‌های انتخاب شده مستقیم متصل می‌شوند و بقیه از پروکسی عبور می‌کنند',
			'meta.invertSelection' => 'معکوس کردن انتخاب',
			'meta.all' => 'همه',
			'meta.showAppIcon' => 'نمایش آیکون برنامه',
			'meta.proxySelection' => 'انتخاب پروکسی',
			'meta.regionHk' => '🇭🇰 هنگ کنگ',
			'meta.regionJp' => '🇯🇵 ژاپن',
			'meta.regionSg' => '🇸🇬 سنگاپور',
			'meta.regionTw' => '🇹🇼 تایوان',
			'meta.regionUs' => '🇺🇸 ایالات متحده',
			'meta.regionKr' => '🇰🇷 کره جنوبی',
			'meta.macMoveToApplications' => 'لطفاً قبل از اجرا، Wmimo را به پوشه Applications منتقل کنید',
			'meta.notifCurrentNode' => 'سرور فعلی',
			'meta.notifMode' => 'حالت',
			'meta.notifPort' => 'پورت',
			'meta.notifProfile' => 'اشتراک',
			'meta.notifDisconnect' => 'قطع اتصال',
			'meta.notifSwitchNode' => 'تغییر سرور',
			'meta.notifVpnConnected' => 'پروکسی VPN متصل است',
			'meta.connectionDetails' => 'جزئیات اتصال',
			'meta.sourceAddress' => 'آدرس مبدا',
			'meta.destinationAddress' => 'آدرس مقصد',
			'meta.host' => 'هاست',
			'meta.process' => 'فرآیند',
			'meta.processPath' => 'مسیر فرآیند',
			'meta.proxyChain' => 'زنجیره پروکسی',
			'meta.networkProtocol' => 'پروتکل',
			'meta.trafficUpload' => 'ترافیک آپلود',
			'meta.trafficDownload' => 'دانلود ترافیک',
			'meta.connectionDuration' => 'مدت زمان',
			'meta.connectionStart' => 'زمان شروع',
			'meta.copyHost' => 'کپی هاست',
			'meta.copyAllDetails' => 'کپی همه جزئیات',
			'meta.closeThisConnection' => 'بستن این اتصال',
			'meta.sortByDownload' => 'بر اساس دانلود',
			'meta.sortByUpload' => 'بر اساس آپلود',
			'meta.sortBySpeed' => 'بر اساس سرعت',
			'meta.sortByDuration' => 'بر اساس مدت',
			'meta.sortByHost' => 'بر اساس هاست',
			'meta.realtimeSpeed' => 'سرعت لحظه‌ای',
			'meta.totalUpload' => 'کل آپلود',
			'meta.totalDownload' => 'کل دانلود',
			'meta.activeConnections' => 'اتصال‌های فعال',
			'meta.openInFolder' => 'نمایش در پوشه',
			'meta.openProfilesDir' => 'باز کردن پوشه پروفایل‌ها',
			'meta.profilePatches' => 'بازنویسی پروفایل',
			'meta.nodeCount' => ({required Object p}) => '${p} گره',
			'meta.copyFilePath' => 'کپی مسیر فایل',
			'meta.duplicateProfile' => 'ایجاد رونوشت',
			'meta.useThisProfile' => 'استفاده از این پروفایل',
			'meta.websiteTest' => 'تست وب‌سایت',
			'meta.testAll' => 'تست همه',
			'meta.addTestWebsite' => 'افزودن وب‌سایت تست',
			'meta.websiteName' => 'نام وب‌سایت',
			'meta.websiteUrl' => 'URL تست',
			'meta.websiteNameHint' => 'نام وب‌سایت (مانند Cloudflare)',
			'meta.websiteInputEmpty' => 'لطفاً نام وب‌سایت و URL را وارد کنید',
			'meta.autoRefresh' => 'به‌روزرسانی خودکار',
			'meta.currentProfile' => 'پروفایل فعلی',
			'meta.quickActions' => 'ابزارهای سریع',
			'meta.fastest' => 'سریع‌ترین',
			'meta.hideTimeout' => 'پنهان‌سازی مهلت‌های تمام شده',
			'meta.filteredTimeout' => 'مهلت‌های تمام شده فیلتر شدند',
			'meta.tunDeviceCreateFailed' => 'ایجاد آداپتور شبکه مجازی TUN انجام نشد',
			'meta.test' => 'تست',
			'meta.addWebsite' => 'افزودن وب‌سایت',
			'meta.maxWebsitesReached' => 'حداکثر ۶ وب‌سایت آزمایشی قابل افزودن است',
			'meta.sideBySideLayout' => 'طرح‌بندی موازی',
			'meta.sideBySideLayoutTips' => 'نمایش کارت‌ها و اشتراک‌ها در کنار هم در صفحه‌های عریض',
			'meta.uiAnimations' => 'انیمیشن‌های رابط کاربری',
			'meta.uiAnimationsTips' => 'فعال‌سازی انتقال‌های روان هنگام جابجایی صفحات، نشانگرهای وضعیت و جمع‌شدن کارت‌ها',
			'meta.homeCardsManage' => 'مدیریت کارت‌های صفحه اصلی',
			'meta.homeCardsManageTips' => 'سفارشی‌سازی نمایش کارت‌ها در صفحه اصلی',
			'meta.cardTrafficChart' => 'نمودار ترافیک',
			'meta.cardWebsiteTest' => 'تست تأخیر وب‌سایت‌ها',
			'meta.cardIpInfo' => 'اطلاعات IP و خروجی',
			'meta.cardSubscription' => 'اشتراک و سهمیه',
			'meta.cardQuickActions' => 'ابزارهای سریع',
			'meta.resetDefaultCards' => 'بازنشانی پیش‌فرض',
			'meta.collapseAllCards' => 'بستن همه',
			'meta.expandAllCards' => 'باز کردن همه',
			'meta.sectionGeneral' => 'عمومی و هسته',
			'meta.sectionRoutingTools' => 'مسیریابی، زنجیره و عیب‌یابی',
			'meta.sectionData' => 'داده‌ها و همگام‌سازی',
			'meta.sectionSupport' => 'راهنما و درباره ما',
			'meta.sectionAppearance' => 'ظاهر و رفتار',
			'meta.sectionNetworkSub' => 'تست سرعت و درخواست‌ها',
			'meta.sectionDesktop' => 'یکپارچه‌سازی دسکتاپ (اجرای خودکار، سینی و پروکسی)',
			'meta.sectionMobile' => 'اجرای پس‌زمینه و مجوزهای موبایل',
			'meta.sectionLaunchConnect' => 'شروع و اتصال',
			'meta.sectionUpdates' => 'به‌روزرسانی‌ها',
			'meta.sectionReset' => 'بازنشانی',
			'meta.sectionCoreBasic' => 'پورت‌ها و کنترل',
			'meta.sectionCoreRouting' => 'مسیریابی، TUN و دسترسی',
			'meta.sectionCoreRules' => 'قوانین و بازنویسی',
			'meta.sectionCoreProtocol' => 'انتقال و پروتکل‌ها',
			'meta.sectionCoreServices' => 'سرویس‌های هسته',
			'meta.batteryOptimization' => 'بهینه‌سازی باتری (اجرای پس‌زمینه)',
			'meta.batteryOptimizationExempted' => 'معاف شده',
			'meta.batteryOptimizationRestricted' => 'محدود شده (برای مجوز لمس کنید)',
			'meta.appPermissionsSettings' => 'مجوزهای سیستمی برنامه',
			'meta.previewFinalConfig' => 'پیش‌نمایش پیکربندی نهایی هسته',
			'meta.filterCategory' => ({required Object p}) => 'فیلتر ${p}',
			'meta.directModeBannerTip' => 'حالت اتصال مستقیم فعال است. تمام ترافیک بدون استفاده از گره‌های پروکسی مستقیماً متصل می‌شود.',
			'meta.iconUrlOptional' => 'آدرس آیکون (برای دریافت خودکار Favicon خالی بگذارید)',
			'meta.schemeConnectConfirm' => 'یک درخواست خارجی می‌خواهد به پروکسی متصل شود. اجازه می‌دهید؟',
			'meta.schemeDisconnectConfirm' => 'یک درخواست خارجی می‌خواهد اتصال پروکسی را قطع کند. اجازه می‌دهید؟',
			'meta.schemeReconnectConfirm' => 'یک درخواست خارجی می‌خواهد دوباره به پروکسی متصل شود. اجازه می‌دهید؟',
			'meta.tvModeTips' => 'بهینه‌شده برای تلویزیون اندروید و ریموت کنترل: پیمایش روان با دکمه‌های جهت‌نما، پنجره ورودی متن و کادر تمرکز واضح',
			'meta.tapQrToEnlarge' => 'برای بزرگ‌نمایی روی کد QR ضربه بزنید',
			'meta.keepVpnOnTaskRemoved' => 'حفظ اتصال هنگام حذف از وظایف پس‌زمینه',
			'meta.keepVpnOnTaskRemovedTips' => 'با بستن برنامه از فهرست اخیر، VPN قطع نمی‌شود؛ برای توقف از اعلان گزینه قطع را بزنید',
			'meta.tunMtuTips' => 'پیشنهادی 1280 تا 1500 (پیش‌فرض 1500) و پشتیبانی تا 9000؛ پس از تغییر TUN را دوباره متصل کنید',
			'meta.mergeProfiles' => 'ادغام اشتراک‌ها',
			'meta.mergeProfilesDesc' => 'ترکیب نودهای چند اشتراک در یک پروفایل یکپارچه با فیلتر بر اساس منبع',
			'meta.mergeProfilesBadge' => 'ادغامی',
			'meta.mergeSelectSources' => 'انتخاب اشتراک‌های مبدا (حداقل 2 مورد)',
			'meta.mergeMinTwoError' => 'لطفاً حداقل 2 پروفایل مبدا انتخاب کنید',
			'meta.mergeRuleSource' => 'منبع قوانین مسیریابی',
			'meta.mergeRuleDefault' => 'قوانین پیش‌فرض داخلی',
			'meta.loadBalanceStrategy' => 'استراتژی توزیع بار',
			'meta.loadBalanceRoundRobin' => 'گردشی (round-robin)',
			'meta.loadBalanceConsistentHash' => 'هش پایدار (consistent-hashing)',
			'meta.loadBalanceRoundRobinTip' => 'توزیع نوبتی درخواست‌ها بین نودهای سالم به‌جای ثابت نگه‌داشتن مقصد روی یک نود',
			'meta.allSources' => 'همه منابع',
			'permission.camera' => 'دوربین',
			'permission.screen' => 'ضبط صفحه',
			'permission.appQuery' => 'دریافت فهرست برنامه‌ها',
			'permission.request' => ({required Object p}) => 'مجوزهای [${p}] را فعال کنید',
			'permission.requestNeed' => ({required Object p}) => 'لطفاً مجوز [${p}] را فعال کنید',
			'tls.insecure' => 'رد شدن از تأیید گواهی',
			'tls.certificate' => 'گواهی',
			'tls.privateKey' => 'کلید خصوصی',
			'tls.customTrustCert' => 'گواهی های سفارشی',
			'tun.stack' => 'پشته شبکه',
			'tun.stackGvisor' => 'gVisor',
			'tun.stackGvisorDesc' => 'پشته شبکه فضای کاربر، پایداری و سازگاری بالا',
			'tun.stackSystem' => 'System',
			'tun.stackSystemDesc' => 'پشته شبکه بومی سیستم‌عامل، عملکرد بالا وابسته به سیستم',
			'tun.stackMixed' => 'Mixed',
			'tun.stackMixedDesc' => 'حالت پشته شبکه ترکیبی، تعادل میان عملکرد و سازگاری',
			'tun.stackMips' => 'MIPS (Mihomo IP Stack)',
			'tun.stackMipsDesc' => 'پشته IP با عملکرد بالا ساخته Mihomo با توان بالا و تاخیر کم',
			'tun.inet4Address' => 'محدوده آدرس IPv4',
			'tun.inet6Address' => 'محدوده آدرس IPv6',
			'tun.dnsHijack' => 'ربودن DNS',
			'tun.strictRoute' => 'مسیریابی دقیق',
			'tun.tunDefaultRoute' => 'مسیر پیش‌فرض',
			'tun.icmpForward' => 'ارسال ICMP',
			'tun.allowBypass' => 'به برنامه‌ها اجازه دهید VPN را دور بزنند',
			'tun.appendHttpProxy' => 'پیوست دادن پروکسی HTTP به وی‌پی‌ان',
			'tun.bypassHttpProxyDomain' => 'دامنه ها مجاز به دور زدن پروکسی HTTP هستند',
			'dns.listen' => 'آدرس گوش دادن',
			'dns.fakeIp' => 'fake-ip',
			'dns.fallback' => 'Fallback',
			'dns.preferH3' => 'اولویت DoH H3',
			'dns.useHosts' => 'استفاده از هاست ها',
			'dns.useSystemHosts' => 'استفاده از هاست های سیستم',
			'dns.enhancedMode' => 'حالت پیشرفته',
			'dns.fakeIPFilterMode' => 'حالت فیلتر ${_root.dns.fakeIp}',
			'dns.fakeIPFilter' => 'فیلتر ${_root.dns.fakeIp}',
			'dns.respectRules' => 'رعایت قوانین',
			'dns.nameServer' => 'سرور DNS',
			'dns.defaultNameServer' => '${_root.meta.byDefault} ${_root.dns.nameServer}',
			'dns.proxyNameServer' => '${_root.meta.proxy} ${_root.dns.nameServer}',
			'dns.directNameServer' => '${_root.meta.direct} ${_root.dns.nameServer}',
			'dns.fallbackNameServer' => '${_root.dns.fallback} ${_root.dns.nameServer}',
			'dns.fallbackGeoIp' => '${_root.dns.fallback} GeoIp',
			'dns.fallbackGeoIpCode' => '${_root.dns.fallback} GeoIpCode',
			'dns.flushCache' => 'پاک کردن حافظه پنهان DNS',
			'dns.flushCacheSuccess' => 'حافظه پنهان DNS و Fake-IP با موفقیت پاک شد',
			'dns.presets' => 'پیش‌تنظیم‌های سریع DNS',
			'dns.presetSpeed' => 'دو پشته پرسرعت',
			'dns.presetSpeedDesc' => 'AliDNS DoH3 + DNSPod DoH: اتصال داخلی فوری و مسیریابی هوشمند',
			'dns.presetSecure' => 'ضد آلودگی و حفظ حریم خصوصی',
			'dns.presetSecureDesc' => 'Cloudflare DoH3 + Google DoH: جلوگیری از سرقت و سانسور',
			'dns.presetAdGuard' => 'مسدودسازی تبلیغات با AdGuard',
			'dns.presetAdGuardDesc' => 'AdGuard DoQ + AliDNS DoH: فیلتر درخواست‌ها و حفاظت از حریم خصوصی',
			'dns.overwriteDesc' => 'بازنویسی تنظیمات DNS از پروفایل‌های اشتراک',
			'dns.enableDesc' => 'فعال‌سازی تحلیل‌کننده DNS سفارشی',
			'dns.resetFakeIpFilter' => 'بازیابی پیش‌فرض‌ها',
			'dns.resetFakeIpFilterConfirm' => 'آیا مطمئن هستید که می‌خواهید لیست فیلتر Fake-IP پیشنهادی را بازیابی کنید؟',
			'dns.dnsTester' => 'تشخیص زنده DNS',
			'dns.testQuery' => 'آزمایش',
			'dns.fakeIpDetected' => 'Fake-IP منطبق شد',
			'dns.realIpDetected' => 'IP عمومی واقعی',
			'dns.addServer' => 'افزودن سرور DNS',
			'dns.geoAssetsTitle' => 'پایگاه‌های داده آفلاین GEO',
			'dns.geoAssetsDesc' => 'مدیریت قوانین دامنه GeoSite، پایگاه‌های داده GeoIP و ASN',
			'dns.cdnSource' => 'آینه CDN دانلود',
			'dns.updateAll' => 'به‌روزرسانی همه',
			'dns.updateSuccess' => 'به‌روزرسانی با موفقیت انجام شد',
			'dns.updateFailed' => 'به‌روزرسانی ناموفق بود',
			'dns.addPresetServer' => 'افزودن DNS پیش‌فرض',
			'dns.manageFakeIpFilter' => ({required Object p}) => 'مدیریت فهرست فیلترها (${p})',
			'dns.fakeIpFilterDesc' => ({required Object p}) => '${p} قانون دامنه برای جلوگیری از مشکلات انزوای شبکه، تفکیک Fake-IP را دور می‌زنند.',
			'dns.geoInstalled' => 'نصب شده',
			'dns.geoNotInstalled' => 'نصب نشده',
			'dns.geoNeverUpdated' => 'هرگز',
			'dns.geoDownloading' => 'در حال دانلود...',
			'dns.geoIntervalHours' => ({required Object p}) => '${p} ساعت',
			'dns.geoIntervalDays' => ({required Object p}) => '${p} روز',
			'dns.cdnJsdelivrName' => 'شبکه جهانی jsDelivr (پیشنهادی)',
			'dns.cdnJsdelivrDesc' => 'شتاب‌دهی با گره‌های Cloudflare، مناسب برای دانلود مستقیم',
			'dns.cdnFastgitName' => 'آینه پرسرعت GitHub (اتصال مستقیم)',
			'dns.cdnFastgitDesc' => 'آینه پروکسی معکوس برای انتشارهای GitHub بدون نیاز به پروکسی',
			'dns.cdnGithubName' => 'منبع رسمی GitHub (MetaCubeX)',
			'dns.cdnGithubDesc' => 'مخزن رسمی انتشارهای MetaCubeX',
			'dns.assetGeositeName' => 'پایگاه داده مسیریابی دامنه GeoSite',
			'dns.assetGeositeDesc' => 'دسته‌بندی دامنه‌ها برای مسیریابی دقیق قوانین GEOSITE',
			'dns.assetGeoipName' => 'پایگاه داده مسیریابی GeoIP',
			'dns.assetGeoipDesc' => 'داده‌های زیرشبکه IP جهانی برای تطبیق قوانین GEOIP',
			'dns.assetCountryName' => 'پایگاه داده کشورها GeoLite2 (MMDB)',
			'dns.assetCountryDesc' => 'پایگاه داده ضروری MaxMind برای استعلام سریع کشور IP و محافظت DNS هسته',
			'dns.assetAsnName' => 'پایگاه داده سیستم‌های مستقل GeoLite2 ASN',
			'dns.assetAsnDesc' => 'شناسایی اپراتور و شماره سیستم مستقل IP مقصد (پشتیبانی از قوانین IP-ASN)',
			'sniffer.overrideDest' => 'پوشش',
			'profilePatchMode.currentSelected' => 'فعلی انتخاب شده',
			'profilePatchMode.overwrite' => 'Overwrite داخلی',
			'profilePatchMode.noOverwrite' => 'داخلی - رونویسی نشده است',
			'protocolSniff' => 'تشخیص پروتکل',
			'protocolSniffOverrideDestination' => 'نام دامنه شناسایی شده آدرس هدف اتصال را پوشش می دهد',
			'edgeRuntimeNotInstalled' => 'زمان اجرا Edge WebView2 روی دستگاه فعلی نصب نشده است و صفحه قابل نمایش نیست لطفاً زمان اجرا Edge WebView2 (x64) را بارگیری و نصب کنید، برنامه را مجدداً راه اندازی کنید و دوباره امتحان کنید.',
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
			'hotkeys.title' => 'تنظیمات کلیدهای میانبر',
			'hotkeys.enableGlobal' => 'فعال‌سازی کلیدهای میانبر سراسری',
			'hotkeys.enableGlobalTip' => 'پاسخ به کلیدهای میانبر حتی در پس‌زمینه',
			'hotkeys.shortcutsList' => 'فهرست کلیدهای میانبر',
			'hotkeys.shortcutsDesc' => 'پیکربندی میانبرهای سراسری در سطح سیستم',
			'hotkeys.toggleWindow' => 'نمایش / پنهان کردن پنجره اصلی',
			'hotkeys.toggleWindowTip' => 'تغییر سریع بین دسکتاپ و سینی سیستم',
			'hotkeys.toggleProxy' => 'اتصال / قطع اتصال پروکسی',
			'hotkeys.toggleProxyTip' => 'تغییر وضعیت اتصال پروکسی با یک کلید',
			'hotkeys.toggleSystemProxy' => 'روشن / خاموش کردن پروکسی سیستم',
			'hotkeys.toggleSystemProxyTip' => 'تغییر سریع تنظیمات پروکسی شبکه سیستم',
			'hotkeys.cycleMode' => 'تغییر دوره‌ای حالت مسیریابی',
			'hotkeys.cycleModeTip' => 'به ترتیب: قوانین ➔ سراسری ➔ مستقیم',
			'hotkeys.resetDefault' => 'بازنشانی به پیش‌فرض',
			'hotkeys.toggleTun' => 'تغییر وضعیت حالت TUN',
			'hotkeys.toggleTunTip' => 'روشن یا خاموش کردن سریع رابط مجازی TUN',
			'hotkeys.pressShortcut' => 'کلید میانبر را بزنید…',
			'hotkeys.recordHint' => 'برای ثبت کلیک کنید (Esc لغو، Backspace پاک‌سازی)',
			'hotkeys.unbound' => 'تنظیم نشده',
			'hotkeys.conflictTip' => ({required Object action}) => 'تداخل با «${action}»',
			'hotkeys.modifierRequired' => 'حداقل یک کلید ترکیبی (Ctrl / Alt / Shift / ⌘) وارد کنید',
			'hotkeys.registerFailed' => 'ثبت ناموفق بود (ممکن است اشغال باشد)',
			'hotkeys.clearShortcut' => 'پاک کردن میانبر',
			'chain_proxy.title' => 'پروکسی زنجیره‌ای',
			'chain_proxy.desc' => 'متصل کردن دو گره به صورت متوالی (گره ورودی ➔ گره خروجی) برای دسترسی به تاخیر کم و رفع مسدودیت محتوا.',
			'chain_proxy.add' => 'افزودن پروکسی زنجیره‌ای',
			'chain_proxy.edit' => 'ویرایش پروکسی زنجیره‌ای',
			'chain_proxy.delete' => 'حذف',
			'chain_proxy.delete_confirm' => 'آیا از حذف این پروکسی زنجیره‌ای اطمینان دارید؟',
			'chain_proxy.name' => 'نام پروکسی زنجیره‌ای',
			'chain_proxy.name_hint' => 'مثال: ترانزیت هنگ‌کنگ ➔ مسکونی آمریکا',
			'chain_proxy.hop1' => 'گام ۱: گره ترانزیت (ورودی)',
			'chain_proxy.hop1_select_title' => 'انتخاب گره گام اول (ورودی)',
			'chain_proxy.hop1_placeholder' => 'گره گام اول',
			'chain_proxy.hop2' => 'گام ۲: گره خروجی',
			'chain_proxy.hop2_select_title' => 'انتخاب گره گام دوم (خروجی)',
			'chain_proxy.hop2_placeholder' => 'گره گام دوم',
			'chain_proxy.select_node' => 'برای انتخاب گره لمس کنید',
			'chain_proxy.preview' => 'پیش‌نمایش توپولوژی',
			'chain_proxy.local_device' => 'دستگاه من',
			'chain_proxy.internet' => 'اینترنت',
			'chain_proxy.save_success' => 'پروکسی زنجیره‌ای با موفقیت ذخیره شد',
			'chain_proxy.empty_tip' => 'هنوز پروکسی زنجیره‌ای وجود ندارد. برای افزودن دکمه زیر را بزنید.',
			'chain_proxy.test_latency' => 'تست پینگ',
			'chain_proxy.node_missing_warning' => 'برخی از گره‌ها در پروفایل فعلی یافت نشدند. لطفاً بررسی کنید.',
			'chain_proxy.name_empty_warning' => 'لطفاً نام پروکسی زنجیره‌ای را وارد کنید',
			'chain_proxy.hop1_empty_warning' => 'لطفاً گره اول (ورودی) را انتخاب کنید',
			'chain_proxy.hop2_empty_warning' => 'لطفاً گره دوم (خروجی) را انتخاب کنید',
			'chain_proxy.hop_same_warning' => 'گره اول و دوم نمی‌توانند یکسان باشند',
			'chain_proxy.active_count' => ({required Object active, required Object total}) => '${active} / ${total} فعال',
			'chain_proxy.hop_count_badge' => ({required Object count}) => '${count} گام',
			'chain_proxy.hop_entry' => 'گام ۱: رله ورودی',
			'chain_proxy.hop_transit' => ({required Object index}) => 'گام ${index}: میانی',
			'chain_proxy.hop_exit' => ({required Object index}) => 'گام ${index}: گره خروجی',
			'chain_proxy.add_transit_hop' => 'افزودن گام میانی',
			'chain_proxy.swap_hops' => 'جابه‌جایی گام‌های مجاور',
			'chain_proxy.remove_hop' => 'حذف گام',
			'chain_proxy.reset_name' => 'نام‌گذاری خودکار از گام‌ها',
			'chain_proxy.use_now' => 'استفاده فوری',
			'chain_proxy.switched_to_chain' => ({required Object group, required Object name}) => '«${group}» به «${name}» تغییر یافت',
			'chain_proxy.enable_before_use' => 'لطفاً ابتدا این پروکسی زنجیره‌ای را فعال کنید',
			'chain_proxy.enable_before_test' => 'لطفاً پیش از تست تأخیر، این پروکسی زنجیره‌ای را فعال کنید',
			'chain_proxy.hop_duplicate_warning' => 'امکان انتخاب گره‌های تکراری در یک زنجیره وجود ندارد',
			'chain_proxy.hop_group_not_exit_warning' => 'گام‌های میانی و خروجی باید گره واقعی باشند نه گروه سیاست',
			'chain_proxy.picker_entry_hint' => 'گام ورودی از گره‌ها و گروه‌های سیاست پشتیبانی می‌کند',
			'chain_proxy.picker_node_only_hint' => 'گام‌های میانی و خروجی فقط از گره‌های واقعی پشتیبانی می‌کنند',
			'chain_proxy.hops_label' => 'ترتیب گام‌ها (بکشید یا جابه‌جا کنید)',
			'chain_proxy.all_nodes' => 'همه',
			'widget.statusTitle' => 'وضعیت سرور',
			'widget.statusDesc' => 'مشاهده وضعیت اتصال VPN، پینگ سرور و اتصال با یک لمس',
			'widget.trafficTitle' => 'ترافیک لحظه‌ای',
			'widget.trafficDesc' => 'بررسی سرعت آپلود و دانلود، مصرف نشست و حجم باقی‌مانده',
			'widget.quickSwitchTitle' => 'تغییر سریع',
			'widget.quickSwitchDesc' => 'تغییر سریع سرورها، حالت مسیریابی و اشتراک از صفحه اصلی',
			'widget.upload' => 'آپلود',
			'widget.download' => 'دانلود',
			'widget.sessionTotal' => 'ترافیک نشست',
			'widget.quota' => 'حجم اشتراک',
			'widget.remaining' => 'باقی‌مانده',
			'widget.noProfile' => 'بدون اشتراک',
			'widget.noNodes' => 'بدون سرور',
			'widget.tapToConnect' => 'لمس برای اتصال',
			'widget.tapToDisconnect' => 'لمس برای قطع',
			'widget.modeRule' => 'قانون',
			'widget.modeGlobal' => 'سراسری',
			'widget.modeDirect' => 'مستقیم',
			'widget.refresh' => 'بروزرسانی',
			'widget.switchNode' => 'تغییر سرور',
			'widget.switchProfile' => 'تغییر اشتراک',
			_ => null,
		};
	}
}
