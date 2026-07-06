import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../repositories/pair_repository.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  // Background tap handling can be expanded to deep-link into a thread.
}

class NotificationService {
  NotificationService({required PairRepository pairRepository})
    : _pairRepository = pairRepository;

  final PairRepository _pairRepository;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const _channelId = 'pairpulse_prompts';

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    const channel = AndroidNotificationChannel(
      _channelId,
      'Pair Prompts',
      description: 'Prompt and partner activity notifications',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen((_) {});
  }

  Future<void> requestPermissions() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
  }

  Future<void> syncToken(String uid) async {
    final token = await FirebaseMessaging.instance.getToken();
    await _pairRepository.updateFcmToken(uid: uid, token: token);
    FirebaseMessaging.instance.onTokenRefresh.listen(
      (newToken) => _pairRepository.updateFcmToken(uid: uid, token: newToken),
    );
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final data = message.data;
    final payload = jsonEncode(data);

    final title = message.notification?.title ?? data['title'] ?? 'PairPulse';
    final body =
        message.notification?.body ??
        data['body'] ??
        'Your partner shared an update.';

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Pair Prompts',
        channelDescription: 'Prompt and partner activity notifications',
        importance: Importance.high,
        priority: Priority.high,
        actions: const [
          AndroidNotificationAction('quick_1', 'I am working'),
          AndroidNotificationAction('quick_2', 'On break'),
          AndroidNotificationAction('quick_3', 'In a call'),
          AndroidNotificationAction('quick_4', 'Outside'),
          AndroidNotificationAction(
            'reply',
            'Reply',
            inputs: [AndroidNotificationActionInput(label: 'Type update')],
          ),
        ],
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      '$title',
      '$body',
      details,
      payload: payload,
    );
  }

  Future<void> _onNotificationResponse(NotificationResponse response) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    final payload = response.payload;
    if (payload == null || payload.isEmpty) {
      return;
    }

    final data = jsonDecode(payload) as Map<String, dynamic>;
    final pairId = data['pairId'] as String?;
    if (pairId == null || pairId.isEmpty) {
      return;
    }

    final quickReply = switch (response.actionId) {
      'quick_1' => 'I am working right now.',
      'quick_2' => 'Taking a short break.',
      'quick_3' => 'Currently in a call.',
      'quick_4' => 'Out for a bit, will update soon.',
      _ => response.input?.trim() ?? '',
    };

    if (quickReply.isEmpty) {
      return;
    }

    await _pairRepository.sendActivity(
      pairId: pairId,
      senderId: user.uid,
      senderName: user.displayName ?? 'Partner',
      message: quickReply,
      type: 'quick_reply',
    );
  }
}
