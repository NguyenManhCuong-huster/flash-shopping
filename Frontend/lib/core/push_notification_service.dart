import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../features/auth/auth_repository.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

/// Quản lý Firebase Cloud Messaging (FCM) và hiển thị thông báo hệ thống trên Android/iOS.
class PushNotificationService {
  PushNotificationService._();
  static final PushNotificationService instance = PushNotificationService._();

  static const _channelId = 'expiry_reminders';
  static const _channelName = 'Nhắc hạn sử dụng & Mua sắm';
  static const _channelDesc = 'Thông báo nhắc thực phẩm sắp hết hạn và cập nhật mua sắm';

  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _firebaseReady = false;
  String? _currentToken;
  StreamSubscription<String>? _tokenRefreshSub;

  /// Callback khi có thông báo đẩy đến lúc app đang mở (ví dụ làm mới số chưa đọc).
  VoidCallback? onForegroundMessage;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;

    try {
      await Firebase.initializeApp();
      _firebaseReady = true;
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('Firebase.initializeApp error: $e');
      return;
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );
    await _local.initialize(initSettings);

    final androidPlugin = _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.high,
      ),
    );

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    onForegroundMessage?.call();
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if (title == null && body == null) return;

    await _local.show(
      message.hashCode,
      title ?? 'Thông báo',
      body ?? '',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  /// Xin quyền thông báo, lấy FCM token và đăng ký với backend.
  Future<void> syncToken(AuthRepository authRepo) async {
    if (kIsWeb || !_firebaseReady) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);

      final androidPlugin = _local
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();

      final token = await messaging.getToken();
      final platform = Platform.isIOS ? 'ios' : 'android';
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        await authRepo.registerDevice(token, platform: platform);
      }

      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) async {
        if (newToken.isEmpty) return;
        _currentToken = newToken;
        try {
          await authRepo.registerDevice(newToken, platform: platform);
        } catch (_) {}
      });
    } catch (e) {
      debugPrint('PushNotificationService.syncToken error: $e');
    }
  }

  /// Hủy đăng ký token thiết bị trước khi đăng xuất.
  Future<void> clearToken(AuthRepository authRepo) async {
    if (kIsWeb || !_firebaseReady) return;
    try {
      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = null;
      final token = _currentToken ?? await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await authRepo.unregisterDevice(token);
      }
      _currentToken = null;
    } catch (e) {
      debugPrint('PushNotificationService.clearToken error: $e');
    }
  }
}
