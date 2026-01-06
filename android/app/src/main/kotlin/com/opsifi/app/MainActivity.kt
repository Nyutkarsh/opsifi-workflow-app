package com.opsifi.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Intent
import android.os.Build
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import me.leolin.shortcutbadger.ShortcutBadger

class MainActivity: FlutterActivity() {

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
//        val launcherClassName: String = "com.opsifi.in"
//        val intent = Intent("android.intent.action.BADGE_COUNT_UPDATE")
//        intent.putExtra("badge_count", 10)
//        intent.putExtra("badge_count_package_name", context.getPackageName())
//        intent.putExtra("badge_count_class_name", launcherClassName)
//        context.sendBroadcast(intent)
//        val badgeCount = 16
//        Log.e("asdasd","loaed error note")
//        ShortcutBadger.applyCount(this, badgeCount) //for 1.1.4+
//        createNotificationChannel()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channelId = "foreground_service_channel"
            val channelName = "Foreground Service Channel"
            val importance = NotificationManager.IMPORTANCE_LOW
            val channel = NotificationChannel(channelId, channelName, importance)
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.createNotificationChannel(channel)
        }
    }
//    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
//        GeneratedPluginRegistrant.registerWith(flutterEngine)
//    }
}
