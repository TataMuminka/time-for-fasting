package com.proboszcz.czasnapost

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Color
import android.media.AudioAttributes
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.roundToInt

/**
 * Owns the rich ongoing notification. Keeping it native means the background
 * loop receiver can update the same layout as the Flutter foreground without
 * fighting over notification id 3001.
 */
object FastingNotificationManager {
    const val CHANNEL_PROGRESS = "fasting_permanent_channel"
    const val CHANNEL_TRANSITION = "fasting_transition_v2"
    const val PROGRESS_ID = 3001
    const val TRANSITION_ID = 1002
    const val PREFS = "czas_na_post"
    private const val ACCENT = 0xFF2DD4BF.toInt()
    private const val KEY_ACTIVE = "notification_active"
    private const val KEY_REFRESH_SCHEDULED = "notification_refresh_scheduled"

    data class ProgressData(
        val title: String,
        val plan: String,
        val detail1: String,
        val detail2: String,
        val progress: Int,
        val chronometerBase: Long,
        val countDown: Boolean,
        val accentColor: Int = ACCENT,
        val progressStart: Long = 0L,
        val progressEnd: Long = 0L,
    )

    fun ensureChannels(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        try {
            createChannels(context)
        } catch (_: Throwable) {
            // A broken channel setting must never take the app down.
        }
    }

    private fun createChannels(context: Context) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val stored = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        val progress = NotificationChannel(
            CHANNEL_PROGRESS,
            stored.getString("channel_status_name", null)
                ?: context.getString(R.string.channel_fasting_status),
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = stored.getString("channel_status_description", null)
                ?: context.getString(R.string.channel_fasting_status_desc)
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        manager.createNotificationChannel(progress)

        val transition = NotificationChannel(
            CHANNEL_TRANSITION,
            stored.getString("channel_alerts_name", null)
                ?: context.getString(R.string.channel_fasting_alerts),
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = stored.getString("channel_alerts_description", null)
                ?: context.getString(R.string.channel_fasting_alerts_desc)
            setSound(
                Settings.System.DEFAULT_NOTIFICATION_URI,
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            enableVibration(true)
            setShowBadge(false)
        }
        manager.createNotificationChannel(transition)
    }

    fun showProgress(context: Context, data: ProgressData) {
        ensureChannels(context)
        val current = data.copy(progress = progressFor(data))
        persist(context, current)
        markActive(context)
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        try {
            manager.notify(PROGRESS_ID, buildProgress(context, current))
        } catch (_: Throwable) {
            // Keep the timer alive even if a vendor rejects a custom view.
        }
    }

    /// Recomputes the bar from the saved phase bounds. The foreground service
    /// and the refresh alarm call this periodically; no Flutter isolate is
    /// needed while the app is in the background.
    fun refreshProgress(context: Context) {
        if (!isActive(context)) return
        val saved = load(context) ?: return
        showProgress(context, saved)
    }

    fun showFromSaved(context: Context) {
        ensureChannels(context)
        val data = load(context) ?: placeholder()
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        try {
            manager.notify(PROGRESS_ID, buildProgress(context, data))
        } catch (_: Throwable) {
            // Keep the timer alive even if a vendor rejects a custom view.
        }
    }

    fun buildFromSaved(context: Context): Notification {
        ensureChannels(context)
        return buildProgress(context, load(context) ?: placeholder())
    }

    fun cancelProgress(context: Context) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(PROGRESS_ID)
        manager.cancel(TRANSITION_ID)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean(KEY_ACTIVE, false)
            .putBoolean(KEY_REFRESH_SCHEDULED, false)
            .apply()
        ProgressRefreshReceiver.cancel(context)
    }

    fun isActive(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getBoolean(KEY_ACTIVE, false)

    fun showTransition(
        context: Context,
        title: String,
        body: String,
        sound: Boolean,
        accentColor: Int = ACCENT,
    ) {
        ensureChannels(context)
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = NotificationCompat.Builder(context, CHANNEL_TRANSITION)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(accentColor)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setContentIntent(openApp(context, TRANSITION_ID))
            .setAutoCancel(true)
            .setOnlyAlertOnce(false)
            .setTimeoutAfter(30_000L)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
        if (sound) {
            builder.setSilent(false)
            builder.setDefaults(NotificationCompat.DEFAULT_SOUND)
        } else {
            builder.setSilent(true)
        }
        try {
            manager.notify(TRANSITION_ID, builder.build())
        } catch (_: Throwable) {
            // A vendor may reject the alert; the ongoing card is unaffected.
        }
    }

    fun loopProgress(
        context: Context,
        phase: String,
        plan: String,
        fastingHours: Double,
        eatingHours: Double,
        scheduledAt: Long,
        fastingTitle: String,
        eatingTitle: String,
        nextFastLabel: String,
        targetLabel: String,
        endLabel: String,
        startLabel: String,
        fastLabel: String,
        breakLabel: String,
        accentColor: Int = ACCENT,
    ): ProgressData {
        return if (phase == "eating") {
            val nextFast = scheduledAt + (eatingHours * 3_600_000L).toLong()
            ProgressData(
                title = eatingTitle,
                plan = plan,
                detail1 = "$nextFastLabel ${formatClock(nextFast)}",
                detail2 = "$fastLabel ${formatHours(fastingHours)} · " +
                    "$breakLabel ${formatHours(eatingHours)}",
                progress = 0,
                chronometerBase = nextFast,
                countDown = true,
                accentColor = accentColor,
                progressStart = nextFast - (eatingHours * 3_600_000L).toLong(),
                progressEnd = nextFast,
            )
        } else {
            val fastEnd = scheduledAt + (fastingHours * 3_600_000L).toLong()
            ProgressData(
                title = fastingTitle,
                plan = plan,
                detail1 = "$targetLabel ${formatHours(fastingHours)} · " +
                    "$endLabel ${formatClock(fastEnd)}",
                detail2 = "$startLabel ${formatClock(scheduledAt)}",
                progress = 0,
                chronometerBase = scheduledAt,
                countDown = false,
                accentColor = accentColor,
                progressStart = scheduledAt,
                progressEnd = fastEnd,
            )
        }
    }

    fun formatHours(hours: Double): String {
        val totalMinutes = (hours * 60).roundToInt().coerceAtLeast(0)
        return String.format(
            Locale.US,
            "%d:%02d",
            totalMinutes / 60,
            totalMinutes % 60,
        )
    }

    fun formatClock(millis: Long): String =
        SimpleDateFormat("HH:mm", Locale.getDefault()).format(Date(millis))

    private fun progressFor(data: ProgressData): Int {
        if (data.progressEnd <= data.progressStart) {
            return data.progress.coerceIn(0, 100)
        }
        val now = System.currentTimeMillis()
        return ((now - data.progressStart).toDouble() /
            (data.progressEnd - data.progressStart) * 100)
            .roundToInt()
            .coerceIn(0, 100)
    }

    private fun placeholder(): ProgressData {
        val now = System.currentTimeMillis()
        return ProgressData(
            title = "Czas na Post",
            plan = "",
            detail1 = "",
            detail2 = "",
            progress = 0,
            chronometerBase = now,
            countDown = false,
        )
    }

    private fun buildProgress(context: Context, data: ProgressData): Notification {
        val collapsed = RemoteViews(context.packageName, R.layout.notification_fasting_collapsed)
        val expanded = RemoteViews(context.packageName, R.layout.notification_fasting_expanded)
        val night = isNight(context)
        val primary = if (night) Color.WHITE else Color.rgb(24, 40, 44)
        val secondary = if (night) Color.rgb(190, 208, 210) else Color.rgb(78, 98, 102)
        applyViews(collapsed, data, primary, secondary, expanded = false)
        applyViews(expanded, data, primary, secondary, expanded = true)

        return NotificationCompat.Builder(context, CHANNEL_PROGRESS)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(data.accentColor)
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setContentIntent(openApp(context, PROGRESS_ID))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setShowWhen(false)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .build()
    }

    private fun applyViews(
        views: RemoteViews,
        data: ProgressData,
        primary: Int,
        secondary: Int,
        expanded: Boolean,
    ) {
        views.setTextViewText(R.id.notification_title, data.title)
        views.setTextColor(R.id.notification_title, primary)
        views.setTextViewText(R.id.notification_plan, data.plan)
        views.setTextColor(R.id.notification_plan, primary)
        views.setViewVisibility(
            R.id.notification_plan,
            if (data.plan.isBlank()) android.view.View.GONE else android.view.View.VISIBLE,
        )
        views.setTextColor(R.id.notification_time, primary)
        // Chronometer uses elapsedRealtime, not a Unix timestamp. Convert the
        // wall-clock start/next time once, so a resumed notification keeps
        // ticking from the right point instead of showing a negative offset.
        val nowWall = System.currentTimeMillis()
        val base = if (data.countDown) {
            SystemClock.elapsedRealtime() + (data.chronometerBase - nowWall)
        } else {
            SystemClock.elapsedRealtime() - (nowWall - data.chronometerBase)
        }
        views.setChronometer(R.id.notification_time, base, null, true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            views.setChronometerCountDown(R.id.notification_time, data.countDown)
        }
        views.setProgressBar(
            R.id.notification_progress,
            100,
            data.progress.coerceIn(0, 100),
            false,
        )
        views.setColorStateList(
            R.id.notification_progress,
            "setProgressTintList",
            ColorStateList.valueOf(data.accentColor),
        )
        views.setColorStateList(
            R.id.notification_plan,
            "setBackgroundTintList",
            ColorStateList.valueOf(
                Color.argb(
                    0x33,
                    Color.red(data.accentColor),
                    Color.green(data.accentColor),
                    Color.blue(data.accentColor),
                ),
            ),
        )
        if (expanded) {
            views.setTextViewText(R.id.notification_detail1, data.detail1)
            views.setTextColor(R.id.notification_detail1, secondary)
            views.setTextViewText(R.id.notification_detail2, data.detail2)
            views.setTextColor(R.id.notification_detail2, secondary)
        }
    }

    private fun openApp(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun isNight(context: Context): Boolean {
        val mode = context.resources.configuration.uiMode and
            Configuration.UI_MODE_NIGHT_MASK
        return mode == Configuration.UI_MODE_NIGHT_YES
    }

    private fun markActive(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(KEY_ACTIVE, true).apply()
        if (!prefs.getBoolean(KEY_REFRESH_SCHEDULED, false)) {
            prefs.edit().putBoolean(KEY_REFRESH_SCHEDULED, true).apply()
            ProgressRefreshReceiver.schedule(context)
        }
    }

    private fun persist(context: Context, data: ProgressData) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString("notification_title", data.title)
            .putString("notification_plan", data.plan)
            .putString("notification_detail1", data.detail1)
            .putString("notification_detail2", data.detail2)
            .putInt("notification_progress", data.progress)
            .putLong("notification_chronometer", data.chronometerBase)
            .putBoolean("notification_count_down", data.countDown)
            .putInt("notification_accent", data.accentColor)
            .putLong("notification_progress_start", data.progressStart)
            .putLong("notification_progress_end", data.progressEnd)
            .apply()
    }

    private fun load(context: Context): ProgressData? {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val title = prefs.getString("notification_title", null) ?: return null
        return ProgressData(
            title = title,
            plan = prefs.getString("notification_plan", "") ?: "",
            detail1 = prefs.getString("notification_detail1", "") ?: "",
            detail2 = prefs.getString("notification_detail2", "") ?: "",
            progress = prefs.getInt("notification_progress", 0),
            chronometerBase = prefs.getLong("notification_chronometer", System.currentTimeMillis()),
            countDown = prefs.getBoolean("notification_count_down", false),
            accentColor = prefs.getInt("notification_accent", ACCENT),
            progressStart = prefs.getLong("notification_progress_start", 0L),
            progressEnd = prefs.getLong("notification_progress_end", 0L),
        )
    }
}
