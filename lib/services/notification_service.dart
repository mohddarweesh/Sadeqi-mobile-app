// ignore_for_file: avoid_print
import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:myfriend_mobile/main.dart';
import 'package:myfriend_mobile/utils/cache_String.dart';
import 'package:myfriend_mobile/utils/cache_service.dart';

class FirebaseServices {
  Future<void> intializeFirebase() async {
    final firebaseToken = await FirebaseMessaging.instance.getToken();
    log(firebaseToken.toString());
    log("Initial token: $firebaseToken");
    await CacheService.setData(
      key: CacheStrings.firebaseToken,
      value: firebaseToken.toString(),
    );
    if (firebaseToken == null) {
      await Future.delayed(Duration(seconds: 2));
      final token = await FirebaseMessaging.instance.getToken();
      log("Retry token: $token");
      await CacheService.setData(
        key: CacheStrings.firebaseToken,
        value: token.toString(),
      );
    }
    NotificationSettings settings = await FirebaseMessaging.instance
        .requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      log('User granted provisional permission');
    } else {
      log('User declined or has not accepted permission');
    }
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    channel = const AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      importance: Importance.max,
    );

    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    FirebaseMessaging.instance.onTokenRefresh
        .listen((fcmToken) {
          CacheService.setData(
            key: CacheStrings.firebaseToken,
            value: fcmToken.toString(),
          );
        })
        .onError((err) {});
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  ////////////////////////////////////////////////////////////////////////
  Future<void> getinitialMessage() async {
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message != null) {
        log(message.data.toString());

        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;
        if (notification != null && android != null && !kIsWeb) {
          flutterLocalNotificationsPlugin.show(
            notification.hashCode,
            notification.title,
            notification.body,

            NotificationDetails(
              android: AndroidNotificationDetails(
                channel.id,
                channel.name,
                icon: '@mipmap/ic_launcher',
                importance: Importance.high,
              ),
            ),
          );
        }
      }
    });
  }

  //////////////////////////////////////////////////////////////////////////
  Future<void> getonMessage() async {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      if (notification != null && android != null && !kIsWeb) {
        log(message.data.toString());

        flutterLocalNotificationsPlugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              icon: '@mipmap/ic_launcher',
              importance: Importance.high,
            ),
          ),
        );
      }
    });
  }
  ////////////////////////////////////////////////////////////////

  Future<void> getonMessageOpenedApp() async {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      if (notification != null && android != null && !kIsWeb) {
        log(message.data.toString());

        flutterLocalNotificationsPlugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              icon: '@mipmap/ic_launcher',
              importance: Importance.high,
            ),
          ),
        );
      }
      log('A new onMessageOpenedApp event was published!');
      // var val;
    });
  }
}
