package com.proboszcz.czasnapost

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Keeps the progress bar of the ongoing notification fresh even when the
 * foreground service is stopped by the system. The alarm is cheap and only
 * runs while a notification is marked active.
 */
class ProgressRefreshReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_REFRESH = "com.proboszcz.czasnapost.REFRESH_PROGRESS"
        const val REQUEST_CODE = 5002
        const val INTERVAL_MS = 5 * 60 * 1000L

        fun schedule(context: Context) {
            val intent = Intent(context, ProgressRefreshReceiver::class.java).apply {
                action = ACTION_REFRESH
            }
            val pending = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val at = System.currentTimeMillis() + INTERVAL_MS
            try {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            } catch (_: Throwable) {
                // Some vendors reject alarm changes; the service ticker is the
                // fallback while the process is alive.
            }
        }

        fun cancel(context: Context) {
            val intent = Intent(context, ProgressRefreshReceiver::class.java).apply {
                action = ACTION_REFRESH
            }
            val pending = PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            manager.cancel(pending)
            pending.cancel()
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_REFRESH) return
        if (!FastingNotificationManager.isActive(context)) return
        FastingNotificationManager.refreshProgress(context)
        if (FastingNotificationManager.isActive(context)) {
            schedule(context)
        }
    }
}
