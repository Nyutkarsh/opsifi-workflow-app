package com.opsifi.app

import android.app.Notification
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
        createNotificationChannels()
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)
            
            // High importance channel for FCM notifications
            val highImportanceChannel = NotificationChannel(
                "high_importance_fcm_channel",
                "High Importance FCM Notifications",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "This channel is used for important FCM notifications that should show as heads-up"
                enableVibration(true)
                setShowBadge(true)
                enableLights(true)
                lightColor = android.graphics.Color.BLUE
                setBypassDnd(false)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            }
            
            // Foreground service channel
            val foregroundChannel = NotificationChannel(
                "foreground_service_channel",
                "Foreground Service Channel",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "This channel is used for foreground service notifications"
                enableVibration(false)
                setShowBadge(false)
            }
            
            // Opsifi foreground service channel
            val opsifiChannel = NotificationChannel(
                "foreground_service_channel_opsifi",
                "OPSIFI Foreground Service",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "This channel is used for Opsifi foreground service notifications"
                enableVibration(false)
                setShowBadge(false)
            }

            // Create all channels
            notificationManager.createNotificationChannel(highImportanceChannel)
            notificationManager.createNotificationChannel(foregroundChannel)
            notificationManager.createNotificationChannel(opsifiChannel)
            // Remove the channel used by older app versions (before the rename)
            notificationManager.deleteNotificationChannel("foreground_service_channel_bkd")
            
            Log.d("MainActivity", "Notification channels created successfully")
        }
    }
}
