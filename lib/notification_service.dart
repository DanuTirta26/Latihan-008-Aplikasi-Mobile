import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'api_service.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

class NotificationService {
  static const _vapidKey =
      'BLCmxTiQ760ga-9Qegy4qBKaZYbrzB5d0kLVRKfPE3MCH7FCdychQP4fdXedT8SCdX8UUXFGSY5KpPbVUZQaptU';
  static bool _listening = false;

  static void show(String text) => messengerKey.currentState
      ?.showSnackBar(SnackBar(content: Text(text)));

  /// ask = true hanya saat user menekan tombol lonceng
  static Future<void> start({bool ask = false}) async {
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = ask
          ? await messaging.requestPermission()
          : await messaging.getNotificationSettings();
      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        if (ask) show('Izin notifikasi ditolak. Cek setelan situs di browser.');
        return;
      }
      final token = await messaging.getToken(vapidKey: _vapidKey);
      if (token == null) return;
      await ApiService.registerDevice(token);
      if (!_listening) {
        _listening = true;
        // App sedang dibuka: tampilkan di dalam app
        FirebaseMessaging.onMessage.listen((message) {
          final n = message.notification;
          if (n != null) show('${n.title}: ${n.body}');
        });
      }
      if (ask) show('Notifikasi aktif');
    } catch (e) {
      if (ask) show('Notifikasi gagal: $e');
    }
  }

  static Future<void> stop() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('$e');
    }
  }
}
