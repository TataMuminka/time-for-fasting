package com.proboszcz.czasnapost

import android.app.Service
import android.content.Intent
import android.os.Handler
import android.os.IBinder
import android.os.Looper

/**
 * Keeps the Flutter process eligible to run while a fast or a loop is active.
 * The visible card is owned by [FastingNotificationManager], so a service
 * restart never replaces the rich notification with a generic one.
 */
class FastingForegroundService : Service() {
    companion object {
        const val ACTION_START = "start"
        const val ACTION_STOP = "stop"
        const val PROGRESS_INTERVAL_MS = 60 * 1000L
    }

    private val handler = Handler(Looper.getMainLooper())
    private val progressTicker = object : Runnable {
        override fun run() {
            FastingNotificationManager.refreshProgress(this@FastingForegroundService)
            handler.postDelayed(this, PROGRESS_INTERVAL_MS)
        }
    }

    override fun onCreate() {
        super.onCreate()
        FastingNotificationManager.ensureChannels(this)
        ProgressRefreshReceiver.schedule(this)
        handler.postDelayed(progressTicker, PROGRESS_INTERVAL_MS)
    }

    override fun onDestroy() {
        handler.removeCallbacks(progressTicker)
        super.onDestroy()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            startForeground(
                FastingNotificationManager.PROGRESS_ID,
                FastingNotificationManager.buildFromSaved(this),
            )
        } catch (_: Throwable) {
            // Notification permission can be revoked while the service runs.
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
