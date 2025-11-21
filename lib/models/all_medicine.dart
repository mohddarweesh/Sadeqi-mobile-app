class AllMedicineModel {
  bool? success;
  int? count;
  List<Data>? data;

  AllMedicineModel({this.success, this.count, this.data});

  AllMedicineModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    count = json['count'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }
}

class Data {
  SpecificTime? specificTime;
  Interval? interval;
  String? sId;
  String? deviceId;
  String? name;
  String? reminderType;
  bool? enabled;
  String? notes;
  String? createdAt;
  String? updatedAt;
  String? nextReminder;
  int? iV;
  List<String>? reminderTimes;
  String? id;

  Data({
    this.specificTime,
    this.interval,
    this.sId,
    this.deviceId,
    this.name,
    this.reminderType,
    this.enabled,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.nextReminder,
    this.iV,
    this.reminderTimes,
    this.id,
  });

  Data.fromJson(Map<String, dynamic> json) {
    specificTime = json['specificTime'] != null
        ? new SpecificTime.fromJson(json['specificTime'])
        : null;
    interval = json['interval'] != null
        ? new Interval.fromJson(json['interval'])
        : null;
    sId = json['_id'];
    deviceId = json['deviceId'];
    name = json['name'];
    reminderType = json['reminderType'];
    enabled = json['enabled'];
    notes = json['notes'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    nextReminder = json['nextReminder'];
    iV = json['__v'];
    reminderTimes = json['reminderTimes'].cast<String>();
    id = json['id'];
  }
}

class SpecificTime {
  Offsets? offsets;
  String? time;
  int? frequency;

  SpecificTime({this.offsets, this.time, this.frequency});

  SpecificTime.fromJson(Map<String, dynamic> json) {
    offsets = json['offsets'] != null
        ? Offsets.fromJson(json['offsets'])
        : null;
    time = json['time'];
    frequency = json['frequency'];
  }
}

class Offsets {
  int? before;
  int? after1;
  int? after2;

  Offsets({this.before, this.after1, this.after2});

  Offsets.fromJson(Map<String, dynamic> json) {
    before = json['before'];
    after1 = json['after1'];
    after2 = json['after2'];
  }
}

class Interval {
  int? hours;
  String? startTime;
  String? endTime;

  Interval({this.hours, this.startTime, this.endTime});

  Interval.fromJson(Map<String, dynamic> json) {
    hours = json['hours'];
    startTime = json['startTime'];
    endTime = json['endTime'];
  }
}
