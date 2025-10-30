import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationHandlerScreen extends StatefulWidget {
  const NotificationHandlerScreen({super.key});


  @override
  State<NotificationHandlerScreen> createState() => _NotificationHandlerScreenState();
}

class _NotificationHandlerScreenState extends State<NotificationHandlerScreen> {
  String? _fcmToken;
  String? _message = "Waiting for notification...";

  @override
  void initState() {
    super.initState();
    _setupFCM();
  }

  Future<void> _setupFCM() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request permission
    await messaging.requestPermission();

    // Get token
    String? token = await messaging.getToken();
    setState(() {
      _fcmToken = token;
    });

    developer.log("✅ FCM Token: $_fcmToken", name: 'NotificationHandler');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      setState(() {
        _message = "📨 Message received: ${message.notification?.title ?? 'No title'}";
      });
      developer.log("📥 Foreground message: ${message.notification?.title}", name: 'NotificationHandler');
    });

    // Handle background tap (when app is in background or terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      developer.log("📲 Notification clicked!", name: 'NotificationHandler');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifications")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("🔔 Push Notification Setup Complete"),
            const SizedBox(height: 16),
            SelectableText("FCM Token:\n${_fcmToken ?? 'Fetching...'}"),
            const SizedBox(height: 16),
            Text("Message:\n$_message"),
          ],
        ),
      ),
    );
  }
}
