class PrayerSettingsDTO {
  bool? success;
  Data? data;

  PrayerSettingsDTO({this.success, this.data});

  PrayerSettingsDTO.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  PrayerReminders? prayerReminders;
  String? sId;
  String? deviceId;
  String? timeSystem;
  int? reminderAfterPrayer;
  String? alarmTone;
  String? fontSize;
  String? language;
  String? country;
  bool? notificationsEnabled;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? id;

  Data({
    this.prayerReminders,
    this.sId,
    this.deviceId,
    this.timeSystem,
    this.reminderAfterPrayer,
    this.alarmTone,
    this.fontSize,
    this.language,
    this.country,
    this.notificationsEnabled,
    this.createdAt,
    this.updatedAt,
    this.iV,
    this.id,
  });

  Data.fromJson(Map<String, dynamic> json) {
    prayerReminders = json['prayerReminders'] != null
        ? new PrayerReminders.fromJson(json['prayerReminders'])
        : null;
    sId = json['_id'];
    deviceId = json['deviceId'];
    timeSystem = json['timeSystem'];
    reminderAfterPrayer = json['reminderAfterPrayer'];
    alarmTone = json['alarmTone'];
    fontSize = json['fontSize'];
    language = json['language'];
    country = json['country'];
    notificationsEnabled = json['notificationsEnabled'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.prayerReminders != null) {
      data['prayerReminders'] = this.prayerReminders!.toJson();
    }
    data['_id'] = this.sId;
    data['deviceId'] = this.deviceId;
    data['timeSystem'] = this.timeSystem;
    data['reminderAfterPrayer'] = this.reminderAfterPrayer;
    data['alarmTone'] = this.alarmTone;
    data['fontSize'] = this.fontSize;
    data['language'] = this.language;
    data['country'] = this.country;
    data['notificationsEnabled'] = this.notificationsEnabled;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['id'] = this.id;
    return data;
  }
}

class PrayerReminders {
  Fajr? fajr;
  Fajr? dhuhr;
  Fajr? asr;
  Fajr? maghrib;
  Fajr? isha;

  PrayerReminders({this.fajr, this.dhuhr, this.asr, this.maghrib, this.isha});

  PrayerReminders.fromJson(Map<String, dynamic> json) {
    fajr = json['fajr'] != null ? new Fajr.fromJson(json['fajr']) : null;
    dhuhr = json['dhuhr'] != null ? new Fajr.fromJson(json['dhuhr']) : null;
    asr = json['asr'] != null ? new Fajr.fromJson(json['asr']) : null;
    maghrib = json['maghrib'] != null
        ? new Fajr.fromJson(json['maghrib'])
        : null;
    isha = json['isha'] != null ? new Fajr.fromJson(json['isha']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.fajr != null) {
      data['fajr'] = this.fajr!.toJson();
    }
    if (this.dhuhr != null) {
      data['dhuhr'] = this.dhuhr!.toJson();
    }
    if (this.asr != null) {
      data['asr'] = this.asr!.toJson();
    }
    if (this.maghrib != null) {
      data['maghrib'] = this.maghrib!.toJson();
    }
    if (this.isha != null) {
      data['isha'] = this.isha!.toJson();
    }
    return data;
  }
}

class Fajr {
  bool? enabled;

  Fajr({this.enabled});

  Fajr.fromJson(Map<String, dynamic> json) {
    enabled = json['enabled'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['enabled'] = this.enabled;
    return data;
  }
}
