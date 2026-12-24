package com.proboszcz.czasnapost

import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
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

    /**
     * The system gives only a few seconds after onTimeout() before it throws
     * ForegroundServiceDidNotStopInTimeException. Keep the card visible
     * (the periodic alarm refreshes it) and stop the service in time.
     */
    override fun onTimeout(startId: Int, fgsType: Int) {
        stopForeground(STOP_FOREGROUND_DETACH)
        stopSelf()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            val notification = FastingNotificationManager.buildFromSaved(this)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    FastingNotificationManager.PROGRESS_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
                )
            } else {
                startForeground(FastingNotificationManager.PROGRESS_ID, notification)
            }
        } catch (_: Throwable) {
            // Notification permission can be revoked while the service runs.
            stopSelf()
            return START_NOT_STICKY
        }
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
