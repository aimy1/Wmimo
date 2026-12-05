package com.wmimo.app

import android.Manifest
import android.app.LocaleManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.LocaleList
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.wmimo.app/native_helper"
    private val WIDGET_CHANNEL = "com.wmimo.app/widget"
    private val VPN_REQUEST_CODE = 1001
    private val NOTIF_REQUEST_CODE = 1002
    private val APP_LIST_REQUEST_CODE = 1003

    private var pendingVpnResult: MethodChannel.Result? = null
    private var pendingNotifResult: MethodChannel.Result? = null
    private var pendingAppListResult: MethodChannel.Result? = null
    private var widgetMethodChannel: MethodChannel? = null
    private var pendingWidgetUri: String? = null
    private var widgetSyncReceiverRegistered = false

    private val widgetSyncReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action != WmimoWidgetUpdater.ACTION_NATIVE_WIDGET_SYNC) return
            val payload = mutableMapOf<String, Any>()
            intent.getStringExtra("mode")?.let { payload["mode"] = it }
            intent.getStringExtra("currentNode")?.let { payload["currentNode"] = it }
            if (intent.hasExtra("vpnStopped")) {
                payload["vpnStopped"] = intent.getBooleanExtra("vpnStopped", false)
            }
            if (intent.hasExtra("vpnStarted")) {
                payload["vpnStarted"] = intent.getBooleanExtra("vpnStarted", false)
            }
            if (payload.isNotEmpty()) {
                runOnUiThread {
                    try {
                        widgetMethodChannel?.invokeMethod("onNativeStateChanged", payload)
                    } catch (_: Throwable) {}
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        captureWidgetIntent(intent, dispatchImmediately = false)
        registerWidgetSyncReceiver()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureWidgetIntent(intent, dispatchImmediately = true)
    }

    private fun captureWidgetIntent(intent: Intent?, dispatchImmediately: Boolean) {
        val dataUri = intent?.data ?: return
        if (dataUri.scheme == "wmimo" && dataUri.host == "widget") {
            val uriStr = dataUri.toString()
            if (dispatchImmediately && widgetMethodChannel != null) {
                try {
                    widgetMethodChannel?.invokeMethod("onWidgetAction", mapOf("uri" to uriStr))
                    return
                } catch (_: Throwable) {}
            }
            pendingWidgetUri = uriStr
        }
    }

    private fun registerWidgetSyncReceiver() {
        if (widgetSyncReceiverRegistered) return
        try {
            val filter = IntentFilter(WmimoWidgetUpdater.ACTION_NATIVE_WIDGET_SYNC)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(widgetSyncReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
            } else {
                registerReceiver(widgetSyncReceiver, filter)
            }
            widgetSyncReceiverRegistered = true
        } catch (_: Throwable) {}
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getNativeLibraryDir" -> {
                    result.success(applicationInfo.nativeLibraryDir)
                }
                "isAndroidTv" -> {
                    val uiModeManager = getSystemService(Context.UI_MODE_SERVICE) as? android.app.UiModeManager
                    val isTvUi = uiModeManager?.currentModeType == android.content.res.Configuration.UI_MODE_TYPE_TELEVISION
                    val hasLeanback = packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK)
                    val noTouch = !packageManager.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN)
                    result.success(isTvUi || hasLeanback || noTouch)
                }
                "getNativeLibraryPath" -> {
                    val libName = call.argument<String>("libName") ?: "libwmimoService.so"
                    val file = File(applicationInfo.nativeLibraryDir, libName)
                    if (file.exists()) {
                        result.success(file.absolutePath)
                    } else {
                        val dir = File(applicationInfo.nativeLibraryDir)
                        val files = dir.listFiles { _, name -> name.endsWith(".so") }
                        val found = files?.firstOrNull { it.name.contains("wmimo") || it.name.contains("clash") || it.name.contains("mihomo") }
                        result.success(found?.absolutePath ?: file.absolutePath)
                    }
                }
                "openAppSettings" -> {
                    var opened = false
                    // 1. First attempt: MIUI / HyperOS PermissionsEditorActivity (where "获取应用列表" resides)
                    try {
                        val miuiIntent = Intent("miui.intent.action.APP_PERM_EDITOR").apply {
                            setClassName("com.miui.securitycenter", "com.miui.permcenter.permissions.PermissionsEditorActivity")
                            putExtra("extra_pkgname", packageName)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(miuiIntent)
                        opened = true
                    } catch (_: Throwable) {
                        try {
                            val miuiIntent2 = Intent("miui.intent.action.APP_PERM_EDITOR").apply {
                                setClassName("com.miui.securitycenter", "com.miui.permcenter.permissions.AppPermissionsEditorActivity")
                                putExtra("extra_pkgname", packageName)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(miuiIntent2)
                            opened = true
                        } catch (_: Throwable) {
                            try {
                                val miuiIntent3 = Intent("miui.intent.action.APP_PERM_EDITOR").apply {
                                    putExtra("extra_pkgname", packageName)
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(miuiIntent3)
                                opened = true
                            } catch (_: Throwable) {}
                        }
                    }

                    // 2. Fallback: Standard Android Application Details Settings
                    if (!opened) {
                        try {
                            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.fromParts("package", packageName, null)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            opened = true
                        } catch (_: Throwable) {
                            try {
                                val fallbackIntent = Intent(Settings.ACTION_SETTINGS).apply {
                                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                }
                                startActivity(fallbackIntent)
                                opened = true
                            } catch (_: Throwable) {}
                        }
                    }
                    result.success(opened)
                }
                "hasAppListPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        try {
                            val permInfo = try {
                                packageManager.getPermissionInfo("com.android.permission.GET_INSTALLED_APPS", 0)
                            } catch (_: Throwable) {
                                null
                            }
                            if (permInfo == null) {
                                result.success(true)
                            } else {
                                val granted = ContextCompat.checkSelfPermission(
                                    this,
                                    "com.android.permission.GET_INSTALLED_APPS"
                                ) == PackageManager.PERMISSION_GRANTED
                                result.success(granted)
                            }
                        } catch (_: Throwable) {
                            result.success(true)
                        }
                    } else {
                        result.success(true)
                    }
                }
                "requestAppListPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        try {
                            val permInfo = try {
                                packageManager.getPermissionInfo("com.android.permission.GET_INSTALLED_APPS", 0)
                            } catch (_: Throwable) {
                                null
                            }

                            if (permInfo != null) {
                                pendingAppListResult = result
                                ActivityCompat.requestPermissions(
                                    this,
                                    arrayOf("com.android.permission.GET_INSTALLED_APPS"),
                                    APP_LIST_REQUEST_CODE
                                )
                                // Safety watchdog: release within 2.5s if OS suppresses dialog
                                Handler(Looper.getMainLooper()).postDelayed({
                                    if (pendingAppListResult != null) {
                                        try {
                                            pendingAppListResult?.success(false)
                                        } catch (_: Throwable) {}
                                        pendingAppListResult = null
                                    }
                                }, 2500)
                            } else {
                                result.success(false)
                            }
                        } catch (_: Throwable) {
                            result.success(false)
                        }
                    } else {
                        result.success(true)
                    }
                }
                "getInstalledAppList" -> {
                    val mainHandler = Handler(Looper.getMainLooper())
                    val pm = packageManager
                    val responded = java.util.concurrent.atomic.AtomicBoolean(false)

                    val watchdog = Runnable {
                        if (responded.compareAndSet(false, true)) {
                            try {
                                result.success(emptyList<Map<String, Any>>())
                            } catch (_: Throwable) {}
                        }
                    }
                    mainHandler.postDelayed(watchdog, 4500)

                    Thread {
                        val list = ArrayList<Map<String, Any>>()
                        val seenPackages = HashSet<String>()
                        try {
                            // Method 1: Direct getInstalledApplications (fastest, 1 IPC call)
                            var allApps: List<ApplicationInfo> = try {
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                    pm.getInstalledApplications(PackageManager.ApplicationInfoFlags.of(0))
                                } else {
                                    @Suppress("DEPRECATION")
                                    pm.getInstalledApplications(0)
                                }
                            } catch (_: Throwable) {
                                emptyList()
                            }

                            if (allApps.isEmpty()) {
                                try {
                                    allApps = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                        pm.getInstalledApplications(PackageManager.ApplicationInfoFlags.of(PackageManager.MATCH_ALL.toLong()))
                                    } else {
                                        @Suppress("DEPRECATION")
                                        pm.getInstalledApplications(PackageManager.MATCH_ALL)
                                    }
                                } catch (_: Throwable) {}
                            }

                            for (app in allApps) {
                                val pkg = app.packageName ?: continue
                                if (pkg == packageName || seenPackages.contains(pkg)) continue
                                seenPackages.add(pkg)

                                val isSystem = (app.flags and ApplicationInfo.FLAG_SYSTEM) != 0
                                val label = try {
                                    app.loadLabel(pm).toString()
                                } catch (_: Throwable) {
                                    app.nonLocalizedLabel?.toString() ?: pkg
                                }

                                list.add(mapOf(
                                    "packageName" to pkg,
                                    "name" to label,
                                    "isSystem" to isSystem,
                                    "flags" to app.flags
                                ))
                            }

                            // Method 2: Always merge launcher activities so OEM-restricted Method 1 still surfaces user apps
                            try {
                                val launcherIntent = Intent(Intent.ACTION_MAIN).apply {
                                    addCategory(Intent.CATEGORY_LAUNCHER)
                                }
                                var launcherApps: List<ResolveInfo> = try {
                                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                        pm.queryIntentActivities(launcherIntent, PackageManager.ResolveInfoFlags.of(0))
                                    } else {
                                        @Suppress("DEPRECATION")
                                        pm.queryIntentActivities(launcherIntent, 0)
                                    }
                                } catch (_: Throwable) {
                                    emptyList()
                                }

                                if (launcherApps.isEmpty()) {
                                    try {
                                        launcherApps = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                            pm.queryIntentActivities(launcherIntent, PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_ALL.toLong()))
                                        } else {
                                            @Suppress("DEPRECATION")
                                            pm.queryIntentActivities(launcherIntent, PackageManager.MATCH_ALL)
                                        }
                                    } catch (_: Throwable) {}
                                }

                                for (resolveInfo in launcherApps) {
                                    val actInfo = resolveInfo.activityInfo ?: continue
                                    val pkg = actInfo.packageName ?: continue
                                    if (pkg == packageName || seenPackages.contains(pkg)) continue
                                    seenPackages.add(pkg)

                                    val label = try {
                                        resolveInfo.loadLabel(pm)?.toString() ?: actInfo.loadLabel(pm)?.toString() ?: pkg
                                    } catch (_: Throwable) {
                                        pkg
                                    }
                                    val appFlags = actInfo.applicationInfo?.flags ?: 0
                                    val isSystem = (appFlags and ApplicationInfo.FLAG_SYSTEM) != 0

                                    list.add(mapOf(
                                        "packageName" to pkg,
                                        "name" to label,
                                        "isSystem" to isSystem,
                                        "flags" to appFlags
                                    ))
                                }
                            } catch (_: Throwable) {}

                            // Method 3: Fallback to getInstalledPackages if combined result is still tiny
                            if (list.size < 5) {
                                try {
                                    var packages: List<PackageInfo> = try {
                                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                            pm.getInstalledPackages(PackageManager.PackageInfoFlags.of(0))
                                        } else {
                                            @Suppress("DEPRECATION")
                                            pm.getInstalledPackages(0)
                                        }
                                    } catch (_: Throwable) {
                                        emptyList()
                                    }

                                    if (packages.isEmpty()) {
                                        try {
                                            packages = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                                pm.getInstalledPackages(PackageManager.PackageInfoFlags.of(PackageManager.MATCH_ALL.toLong()))
                                            } else {
                                                @Suppress("DEPRECATION")
                                                pm.getInstalledPackages(PackageManager.MATCH_ALL)
                                            }
                                        } catch (_: Throwable) {}
                                    }

                                    for (p in packages) {
                                        val pkg = p.packageName ?: continue
                                        if (pkg == packageName || seenPackages.contains(pkg)) continue
                                        seenPackages.add(pkg)

                                        val appInfo = p.applicationInfo
                                        val isSystem = if (appInfo != null) (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0 else false
                                        val appFlags = appInfo?.flags ?: (if (isSystem) 1 else 0)
                                        val label = try {
                                            appInfo?.loadLabel(pm)?.toString() ?: pkg
                                        } catch (_: Throwable) {
                                            appInfo?.nonLocalizedLabel?.toString() ?: pkg
                                        }

                                        list.add(mapOf(
                                            "packageName" to pkg,
                                            "name" to label,
                                            "isSystem" to isSystem,
                                            "flags" to appFlags
                                        ))
                                    }
                                } catch (_: Throwable) {}
                            }
                        } catch (_: Throwable) {}

                        mainHandler.removeCallbacks(watchdog)
                        if (responded.compareAndSet(false, true)) {
                            mainHandler.post {
                                try {
                                    result.success(list)
                                } catch (_: Throwable) {}
                            }
                        }
                    }.start()
                }
                "getAppIcon" -> {
                    val pkg = call.argument<String>("packageName")
                    if (pkg != null) {
                        Thread {
                            try {
                                val pm = packageManager
                                val iconDrawable = pm.getApplicationIcon(pkg)
                                val bitmap = if (iconDrawable is BitmapDrawable) {
                                    iconDrawable.bitmap
                                } else {
                                    val bmp = Bitmap.createBitmap(
                                        iconDrawable.intrinsicWidth.coerceAtLeast(1),
                                        iconDrawable.intrinsicHeight.coerceAtLeast(1),
                                        Bitmap.Config.ARGB_8888
                                    )
                                    val canvas = Canvas(bmp)
                                    iconDrawable.setBounds(0, 0, canvas.width, canvas.height)
                                    iconDrawable.draw(canvas)
                                    bmp
                                }
                                val stream = ByteArrayOutputStream()
                                bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                                val bytes = stream.toByteArray()
                                runOnUiThread {
                                    try {
                                        result.success(bytes)
                                    } catch (_: Throwable) {
                                        result.success(null)
                                    }
                                }
                            } catch (_: Throwable) {
                                runOnUiThread {
                                    try {
                                        result.success(null)
                                    } catch (_: Throwable) {}
                                }
                            }
                        }.start()
                    } else {
                        result.success(null)
                    }
                }
                "checkVpnPermission" -> {
                    val vpnIntent = VpnService.prepare(this)
                    result.success(vpnIntent == null)
                }
                "requestVpnPermission" -> {
                    val vpnIntent = VpnService.prepare(this)
                    if (vpnIntent != null) {
                        pendingVpnResult = result
                        startActivityForResult(vpnIntent, VPN_REQUEST_CODE)
                    } else {
                        result.success(true)
                    }
                }
                "checkNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.POST_NOTIFICATIONS
                        ) == PackageManager.PERMISSION_GRANTED
                        result.success(granted)
                    } else {
                        result.success(true)
                    }
                }
                "requestNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.POST_NOTIFICATIONS
                        ) == PackageManager.PERMISSION_GRANTED
                        if (!granted) {
                            pendingNotifResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                NOTIF_REQUEST_CODE
                            )
                        } else {
                            result.success(true)
                        }
                    } else {
                        result.success(true)
                    }
                }
                "checkIgnoreBatteryOptimizations" -> {
                    val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager
                    val isIgnoring = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && powerManager != null) {
                        powerManager.isIgnoringBatteryOptimizations(packageName)
                    } else {
                        true
                    }
                    result.success(isIgnoring)
                }
                "requestIgnoreBatteryOptimizations" -> {
                    val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && powerManager != null) {
                        if (!powerManager.isIgnoringBatteryOptimizations(packageName)) {
                            try {
                                val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                    data = Uri.parse("package:$packageName")
                                }
                                startActivity(intent)
                                result.success(true)
                            } catch (e: Exception) {
                                try {
                                    val fallbackIntent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                                    startActivity(fallbackIntent)
                                    result.success(true)
                                } catch (e2: Exception) {
                                    result.success(false)
                                }
                            }
                        } else {
                            result.success(true)
                        }
                    } else {
                        result.success(true)
                    }
                }
                "startVpnService" -> {
                    val mixedPort = call.argument<Int>("mixedPort") ?: 7890
                    val mtu = (call.argument<Int>("mtu") ?: 1500).coerceIn(1280, 9000)
                    val keepVpnOnTaskRemoved = call.argument<Boolean>("keepVpnOnTaskRemoved") ?: true
                    val content = call.argument<String>("notificationContent")
                    val disconnect = call.argument<String>("notificationDisconnect")
                    val perAppEnable = call.argument<Boolean>("perAppEnable") ?: false
                    val perAppWhitelist = call.argument<Boolean>("perAppWhitelist") ?: false
                    val perAppPackages = (call.argument<List<String>>("perAppPackages") ?: emptyList())
                        .map { it.trim() }
                        .filter { it.isNotEmpty() }
                        .distinct()

                    WmimoWidgetUpdater.saveVpnKeepAlive(this, keepVpnOnTaskRemoved)
                    val intent = Intent(this, WmimoVpnService::class.java).apply {
                        action = WmimoVpnService.ACTION_START
                        putExtra("mixedPort", mixedPort)
                        putExtra("mtu", mtu)
                        putExtra("keepVpnOnTaskRemoved", keepVpnOnTaskRemoved)
                        if (content != null) putExtra("notificationContent", content)
                        if (disconnect != null) putExtra("notificationDisconnect", disconnect)
                        putExtra("perAppEnable", perAppEnable)
                        putExtra("perAppWhitelist", perAppWhitelist)
                        putStringArrayListExtra("perAppPackages", ArrayList(perAppPackages))
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(true)
                }
                "updateNotification" -> {
                    val content = call.argument<String>("notificationContent")
                    val disconnect = call.argument<String>("notificationDisconnect")
                    val intent = Intent(this, WmimoVpnService::class.java).apply {
                        action = WmimoVpnService.ACTION_UPDATE
                        if (content != null) putExtra("notificationContent", content)
                        if (disconnect != null) putExtra("notificationDisconnect", disconnect)
                    }
                    if (WmimoVpnService.isServiceRunning) {
                        startService(intent)
                    }
                    result.success(true)
                }
                "updateVpnKeepAlive" -> {
                    val keepAlive = call.argument<Boolean>("keepVpnOnTaskRemoved") ?: true
                    WmimoWidgetUpdater.saveVpnKeepAlive(this, keepAlive)
                    if (WmimoVpnService.isServiceRunning) {
                        val intent = Intent(this, WmimoVpnService::class.java).apply {
                            action = WmimoVpnService.ACTION_UPDATE
                            putExtra("keepVpnOnTaskRemoved", keepAlive)
                        }
                        startService(intent)
                    }
                    result.success(true)
                }
                "setAppLocale" -> {
                    val tag = call.argument<String>("languageTag") ?: "zh-CN"
                    try {
                        val locale = Locale.forLanguageTag(tag)
                        Locale.setDefault(locale)
                        val config = resources.configuration
                        config.setLocale(locale)
                        resources.updateConfiguration(config, resources.displayMetrics)
                        applicationContext.resources.updateConfiguration(config, applicationContext.resources.displayMetrics)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            val localeManager = getSystemService(LocaleManager::class.java)
                            localeManager?.applicationLocales = LocaleList.forLanguageTags(tag)
                        }
                    } catch (_: Exception) {}
                    result.success(true)
                }
                "stopVpnService" -> {
                    WmimoVpnService.terminateActiveNativeCore()
                    WmimoWidgetUpdater.terminateOrphanedCoreIfNeeded(this)
                    val intent = Intent(this, WmimoVpnService::class.java).apply {
                        action = WmimoVpnService.ACTION_STOP
                        putExtra("fromFlutter", true)
                    }
                    startService(intent)
                    result.success(true)
                }
                "getVpnStatus" -> {
                    val status = when {
                        WmimoVpnService.isServiceRunning -> "connected"
                        WmimoVpnService.isStarting -> "connecting"
                        else -> "disconnected"
                    }
                    result.success(status)
                }
                "setExcludeFromRecents" -> {
                    val enable = call.argument<Boolean>("enable") ?: false
                    try {
                        val am = getSystemService(Context.ACTIVITY_SERVICE) as? android.app.ActivityManager
                        am?.appTasks?.forEach { task ->
                            task.setExcludeFromRecents(enable)
                        }
                        result.success(null)
                    } catch (e: Throwable) {
                        result.success(e.message)
                    }
                }
                else -> result.notImplemented()
            }
        }

        val wChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
        widgetMethodChannel = wChannel
        wChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getWidgetToken" -> {
                    result.success(WmimoWidgetUpdater.getOrCreateToken(this))
                }
                "syncWidgetSnapshot" -> {
                    val snapshot = call.argument<String>("snapshot")
                    if (!snapshot.isNullOrEmpty()) {
                        WmimoWidgetUpdater.saveSnapshotAndRefresh(this, snapshot)
                    } else {
                        WmimoWidgetUpdater.refreshAllWidgets(this)
                    }
                    result.success(true)
                }
                "consumeNativeOverrides" -> {
                    result.success(WmimoWidgetUpdater.consumeNativeOverrides(this))
                }
                "getPendingWidgetAction" -> {
                    val uriStr = pendingWidgetUri
                    pendingWidgetUri = null
                    if (!uriStr.isNullOrEmpty()) {
                        result.success(mapOf("uri" to uriStr))
                    } else {
                        result.success(null)
                    }
                }
                "registerCorePid" -> {
                    val pid = call.argument<Int>("pid") ?: 0
                    WmimoWidgetUpdater.saveCorePid(this, pid)
                    result.success(true)
                }
                "saveNativeStartConfig" -> {
                    @Suppress("UNCHECKED_CAST")
                    val args = call.arguments as? Map<String, Any?>
                    if (args != null) {
                        WmimoWidgetUpdater.saveNativeStartConfig(this, args)
                        WmimoWidgetUpdater.refreshAllWidgets(this)
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == VPN_REQUEST_CODE) {
            val isGranted = (resultCode == RESULT_OK)
            if (isGranted) {
                WmimoWidgetUpdater.refreshAllWidgets(this)
            }
            pendingVpnResult?.success(isGranted)
            pendingVpnResult = null
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIF_REQUEST_CODE) {
            val isGranted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingNotifResult?.success(isGranted)
            pendingNotifResult = null
        } else if (requestCode == APP_LIST_REQUEST_CODE) {
            val isGranted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingAppListResult?.success(isGranted)
            pendingAppListResult = null
        }
    }

    override fun onDestroy() {
        if (isFinishing && !isChangingConfigurations &&
            (WmimoVpnService.isServiceRunning || WmimoVpnService.isStarting)
        ) {
            try {
                WmimoVpnService.terminateActiveNativeCore()
                WmimoWidgetUpdater.terminateOrphanedCoreIfNeeded(this)
                val stopIntent = Intent(this, WmimoVpnService::class.java).apply {
                    action = WmimoVpnService.ACTION_STOP
                    putExtra("fromFlutter", true)
                }
                startService(stopIntent)
            } catch (_: Throwable) {}
        }
        if (widgetSyncReceiverRegistered) {
            widgetSyncReceiverRegistered = false
            try {
                unregisterReceiver(widgetSyncReceiver)
            } catch (_: Throwable) {}
        }
        widgetMethodChannel = null
        pendingVpnResult = null
        pendingNotifResult = null
        pendingAppListResult = null
        super.onDestroy()
    }
}
