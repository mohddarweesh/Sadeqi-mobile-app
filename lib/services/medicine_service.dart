//lib/services/medicine_service.dart
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:myfriend_mobile/models/add_medicine.dart';
import 'package:myfriend_mobile/utils/cache_String.dart';
import 'package:myfriend_mobile/utils/cache_service.dart';
import '../models/medication.dart';
import '../services/language_service.dart';

class MedicationService {
  // Base URL for the API
  static const String _baseUrl = 'https://api.sadiqi.me/api';
  static const String _medicationsEndpoint = '/medicine';
  static const String _addMedicine = '/medicine';

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'x-device-id': CacheService.getData(key: CacheStrings.deviceId),
    'x-device-token': CacheService.getData(key: CacheStrings.firebaseToken),
  };

  // Load medications from API server
  Future<List<Medication>> loadMedications() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl$_medicationsEndpoint'),
        headers: _headers,
      );
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      log(response.body);

      if (responseData['success'] == true) {
        final List<dynamic> medicationsList = responseData['data'] ?? [];
        return medicationsList.map((item) => _convertLegacyData(item)).toList();
      } else {
        log('${'failed_to_load_medications'.tr}${response.statusCode}');
        return _getDefaultMedications();
      }
    } catch (e) {
      log('${'error_loading_medications'.tr}$e');
      return _getDefaultMedications();
    }
  }

  // Convert legacy data to the new model
  Medication _convertLegacyData(Map<String, dynamic> item) {
    // If data contains new keys, use them directly
    if (item.containsKey('timeKey') && item.containsKey('timeParams')) {
      return Medication.fromMap(item);
    }

    // Convert legacy data
    String oldTime = item['specificTime']['time'] ?? '';
    String type = item['reminderType'] ?? 'specific_time';

    if (type == 'every_x_hours'
    // oldTime.contains('every') ||
    // oldTime.contains('كل')
    ) {
      // Extract hours count from text
      int hours = item['interval']['hours'] ?? 6;
      return Medication.createEveryXHours(
        name: item['name'],
        id: item['id'],
        hours: hours,
        isActive: item['enabled'] ?? true,
      );
    } else {
      // Determine frequency from text
      // int timesPerDay = 1;
      // String timeText = oldTime;

      // if (oldTime.contains('times daily') || oldTime.contains('مرات يوميا')) {
      //   RegExp regExp = RegExp(r'\((\d+)');
      //   Match? match = regExp.firstMatch(oldTime);
      //   if (match != null) {
      //     timesPerDay = int.tryParse(match.group(1) ?? '1') ?? 1;
      //   }
      //   timeText = oldTime.split('(')[0].trim();
      // }

      // // Extract time components from text
      TimeOfDay parsedTime = _parseTimeString(oldTime);

      return Medication.createSpecificTime(
        name: item['name'],
        id: item['id'],
        time: parsedTime,
        timesPerDay: item['specificTime']['frequency'] ?? 1,
        isActive: item['enabled'] ?? true,
      );
    }
  }

  // Function to parse time text and convert to TimeOfDay
  TimeOfDay _parseTimeString(String timeText) {
    timeText = timeText.trim();

    // Search for time pattern (e.g., "2:30 PM", "2:30PM", or "14:30")
    RegExp timeRegex = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM|am|pm|ص|م)?');
    Match? match = timeRegex.firstMatch(timeText);

    if (match != null) {
      int hour = int.tryParse(match.group(1) ?? '9') ?? 9;
      int minute = int.tryParse(match.group(2) ?? '0') ?? 0;
      String? period = match.group(3);

      // Convert to 24-hour format if necessary
      if (period != null) {
        period = period.toLowerCase();
        if ((period == 'pm' || period == 'م') && hour != 12) {
          hour += 12;
        } else if ((period == 'am' || period == 'ص') && hour == 12) {
          hour = 0;
        }
      }

      return TimeOfDay(hour: hour, minute: minute);
    }

    // Default value if text cannot be parsed
    return TimeOfDay(hour: 9, minute: 0);
  }

  // Save all medications to API server
  // Future<bool> saveMedications(List<Medication> medications) async {
  //   try {
  //     final body = json.encode({
  //       'medications': medications.map((med) => med.toMap()).toList(),
  //     });

  //     final response = await http.put(
  //       Uri.parse('$_baseUrl$_medicationsEndpoint'),
  //       headers: _headers,
  //       body: body,
  //     );

  //     if (response.statusCode == 200) {
  //       log('medications_saved_successfully'.tr);
  //       return true;
  //     } else {
  //       log('${'failed_to_save_medications'.tr}${response.statusCode}');
  //       return false;
  //     }
  //   } catch (e) {
  //     log('${'error_saving_medications'.tr}$e');
  //     return false;
  //   }
  // }

  // Add a single medication to server
  Future<bool> addMedication({required AddMedicineBody addmedicine}) async {
    try {
      var data = addmedicine.toJson()..removeWhere((k, v) => v == null);
      final body = json.encode(data);

      final response = await http.post(
        Uri.parse('$_baseUrl$_addMedicine'),
        headers: _headers,
        body: body,
      );
      log(body);
      log(response.body);
      if (response.statusCode == 201) {
        log('medication_added_successfully'.tr);
        return true;
      } else {
        log('${'failed_to_add_medication'.tr}${response.statusCode}');
        return false;
      }
    } catch (e) {
      log('${'error_adding_medication'.tr}$e');
      return false;
    }
  }

  // Update medication status on server
  Future<bool> updateMedicationStatus(
    List<Medication> medications,
    int index,
    String id,
    bool isActive,
  ) async {
    if (index < 0 || index >= medications.length) {
      log('invalid_medication_index'.tr);
      return false;
    }

    try {
      // final medication = medications[index];
      final body = json.encode({'enabled': isActive});

      final response = await http.patch(
        Uri.parse('$_baseUrl/medicine/$id/toggle'),
        headers: _headers,
        body: body,
      );
      var data = jsonDecode(response.body);
      log(response.body);
      if (data['success'] == true) {
        medications[index].isActive = isActive;
        log('medication_status_updated_successfully'.tr);
        return true;
      } else {
        log('${'failed_to_update_medication_status'.tr}${response.statusCode}');
        return false;
      }
    } catch (e) {
      log('${'error_updating_medication_status'.tr}$e');
      return false;
    }
  }

  // Default medications with new structure
  List<Medication> _getDefaultMedications() {
    return [
      Medication.createSpecificTime(
        name: 'Paracetamol',
        id: '',
        time: TimeOfDay(hour: 9, minute: 0),
        timesPerDay: 1,
        isActive: true,
      ),
      Medication.createEveryXHours(
        name: 'Vitamin D',
        id: '',
        hours: 12,
        isActive: true,
      ),
      Medication.createSpecificTime(
        name: 'Iron Supplement',
        id: '',
        time: TimeOfDay(hour: 14, minute: 0),
        timesPerDay: 2,
        isActive: false,
      ),
      Medication.createEveryXHours(
        id: '',
        name: 'Blood Pressure Medicine',
        hours: 6,
        isActive: true,
      ),
    ];
  }
}
