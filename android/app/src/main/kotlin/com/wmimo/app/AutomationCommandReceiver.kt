package com.wmimo.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class AutomationCommandReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_CONNECT = "com.wmimo.app.action.CONNECT"
        const val ACTION_DISCONNECT = "com.wmimo.app.action.DISCONNECT"
        const val ACTION_RECONNECT = "com.wmimo.app.action.RECONNECT"

        const val VPN_SERVICE_CLASS = "com.wmimo.app.WmimoVpnService"
        const val ACTION_START = "com.wmimo.app.vpn.START"
        const val ACTION_STOP = "com.wmimo.app.vpn.STOP"
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        when (action) {
            ACTION_CONNECT -> connect(context)
            ACTION_DISCONNECT -> disconnect(context)
            ACTION_RECONNECT -> reconnect(context)
        }
    }

    private fun connect(context: Context) {
        val serviceIntent = createServiceIntent(context)
        serviceIntent.action = if (WmimoVpnService.canStartSilently(context)) {
            WmimoVpnService.ACTION_START_SILENT
        } else {
            ACTION_START
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }
    }

    private fun disconnect(context: Context) {
        val serviceIntent = createServiceIntent(context)
        serviceIntent.action = ACTION_STOP
        context.startService(serviceIntent)
    }

    private fun reconnect(context: Context) {
        disconnect(context)
        connect(context)
    }

    private fun createServiceIntent(context: Context): Intent {
        val serviceIntent = Intent()
        serviceIntent.setClassName(
                context.packageName,
                VPN_SERVICE_CLASS
        )
        serviceIntent.putExtra("actionBy", "automation")
        serviceIntent.putExtra("source", "broadcast")
        return serviceIntent
    }
}
