package com.proboszcz.czasnapost

import android.Manifest
import android.app.AlarmManager
import android.app.LocaleManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.LocaleList
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.proboszcz.czasnapost/native_bridge"
    private val prefs by lazy {
        getSharedPreferences("czas_na_post", Context.MODE_PRIVATE)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        applyStoredLocale()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        FastingNotificationManager.ensureChannels(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "showFastingNotification" -> {
                        val args = call.arguments as? Map<*, *>
                        try {
                            FastingNotificationManager.showProgress(
                                this,
                                FastingNotificationManager.ProgressData(
                                    title = args?.get("title") as? String ?: "Czas na Post",
                                    plan = args?.get("plan") as? String ?: "",
                                    detail1 = args?.get("detail1") as? String ?: "",
                                    detail2 = args?.get("detail2") as? String ?: "",
                                    progress = (args?.get("progress") as? Number)?.toInt() ?: 0,
                                    chronometerBase = (args?.get("chronometerBase") as? Number)?.toLong()
                                        ?: System.currentTimeMillis(),
                                    countDown = args?.get("countDown") as? Boolean ?: false,
                                    accentColor = (args?.get("accentColor") as? Number)?.toInt()
                                        ?: 0xFF2DD4BF.toInt(),
                                    progressStart = (args?.get("progressStart") as? Number)?.toLong()
                                        ?: 0L,
                                    progressEnd = (args?.get("progressEnd") as? Number)?.toLong()
                                        ?: 0L,
                                ),
                            )
                            result.success(true)
                        } catch (_: Throwable) {
                            result.success(false)
                        }
                    }
                    "cancelFastingNotification" -> {
                        FastingNotificationManager.cancelProgress(this)
                        result.success(true)
                    }
                    "consumeNativeTransition" -> {
                        val millis = prefs.getLong("last_native_transition", 0L)
                        if (millis > 0L) {
                            prefs.edit().remove("last_native_transition").apply()
                        }
                        result.success(if (millis > 0L) millis else null)
                    }
                    "getMaterialYouColors" -> {
                        if (Build.VERSION.SDK_INT < 31) {
                            result.success(null)
                        } else {
                            try {
                                val toneIds = intArrayOf(
                                    android.R.color.system_accent1_1000,
                                    android.R.color.system_accent1_900,
                                    android.R.color.system_accent1_800,
                                    android.R.color.system_accent1_700,
                                    android.R.color.system_accent1_600,
                                    android.R.color.system_accent1_500,
                                    android.R.color.system_accent1_400,
                                    android.R.color.system_accent1_300,
                                    android.R.color.system_accent1_200,
                                    android.R.color.system_accent1_100,
                                    android.R.color.system_accent1_50,
                                    android.R.color.system_accent1_10,
                                    android.R.color.system_accent1_0,
                                    android.R.color.system_accent2_1000,
                                    android.R.color.system_accent2_900,
                                    android.R.color.system_accent2_800,
                                    android.R.color.system_accent2_700,
                                    android.R.color.system_accent2_600,
                                    android.R.color.system_accent2_500,
                                    android.R.color.system_accent2_400,
                                    android.R.color.system_accent2_300,
                                    android.R.color.system_accent2_200,
                                    android.R.color.system_accent2_100,
                                    android.R.color.system_accent2_50,
                                    android.R.color.system_accent2_10,
                                    android.R.color.system_accent2_0,
                                    android.R.color.system_accent3_1000,
                                    android.R.color.system_accent3_900,
                                    android.R.color.system_accent3_800,
                                    android.R.color.system_accent3_700,
                                    android.R.color.system_accent3_600,
                                    android.R.color.system_accent3_500,
                                    android.R.color.system_accent3_400,
                                    android.R.color.system_accent3_300,
                                    android.R.color.system_accent3_200,
                                    android.R.color.system_accent3_100,
                                    android.R.color.system_accent3_50,
                                    android.R.color.system_accent3_10,
                                    android.R.color.system_accent3_0,
                                    android.R.color.system_neutral1_1000,
                                    android.R.color.system_neutral1_900,
                                    android.R.color.system_neutral1_800,
                                    android.R.color.system_neutral1_700,
                                    android.R.color.system_neutral1_600,
                                    android.R.color.system_neutral1_500,
                                    android.R.color.system_neutral1_400,
                                    android.R.color.system_neutral1_300,
                                    android.R.color.system_neutral1_200,
                                    android.R.color.system_neutral1_100,
                                    android.R.color.system_neutral1_50,
                                    android.R.color.system_neutral1_10,
                                    android.R.color.system_neutral1_0,
                                    android.R.color.system_neutral2_1000,
                                    android.R.color.system_neutral2_900,
                                    android.R.color.system_neutral2_800,
                                    android.R.color.system_neutral2_700,
                                    android.R.color.system_neutral2_600,
                                    android.R.color.system_neutral2_500,
                                    android.R.color.system_neutral2_400,
                                    android.R.color.system_neutral2_300,
                                    android.R.color.system_neutral2_200,
                                    android.R.color.system_neutral2_100,
                                    android.R.color.system_neutral2_50,
                                    android.R.color.system_neutral2_10,
                                    android.R.color.system_neutral2_0,
                                )
                                result.success(toneIds.map { getColor(it) })
                            } catch (_: Throwable) {
                                result.success(null)
                            }
                        }
                    }
                    "showPhaseAlert" -> {
                        val args = call.arguments as? Map<*, *>
                        FastingNotificationManager.showTransition(
                            this,
                            args?.get("title") as? String ?: "",
                            args?.get("body") as? String ?: "",
                            args?.get("sound") as? Boolean ?: true,
                            (args?.get("accentColor") as? Number)?.toInt()
                                ?: 0xFF2DD4BF.toInt(),
                        )
                        result.success(true)
                    }
                    "markTransitionHandled" -> {
                        val millis = (call.arguments as? Number)?.toLong() ?: 0L
                        prefs.edit().putLong("flutter_handled_transition", millis).apply()
                        result.success(true)
                    }
                    "setAppLocale" -> {
                        val args = call.arguments as? Map<*, *>
                        val language = args?.get("language") as? String
                        applyAppLocale(language)
                        val editor = prefs.edit()
                        (args?.get("statusName") as? String)?.let {
                            editor.putString("channel_status_name", it)
                        }
                        (args?.get("statusDescription") as? String)?.let {
                            editor.putString("channel_status_description", it)
                        }
                        (args?.get("alertsName") as? String)?.let {
                            editor.putString("channel_alerts_name", it)
                        }
                        (args?.get("alertsDescription") as? String)?.let {
                            editor.putString("channel_alerts_description", it)
                        }
                        editor.apply()
                        FastingNotificationManager.ensureChannels(this)
                        result.success(true)
                    }
                    "isNotificationsAllowed" -> result.success(notificationsAllowed())
                    "requestPermissionToSendNotifications" -> {
                        requestNotifications()
                        result.success(true)
                    }
                    "requestExactAlarmPermission" -> {
                        requestExactAlarm()
                        result.success(true)
                    }
                    "showNotificationConfigPage" -> {
                        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        }
                        startActivity(intent)
                        result.success(true)
                    }
                    "updateContext" -> {
                        prefs.edit()
                            .putString("context_data", call.arguments as? String)
                            .apply()
                        result.success(true)
                    }
                    "setActiveGroupId" -> {
                        val args = call.arguments as? Map<*, *>
                        prefs.edit()
                            .putString("active_group_id", args?.get("groupId") as? String)
                            .apply()
                        result.success(true)
                    }
                    "drainPendingHistory" -> {
                        result.success(mapOf("history" to emptyMap<String, Any>()))
                    }
                    "ackPendingHistory" -> {
                        prefs.edit().remove("pending_history").apply()
                        result.success(true)
                    }
                    "startFastingService" -> {
                        val intent = Intent(this, FastingForegroundService::class.java)
                        ContextCompat.startForegroundService(this, intent)
                        result.success(true)
                    }
                    "stopFastingService" -> {
                        stopService(Intent(this, FastingForegroundService::class.java))
                        result.success(true)
                    }
                    "scheduleLoopAlarm" -> {
                        val args = call.arguments as? Map<*, *>
                        val nextAt = (args?.get("nextAtMillis") as? Number)?.toLong()
                            ?: System.currentTimeMillis()
                        val alarmIntent = Intent(this, LoopAlarmReceiver::class.java).apply {
                            action = LoopAlarmReceiver.ACTION_LOOP
                            putExtra("mode", args?.get("mode") as? String)
                            putExtra("phase", args?.get("phase") as? String)
                            putExtra("fasting_hours", (args?.get("fastingHours") as? Number)?.toDouble() ?: 0.0)
                            putExtra("eating_hours", (args?.get("eatingHours") as? Number)?.toDouble() ?: 0.0)
                            putExtra("eating_title", args?.get("eatingTitle") as? String)
                            putExtra("fasting_title", args?.get("fastingTitle") as? String)
                            putExtra("eating_body", args?.get("eatingBody") as? String)
                            putExtra("fasting_body", args?.get("fastingBody") as? String)
                            putExtra("label_next_fast", args?.get("labelNextFast") as? String)
                            putExtra("label_target", args?.get("labelTarget") as? String)
                            putExtra("label_end", args?.get("labelEnd") as? String)
                            putExtra("label_start", args?.get("labelStart") as? String)
                            putExtra("label_fast", args?.get("labelFast") as? String)
                            putExtra("label_break", args?.get("labelBreak") as? String)
                            putExtra("alert_fast_end", args?.get("alertFastEnd") as? String)
                            putExtra("alert_fast_start", args?.get("alertFastStart") as? String)
                            putExtra(
                                "sound_fast_end",
                                args?.get("soundFastEnd") as? Boolean ?: true,
                            )
                            putExtra(
                                "sound_cycle_start",
                                args?.get("soundCycleStart") as? Boolean ?: true,
                            )
                            putExtra(
                                "accent_color",
                                (args?.get("accentColor") as? Number)?.toInt()
                                    ?: 0xFF2DD4BF.toInt(),
                            )
                            putExtra("scheduled_at", nextAt)
                        }
                        val pending = PendingIntent.getBroadcast(
                            this,
                            LoopAlarmReceiver.REQUEST_CODE,
                            alarmIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                        )
                        val manager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        if (Build.VERSION.SDK_INT >= 31 && !manager.canScheduleExactAlarms()) {
                            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextAt, pending)
                        } else {
                            manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, nextAt, pending)
                        }
                        result.success(true)
                    }
                    "scheduleFastEndAlarm" -> {
                        val args = call.arguments as? Map<*, *>
                        val at = (args?.get("atMillis") as? Number)?.toLong() ?: 0L
                        if (at <= 0L) {
                            result.success(false)
                        } else {
                            prefs.edit()
                                .putLong(FastEndReceiver.KEY_SCHEDULED_AT, at)
                                .apply()
                            val title = args?.get("title") as? String ?: ""
                            val body = args?.get("body") as? String ?: ""
                            val sound = args?.get("sound") as? Boolean ?: true
                            val accent = (args?.get("accentColor") as? Number)?.toInt()
                                ?: 0xFF2DD4BF.toInt()
                            val intent = Intent(this, FastEndReceiver::class.java).apply {
                                action = FastEndReceiver.ACTION_FAST_END
                                putExtra("scheduled_at", at)
                                putExtra("title", title)
                                putExtra("body", body)
                                putExtra("sound", sound)
                                putExtra("accent_color", accent)
                            }
                            val pending = PendingIntent.getBroadcast(
                                this,
                                FastEndReceiver.REQUEST_CODE,
                                intent,
                                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                            )
                            val manager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                            if (Build.VERSION.SDK_INT >= 31 && !manager.canScheduleExactAlarms()) {
                                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
                            } else {
                                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
                            }
                            result.success(true)
                        }
                    }
                    "cancelFastEndAlarm" -> {
                        prefs.edit().remove(FastEndReceiver.KEY_SCHEDULED_AT).apply()
                        FastEndReceiver.cancel(this)
                        result.success(true)
                    }
                    "cancelLoopAlarm" -> {
                        val alarmIntent = Intent(this, LoopAlarmReceiver::class.java).apply {
                            action = LoopAlarmReceiver.ACTION_LOOP
                        }
                        val pending = PendingIntent.getBroadcast(
                            this,
                            LoopAlarmReceiver.REQUEST_CODE,
                            alarmIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                        )
                        val manager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
                        manager.cancel(pending)
                        pending.cancel()
                        result.success(true)
                    }
                    "clearGroupNotifications" -> result.success(true)
                    else -> result.notImplemented()
                }
            }
    }

    private fun applyStoredLocale() {
        if (Build.VERSION.SDK_INT < 33) return
        val language = prefs.getString("flutter.locale", null) ?: return
        applyAppLocale(language)
    }

    private fun applyAppLocale(language: String?) {
        if (Build.VERSION.SDK_INT < 33) return
        if (language !in setOf("pl", "en", "hi", "de")) return
        try {
            val manager = getSystemService(LocaleManager::class.java)
            val current = manager.applicationLocales
            if (current.isEmpty || current[0].language != language) {
                manager.applicationLocales = LocaleList.forLanguageTags(language)
            }
        } catch (_: Throwable) {
            // Per-app language is optional; the in-app language still works.
        }
    }

    private fun notificationsAllowed(): Boolean {
        if (Build.VERSION.SDK_INT < 33) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.POST_NOTIFICATIONS,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestNotifications() {
        if (Build.VERSION.SDK_INT >= 33) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                1001,
            )
        }
    }

    private fun requestExactAlarm() {
        if (Build.VERSION.SDK_INT < 31) return
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (alarmManager.canScheduleExactAlarms()) return
        val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
            data = Uri.parse("package:$packageName")
        }
        startActivity(intent)
    }
}
