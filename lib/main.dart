import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final messaging = FirebaseMessaging.instance;

  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  final token = await messaging.getToken();
  debugPrint('FCM TOKEN: $token');
  if (token != null) {
  debugPrint('SAVE THIS TOKEN');
}

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    debugPrint('Push title: ${message.notification?.title}');
    debugPrint('Push body: ${message.notification?.body}');
  });

  runApp(App());
}