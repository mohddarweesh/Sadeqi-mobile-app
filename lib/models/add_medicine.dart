class AddMedicineBody {
  String? name;
  String? reminderType;
  SpecificTime? specificTime;
  Interval? interval;
  String? notes;

  AddMedicineBody({
    this.name,
    this.reminderType,
    this.specificTime,
    this.interval,
    this.notes,
  });

  AddMedicineBody.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    reminderType = json['reminderType'];
    specificTime = json['specificTime'] != null
        ? new SpecificTime.fromJson(json['specificTime'])
        : null;
    interval = json['interval'] != null
        ? new Interval.fromJson(json['interval'])
        : null;
    notes = json['notes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['reminderType'] = reminderType;
    if (specificTime != null) {
      data['specificTime'] = specificTime!.toJson();
    }
    if (interval != null) {
      data['interval'] = interval!.toJson();
    }
    data['notes'] = notes;
    return data;
  }
}

class SpecificTime {
  String? time;
  int? frequency;

  SpecificTime({this.time, this.frequency});

  SpecificTime.fromJson(Map<String, dynamic> json) {
    time = json['time'];
    frequency = json['frequency'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['time'] = time;
    data['frequency'] = frequency;
    return data;
  }
}

class Interval {
  int? hours;
  String? startTime;
  String? endTime;

  Interval({this.hours, this.startTime, this.endTime});

  Interval.fromJson(Map<String, dynamic> json) {
    if (startTime == null && endTime == null) {
      hours = json['hours'];
    } else {
      hours = json['hours'];
      startTime = json['startTime'];
      endTime = json['endTime'];
    }
  }

  Map<String, dynamic> toJson() {
    if (startTime == null && endTime == null) {
      final Map<String, dynamic> data = <String, dynamic>{};
      data['hours'] = hours;

      return data;
    } else {
      final Map<String, dynamic> data = <String, dynamic>{};
      data['hours'] = hours;
      data['startTime'] = startTime;
      data['endTime'] = endTime;

      return data;
    }
  }
}
