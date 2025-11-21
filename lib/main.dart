import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_timezone/timezone_info.dart';
import 'package:myfriend_mobile/routs/app_routs.dart';
import 'package:myfriend_mobile/services/device_service.dart';
import 'package:myfriend_mobile/services/language_service.dart';
import 'package:myfriend_mobile/services/notification_service.dart';
import 'package:myfriend_mobile/services/prayer_settings_service.dart';
import 'package:myfriend_mobile/services/prayer_times_service.dart';
import 'package:myfriend_mobile/screens/main_screen.dart';
import 'package:myfriend_mobile/utils/cache_String.dart';
import 'package:myfriend_mobile/utils/cache_service.dart';

Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Handling a background message ');
}

late AndroidNotificationChannel channel;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
String timezone = '';
String countryCode = '';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheService.init();
  await Firebase.initializeApp();
  timezone = await getIanaTimezone();
  await getDeviceId();
  await getDeviceCountryCode();
  runApp(const MyApp());
}

//////////////////////////////////////////////////////////////
getDeviceCountryCode() async {
  try {
    // 1. Get public IP
    final ipRes = await http.get(
      Uri.parse("https://api.ipify.org?format=json"),
    );
    final ip = jsonDecode(ipRes.body)["ip"];

    // 2. Lookup the IP for country info
    final countryRes = await http.get(Uri.parse("https://ipapi.co/$ip/json/"));
    final data = jsonDecode(countryRes.body);
    countryCode = data["country_code_iso3"];
    CacheService.setData(
      key: CacheStrings.countryCode,
      value: data["country_code_iso3"],
    );
    return countryCode; // <-- "OMN", "EGY", "USA" ...
  } catch (e) {
    log(e.toString());
    return null;
  }
}

////////////////////////////////////////////////////////////
Future<String> getIanaTimezone() async {
  try {
    final TimezoneInfo currentTimeZone =
        await FlutterTimezone.getLocalTimezone();
    log(currentTimeZone.identifier);
    return currentTimeZone.identifier;
  } catch (e) {
    log('Error getting time zone: $e');
    return 'Unknown';
  }
}
////////////////////////////////////////////////////////////////////

Future<String?> getDeviceId() async {
  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    log(androidInfo.id);
    CacheService.setData(key: CacheStrings.deviceId, value: androidInfo.id);
    return androidInfo.id; // Unique device ID
  }

  if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    CacheService.setData(
      key: CacheStrings.deviceId,
      value: iosInfo.identifierForVendor,
    );
    return iosInfo.identifierForVendor; // Unique per-app vendor
  }

  return null;
}

////////////////////////////////////////////////////////////////////
class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final LanguageService _languageService = LanguageService();
  final PrayerSettingsService _prayerSettingsService = PrayerSettingsService();
  final PrayerTimesService _prayerTimesService = PrayerTimesService();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    FirebaseServices().intializeFirebase();
    FirebaseServices().getinitialMessage();
    FirebaseServices().getonMessage();
    FirebaseServices().getonMessageOpenedApp();
    _languageService.addListener(_onLanguageChanged);

    if (CacheService.getData(key: CacheStrings.firebaseToken) != null) {
      if (CacheService.getData(key: CacheStrings.isLogin) == true) {
        if (CacheService.getData(key: CacheStrings.isVerified) != true) {
          DeviceService().verifyDevice();
        } else if (CacheService.getData(key: CacheStrings.isActive) != true) {
          DeviceService().activeDevice();
        } else {
          // DeviceService().updateDeviceToken();
        }
      } else {
        DeviceService().registerDevice();
      }
    } else {
      FirebaseMessaging.instance.getToken().then((v) {
        if (v != null) {
          CacheService.setData(key: CacheStrings.firebaseToken, value: v);
          DeviceService().registerDevice();
        }
      });
    }
    _initializeApp();
  }

  @override
  void dispose() {
    _languageService.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _initializeApp() async {
    try {
      final userId = await _getUserId();

      _prayerSettingsService.setUserId(userId);
      _prayerTimesService.setUserId(userId);

      await _prayerSettingsService.initialize();
      await _prayerTimesService.loadPrayerTimes();

      final savedLanguage = await _languageService.getSavedLanguage();
      await _languageService.loadLanguage(savedLanguage);

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error initializing app: $e');
      await _languageService.loadLanguage('en');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  Future<String> _getUserId() async {
    return 'user123';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Container(
            color: const Color(0xFFF5F5DC),
            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFF4A7C59)),
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'MyFriend Mobile',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en', ''), Locale('ar', '')],
      locale: _languageService.currentLocale,
      localeResolutionCallback: (locale, supportedLocales) {
        for (var supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }
        return supportedLocales.first;
      },
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF5F5DC),
      ),
      home: const MainScreen(),
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
