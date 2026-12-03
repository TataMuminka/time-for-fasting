package com.proboszcz.czasnapost

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import kotlin.math.abs

/**
 * Native loop ticker. It keeps alternating the rich notification between
 * fasting and eating even when the Flutter isolate is paused in the
 * background. It also catches up several missed cycles at once after Doze or
 * a reboot, so the notification never stays on a phase that already ended.
 */
class LoopAlarmReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_LOOP = "com.proboszcz.czasnapost.LOOP_ALARM"
        const val REQUEST_CODE = 5001
        private const val RECENT_TRANSITION_MS = 15 * 60 * 1000L
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_LOOP) return
        val fastingHours = (intent.extras?.get("fasting_hours") as? Number)?.toDouble() ?: 0.0
        val eatingHours = (intent.extras?.get("eating_hours") as? Number)?.toDouble() ?: 0.0
        if (fastingHours <= 0.0 || eatingHours <= 0.0) return

        val mode = intent.getStringExtra("mode")?.trim().orEmpty()
        val plan = mode.ifBlank { "—" }
        val eatingTitle = intent.getStringExtra("eating_title") ?: "Przerwa na jedzenie"
        val fastingTitle = intent.getStringExtra("fasting_title") ?: "Post trwa"
        val nextFastLabel = intent.getStringExtra("label_next_fast") ?: "Następny post"
        val targetLabel = intent.getStringExtra("label_target") ?: "Cel"
        val endLabel = intent.getStringExtra("label_end") ?: "Koniec"
        val startLabel = intent.getStringExtra("label_start") ?: "Start"
        val fastLabel = intent.getStringExtra("label_fast") ?: "Post"
        val breakLabel = intent.getStringExtra("label_break") ?: "Przerwa"
        val alertFastEnd = intent.getStringExtra("alert_fast_end") ?: "Post ukończony"
        val alertFastStart = intent.getStringExtra("alert_fast_start") ?: "Nowy post rozpoczęty"
        val accentColor = intent.getIntExtra("accent_color", 0xFF2DD4BF.toInt())

        val now = System.currentTimeMillis()
        val fastingMs = (fastingHours * 3_600_000L).toLong()
        val eatingMs = (eatingHours * 3_600_000L).toLong()
        var phase = intent.getStringExtra("phase") ?: "eating"
        var phaseStart = intent.getLongExtra("scheduled_at", now)
        if (phaseStart <= 0L) phaseStart = now

        // The alarm can be late by one or more whole cycles (Doze, battery
        // saver, device asleep). Advance to the phase that is active now
        // instead of replaying every missed transition.
        var guard = 0
        while (guard++ < 1000) {
            val length = if (phase == "eating") eatingMs else fastingMs
            val end = phaseStart + length
            if (now < end) break
            phaseStart = end
            phase = if (phase == "eating") "fasting" else "eating"
        }

        val data = FastingNotificationManager.loopProgress(
            context = context,
            phase = phase,
            plan = plan,
            fastingHours = fastingHours,
            eatingHours = eatingHours,
            scheduledAt = phaseStart,
            fastingTitle = fastingTitle,
            eatingTitle = eatingTitle,
            nextFastLabel = nextFastLabel,
            targetLabel = targetLabel,
            endLabel = endLabel,
            startLabel = startLabel,
            fastLabel = fastLabel,
            breakLabel = breakLabel,
            accentColor = accentColor,
        )
        FastingNotificationManager.showProgress(context, data)

        val nextAt = phaseStart + (if (phase == "eating") eatingMs else fastingMs)
        val prefs = context.getSharedPreferences(
            FastingNotificationManager.PREFS,
            Context.MODE_PRIVATE,
        )
        prefs.edit()
            .putString("loop_phase", phase)
            .putLong("loop_phase_started_at", phaseStart)
            .putLong("loop_next_at", nextAt)
            .putInt("loop_accent", accentColor)
            .apply()

        val sound = if (phase == "eating") {
            intent.getBooleanExtra("sound_fast_end", true)
        } else {
            intent.getBooleanExtra("sound_cycle_start", true)
        }
        val recentlyTransitioned = now >= phaseStart &&
            now - phaseStart <= RECENT_TRANSITION_MS
        val handledAt = prefs.getLong("flutter_handled_transition", 0L)
        val handledByFlutter = handledAt > 0L &&
            abs(handledAt - phaseStart) < RECENT_TRANSITION_MS
        if (sound && recentlyTransitioned && !handledByFlutter) {
            prefs.edit()
                .putLong("last_native_transition", phaseStart)
                .putLong("flutter_handled_transition", 0L)
                .apply()
            FastingNotificationManager.showTransition(
                context,
                if (phase == "eating") alertFastEnd else alertFastStart,
                if (phase == "eating") "$eatingTitle · $plan" else "$fastingTitle · $plan",
                true,
                accentColor,
            )
        }

        val nextPhase = if (phase == "eating") "fasting" else "eating"
        val nextIntent = Intent(context, LoopAlarmReceiver::class.java).apply {
            action = ACTION_LOOP
            putExtras(intent)
            putExtra("phase", nextPhase)
            putExtra("scheduled_at", nextAt)
        }
        val pending = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            nextIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (Build.VERSION.SDK_INT >= 31 && !manager.canScheduleExactAlarms()) {
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextAt, pending)
        } else {
            manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextAt, pending)
        }
    }
}
