import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

///  Background үед ажиллах handler (TOP-LEVEL function байх ёстой)
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // энд firebase initialize хийх шаардлагатай үед нэмдэг,
  // гэхдээ ихэнх тохиолдолд зөвхөн лог байхад хангалттай
  debugPrint(
    "BG message: ${message.messageId} / ${message.notification?.title}",
  );
}

class FcmService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<String?> init() async {
    // iOS дээр зөвшөөрөл хүснэ, Android дээр Android 13+ дээр хэрэгтэй
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint("Permission: ${settings.authorizationStatus}");

    // Token (серверээс яг энэ төхөөрөмж рүү push явуулахад хэрэгтэй)
    final token = await _messaging.getToken();
    debugPrint("FCM Token: $token");

    // Foreground үед ирэх мэдэгдэл
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        "FG message: ${message.notification?.title} / ${message.notification?.body}",
      );
    });

    // Notification дарж апп руу орж ирэх үед
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("Opened from notification: ${message.notification?.title}");
    });

    return token;
  }
}
