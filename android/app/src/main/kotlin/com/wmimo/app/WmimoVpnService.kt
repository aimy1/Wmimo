package com.wmimo.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.ProxyInfo
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import androidx.core.app.NotificationCompat
import org.json.JSONObject
import java.io.File
import java.net.InetSocketAddress
import java.net.Socket
import java.net.URLEncoder
import java.util.Locale
import java.util.concurrent.atomic.AtomicLong

class WmimoVpnService : VpnService() {
    private var vpnInterface: ParcelFileDescriptor? = null
    private var isRunning = false
    private var mixedPort = 7890
    private var vpnMtu = 1500
    private var keepVpnOnTaskRemoved = true
    private var perAppEnable = false
    private var perAppWhitelist = false
    private var perAppPackages: ArrayList<String> = ArrayList()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var consecutiveDeadChecks = 0

    private val coreWatchdogRunnable = object : Runnable {
        override fun run() {
            if (!isRunning) return
            Thread {
                val alive = isCorePortListening(mixedPort)
                mainHandler.post {
                    if (!isRunning) return@post
                    if (alive) {
                        consecutiveDeadChecks = 0
                        mainHandler.postDelayed(this, 2500L)
                    } else {
                        consecutiveDeadChecks++
                        if (consecutiveDeadChecks >= 2) {
                            stopVpn()
                        } else {
                            mainHandler.postDelayed(this, 1500L)
                        }
                    }
                }
            }.start()
        }
    }

    private fun isCorePortListening(port: Int): Boolean {
        if (port <= 0) return false
        return try {
            Socket().use { socket ->
                socket.connect(InetSocketAddress("127.0.0.1", port), 400)
                true
            }
        } catch (_: Throwable) {
            false
        }
    }

    private val startGeneration = AtomicLong(0L)

    companion object {
        const val ACTION_START = "com.wmimo.app.vpn.START"
        const val ACTION_START_SILENT = "com.wmimo.app.vpn.START_SILENT"
        const val ACTION_STARTING = "com.wmimo.app.vpn.STARTING"
        const val ACTION_STOP = "com.wmimo.app.vpn.STOP"
        const val ACTION_UPDATE = "com.wmimo.app.vpn.UPDATE"
        const val NOTIFICATION_CHANNEL_ID = "wmimo_vpn_channel"
        const val NOTIFICATION_ID = 10001
        @Volatile
        var isServiceRunning = false
            private set
        @Volatile
        var isStarting = false
            private set
        @Volatile
        private var activeNativeCoreProcess: Process? = null
        @Volatile
        var currentNotificationContent: String? = null
        @Volatile
        var currentNotificationDisconnect: String? = null

        fun resolveCoreExecutable(context: Context): File? {
            return try {
                val nativeDir = context.applicationInfo.nativeLibraryDir ?: return null
                val candidates = listOf(
                    "libwmimoService.so",
                    "libmihomo.so",
                    "libclash.so"
                )
                for (name in candidates) {
                    val f = File(nativeDir, name)
                    if (f.exists() && f.isFile) return f
                }
                val dir = File(nativeDir)
                dir.listFiles { _, name ->
                    name.endsWith(".so") && (
                        name.contains("wmimo", ignoreCase = true) ||
                            name.contains("clash", ignoreCase = true) ||
                            name.contains("mihomo", ignoreCase = true)
                        )
                }?.firstOrNull()
            } catch (_: Throwable) {
                null
            }
        }

        fun canStartSilently(context: Context): Boolean {
            return try {
                if (VpnService.prepare(context) != null) return false
                val cfg = WmimoWidgetUpdater.loadNativeStartConfig(context) ?: return false
                val core = resolveCoreExecutable(context) ?: return false
                File(cfg.configPath).exists() && core.exists()
            } catch (_: Throwable) {
                false
            }
        }

        fun startSilent(context: Context) {
            val intent = Intent(context, WmimoVpnService::class.java).apply {
                action = ACTION_START_SILENT
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun terminateActiveNativeCore(): Boolean {
            val proc = activeNativeCoreProcess ?: return false
            activeNativeCoreProcess = null
            var terminated = false
            try {
                if (proc.isAlive) {
                    terminated = true
                    proc.destroy()
                    if (proc.isAlive) {
                        proc.destroyForcibly()
                    }
                }
            } catch (_: Throwable) {}
            return terminated
        }
    }

    override fun onCreate() {
        super.onCreate()
        keepVpnOnTaskRemoved = WmimoWidgetUpdater.loadVpnKeepAlive(this)
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action ?: ACTION_START
        when (action) {
            ACTION_START -> {
                startGeneration.incrementAndGet()
                isStarting = false
                if (intent?.hasExtra("mixedPort") == true) {
                    mixedPort = intent.getIntExtra("mixedPort", 7890)
                }
                if (intent?.hasExtra("mtu") == true) {
                    vpnMtu = intent.getIntExtra("mtu", 1500).coerceIn(1280, 9000)
                }
                if (intent?.hasExtra("keepVpnOnTaskRemoved") == true) {
                    keepVpnOnTaskRemoved = intent.getBooleanExtra("keepVpnOnTaskRemoved", true)
                    WmimoWidgetUpdater.saveVpnKeepAlive(this, keepVpnOnTaskRemoved)
                } else {
                    keepVpnOnTaskRemoved = WmimoWidgetUpdater.loadVpnKeepAlive(this)
                }
                if (intent?.hasExtra("perAppEnable") == true) {
                    perAppEnable = intent.getBooleanExtra("perAppEnable", false)
                }
                if (intent?.hasExtra("perAppWhitelist") == true) {
                    perAppWhitelist = intent.getBooleanExtra("perAppWhitelist", false)
                }
                intent?.getStringArrayListExtra("perAppPackages")?.let {
                    perAppPackages = it
                }
                intent?.getStringExtra("notificationContent")?.let {
                    if (it.isNotEmpty()) currentNotificationContent = it
                }
                intent?.getStringExtra("notificationDisconnect")?.let {
                    if (it.isNotEmpty()) currentNotificationDisconnect = it
                }
                WmimoWidgetUpdater.clearVpnStoppedOverride(this)
                startVpn()
            }
            ACTION_START_SILENT -> {
                startForegroundCompat(createNotification(connecting = true))
                startSilentVpn()
            }
            ACTION_STOP -> {
                val fromFlutter = intent?.getBooleanExtra("fromFlutter", false) ?: false
                stopVpn(recordOverride = !fromFlutter)
            }
            ACTION_UPDATE -> {
                intent?.getStringExtra("notificationContent")?.let {
                    if (it.isNotEmpty()) currentNotificationContent = it
                }
                intent?.getStringExtra("notificationDisconnect")?.let {
                    if (it.isNotEmpty()) currentNotificationDisconnect = it
                }
                if (intent?.hasExtra("keepVpnOnTaskRemoved") == true) {
                    keepVpnOnTaskRemoved = intent.getBooleanExtra("keepVpnOnTaskRemoved", true)
                    WmimoWidgetUpdater.saveVpnKeepAlive(this, keepVpnOnTaskRemoved)
                }
                updateNotification()
            }
        }
        return START_NOT_STICKY
    }

    private fun startForegroundCompat(notification: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun updateNotification() {
        if (!isRunning) return
        val manager = getSystemService(NotificationManager::class.java)
        manager?.notify(NOTIFICATION_ID, createNotification(connecting = false))
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIFICATION_CHANNEL_ID,
                "Wmimo VPN Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Wmimo VPN foreground service notification"
                setShowBadge(false)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(channel)
        }
    }

    private fun createNotification(connecting: Boolean = false): Notification {
        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
            ?: Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            launchIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val stopIntent = Intent(this, WmimoVpnService::class.java).apply {
            this.action = ACTION_STOP
        }
        val stopPendingIntent = PendingIntent.getService(
            this,
            1,
            stopIntent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val title = getString(R.string.app_name)
        val content = if (connecting) {
            getString(R.string.tile_connecting)
        } else {
            currentNotificationContent ?: getString(R.string.notif_vpn_connected)
        }
        val disconnect = currentNotificationDisconnect ?: getString(R.string.notif_action_disconnect)

        return NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(content)
            .setSmallIcon(R.drawable.ic_statusbar)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .addAction(0, disconnect, stopPendingIntent)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .build()
    }

    private fun startSilentVpn() {
        if (isRunning) {
            updateNotification()
            notifyTileStateChanged(true)
            return
        }
        if (isStarting) return
        isStarting = true
        val gen = startGeneration.incrementAndGet()

        WmimoWidgetUpdater.onVpnServiceTransitioning(this, true)
        try {
            val startingIntent = Intent(ACTION_STARTING).apply {
                setPackage(packageName)
            }
            sendBroadcast(startingIntent)
            TileService.requestTileUpdate(this)
        } catch (_: Throwable) {}

        Thread {
            try {
                val cfg = WmimoWidgetUpdater.loadNativeStartConfig(this)
                val coreExe = resolveCoreExecutable(this)
                if (VpnService.prepare(this@WmimoVpnService) != null || cfg == null || coreExe == null) {
                    mainHandler.post { failSilentStart("missing config or permission", gen) }
                    return@Thread
                }

                mixedPort = cfg.mixedPort
                vpnMtu = cfg.mtu.coerceIn(1280, 9000)
                keepVpnOnTaskRemoved = cfg.keepVpnOnTaskRemoved
                WmimoWidgetUpdater.saveVpnKeepAlive(this, keepVpnOnTaskRemoved)
                perAppEnable = cfg.perAppEnable
                perAppWhitelist = cfg.perAppWhitelist
                perAppPackages = ArrayList(cfg.perAppPackages)
                if (cfg.notificationContent.isNotEmpty()) {
                    currentNotificationContent = cfg.notificationContent
                }
                if (cfg.notificationDisconnect.isNotEmpty()) {
                    currentNotificationDisconnect = cfg.notificationDisconnect
                }

                val killedActive = terminateActiveNativeCore()
                val killedOrphan = WmimoWidgetUpdater.terminateOrphanedCoreIfNeeded(this)
                if (killedActive || killedOrphan) {
                    Thread.sleep(150L)
                }

                if (startGeneration.get() != gen || !isStarting) {
                    return@Thread
                }

                val effectiveWorkDir = if (cfg.workDir.isNotEmpty() && File(cfg.workDir).exists()) {
                    cfg.workDir
                } else {
                    File(cfg.configPath).parent ?: filesDir.absolutePath
                }

                val pb = ProcessBuilder(
                    coreExe.absolutePath,
                    "-d",
                    effectiveWorkDir,
                    "-f",
                    cfg.configPath
                )
                val workDirFile = File(effectiveWorkDir)
                if (workDirFile.exists()) {
                    pb.directory(workDirFile)
                }
                pb.redirectErrorStream(true)

                var redirected = false
                if (cfg.logPath.isNotEmpty()) {
                    try {
                        val logFile = File(cfg.logPath)
                        logFile.parentFile?.mkdirs()
                        pb.redirectOutput(ProcessBuilder.Redirect.to(logFile))
                        redirected = true
                    } catch (_: Throwable) {}
                }
                if (!redirected) {
                    try {
                        pb.redirectOutput(ProcessBuilder.Redirect.to(File("/dev/null")))
                        redirected = true
                    } catch (_: Throwable) {}
                }

                val proc = pb.start()
                activeNativeCoreProcess = proc

                if (!redirected) {
                    Thread {
                        try {
                            val buf = ByteArray(4096)
                            val input = proc.inputStream
                            while (input.read(buf) != -1) {}
                        } catch (_: Throwable) {}
                    }.apply {
                        isDaemon = true
                        start()
                    }
                }

                val pid = extractProcessPid(proc)
                if (pid > 0) {
                    WmimoWidgetUpdater.saveCorePid(this, pid)
                }

                val versionUrl = "http://127.0.0.1:${cfg.controlPort}/version"
                var ready = false
                val deadlineMs = System.currentTimeMillis() + 15000L
                while (System.currentTimeMillis() < deadlineMs) {
                    if (startGeneration.get() != gen || !isStarting) {
                        destroyProcessQuietly(proc)
                        if (activeNativeCoreProcess === proc) {
                            activeNativeCoreProcess = null
                        }
                        return@Thread
                    }
                    if (!proc.isAlive) {
                        break
                    }
                    val resp = WmimoWidgetUpdater.httpRequest(
                        url = versionUrl,
                        method = "GET",
                        secret = cfg.controlSecret,
                        connectTimeoutMs = 300,
                        readTimeoutMs = 400
                    )
                    if (resp != null) {
                        ready = true
                        break
                    }
                    Thread.sleep(150L)
                }

                if (!ready) {
                    destroyProcessQuietly(proc)
                    if (activeNativeCoreProcess === proc) {
                        activeNativeCoreProcess = null
                    }
                    WmimoWidgetUpdater.saveCorePid(this, 0)
                    mainHandler.post { failSilentStart("core start timeout", gen) }
                    return@Thread
                }

                applyPendingWidgetOverridesToCore(cfg)

                mainHandler.post {
                    if (startGeneration.get() != gen || !isStarting) {
                        destroyProcessQuietly(proc)
                        if (activeNativeCoreProcess === proc) {
                            activeNativeCoreProcess = null
                        }
                        return@post
                    }
                    isStarting = false
                    WmimoWidgetUpdater.clearVpnStoppedOverride(this)
                    startVpn()
                }
            } catch (e: Throwable) {
                mainHandler.post { failSilentStart(e.message ?: "silent start error", gen) }
            }
        }.start()
    }

    private fun extractProcessPid(process: Process): Int {
        var cls: Class<*>? = process.javaClass
        while (cls != null) {
            try {
                val field = cls.getDeclaredField("pid")
                field.isAccessible = true
                val value = field.get(process)
                if (value is Number) {
                    return value.toInt()
                }
            } catch (_: Throwable) {}
            cls = cls.superclass
        }
        return try {
            val match = Regex("pid=(\\d+)").find(process.toString())
            match?.groupValues?.getOrNull(1)?.toIntOrNull() ?: 0
        } catch (_: Throwable) {
            0
        }
    }

    private fun destroyProcessQuietly(proc: Process) {
        try {
            if (proc.isAlive) {
                proc.destroy()
                if (proc.isAlive) {
                    proc.destroyForcibly()
                }
            }
        } catch (_: Throwable) {}
    }

    private fun applyPendingWidgetOverridesToCore(cfg: WmimoWidgetUpdater.NativeStartConfig) {
        try {
            val snap = WmimoWidgetUpdater.loadSnapshot(this)
            val mode = snap.optString("mode", "").lowercase(Locale.US)
            if (mode == "rule" || mode == "global" || mode == "direct") {
                WmimoWidgetUpdater.httpRequest(
                    url = "http://127.0.0.1:${cfg.controlPort}/configs",
                    method = "PATCH",
                    secret = cfg.controlSecret,
                    body = JSONObject().put("mode", mode).toString(),
                    connectTimeoutMs = 500,
                    readTimeoutMs = 800
                )
            }
            val nodeName = snap.optString("currentNode", "").trim()
            if (nodeName.isNotEmpty()) {
                val groupName = snap.optString("groupName", "节点选择").ifEmpty { "节点选择" }
                val encodedGroup = URLEncoder.encode(groupName, "UTF-8").replace("+", "%20")
                val body = JSONObject().put("name", nodeName).toString()
                WmimoWidgetUpdater.httpRequest(
                    url = "http://127.0.0.1:${cfg.controlPort}/proxies/$encodedGroup",
                    method = "PUT",
                    secret = cfg.controlSecret,
                    body = body,
                    connectTimeoutMs = 500,
                    readTimeoutMs = 800
                )
                if (groupName != "GLOBAL") {
                    WmimoWidgetUpdater.httpRequest(
                        url = "http://127.0.0.1:${cfg.controlPort}/proxies/GLOBAL",
                        method = "PUT",
                        secret = cfg.controlSecret,
                        body = body,
                        connectTimeoutMs = 500,
                        readTimeoutMs = 800
                    )
                }
            }
        } catch (_: Throwable) {}
    }

    private fun failSilentStart(reason: String, gen: Long) {
        if (startGeneration.get() != gen) return
        isStarting = false
        try {
            val broadcast = Intent(TileService.ACTION_START_RESULT).apply {
                setPackage(packageName)
                putExtra("err", reason)
            }
            sendBroadcast(broadcast)
        } catch (_: Throwable) {}
        stopVpn(recordOverride = false, forceNotify = true)
    }

    private fun startVpn() {
        try {
            val builder = Builder()
                .setSession("Wmimo")
                .setMtu(vpnMtu.coerceIn(1280, 9000))
                .addAddress("172.19.0.1", 30)
                .addDnsServer("223.5.5.5")
                .addDnsServer("1.1.1.1")

            var applyHttpProxy = true

            // Apply Per-App routing configuration
            if (perAppEnable) {
                if (perAppWhitelist) {
                    // Whitelist mode: ONLY route valid selected applications through the VPN
                    var allowedCount = 0
                    for (pkg in perAppPackages) {
                        if (pkg.isNotEmpty() && pkg != packageName) {
                            try {
                                builder.addAllowedApplication(pkg)
                                allowedCount++
                            } catch (_: Exception) {}
                        }
                    }
                    if (allowedCount == 0) {
                        // Empty whitelist must NOT fall back to proxying all apps
                        applyHttpProxy = false
                        try {
                            builder.addDisallowedApplication(packageName)
                        } catch (_: Exception) {}
                    }
                } else {
                    // Blacklist mode: Bypass selected applications, and always bypass Wmimo itself
                    try {
                        builder.addDisallowedApplication(packageName)
                    } catch (_: Exception) {}
                    for (pkg in perAppPackages) {
                        if (pkg.isNotEmpty() && pkg != packageName) {
                            try {
                                builder.addDisallowedApplication(pkg)
                            } catch (_: Exception) {}
                        }
                    }
                }
            } else {
                // Default mode: Route all applications through the VPN, disallowing Wmimo itself
                try {
                    builder.addDisallowedApplication(packageName)
                } catch (_: Exception) {}
            }

            // On Android 10+ (API 29+), set direct system HTTP proxy to Mihomo mixed-port
            if (applyHttpProxy && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                try {
                    builder.setHttpProxy(ProxyInfo.buildDirectProxy("127.0.0.1", mixedPort))
                } catch (_: Exception) {}
            }

            startForegroundCompat(createNotification(connecting = false))

            val oldInterface = vpnInterface
            val newInterface = builder.establish()
            if (newInterface != null) {
                vpnInterface = newInterface
                try {
                    oldInterface?.close()
                } catch (_: Exception) {}
                isRunning = true
                isServiceRunning = true
                consecutiveDeadChecks = 0
                mainHandler.removeCallbacks(coreWatchdogRunnable)
                mainHandler.postDelayed(coreWatchdogRunnable, 3000L)
                WmimoWidgetUpdater.onVpnServiceStateChanged(this, true)
                notifyTileStateChanged(true)
            } else if (!isRunning) {
                stopVpn(recordOverride = false, forceNotify = true)
            }
        } catch (e: Exception) {
            if (!isRunning) {
                stopVpn(recordOverride = false, forceNotify = true)
            }
        }
    }

    private fun stopVpn(recordOverride: Boolean = true, forceNotify: Boolean = false) {
        startGeneration.incrementAndGet()
        mainHandler.removeCallbacks(coreWatchdogRunnable)
        consecutiveDeadChecks = 0
        val wasActive = isRunning || isServiceRunning || isStarting
        isStarting = false
        isRunning = false
        isServiceRunning = false
        currentNotificationContent = null
        currentNotificationDisconnect = null
        terminateActiveNativeCore()
        WmimoWidgetUpdater.terminateOrphanedCoreIfNeeded(this)
        if (wasActive || vpnInterface != null || forceNotify) {
            if (recordOverride) {
                WmimoWidgetUpdater.recordNativeOverride(this, vpnStopped = true)
            }
            WmimoWidgetUpdater.onVpnServiceStateChanged(this, false)
            notifyTileStateChanged(false)
        }
        try {
            vpnInterface?.close()
            vpnInterface = null
        } catch (_: Exception) {}

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    private fun notifyTileStateChanged(connected: Boolean) {
        try {
            val action = if (connected) TileService.ACTION_START_RESULT else TileService.ACTION_STOPED
            val broadcast = Intent(action).apply {
                setPackage(packageName)
                if (connected) putExtra("err", "")
            }
            sendBroadcast(broadcast)
            TileService.requestTileUpdate(this)
        } catch (_: Throwable) {}
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        val shouldKeep = keepVpnOnTaskRemoved && WmimoWidgetUpdater.loadVpnKeepAlive(this)
        if (!shouldKeep) {
            stopVpn()
        }
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        stopVpn(recordOverride = false)
        super.onDestroy()
    }

    override fun onRevoke() {
        stopVpn()
        super.onRevoke()
    }
}
