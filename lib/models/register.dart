class RegisterModel {
  bool? success;
  Data? data;

  RegisterModel({this.success, this.data});

  RegisterModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
}

class Data {
  String? deviceId;
  String? platform;
  bool? isActive;
  String? timezone;
  String? language;
  String? country;
  String? registeredAt;

  Data({
    this.deviceId,
    this.platform,
    this.isActive,
    this.timezone,
    this.language,
    this.country,
    this.registeredAt,
  });

  Data.fromJson(Map<String, dynamic> json) {
    deviceId = json['deviceId'];
    platform = json['platform'];
    isActive = json['isActive'];
    timezone = json['timezone'];
    language = json['language'];
    country = json['country'];
    registeredAt = json['registeredAt'];
  }
}
