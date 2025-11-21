import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:myfriend_mobile/main.dart';
import 'package:myfriend_mobile/models/register.dart';
import 'package:myfriend_mobile/utils/cache_String.dart';
import 'package:myfriend_mobile/utils/cache_service.dart';

class DeviceService {
  final String _baseUrl = 'https://api.sadiqi.me/api';
  final String _register = '/device/register';
  final String _verifyDevice = '/device/verify';
  final String _updateDeviceToken = '/device/token';
  final String _deviceStatus = '/device/me/status';

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, String> get _headersAuthorized => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'x-device-id': CacheService.getData(key: CacheStrings.deviceId),
    'x-device-token': CacheService.getData(key: CacheStrings.firebaseToken),
  };
  Future<void> registerDevice() async {
    final body = jsonEncode({
      "deviceId": CacheService.getData(key: CacheStrings.deviceId),
      "fcmToken": CacheService.getData(key: CacheStrings.firebaseToken),
      "platform": (Platform.isAndroid) ? "android" : "ios",
      "timezone": timezone,
      "language": CacheService.getData(key: 'selected_language'),
      "country": countryCode != ''
          ? countryCode
          : CacheService.getData(key: CacheStrings.countryCode),
    });
    log(body);
    try {
      var response = await http.post(
        Uri.parse(_baseUrl + _register),
        headers: _headers,
        body: body,
      );

      if (response.statusCode == 200) {
        log('Device register successfully');
        var data = jsonDecode(response.body);
        RegisterModel registerModel = RegisterModel.fromJson(data);
        CacheService.setData(key: CacheStrings.isLogin, value: true);
        verifyDevice();
        if (registerModel.data!.isActive != true) {
          activeDevice();
        }
      }
    } catch (e) {
      log("Register error : $e");
    }
  }

  ////////////////////////////////////////////////////////////////////////////
  Future<void> verifyDevice() async {
    final body = jsonEncode({
      "deviceId": CacheService.getData(key: CacheStrings.deviceId),
      "fcmToken": CacheService.getData(key: CacheStrings.firebaseToken),
    });
    try {
      var response = await http.post(
        Uri.parse(_baseUrl + _verifyDevice),
        headers: _headers,
        body: body,
      );
      if (response.statusCode == 200) {
        log('Device verified successfully');
        activeDevice();
        CacheService.setData(key: CacheStrings.isVerified, value: true);
      }
    } catch (e) {
      log(e.toString());
    }
  }

  ////////////////////////////////////////////////////////////////////////////
  Future<void> activeDevice() async {
    final body = jsonEncode({"isActive": true});

    try {
      var response = await http.put(
        Uri.parse(_baseUrl + _deviceStatus),
        headers: _headersAuthorized,
        body: body,
      );
      if (response.statusCode == 200) {
        CacheService.setData(key: CacheStrings.isActive, value: true);
        log('device activated succesfully');
      }
    } catch (e) {
      log(e.toString());
    }
  }

  ////////////////////////////////////////////////////////////////////////////
  Future<void> updateDeviceToken() async {
    final body = jsonEncode({
      "fcmToken": CacheService.getData(key: CacheStrings.firebaseToken),
    });
    try {
      var response = await http.put(
        Uri.parse(_baseUrl + _updateDeviceToken),
        headers: _headersAuthorized,
        body: body,
      );
      if (response.statusCode == 200) {
        activeDevice();
        log('token updated succesfully');
      }
    } catch (e) {
      log(e.toString());
    }
  }
}
