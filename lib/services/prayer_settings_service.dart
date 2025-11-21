// lib/services/prayer_settings_service.dart
import 'package:flutter/foundation.dart';
import 'package:myfriend_mobile/models/prayer_settings_dto.dart';
import 'package:myfriend_mobile/services/setting_service.dart';

class PrayerSettingsService extends ChangeNotifier {
  static final PrayerSettingsService _instance =
      PrayerSettingsService._internal();
  factory PrayerSettingsService() => _instance;
  PrayerSettingsService._internal();

  final BackendService _backendService = BackendService();
  String? _userId;

  PrayerSettingsDTO _settings = PrayerSettingsDTO(
    data: Data(
      prayerReminders: PrayerReminders(
        fajr: Fajr(enabled: true),
        dhuhr: Fajr(enabled: false),
        asr: Fajr(enabled: false),
        maghrib: Fajr(enabled: false),
        isha: Fajr(enabled: true),
      ),
      alarmTone: 'Default',
      fontSize: 'Medium',
      notificationsEnabled: true,
      timeSystem: '24 Hour',
      reminderAfterPrayer: 15,
    ),
  );

  PrayerReminders get prayerStates => _settings.data!.prayerReminders!;
  String get selectedAlertSound => _settings.data!.alarmTone!;
  String get selectedFontSize => _settings.data!.fontSize!;
  bool get notificationsEnabled => _settings.data!.notificationsEnabled!;
  String get selectedTimeFormat => _settings.data!.timeSystem!;
  int get selectedReminderTime => _settings.data!.reminderAfterPrayer!;

  void setUserId(String userId) {
    _userId = userId;
  }

  Future<void> initialize() async {
    if (_userId == null) {
      throw Exception('User ID not set. Call setUserId first.');
    }

    try {
      _settings = await _backendService.getPrayerSettings(_userId!);
      notifyListeners();
    } catch (e) {
      print('Error loading settings from backend: $e');
    }
  }

  Future<void> _saveSettings({
    required String timeFormate,
    required String alarmTone,
    required String fontSize,
    required bool notificationsEnabled,
    required int reminderAfterPrayer,
  }) async {
    try {
      await _backendService.updatePrayerSettings(
        timeFormate: timeFormate,
        alarmTone: alarmTone,
        fontSize: fontSize,
        notificationsEnabled: notificationsEnabled,
        reminderAfterPrayer: reminderAfterPrayer,
      );
    } catch (e) {
      print('Error saving settings to backend: $e');
      throw e;
    }
  }

  Future<void> _savePrayerReminder({
    required String prayerName,
    required bool enabled,
  }) async {
    if (_userId == null) return;

    try {
      await _backendService.updatePrayerReminder(
        prayerName: prayerName,
        enabled: enabled,
      );
    } catch (e) {
      print('Error saving settings to backend: $e');
      throw e;
    }
  }

  void togglePrayer(String prayerName, bool value) {
    if (prayerName == 'fajr') {
      _settings.data!.prayerReminders!.fajr!.enabled = value;
    } else if (prayerName == 'dhuhr') {
      _settings.data!.prayerReminders!.dhuhr!.enabled = value;
    } else if (prayerName == 'asr') {
      _settings.data!.prayerReminders!.asr!.enabled = value;
    } else if (prayerName == 'maghrib') {
      _settings.data!.prayerReminders!.maghrib!.enabled = value;
    } else if (prayerName == 'isha') {
      _settings.data!.prayerReminders!.isha!.enabled = value;
    }
    _savePrayerReminder(prayerName: prayerName, enabled: value);
    // _saveSettings(
    //   timeFormate: selectedTimeFormat,
    //   alarmTone: selectedAlertSound,
    //   fontSize: selectedFontSize,
    //   notificationsEnabled: notificationsEnabled,
    //   reminderAfterPrayer: selectedReminderTime,
    // );
    notifyListeners();
  }

  void setAlertSound(String sound) {
    _settings.data!.alarmTone = sound;
    _saveSettings(
      timeFormate: selectedTimeFormat,
      alarmTone: selectedAlertSound,
      fontSize: selectedFontSize,
      notificationsEnabled: notificationsEnabled,
      reminderAfterPrayer: selectedReminderTime,
    );
    notifyListeners();
  }

  void setFontSize(String size) {
    _settings.data!.fontSize = size;
    _saveSettings(
      timeFormate: selectedTimeFormat,
      alarmTone: selectedAlertSound,
      fontSize: selectedFontSize,
      notificationsEnabled: notificationsEnabled,
      reminderAfterPrayer: selectedReminderTime,
    );
    notifyListeners();
  }

  void setNotifications(bool enabled) {
    _settings.data!.notificationsEnabled = enabled;
    _saveSettings(
      timeFormate: selectedTimeFormat,
      alarmTone: selectedAlertSound,
      fontSize: selectedFontSize,
      notificationsEnabled: notificationsEnabled,
      reminderAfterPrayer: selectedReminderTime,
    );
    notifyListeners();
  }

  void setTimeFormat(String format) {
    _settings.data!.timeSystem = format;
    _saveSettings(
      timeFormate: selectedTimeFormat,
      alarmTone: selectedAlertSound,
      fontSize: selectedFontSize,
      notificationsEnabled: notificationsEnabled,
      reminderAfterPrayer: selectedReminderTime,
    );
    notifyListeners();
  }

  void setReminderTime(String time) {
    _settings.data!.reminderAfterPrayer = int.parse(time);
    _saveSettings(
      timeFormate: selectedTimeFormat,
      alarmTone: selectedAlertSound,
      fontSize: selectedFontSize,
      notificationsEnabled: notificationsEnabled,
      reminderAfterPrayer: selectedReminderTime,
    );
    notifyListeners();
  }

  bool isPrayerEnabled(String prayerName) {
    if (prayerName == 'fajr' &&
        _settings.data!.prayerReminders!.fajr!.enabled == true) {
      return true;
    } else if (prayerName == 'dhuhr' &&
        _settings.data!.prayerReminders!.dhuhr!.enabled == true) {
      return true;
    } else if (prayerName == 'asr' &&
        _settings.data!.prayerReminders!.asr!.enabled == true) {
      return true;
    } else if (prayerName == 'maghrib' &&
        _settings.data!.prayerReminders!.maghrib!.enabled == true) {
      return true;
    } else if (prayerName == 'isha' &&
        _settings.data!.prayerReminders!.isha!.enabled == true) {
      return true;
    } else {
      return false;
    }
  }

  List<String> getEnabledPrayers() {
    List<String> prayers = [];
    if (_settings.data!.prayerReminders!.fajr!.enabled == true) {
      prayers.add('Fajr');
    }
    if (_settings.data!.prayerReminders!.dhuhr!.enabled == true) {
      prayers.add('Dhuhr');
    }
    if (_settings.data!.prayerReminders!.asr!.enabled == true) {
      prayers.add('Asr');
    }
    if (_settings.data!.prayerReminders!.maghrib!.enabled == true) {
      prayers.add('Maghrib');
    }
    if (_settings.data!.prayerReminders!.isha!.enabled == true) {
      prayers.add('isha');
    }
    return prayers;
  }
}
