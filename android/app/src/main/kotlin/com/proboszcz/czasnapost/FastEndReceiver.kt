package com.proboszcz.czasnapost

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import kotlin.math.abs

/**
 * Fires once when a single (non-looping) fast reaches its planned length.
 *
 * The Flutter ticker only runs while the app is in the foreground, so without
 * this alarm a fast that ends with the phone in a pocket stayed silent until
 * the app was opened again.
 */
class FastEndReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_FAST_END = "com.proboszcz.czasnapost.FAST_END"
        const val REQUEST_CODE = 5003
        const val KEY_SCHEDULED_AT = "fast_end_scheduled_at"
        private const val RECENT_TRANSITION_MS = 15 * 60 * 1000L

        fun schedule(context: Context, at: Long) {
            val pending = pendingIntent(context, at)
            val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            if (Build.VERSION.SDK_INT >= 31 && !manager.canScheduleExactAlarms()) {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            } else {
                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            }
        }

        fun cancel(context: Context) {
            val pending = pendingIntent(context, 0L)
            val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            manager.cancel(pending)
            pending.cancel()
        }

        private fun pendingIntent(context: Context, at: Long): PendingIntent {
            val intent = Intent(context, FastEndReceiver::class.java).apply {
                action = ACTION_FAST_END
                putExtra("scheduled_at", at)
            }
            return PendingIntent.getBroadcast(
                context,
                REQUEST_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_FAST_END) return
        val at = intent.getLongExtra("scheduled_at", 0L)
        val prefs = context.getSharedPreferences(
            FastingNotificationManager.PREFS,
            Context.MODE_PRIVATE,
        )
        // An alarm the user edited or cancelled must not fire for an old fast.
        val expected = prefs.getLong(KEY_SCHEDULED_AT, 0L)
        if (at <= 0L || at != expected) return
        prefs.edit().remove(KEY_SCHEDULED_AT).apply()

        // The Flutter ticker may have shown the alert moments earlier.
        val handledAt = prefs.getLong("flutter_handled_transition", 0L)
        val handledByFlutter = handledAt > 0L &&
            abs(handledAt - at) < RECENT_TRANSITION_MS
        if (handledByFlutter) return

        prefs.edit().putLong("last_native_transition", at).apply()
        val title = intent.getStringExtra("title") ?: "Post ukończony"
        val body = intent.getStringExtra("body") ?: ""
        val sound = intent.getBooleanExtra("sound", true)
        val accentColor = intent.getIntExtra("accent_color", 0xFF2DD4BF.toInt())
        FastingNotificationManager.showTransition(
            context,
            title,
            body,
            sound,
            accentColor,
        )
    }
}
