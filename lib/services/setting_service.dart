// lib/services/backend_service.dart
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:myfriend_mobile/main.dart';
import 'package:myfriend_mobile/models/prayer_settings_dto.dart';
import 'package:myfriend_mobile/models/prayer_times_dto.dart';
import 'package:myfriend_mobile/utils/cache_String.dart';
import 'package:myfriend_mobile/utils/cache_service.dart';

class BackendService {
  static const String baseUrl = 'https://api.sadiqi.me/api';
  static final BackendService _instance = BackendService._internal();

  factory BackendService() => _instance;
  BackendService._internal();

  Future<PrayerSettingsDTO> getPrayerSettings(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/settings'),
        headers: {
          'Accept': 'application/json',
          'x-device-id': CacheService.getData(key: CacheStrings.deviceId),
          'x-device-token': CacheService.getData(
            key: CacheStrings.firebaseToken,
          ),
        },
      );
      var data = json.decode(response.body);
      log(response.body);
      // if (response.statusCode == 200) {

      if (data['success'] == true) {
        return PrayerSettingsDTO.fromJson(data);
        // }
      } else {
        throw Exception('Failed to load prayer settings');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<void> updatePrayerSettings({
    required String timeFormate,
    required String alarmTone,
    required String fontSize,
    required bool notificationsEnabled,
    required int reminderAfterPrayer,
  }) async {
    try {
      final body = jsonEncode({
        "timeSystem": timeFormate,
        "reminderAfterPrayer": reminderAfterPrayer,
        "alarmTone": alarmTone,
        "fontSize": fontSize,
        "language": CacheService.getData(key: 'selected_language') ?? "en",
        "country": countryCode != ''
            ? countryCode
            : CacheService.getData(key: CacheStrings.countryCode),
        "notificationsEnabled": true,
      });
      log("Request Body: $body");
      final response = await http.put(
        Uri.parse('$baseUrl/settings'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-device-id': CacheService.getData(key: CacheStrings.deviceId),
          'x-device-token': CacheService.getData(
            key: CacheStrings.firebaseToken,
          ),
        },
        body: body,
      );
      var data = jsonDecode(response.body);
      if (data['success'] != true) {
        throw Exception('Failed to update prayer settings');
      } else {
        log('Setting updated successfully');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<void> updatePrayerReminder({
    required String prayerName,
    required bool enabled,
  }) async {
    try {
      final body = jsonEncode({"enabled": enabled, "prayerName": prayerName});

      log("Request Body: $body");
      final response = await http.patch(
        Uri.parse('$baseUrl/settings/prayer-reminder'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-device-id': CacheService.getData(key: CacheStrings.deviceId),
          'x-device-token': CacheService.getData(
            key: CacheStrings.firebaseToken,
          ),
        },
        body: body,
      );
      log(response.body);
      var data = jsonDecode(response.body);
      if (data['success'] != true) {
        throw Exception('Failed to update prayer settings');
      } else {
        log('prayer reminder updated successfully');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<PrayerTimesDTO> getPrayerTimes(String userId) async {
    final String formatted = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final String country = countryCode != ''
        ? countryCode
        : CacheService.getData(key: CacheStrings.countryCode);
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/prayer/times?country=$country&date=$formatted'),
        headers: {'Content-Type': 'application/json'},
      );
      log('$baseUrl/prayer/times?country=$country&date=$formatted');
      log(response.body);
      var data = json.decode(response.body);
      if (data['success'] == true) {
        return PrayerTimesDTO.fromJson(data);
      } else {
        throw Exception('Failed to load prayer times');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
