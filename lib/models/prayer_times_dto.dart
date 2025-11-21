// lib/models/prayer_times_dto.dart
class PrayerTimesDTO {
  bool? success;
  Data? data;

  PrayerTimesDTO({this.success, this.data});

  PrayerTimesDTO.fromJson(Map<String, dynamic> json) {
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
  String? country;
  String? date;
  Times? times;
  String? calculationMethod;

  Data({this.country, this.date, this.times, this.calculationMethod});

  Data.fromJson(Map<String, dynamic> json) {
    country = json['country'];
    date = json['date'];
    times = json['times'] != null ? new Times.fromJson(json['times']) : null;
    calculationMethod = json['calculationMethod'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['country'] = this.country;
    data['date'] = this.date;
    if (this.times != null) {
      data['times'] = this.times!.toJson();
    }
    data['calculationMethod'] = this.calculationMethod;
    return data;
  }
}

class Times {
  String? fajr;
  String? sunrise;
  String? dhuhr;
  String? asr;
  String? maghrib;
  String? isha;

  Times({
    this.fajr,
    this.sunrise,
    this.dhuhr,
    this.asr,
    this.maghrib,
    this.isha,
  });

  Times.fromJson(Map<String, dynamic> json) {
    fajr = json['fajr'];
    sunrise = json['sunrise'];
    dhuhr = json['dhuhr'];
    asr = json['asr'];
    maghrib = json['maghrib'];
    isha = json['isha'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['fajr'] = this.fajr;
    data['sunrise'] = this.sunrise;
    data['dhuhr'] = this.dhuhr;
    data['asr'] = this.asr;
    data['maghrib'] = this.maghrib;
    data['isha'] = this.isha;
    return data;
  }
}
