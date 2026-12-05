package com.wmimo.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.io.BufferedReader
import java.io.File
import java.io.InputStreamReader
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.security.SecureRandom
import java.util.Locale
import java.util.concurrent.Executors

object WmimoWidgetUpdater {
    const val PREFS_NAME = "wmimo_widget_prefs"
    private const val KEY_SNAPSHOT = "widget_snapshot"
    private const val KEY_TOKEN = "widget_action_token"
    private const val KEY_CORE_PID = "widget_core_pid"
    private const val KEY_OVERRIDE_MODE = "override_mode"
    private const val KEY_OVERRIDE_NODE = "override_node"
    private const val KEY_OVERRIDE_VPN_STOPPED = "override_vpn_stopped"
    private const val KEY_NATIVE_START_CONFIG = "native_start_config"
    private const val KEY_KEEP_VPN_ON_TASK_REMOVED = "keep_vpn_on_task_removed"

    data class NativeStartConfig(
        val configPath: String,
        val workDir: String,
        val logPath: String,
        val mixedPort: Int,
        val controlPort: Int,
        val controlSecret: String,
        val mode: String,
        val perAppEnable: Boolean,
        val perAppWhitelist: Boolean,
        val perAppPackages: ArrayList<String>,
        val mtu: Int = 1500,
        val keepVpnOnTaskRemoved: Boolean = true,
        val notificationContent: String,
        val notificationDisconnect: String
    )

    const val ACTION_WIDGET_REFRESH = "com.wmimo.app.widget.ACTION_REFRESH"
    const val ACTION_WIDGET_TOGGLE_VPN = "com.wmimo.app.widget.ACTION_TOGGLE_VPN"
    const val ACTION_WIDGET_CYCLE_MODE = "com.wmimo.app.widget.ACTION_CYCLE_MODE"
    const val ACTION_WIDGET_SET_MODE = "com.wmimo.app.widget.ACTION_SET_MODE"
    const val ACTION_WIDGET_SWITCH_NODE = "com.wmimo.app.widget.ACTION_SWITCH_NODE"
    const val ACTION_NATIVE_WIDGET_SYNC = "com.wmimo.app.widget.ACTION_NATIVE_WIDGET_SYNC"

    const val EXTRA_MODE = "extra_mode"
    const val EXTRA_GROUP_NAME = "extra_group_name"
    const val EXTRA_NODE_NAME = "extra_node_name"
    const val EXTRA_NODE_SLOT = "extra_node_slot"

    private val ioExecutor = Executors.newSingleThreadExecutor()

    fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    @Synchronized
    fun getOrCreateToken(context: Context): String {
        val sp = prefs(context)
        val existing = sp.getString(KEY_TOKEN, null)
        if (!existing.isNullOrEmpty()) {
            return existing
        }
        val bytes = ByteArray(16)
        SecureRandom().nextBytes(bytes)
        val sb = StringBuilder(32)
        for (b in bytes) {
            sb.append(String.format(Locale.US, "%02x", b))
        }
        val generated = sb.toString()
        sp.edit().putString(KEY_TOKEN, generated).apply()
        return generated
    }

    fun saveCorePid(context: Context, pid: Int) {
        prefs(context).edit().putInt(KEY_CORE_PID, pid).apply()
    }

    fun terminateOrphanedCoreIfNeeded(context: Context): Boolean {
        var signaled = false
        try {
            val sp = prefs(context)
            val pid = sp.getInt(KEY_CORE_PID, 0)
            if (pid <= 0) return false
            try {
                val cmdlineFile = File("/proc/$pid/cmdline")
                if (cmdlineFile.exists()) {
                    val cmdline = cmdlineFile.readText()
                    if (cmdline.contains("wmimo") || cmdline.contains("clash") || cmdline.contains("mihomo")) {
                        android.os.Process.sendSignal(pid, 15) // SIGTERM
                        signaled = true
                    }
                }
            } catch (_: Throwable) {}
            sp.edit().putInt(KEY_CORE_PID, 0).apply()
        } catch (_: Throwable) {}
        return signaled
    }

    fun saveSnapshotAndRefresh(context: Context, snapshotJson: String) {
        prefs(context).edit().putString(KEY_SNAPSHOT, snapshotJson).apply()
        refreshAllWidgets(context)
    }

    fun loadSnapshot(context: Context): JSONObject {
        try {
            val raw = prefs(context).getString(KEY_SNAPSHOT, null)
            if (!raw.isNullOrEmpty()) {
                return JSONObject(raw)
            }
        } catch (_: Throwable) {}
        return JSONObject()
    }

    fun saveNativeStartConfig(context: Context, map: Map<String, Any?>) {
        val configPath = map["configPath"]?.toString()?.trim() ?: ""
        if (configPath.isEmpty()) return
        try {
            val obj = JSONObject()
            obj.put("configPath", configPath)
            obj.put("workDir", map["workDir"]?.toString()?.trim() ?: "")
            obj.put("logPath", map["logPath"]?.toString()?.trim() ?: "")
            val mixedPort = (map["mixedPort"] as? Number)?.toInt() ?: 7890
            val controlPort = (map["controlPort"] as? Number)?.toInt() ?: 9090
            obj.put("mixedPort", if (mixedPort > 0) mixedPort else 7890)
            obj.put("controlPort", if (controlPort > 0) controlPort else 9090)
            obj.put("controlSecret", map["controlSecret"]?.toString() ?: "")
            obj.put("mode", map["mode"]?.toString() ?: "rule")
            obj.put("perAppEnable", map["perAppEnable"] as? Boolean ?: false)
            obj.put("perAppWhitelist", map["perAppWhitelist"] as? Boolean ?: false)
            val pkgArr = JSONArray()
            val pkgs = map["perAppPackages"] as? Iterable<*>
            pkgs?.forEach { item ->
                val s = item?.toString()?.trim() ?: ""
                if (s.isNotEmpty()) pkgArr.put(s)
            }
            obj.put("perAppPackages", pkgArr)
            val rawMtu = (map["mtu"] as? Number)?.toInt() ?: 1500
            val mtu = rawMtu.coerceIn(1280, 9000)
            val keepVpnOnTaskRemoved = map["keepVpnOnTaskRemoved"] as? Boolean ?: loadVpnKeepAlive(context)
            obj.put("mtu", mtu)
            obj.put("keepVpnOnTaskRemoved", keepVpnOnTaskRemoved)
            obj.put("notificationContent", map["notificationContent"]?.toString() ?: "")
            obj.put("notificationDisconnect", map["notificationDisconnect"]?.toString() ?: "")
            prefs(context).edit()
                .putString(KEY_NATIVE_START_CONFIG, obj.toString())
                .putBoolean(KEY_KEEP_VPN_ON_TASK_REMOVED, keepVpnOnTaskRemoved)
                .apply()
        } catch (_: Throwable) {}
    }

    fun saveVpnKeepAlive(context: Context, keepAlive: Boolean) {
        try {
            val edit = prefs(context).edit().putBoolean(KEY_KEEP_VPN_ON_TASK_REMOVED, keepAlive)
            val raw = prefs(context).getString(KEY_NATIVE_START_CONFIG, null)
            if (!raw.isNullOrEmpty()) {
                val obj = JSONObject(raw)
                obj.put("keepVpnOnTaskRemoved", keepAlive)
                edit.putString(KEY_NATIVE_START_CONFIG, obj.toString())
            }
            edit.apply()
        } catch (_: Throwable) {}
    }

    fun loadVpnKeepAlive(context: Context): Boolean {
        return try {
            prefs(context).getBoolean(KEY_KEEP_VPN_ON_TASK_REMOVED, true)
        } catch (_: Throwable) {
            true
        }
    }

    fun loadNativeStartConfig(context: Context): NativeStartConfig? {
        return try {
            val raw = prefs(context).getString(KEY_NATIVE_START_CONFIG, null)
            if (raw.isNullOrEmpty()) return null
            val obj = JSONObject(raw)
            val configPath = obj.optString("configPath", "").trim()
            if (configPath.isEmpty()) return null
            val configFile = File(configPath)
            if (!configFile.exists() || configFile.length() <= 0L) return null

            val pkgs = ArrayList<String>()
            val pkgArr = obj.optJSONArray("perAppPackages")
            if (pkgArr != null) {
                for (i in 0 until pkgArr.length()) {
                    val s = pkgArr.optString(i, "").trim()
                    if (s.isNotEmpty()) pkgs.add(s)
                }
            }
            val mixedPort = obj.optInt("mixedPort", 7890).let { if (it > 0) it else 7890 }
            val controlPort = obj.optInt("controlPort", 9090).let { if (it > 0) it else 9090 }
            val mtu = obj.optInt("mtu", 1500).coerceIn(1280, 9000)
            val keepVpnOnTaskRemoved = obj.optBoolean("keepVpnOnTaskRemoved", loadVpnKeepAlive(context))
            NativeStartConfig(
                configPath = configPath,
                workDir = obj.optString("workDir", "").trim(),
                logPath = obj.optString("logPath", "").trim(),
                mixedPort = mixedPort,
                controlPort = controlPort,
                controlSecret = obj.optString("controlSecret", ""),
                mode = obj.optString("mode", "rule").ifEmpty { "rule" },
                perAppEnable = obj.optBoolean("perAppEnable", false),
                perAppWhitelist = obj.optBoolean("perAppWhitelist", false),
                perAppPackages = pkgs,
                mtu = mtu,
                keepVpnOnTaskRemoved = keepVpnOnTaskRemoved,
                notificationContent = obj.optString("notificationContent", ""),
                notificationDisconnect = obj.optString("notificationDisconnect", "")
            )
        } catch (_: Throwable) {
            null
        }
    }

    fun clearVpnStoppedOverride(context: Context) {
        try {
            prefs(context).edit().remove(KEY_OVERRIDE_VPN_STOPPED).apply()
            val syncIntent = Intent(ACTION_NATIVE_WIDGET_SYNC).apply {
                setPackage(context.packageName)
                putExtra("vpnStarted", true)
            }
            context.sendBroadcast(syncIntent)
        } catch (_: Throwable) {}
    }

    fun onVpnServiceTransitioning(context: Context, connecting: Boolean) {
        val snap = loadSnapshot(context)
        try {
            snap.put("connected", false)
            snap.put("transitioning", connecting)
            snap.put("vpnState", if (connecting) "connecting" else "disconnected")
            snap.put("updatedAt", System.currentTimeMillis())
            prefs(context).edit().putString(KEY_SNAPSHOT, snap.toString()).apply()
        } catch (_: Throwable) {}
        refreshAllWidgets(context)
    }

    fun recordNativeOverride(
        context: Context,
        mode: String? = null,
        node: String? = null,
        vpnStopped: Boolean? = null
    ) {
        val editor = prefs(context).edit()
        if (!mode.isNullOrEmpty()) editor.putString(KEY_OVERRIDE_MODE, mode)
        if (!node.isNullOrEmpty()) editor.putString(KEY_OVERRIDE_NODE, node)
        if (vpnStopped != null) editor.putBoolean(KEY_OVERRIDE_VPN_STOPPED, vpnStopped)
        editor.apply()

        val syncIntent = Intent(ACTION_NATIVE_WIDGET_SYNC).apply {
            setPackage(context.packageName)
            if (!mode.isNullOrEmpty()) putExtra("mode", mode)
            if (!node.isNullOrEmpty()) putExtra("currentNode", node)
            if (vpnStopped != null) putExtra("vpnStopped", vpnStopped)
        }
        try {
            context.sendBroadcast(syncIntent)
        } catch (_: Throwable) {}
    }

    fun consumeNativeOverrides(context: Context): Map<String, Any> {
        val sp = prefs(context)
        val map = mutableMapOf<String, Any>()
        sp.getString(KEY_OVERRIDE_MODE, null)?.let {
            if (it.isNotEmpty()) map["mode"] = it
        }
        sp.getString(KEY_OVERRIDE_NODE, null)?.let {
            if (it.isNotEmpty()) map["currentNode"] = it
        }
        if (sp.getBoolean(KEY_OVERRIDE_VPN_STOPPED, false)) {
            map["vpnStopped"] = true
        }
        sp.edit()
            .remove(KEY_OVERRIDE_MODE)
            .remove(KEY_OVERRIDE_NODE)
            .remove(KEY_OVERRIDE_VPN_STOPPED)
            .apply()
        return map
    }

    fun onVpnServiceStateChanged(context: Context, isRunning: Boolean) {
        val snap = loadSnapshot(context)
        try {
            snap.put("connected", isRunning)
            snap.put("transitioning", false)
            snap.put("vpnState", if (isRunning) "connected" else "disconnected")
            snap.put("updatedAt", System.currentTimeMillis())
            if (!isRunning) {
                snap.put("upSpeed", 0)
                snap.put("downSpeed", 0)
                snap.put("upSpeedText", "0 B/s")
                snap.put("downSpeedText", "0 B/s")
            }
            prefs(context).edit().putString(KEY_SNAPSHOT, snap.toString()).apply()
        } catch (_: Throwable) {}
        refreshAllWidgets(context)
    }

    fun refreshAllWidgets(context: Context) {
        val appContext = context.applicationContext
        val manager = AppWidgetManager.getInstance(appContext)
        val snap = loadSnapshot(appContext)

        val statusIds = manager.getAppWidgetIds(
            ComponentName(appContext, WmimoStatusWidgetProvider::class.java)
        )
        for (id in statusIds) {
            manager.updateAppWidget(id, buildStatusRemoteViews(appContext, snap))
        }

        val trafficIds = manager.getAppWidgetIds(
            ComponentName(appContext, WmimoTrafficWidgetProvider::class.java)
        )
        for (id in trafficIds) {
            manager.updateAppWidget(id, buildTrafficRemoteViews(appContext, snap))
        }

        val qsIds = manager.getAppWidgetIds(
            ComponentName(appContext, WmimoQuickSwitchWidgetProvider::class.java)
        )
        for (id in qsIds) {
            manager.updateAppWidget(id, buildQuickSwitchRemoteViews(appContext, snap))
        }

        TileService.requestTileUpdate(appContext)
    }

    private fun label(context: Context, snap: JSONObject, key: String, fallbackRes: Int): String {
        val labels = snap.optJSONObject("labels")
        val fromSnap = labels?.optString(key, "") ?: ""
        return if (fromSnap.isNotEmpty()) fromSnap else context.getString(fallbackRes)
    }

    private fun isEffectiveConnected(): Boolean = WmimoVpnService.isServiceRunning

    private fun isEffectiveTransitioning(snap: JSONObject): Boolean {
        if (WmimoVpnService.isServiceRunning) return false
        if (WmimoVpnService.isStarting) return true
        if (!snap.optBoolean("transitioning", false)) return false
        val updatedAt = snap.optLong("updatedAt", 0L)
        val ageMs = System.currentTimeMillis() - updatedAt
        return ageMs in 0L..30_000L
    }

    private fun resolveControlEndpoint(context: Context, snap: JSONObject): Pair<Int, String> {
        val snapPort = snap.optInt("controlPort", 0)
        val snapSecret = snap.optString("controlSecret", "")
        if (snapPort > 0) {
            if (snapSecret.isNotEmpty()) {
                return Pair(snapPort, snapSecret)
            }
            val nativeCfg = loadNativeStartConfig(context)
            return Pair(snapPort, nativeCfg?.controlSecret ?: "")
        }
        val nativeCfg = loadNativeStartConfig(context)
        val port = nativeCfg?.controlPort?.takeIf { it > 0 } ?: 9090
        val secret = if (snapSecret.isNotEmpty()) snapSecret else (nativeCfg?.controlSecret ?: "")
        return Pair(port, secret)
    }

    private fun applyToggleButtonStyle(
        context: Context,
        views: RemoteViews,
        viewId: Int,
        connected: Boolean,
        transitioning: Boolean
    ) {
        when {
            connected -> {
                views.setInt(viewId, "setBackgroundResource", R.drawable.widget_toggle_on_bg)
                views.setInt(viewId, "setColorFilter", 0xFFFFFFFF.toInt())
            }
            transitioning -> {
                views.setInt(viewId, "setBackgroundResource", R.drawable.widget_pill_active_bg)
                views.setInt(viewId, "setColorFilter", ContextCompat.getColor(context, R.color.widget_accent))
            }
            else -> {
                views.setInt(viewId, "setBackgroundResource", R.drawable.widget_toggle_off_bg)
                views.setInt(viewId, "setColorFilter", ContextCompat.getColor(context, R.color.widget_text_primary))
            }
        }
    }

    private fun statusColor(context: Context, connected: Boolean, transitioning: Boolean): Int {
        return when {
            connected -> ContextCompat.getColor(context, R.color.widget_green)
            transitioning -> ContextCompat.getColor(context, R.color.widget_accent)
            else -> ContextCompat.getColor(context, R.color.widget_grey)
        }
    }

    private fun delayColor(context: Context, delay: Int): Int {
        return when {
            delay <= 0 -> ContextCompat.getColor(context, R.color.widget_text_secondary)
            delay < 300 -> ContextCompat.getColor(context, R.color.widget_green)
            delay < 800 -> ContextCompat.getColor(context, R.color.widget_amber)
            else -> ContextCompat.getColor(context, R.color.widget_red)
        }
    }

    private fun modeDisplayText(context: Context, snap: JSONObject, mode: String): String {
        return when (mode.lowercase(Locale.US)) {
            "global" -> label(context, snap, "modeGlobal", R.string.widget_mode_global)
            "direct" -> label(context, snap, "modeDirect", R.string.widget_mode_direct)
            else -> label(context, snap, "modeRule", R.string.widget_mode_rule)
        }
    }

    fun buildStatusRemoteViews(context: Context, snap: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_status)
        val connected = isEffectiveConnected()
        val transitioning = isEffectiveTransitioning(snap)

        val stateText = when {
            transitioning -> label(context, snap, "connecting", R.string.tile_connecting)
            connected -> label(context, snap, "connected", R.string.tile_connected)
            else -> label(context, snap, "disconnected", R.string.tile_disconnected)
        }
        views.setTextViewText(R.id.widget_status_state_text, stateText)
        views.setInt(
            R.id.widget_status_dot,
            "setColorFilter",
            statusColor(context, connected, transitioning)
        )

        val mode = snap.optString("mode", "rule")
        views.setTextViewText(R.id.widget_status_mode_btn, modeDisplayText(context, snap, mode))

        applyToggleButtonStyle(context, views, R.id.widget_status_toggle_btn, connected, transitioning)

        val nodeName = snap.optString("currentNodeDisplay", "").ifEmpty {
            snap.optString("currentNode", "").ifEmpty {
                label(context, snap, "noNodes", R.string.widget_no_nodes)
            }
        }
        val profileName = snap.optString("profileName", "").ifEmpty {
            label(context, snap, "noProfile", R.string.widget_no_profile)
        }
        views.setTextViewText(R.id.widget_status_node_name, nodeName)
        views.setTextViewText(R.id.widget_status_profile_name, profileName)

        val delay = snap.optInt("currentDelay", 0)
        if (delay > 0) {
            views.setViewVisibility(R.id.widget_status_delay_badge, View.VISIBLE)
            views.setTextViewText(R.id.widget_status_delay_badge, "$delay ms")
            views.setTextColor(R.id.widget_status_delay_badge, delayColor(context, delay))
        } else {
            views.setViewVisibility(R.id.widget_status_delay_badge, View.GONE)
        }

        val upSpeed = if (connected) snap.optString("upSpeedText", "0 B/s") else "0 B/s"
        val downSpeed = if (connected) snap.optString("downSpeedText", "0 B/s") else "0 B/s"
        views.setTextViewText(R.id.widget_status_up_speed, "↑ $upSpeed")
        views.setTextViewText(R.id.widget_status_down_speed, "↓ $downSpeed")

        // PendingIntents — perform actions directly on the widget without opening the app UI
        views.setOnClickPendingIntent(
            R.id.widget_status_node_card,
            buildBroadcastPendingIntent(
                context,
                WmimoStatusWidgetProvider::class.java,
                ACTION_WIDGET_REFRESH,
                101
            )
        )
        views.setOnClickPendingIntent(
            R.id.widget_status_mode_btn,
            buildBroadcastPendingIntent(
                context,
                WmimoStatusWidgetProvider::class.java,
                ACTION_WIDGET_CYCLE_MODE,
                102
            )
        )
        views.setOnClickPendingIntent(
            R.id.widget_status_refresh_btn,
            buildBroadcastPendingIntent(
                context,
                WmimoStatusWidgetProvider::class.java,
                ACTION_WIDGET_REFRESH,
                103
            )
        )
        views.setOnClickPendingIntent(
            R.id.widget_status_toggle_btn,
            if (connected || transitioning || WmimoVpnService.canStartSilently(context)) {
                buildBroadcastPendingIntent(
                    context,
                    WmimoStatusWidgetProvider::class.java,
                    ACTION_WIDGET_TOGGLE_VPN,
                    104
                )
            } else {
                buildConnectAppPendingIntent(context, 105)
            }
        )

        return views
    }

    fun buildTrafficRemoteViews(context: Context, snap: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_traffic)
        val connected = isEffectiveConnected()
        val transitioning = isEffectiveTransitioning(snap)

        views.setInt(
            R.id.widget_traffic_dot,
            "setColorFilter",
            statusColor(context, connected, transitioning)
        )
        views.setTextViewText(
            R.id.widget_traffic_title,
            label(context, snap, "trafficTitle", R.string.widget_traffic_title)
        )
        val profileName = snap.optString("profileName", "").ifEmpty {
            label(context, snap, "noProfile", R.string.widget_no_profile)
        }
        views.setTextViewText(R.id.widget_traffic_profile, profileName)

        val downLabel = label(context, snap, "download", R.string.widget_download)
        val upLabel = label(context, snap, "upload", R.string.widget_upload)
        views.setTextViewText(R.id.widget_traffic_down_label, "↓ $downLabel")
        views.setTextViewText(R.id.widget_traffic_up_label, "↑ $upLabel")

        val downSpeed = if (connected) snap.optString("downSpeedText", "0 B/s") else "0 B/s"
        val upSpeed = if (connected) snap.optString("upSpeedText", "0 B/s") else "0 B/s"
        views.setTextViewText(R.id.widget_traffic_down_speed, downSpeed)
        views.setTextViewText(R.id.widget_traffic_up_speed, upSpeed)

        val downTotal = snap.optString("downTotalText", "0 B")
        val upTotal = snap.optString("upTotalText", "0 B")
        views.setTextViewText(R.id.widget_traffic_down_total, downTotal)
        views.setTextViewText(R.id.widget_traffic_up_total, upTotal)

        val subTotal = snap.optLong("subTotal", 0L)
        if (subTotal > 0L) {
            val subUsedText = snap.optString("subUsedText", "0 B")
            val subTotalText = snap.optString("subTotalText", "0 B")
            val subPercent = snap.optInt("subPercent", 0).coerceIn(0, 100)
            val quotaLabel = label(context, snap, "quota", R.string.widget_quota)
            views.setTextViewText(
                R.id.widget_traffic_quota_text,
                "$quotaLabel: $subUsedText / $subTotalText"
            )
            views.setTextViewText(R.id.widget_traffic_quota_percent, "$subPercent%")
            views.setViewVisibility(R.id.widget_traffic_quota_bar, View.VISIBLE)
            views.setProgressBar(R.id.widget_traffic_quota_bar, 100, subPercent, false)
        } else {
            val sessionLabel = label(context, snap, "sessionTotal", R.string.widget_session_total)
            val sessionTotal = snap.optString("sessionTotalText", "0 B")
            views.setTextViewText(
                R.id.widget_traffic_quota_text,
                "$sessionLabel: $sessionTotal"
            )
            views.setTextViewText(
                R.id.widget_traffic_quota_percent,
                snap.optString("currentNode", "")
            )
            views.setViewVisibility(R.id.widget_traffic_quota_bar, View.GONE)
        }

        views.setOnClickPendingIntent(
            R.id.widget_traffic_root,
            buildBroadcastPendingIntent(
                context,
                WmimoTrafficWidgetProvider::class.java,
                ACTION_WIDGET_REFRESH,
                200
            )
        )
        views.setOnClickPendingIntent(
            R.id.widget_traffic_refresh_btn,
            buildBroadcastPendingIntent(
                context,
                WmimoTrafficWidgetProvider::class.java,
                ACTION_WIDGET_REFRESH,
                201
            )
        )
        return views
    }

    fun buildQuickSwitchRemoteViews(context: Context, snap: JSONObject): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_quick_switch)
        val connected = isEffectiveConnected()
        val transitioning = isEffectiveTransitioning(snap)

        views.setInt(
            R.id.widget_qs_dot,
            "setColorFilter",
            statusColor(context, connected, transitioning)
        )

        val profileName = snap.optString("profileName", "").ifEmpty {
            label(context, snap, "quickSwitchTitle", R.string.widget_quick_switch_title)
        }
        views.setTextViewText(R.id.widget_qs_profile_btn, profileName)

        // Outbound Mode Pills
        val currentMode = snap.optString("mode", "rule").lowercase(Locale.US)
        val accentColor = ContextCompat.getColor(context, R.color.widget_accent)
        val secondaryColor = ContextCompat.getColor(context, R.color.widget_text_secondary)

        val modes = listOf(
            Triple(R.id.widget_qs_mode_rule, "rule", label(context, snap, "modeRule", R.string.widget_mode_rule)),
            Triple(R.id.widget_qs_mode_global, "global", label(context, snap, "modeGlobal", R.string.widget_mode_global)),
            Triple(R.id.widget_qs_mode_direct, "direct", label(context, snap, "modeDirect", R.string.widget_mode_direct))
        )
        for ((idx, triple) in modes.withIndex()) {
            val (btnId, modeVal, modeText) = triple
            val active = currentMode == modeVal
            views.setTextViewText(btnId, modeText)
            views.setInt(
                btnId,
                "setBackgroundResource",
                if (active) R.drawable.widget_pill_active_bg else R.drawable.widget_pill_bg
            )
            views.setTextColor(btnId, if (active) accentColor else secondaryColor)
            views.setOnClickPendingIntent(
                btnId,
                buildBroadcastPendingIntent(
                    context,
                    WmimoQuickSwitchWidgetProvider::class.java,
                    ACTION_WIDGET_SET_MODE,
                    310 + idx
                ) {
                    putExtra(EXTRA_MODE, modeVal)
                }
            )
        }

        // Power Toggle
        applyToggleButtonStyle(context, views, R.id.widget_qs_toggle_btn, connected, transitioning)
        views.setOnClickPendingIntent(
            R.id.widget_qs_toggle_btn,
            if (connected || transitioning || WmimoVpnService.canStartSilently(context)) {
                buildBroadcastPendingIntent(
                    context,
                    WmimoQuickSwitchWidgetProvider::class.java,
                    ACTION_WIDGET_TOGGLE_VPN,
                    301
                )
            } else {
                buildConnectAppPendingIntent(context, 302)
            }
        )

        views.setOnClickPendingIntent(
            R.id.widget_qs_profile_btn,
            buildBroadcastPendingIntent(
                context,
                WmimoQuickSwitchWidgetProvider::class.java,
                ACTION_WIDGET_REFRESH,
                303
            )
        )
        views.setOnClickPendingIntent(
            R.id.widget_qs_refresh_btn,
            buildBroadcastPendingIntent(
                context,
                WmimoQuickSwitchWidgetProvider::class.java,
                ACTION_WIDGET_REFRESH,
                304
            )
        )

        // 4 Quick-Switch Node Slots
        val slotIds = listOf(
            Triple(R.id.widget_qs_node_1, R.id.widget_qs_node_1_name, R.id.widget_qs_node_1_delay),
            Triple(R.id.widget_qs_node_2, R.id.widget_qs_node_2_name, R.id.widget_qs_node_2_delay),
            Triple(R.id.widget_qs_node_3, R.id.widget_qs_node_3_name, R.id.widget_qs_node_3_delay),
            Triple(R.id.widget_qs_node_4, R.id.widget_qs_node_4_name, R.id.widget_qs_node_4_delay)
        )

        val nodesArray = snap.optJSONArray("nodes") ?: JSONArray()
        val currentNode = snap.optString("currentNode", "")
        val groupName = snap.optString("groupName", "节点选择").ifEmpty { "节点选择" }
        val noNodesText = label(context, snap, "noNodes", R.string.widget_no_nodes)

        for (i in slotIds.indices) {
            val (boxId, nameId, delayId) = slotIds[i]
            val nodeObj = if (i < nodesArray.length()) nodesArray.optJSONObject(i) else null
            if (nodeObj != null) {
                val nName = nodeObj.optString("name", "")
                val nDisplay = nodeObj.optString("displayName", "").ifEmpty { nName }
                val nDelay = nodeObj.optInt("delay", 0)
                val isSelected = nodeObj.optBoolean("selected", false) ||
                    (currentNode.isNotEmpty() && nName == currentNode)

                views.setTextViewText(nameId, nDisplay)
                if (nDelay > 0) {
                    views.setTextViewText(delayId, "${nDelay}ms")
                    views.setTextColor(delayId, delayColor(context, nDelay))
                } else {
                    views.setTextViewText(delayId, "")
                }
                views.setInt(
                    boxId,
                    "setBackgroundResource",
                    if (isSelected) R.drawable.widget_node_item_active_bg else R.drawable.widget_node_item_bg
                )
                views.setOnClickPendingIntent(
                    boxId,
                    buildBroadcastPendingIntent(
                        context,
                        WmimoQuickSwitchWidgetProvider::class.java,
                        ACTION_WIDGET_SWITCH_NODE,
                        320 + i
                    ) {
                        putExtra(EXTRA_GROUP_NAME, groupName)
                        putExtra(EXTRA_NODE_NAME, nName)
                        putExtra(EXTRA_NODE_SLOT, i)
                    }
                )
            } else {
                views.setTextViewText(nameId, if (i == 0) noNodesText else "--")
                views.setTextViewText(delayId, "")
                views.setInt(boxId, "setBackgroundResource", R.drawable.widget_node_item_bg)
                views.setOnClickPendingIntent(
                    boxId,
                    buildBroadcastPendingIntent(
                        context,
                        WmimoQuickSwitchWidgetProvider::class.java,
                        ACTION_WIDGET_REFRESH,
                        330 + i
                    )
                )
            }
        }

        return views
    }

    private fun buildConnectMainActivityIntent(context: Context): Intent {
        val token = getOrCreateToken(context)
        val uri = Uri.parse("wmimo://widget?action=connect&background=true&token=$token")
        return Intent(Intent.ACTION_VIEW, uri, context, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }
    }

    private fun buildConnectAppPendingIntent(
        context: Context,
        requestCode: Int
    ): PendingIntent {
        val intent = buildConnectMainActivityIntent(context)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun buildBroadcastPendingIntent(
        context: Context,
        receiverClass: Class<*>,
        action: String,
        requestCode: Int,
        extras: (Intent.() -> Unit)? = null
    ): PendingIntent {
        val token = getOrCreateToken(context)
        val intent = Intent(context, receiverClass).apply {
            this.action = action
            setPackage(context.packageName)
            putExtra("token", token)
            extras?.invoke(this)
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun handleBroadcastActionAsync(
        context: Context,
        intent: Intent,
        pendingResult: android.content.BroadcastReceiver.PendingResult?
    ) {
        val appContext = context.applicationContext
        val action = intent.action ?: run {
            pendingResult?.finish()
            return
        }
        val expectedToken = getOrCreateToken(appContext)
        val providedToken = intent.getStringExtra("token")
        if (providedToken.isNullOrEmpty() || providedToken != expectedToken) {
            pendingResult?.finish()
            return
        }

        if (action == ACTION_WIDGET_TOGGLE_VPN) {
            try {
                if (WmimoVpnService.isServiceRunning || WmimoVpnService.isStarting) {
                    val stopIntent = Intent(appContext, WmimoVpnService::class.java).apply {
                        this.action = WmimoVpnService.ACTION_STOP
                    }
                    appContext.startService(stopIntent)
                    recordNativeOverride(appContext, vpnStopped = true)
                    onVpnServiceStateChanged(appContext, false)
                } else if (WmimoVpnService.canStartSilently(appContext)) {
                    onVpnServiceTransitioning(appContext, true)
                    WmimoVpnService.startSilent(appContext)
                } else {
                    try {
                        appContext.startActivity(buildConnectMainActivityIntent(appContext))
                    } catch (_: Throwable) {}
                    refreshAllWidgets(appContext)
                }
            } catch (_: Throwable) {
            } finally {
                try {
                    pendingResult?.finish()
                } catch (_: Throwable) {}
            }
            return
        }

        ioExecutor.execute {
            try {
                when (action) {
                    ACTION_WIDGET_CYCLE_MODE -> {
                        val snap = loadSnapshot(appContext)
                        val cur = snap.optString("mode", "rule").lowercase(Locale.US)
                        val next = when (cur) {
                            "rule" -> "global"
                            "global" -> "direct"
                            else -> "rule"
                        }
                        applyModeFromWidget(appContext, snap, next)
                    }

                    ACTION_WIDGET_SET_MODE -> {
                        val targetMode = intent.getStringExtra(EXTRA_MODE)?.lowercase(Locale.US) ?: "rule"
                        val snap = loadSnapshot(appContext)
                        applyModeFromWidget(appContext, snap, targetMode)
                    }

                    ACTION_WIDGET_SWITCH_NODE -> {
                        val groupName = intent.getStringExtra(EXTRA_GROUP_NAME) ?: "节点选择"
                        val nodeName = intent.getStringExtra(EXTRA_NODE_NAME) ?: ""
                        if (nodeName.isNotEmpty()) {
                            val snap = loadSnapshot(appContext)
                            applyNodeSwitchFromWidget(appContext, snap, groupName, nodeName)
                        }
                    }

                    ACTION_WIDGET_REFRESH -> {
                        val snap = loadSnapshot(appContext)
                        refreshLiveCoreMetrics(appContext, snap)
                    }
                }
            } catch (_: Throwable) {
            } finally {
                try {
                    pendingResult?.finish()
                } catch (_: Throwable) {}
            }
        }
    }

    private fun applyModeFromWidget(context: Context, snap: JSONObject, mode: String) {
        val (port, secret) = resolveControlEndpoint(context, snap)
        if (isEffectiveConnected()) {
            httpRequest(
                url = "http://127.0.0.1:$port/configs",
                method = "PATCH",
                secret = secret,
                body = JSONObject().put("mode", mode).toString()
            )
        }
        snap.put("mode", mode)
        snap.put("updatedAt", System.currentTimeMillis())
        prefs(context).edit().putString(KEY_SNAPSHOT, snap.toString()).apply()
        recordNativeOverride(context, mode = mode)
        refreshAllWidgets(context)
    }

    private fun applyNodeSwitchFromWidget(
        context: Context,
        snap: JSONObject,
        groupName: String,
        nodeName: String
    ) {
        val (port, secret) = resolveControlEndpoint(context, snap)
        if (isEffectiveConnected()) {
            val encodedGroup = URLEncoder.encode(groupName, "UTF-8").replace("+", "%20")
            val body = JSONObject().put("name", nodeName).toString()
            httpRequest(
                url = "http://127.0.0.1:$port/proxies/$encodedGroup",
                method = "PUT",
                secret = secret,
                body = body
            )
            if (groupName != "GLOBAL") {
                httpRequest(
                    url = "http://127.0.0.1:$port/proxies/GLOBAL",
                    method = "PUT",
                    secret = secret,
                    body = body
                )
            }
        }

        snap.put("currentNode", nodeName)
        var resolvedDisplay = nodeName
        val nodes = snap.optJSONArray("nodes")
        if (nodes != null) {
            for (i in 0 until nodes.length()) {
                val item = nodes.optJSONObject(i) ?: continue
                val isTarget = item.optString("name") == nodeName
                item.put("selected", isTarget)
                if (isTarget) {
                    val disp = item.optString("displayName", "")
                    if (disp.isNotEmpty()) resolvedDisplay = disp
                    val d = item.optInt("delay", 0)
                    if (d > 0) snap.put("currentDelay", d)
                }
            }
        }
        snap.put("currentNodeDisplay", resolvedDisplay)
        snap.put("updatedAt", System.currentTimeMillis())
        prefs(context).edit().putString(KEY_SNAPSHOT, snap.toString()).apply()
        recordNativeOverride(context, node = nodeName)
        refreshAllWidgets(context)
    }

    private fun refreshLiveCoreMetrics(context: Context, snap: JSONObject) {
        if (!isEffectiveConnected()) {
            onVpnServiceStateChanged(context, false)
            return
        }
        val (port, secret) = resolveControlEndpoint(context, snap)

        // 1. Fetch /connections for session uploadTotal & downloadTotal
        val connStr = httpRequest("http://127.0.0.1:$port/connections", "GET", secret)
        if (!connStr.isNullOrEmpty()) {
            try {
                val connJson = JSONObject(connStr)
                val upTotal = connJson.optLong("uploadTotal", 0L)
                val downTotal = connJson.optLong("downloadTotal", 0L)
                snap.put("upTotal", upTotal)
                snap.put("downTotal", downTotal)
                snap.put("upTotalText", formatBytes(upTotal))
                snap.put("downTotalText", formatBytes(downTotal))
                snap.put("sessionTotalText", formatBytes(upTotal + downTotal))
            } catch (_: Throwable) {}
        }

        // 2. Read single line from /traffic stream for instantaneous speed
        val trafficLine = readFirstStreamLine("http://127.0.0.1:$port/traffic", secret)
        if (!trafficLine.isNullOrEmpty()) {
            try {
                val tJson = JSONObject(trafficLine)
                val up = tJson.optLong("up", 0L)
                val down = tJson.optLong("down", 0L)
                snap.put("upSpeed", up)
                snap.put("downSpeed", down)
                snap.put("upSpeedText", "${formatBytes(up)}/s")
                snap.put("downSpeedText", "${formatBytes(down)}/s")
            } catch (_: Throwable) {}
        }

        // 3. Fetch /configs for live outbound routing mode
        val configsStr = httpRequest("http://127.0.0.1:$port/configs", "GET", secret)
        if (!configsStr.isNullOrEmpty()) {
            try {
                val cfgJson = JSONObject(configsStr)
                val liveMode = cfgJson.optString("mode", "").lowercase(Locale.US)
                if (liveMode == "rule" || liveMode == "global" || liveMode == "direct") {
                    snap.put("mode", liveMode)
                }
            } catch (_: Throwable) {}
        }

        // 4. Fetch /proxies/{groupName} for live selected node and delay
        val groupName = snap.optString("groupName", "节点选择").ifEmpty { "节点选择" }
        try {
            val encodedGroup = URLEncoder.encode(groupName, "UTF-8").replace("+", "%20")
            val proxyStr = httpRequest("http://127.0.0.1:$port/proxies/$encodedGroup", "GET", secret)
            if (!proxyStr.isNullOrEmpty()) {
                val proxyJson = JSONObject(proxyStr)
                val liveNow = proxyJson.optString("now", "").trim()
                if (liveNow.isNotEmpty()) {
                    snap.put("currentNode", liveNow)
                    var resolvedDisplay = liveNow
                    var resolvedDelay = 0
                    val nodes = snap.optJSONArray("nodes")
                    if (nodes != null) {
                        for (i in 0 until nodes.length()) {
                            val item = nodes.optJSONObject(i) ?: continue
                            val isTarget = item.optString("name") == liveNow
                            item.put("selected", isTarget)
                            if (isTarget) {
                                val disp = item.optString("displayName", "")
                                if (disp.isNotEmpty()) resolvedDisplay = disp
                                val d = item.optInt("delay", 0)
                                if (d > 0) resolvedDelay = d
                            }
                        }
                    }
                    if (resolvedDelay <= 0) {
                        val history = proxyJson.optJSONArray("history")
                        if (history != null && history.length() > 0) {
                            val lastDelay = history.optJSONObject(history.length() - 1)?.optInt("delay", 0) ?: 0
                            if (lastDelay > 0) resolvedDelay = lastDelay
                        }
                    }
                    snap.put("currentNodeDisplay", resolvedDisplay)
                    if (resolvedDelay > 0) {
                        snap.put("currentDelay", resolvedDelay)
                    }
                }
            }
        } catch (_: Throwable) {}

        snap.put("connected", true)
        snap.put("transitioning", false)
        snap.put("vpnState", "connected")
        snap.put("updatedAt", System.currentTimeMillis())
        prefs(context).edit().putString(KEY_SNAPSHOT, snap.toString()).apply()
        refreshAllWidgets(context)
    }

    internal fun httpRequest(
        url: String,
        method: String,
        secret: String,
        body: String? = null,
        connectTimeoutMs: Int = 1200,
        readTimeoutMs: Int = 1500
    ): String? {
        var conn: HttpURLConnection? = null
        return try {
            conn = (URL(url).openConnection() as HttpURLConnection).apply {
                requestMethod = method
                connectTimeout = connectTimeoutMs
                readTimeout = readTimeoutMs
                if (secret.isNotEmpty()) {
                    setRequestProperty("Authorization", "Bearer $secret")
                }
                if (body != null) {
                    doOutput = true
                    setRequestProperty("Content-Type", "application/json; charset=UTF-8")
                    OutputStreamWriter(outputStream, Charsets.UTF_8).use {
                        it.write(body)
                        it.flush()
                    }
                }
            }
            val code = conn.responseCode
            if (code in 200..299) {
                BufferedReader(InputStreamReader(conn.inputStream, Charsets.UTF_8)).use {
                    it.readText()
                }
            } else {
                null
            }
        } catch (_: Throwable) {
            null
        } finally {
            try {
                conn?.disconnect()
            } catch (_: Throwable) {}
        }
    }

    private fun readFirstStreamLine(url: String, secret: String): String? {
        var conn: HttpURLConnection? = null
        return try {
            conn = (URL(url).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 800
                readTimeout = 1300
                if (secret.isNotEmpty()) {
                    setRequestProperty("Authorization", "Bearer $secret")
                }
            }
            if (conn.responseCode in 200..299) {
                BufferedReader(InputStreamReader(conn.inputStream, Charsets.UTF_8)).use { reader ->
                    reader.readLine()
                }
            } else {
                null
            }
        } catch (_: Throwable) {
            null
        } finally {
            try {
                conn?.disconnect()
            } catch (_: Throwable) {}
        }
    }

    fun formatBytes(bytes: Long): String {
        if (bytes <= 0L) return "0 B"
        val kb = 1024.0
        val mb = kb * 1024.0
        val gb = mb * 1024.0
        val tb = gb * 1024.0
        return when {
            bytes >= tb -> String.format(Locale.US, "%.1f TB", bytes / tb)
            bytes >= gb -> String.format(Locale.US, "%.1f GB", bytes / gb)
            bytes >= mb -> String.format(Locale.US, "%.1f MB", bytes / mb)
            bytes >= kb -> String.format(Locale.US, "%.1f KB", bytes / kb)
            else -> "$bytes B"
        }
    }
}
