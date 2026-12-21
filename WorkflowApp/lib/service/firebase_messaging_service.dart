import 'dart:convert';
import 'dart:io';

import 'package:opsifi_flutter/service/notification_service.dart';
import 'package:opsifi_flutter/utils/global.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class FirebaseMessagingService with WidgetsBindingObserver {
  static final FirebaseMessagingService _instance =
      FirebaseMessagingService._internal();
  factory FirebaseMessagingService() => _instance;
  FirebaseMessagingService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final NotificationService _notificationService = NotificationService();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isAppInForeground = true;
  DateTime? _lastNotificationTime;

  /// Initialize Firebase Messaging Service
  Future<void> initialize() async {
    try {
      // Skip on web
      if (kIsWeb) {
        print('🌐 Running on Web - Skipping FCM initialization');
        return;
      }

      // Check if Firebase services are available first
      bool servicesAvailable = await _checkFirebaseServicesAvailability();
      if (!servicesAvailable) {
        print(
            '🔧 Firebase services not available - skipping full initialization');
        return;
      }

      // Request notification permissions
      await _requestPermissions();

      // Initialize local notifications with custom channel
      await _initializeLocalNotifications();

      // Add app lifecycle observer
      WidgetsBinding.instance.addObserver(this);

      // Disable automatic notification display by Firebase
      // This prevents double notifications
      await _firebaseMessaging.setForegroundNotificationPresentationOptions(
        alert: false, // Disable Firebase's automatic foreground notifications
        badge: false,
        sound: false,
      );

      // Setup message handlers
      await _setupMessageHandlers();

      // Get and log FCM token
      final String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        print('📱 FCM Token: $token');
        // You can send this token to your server for targeted notifications
      }

      print('✅ Firebase Messaging Service initialized successfully');
    } catch (e) {
      print('❌ Error initializing Firebase Messaging: $e');
      // Don't rethrow - allow app to continue without FCM
    }
  }

  /// Check if Firebase services are available
  Future<bool> _checkFirebaseServicesAvailability() async {
    try {
      // Try to get FCM token as a connectivity test
      final String? token = await _firebaseMessaging.getToken();
      if (token == null) {
        print('⚠️ FCM Token is null - Firebase services may not be available');
        return false;
      }
      print('✅ Firebase services are available');
      return true;
    } catch (e) {
      print('⚠️ Firebase services check failed: $e');
      if (e.toString().contains('SERVICE_NOT_AVAILABLE')) {
        print('🔧 Google Play Services not available');
        return false;
      }
      return false;
    }
  }

  /// Request notification permissions
  Future<void> _requestPermissions() async {
    try {
      final NotificationSettings settings =
          await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        criticalAlert: false,
        carPlay: false,
        announcement: false,
      );

      print(
          '🔔 Notification permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ User granted notification permissions');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('⚠️ User granted provisional notification permissions');
      } else {
        print('❌ User declined or has not accepted notification permissions');
      }
    } catch (e) {
      print('❌ Error requesting permissions: $e');
      // Don't rethrow - continue without permissions if needed
    }
  }

  /// Initialize local notifications with high priority channel
  Future<void> _initializeLocalNotifications() async {
    try {
      // Android notification channel for high priority notifications
      // Channel ID changed to force new channel with custom sound (v2)
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'high_importance_fcm_channel_v2',
        'High Importance FCM Notifications',
        description:
            'This channel is used for important FCM notifications that should show as heads-up.',
        importance: Importance.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('notification_sound'),
        enableVibration: true,
        showBadge: true,
      );

      // Create the notification channel
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      print('✅ High priority notification channel created');
    } catch (e) {
      print('❌ Error creating notification channel: $e');
    }
  }

  /// Setup all message handlers
  Future<void> _setupMessageHandlers() async {
    try {
      // Handle messages when app is in foreground
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle messages when app is opened from background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      // Handle messages when app is opened from terminated state
      final RemoteMessage? initialMessage =
          await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpenedApp(initialMessage);
      }

      print('✅ Firebase message handlers setup complete');
    } catch (e) {
      print('❌ Error setting up message handlers: $e');
    }
  }

  /// Handle foreground messages (when app is open and visible)
  void _handleForegroundMessage(RemoteMessage message) async {
    print('📨 Received foreground FCM message:');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');
    print('🔍 App in foreground: $_isAppInForeground');

    try {
      // Prevent duplicate notifications within 2 seconds
      final now = DateTime.now();
      if (_lastNotificationTime != null &&
          now.difference(_lastNotificationTime!).inSeconds < 2) {
        print('🚫 Skipping duplicate notification - too soon since last one');
        return;
      }

      // Only show custom notification if app is truly in foreground
      if (_isAppInForeground) {
        _lastNotificationTime = now;
        await _showForegroundNotification(message);
      } else {
        print('🔕 App not in foreground, skipping custom notification');
      }
    } catch (e) {
      print('❌ Error showing foreground notification: $e');
    }
  }

  /// Handle messages when app is opened from notification
  void _handleMessageOpenedApp(RemoteMessage message) {
    print('📲 App opened from FCM notification:');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');

    // Handle navigation based on message data
    _handleNotificationTap(message);
  }

  /// Show custom notification for foreground messages
  Future<void> _showForegroundNotification(RemoteMessage message) async {
    try {
      final String title = message.notification?.title ?? 'New Notification';
      final String body = message.notification?.body ?? '';
      final Map<String, dynamic> data = message.data;

      // Create high priority notification details
      AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'high_importance_fcm_channel_v2',
        'High Importance FCM Notifications',
        channelDescription:
            'This channel is used for important FCM notifications that should show as heads-up.',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('notification_sound'),
        fullScreenIntent: true,
        category: AndroidNotificationCategory.message,
        visibility: NotificationVisibility.public,
        colorized: true,
        color: Color(0xFF2196F3), // Blue color
        largeIcon: DrawableResourceAndroidBitmap('opsifi_logo'),
        styleInformation: BigTextStyleInformation(
          body,
          htmlFormatBigText: true,
          contentTitle: title,
          htmlFormatContentTitle: true,
          summaryText: 'Opsifi App',
          htmlFormatSummaryText: true,
        ),
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
        sound: 'notification_sound.mp3',
      );

      NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Generate unique notification ID
      final int notificationId =
          DateTime.now().millisecondsSinceEpoch.remainder(100000);

      // Show the notification
      await _localNotifications.show(
        notificationId,
        title,
        body,
        notificationDetails,
        payload: jsonEncode({
          'type': data['type'] ?? 'notification',
          'action_id': data['action_id'] ?? '',
          'click_action': data['click_action'] ?? '',
          'screen': data['screen'] ?? '',
          'id': data['id'] ?? '',
        }),
      );

      print('✅ Foreground notification displayed with ID: $notificationId');

      // Update app badge (if supported)
      try {
        // You can integrate with app_badge_plus here
        print('🔢 Badge updated for new notification');
      } catch (e) {
        print('❌ Error updating app badge: $e');
      }
    } catch (e) {
      print('❌ Error in _showForegroundNotification: $e');
    }
  }

  /// Handle notification tap navigation
  void _handleNotificationTap(RemoteMessage message) {
    try {
      final Map<String, dynamic> data = message.data;
      final String type = data['type'] ?? '';
      final String actionId = data['action_id'] ?? '';

      // Use existing notification service click handler
      if (type.isNotEmpty && actionId.isNotEmpty) {
        _notificationService.onClickEvent(type, actionId);
      }
    } catch (e) {
      print('❌ Error handling notification tap: $e');
    }
  }

  /// Subscribe to FCM topics with retry mechanism
  Future<void> subscribeToTopics({
    required String tenantId,
    required String userId,
    int maxRetries = 3,
  }) async {
    if (kIsWeb) {
      print('🌐 Web platform - Skipping topic subscription');
      return;
    }

    try {
      // Check if Firebase services are available
      bool servicesAvailable = await _checkFirebaseServicesAvailability();
      if (!servicesAvailable) {
        print('🔧 Skipping topic subscription due to service unavailability');
        return;
      }

      // Subscribe to user-specific topic
      await _subscribeToTopicWithRetry(
        'noti_${tenantId}_$userId',
        'user-specific',
        maxRetries: maxRetries,
      );

      // Subscribe to tenant-wide topic
      await _subscribeToTopicWithRetry(
        'noti_$tenantId',
        'tenant-wide',
        maxRetries: maxRetries,
      );
    } catch (e) {
      print('❌ Error in subscribeToTopics: $e');

      // Handle specific Firebase errors
      if (e.toString().contains('SERVICE_NOT_AVAILABLE')) {
        print(
            '🔧 Google Play Services not available. Notifications may not work properly.');
        print(
            '💡 This is common on emulators or devices without Google Play Services.');
      } else if (e.toString().contains('NETWORK_ERROR')) {
        print('🌐 Network error. Check internet connectivity.');
      }

      // Don't throw the error to prevent app crash
    }
  }

  /// Subscribe to topic with retry mechanism
  Future<void> _subscribeToTopicWithRetry(
    String topic,
    String topicType, {
    int maxRetries = 3,
  }) async {
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        await _firebaseMessaging.subscribeToTopic(topic);
        print('✅ Subscribed to FCM $topicType topic: $topic');
        return; // Success, exit retry loop
      } catch (e) {
        print(
            '❌ Attempt $attempt/$maxRetries failed for $topicType topic ($topic): $e');

        // Check for specific SERVICE_NOT_AVAILABLE error
        if (e.toString().contains('SERVICE_NOT_AVAILABLE')) {
          print('🔧 Google Play Services unavailable for topic: $topic');
          print('💡 Stopping retry attempts for this topic');
          return; // Don't retry on service unavailable
        }

        if (attempt == maxRetries) {
          print(
              '🚫 Failed to subscribe to $topicType topic after $maxRetries attempts');
          return; // Give up after max attempts
        }

        // Wait before retrying (exponential backoff)
        await Future.delayed(Duration(seconds: attempt * 2));
      }
    }
  }

  /// Unsubscribe from FCM topics
  Future<void> unsubscribeFromTopics({
    required String tenantId,
    required String userId,
  }) async {
    if (kIsWeb) {
      print('🌐 Web platform - Skipping topic unsubscription');
      return;
    }

    try {
      // Unsubscribe from user-specific topic
      final String userTopic = 'noti_${tenantId}_$userId';
      await _firebaseMessaging.unsubscribeFromTopic(userTopic);
      print('✅ Unsubscribed from FCM topic: $userTopic');

      // Unsubscribe from tenant-wide topic
      final String tenantTopic = 'noti_$tenantId';
      await _firebaseMessaging.unsubscribeFromTopic(tenantTopic);
      print('✅ Unsubscribed from FCM topic: $tenantTopic');
    } catch (e) {
      print('❌ Error unsubscribing from FCM topics: $e');
    }
  }

  /// Get FCM token
  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('❌ Error getting FCM token: $e');
      return null;
    }
  }

  /// Handle token refresh
  void listenToTokenRefresh() {
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('🔄 FCM Token refreshed: $newToken');
      // Send new token to your server
    });
  }

  /// Set foreground notification presentation options for iOS
  Future<void> setForegroundNotificationPresentationOptions({
    bool alert = true,
    bool badge = true,
    bool sound = true,
  }) async {
    await _firebaseMessaging.setForegroundNotificationPresentationOptions(
      alert: alert,
      badge: badge,
      sound: sound,
    );
  }

  /// Handle app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        _isAppInForeground = true;
        print('🟢 App is in foreground - notifications will show as heads-up');
        break;
      case AppLifecycleState.paused:
        _isAppInForeground = false;
        print('🟡 App is paused - using system notifications');
        break;
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.inactive:
        _isAppInForeground = false;
        print('🔴 App is in background - using system notifications');
        break;
    }
  }

  /// Clean up observer
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📨 Handling background FCM message:');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Data: ${message.data}');

  // You can show a local notification here if needed
  // Note: Be careful with heavy operations in background handler
}
