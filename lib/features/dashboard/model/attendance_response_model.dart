class AttendenaceResponseModel {
  bool? success;
  String? message;
  List<Attendance>? attendances;

  AttendenaceResponseModel({
    this.success,
    this.message,
    this.attendances,
  });

  factory AttendenaceResponseModel.fromJson(Map<String, dynamic> json) => AttendenaceResponseModel(
    success: json["success"],
    message: json["message"],
    attendances: json["attendances"] == null ? [] : List<Attendance>.from(json["attendances"]!.map((x) => Attendance.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "attendances": attendances == null ? [] : List<dynamic>.from(attendances!.map((x) => x.toJson())),
  };
}

class Attendance {
  String? id;
  DateTime? inTime;
  DateTime? outTime;
  String? totalBreak;
  String? totalHours;
  String? clientId;
  String? createdBy;
  String? updatedBy;
  String? dateInIsoFormat;
  dynamic approverBy;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  dynamic remoteLatitude;
  dynamic remoteLongitude;
  String? overtime;
  String? shiftId;
  bool? isLate;
  bool? isInvalidAttendance;
  bool? isHybridOverrideApplied;
  List<Break>? breaks;
  List<WorkPeriod>? workPeriods;
  bool? isWeeklyOff;
  String? productiveTrackerHoursFilled;
  int? productiveTrackerHoursRequired;
  
  Attendance({
    this.id,
    this.inTime,
    this.outTime,
    this.totalBreak,
    this.totalHours,
    this.clientId,
    this.createdBy,
    this.updatedBy,
    this.dateInIsoFormat,
    this.approverBy,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.remoteLatitude,
    this.remoteLongitude,
    this.overtime,
    this.shiftId,
    this.isLate,
    this.isInvalidAttendance,
     this.isHybridOverrideApplied,
    this.breaks,
    this.workPeriods,
    this.isWeeklyOff,
     this.productiveTrackerHoursFilled,
     this.productiveTrackerHoursRequired,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
    id: json["id"],
    inTime: json["in_time"] == null ? null : DateTime.parse(json["in_time"]),
    outTime: json["out_time"] == null ? null : DateTime.parse(json["out_time"]),
    totalBreak: json["total_break"],
    totalHours: json["total_hours"],
    clientId: json["client_id"],
    createdBy: json["created_by"],
    updatedBy: json["updated_by"],
    dateInIsoFormat: json["date_in_iso_format"],
    approverBy: json["approver_by"],
    status: json["status"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    remoteLatitude: json["remote_latitude"],
    remoteLongitude: json["remote_longitude"],
    overtime: json["overtime"],
    shiftId: json["shift_id"],
    isLate: json["is_late"],
    isInvalidAttendance: json["is_invalid_attendance"],
    isHybridOverrideApplied: json["is_hybrid_override_applied"] ?? false,
    breaks: json["breaks"] == null ? [] : List<Break>.from(json["breaks"]!.map((x) => Break.fromJson(x))),
    workPeriods: json["work_periods"] == null ? [] : List<WorkPeriod>.from(json["work_periods"]!.map((x) => WorkPeriod.fromJson(x))),
    isWeeklyOff: json["is_weekly_off"] == true || json["isWeeklyOff"] == true || json["is_weekly_off"].toString() == 'true' || json["is_weekly_off"] == 1,
    productiveTrackerHoursFilled: json["productive_tracker_hours_filled"]?.toString(),
    productiveTrackerHoursRequired: json["productive_tracker_hours_required"] != null 
        ? int.tryParse(json["productive_tracker_hours_required"].toString()) 
        : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "in_time": inTime?.toIso8601String(),
    "out_time": outTime?.toIso8601String(),
    "total_break": totalBreak,
    "total_hours": totalHours,
    "client_id": clientId,
    "created_by": createdBy,
    "updated_by": updatedBy,
    "date_in_iso_format": dateInIsoFormat,
    "approver_by": approverBy,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "remote_latitude": remoteLatitude,
    "remote_longitude": remoteLongitude,
    "overtime": overtime,
    "shift_id": shiftId,
    "is_late": isLate,
    "is_invalid_attendance": isInvalidAttendance,
    "is_hybrid_override_applied": isHybridOverrideApplied,
    "breaks": breaks == null ? [] : List<dynamic>.from(breaks!.map((x) => x.toJson())),
    "work_periods": workPeriods == null ? [] : List<dynamic>.from(workPeriods!.map((x) => x.toJson())),
    "is_weekly_off": isWeeklyOff,
    "productive_tracker_hours_filled": productiveTrackerHoursFilled,
    "productive_tracker_hours_required": productiveTrackerHoursRequired,
  };
  
  // Helper method to check if there are any open work periods
  bool hasOpenWorkPeriods() {
    if (workPeriods == null || workPeriods!.isEmpty) return false;
    return workPeriods!.any((period) => period.punchOutTime == null && (period.isOpen ?? false));
  }
  
  // Helper method to check if user is on break
  bool isOnBreak() {
    if (breaks == null || breaks!.isEmpty) return false;
    final lastBreak = breaks!.last;
    return lastBreak.resumeTime == null;
  }
}

class Break {
  DateTime? breakTime;
  DateTime? resumeTime;
  String? breakAttendanceType;
  String? resumeAttendanceType;
  bool? isActive;
  double? breakLatitude;
  double? breakLongitude;
  double? resumeLatitude;
  double? resumeLongitude;

  Break({
    this.breakTime,
    this.resumeTime,
    this.breakAttendanceType,
    this.resumeAttendanceType,
    this.isActive,
    this.breakLatitude,
    this.breakLongitude,
    this.resumeLatitude,
    this.resumeLongitude,
  });

  factory Break.fromJson(Map<String, dynamic> json) => Break(
    breakTime: json["break_time"] == null ? null : DateTime.parse(json["break_time"]),
    resumeTime: json["resume_time"] == null ? null : DateTime.parse(json["resume_time"]),
    breakAttendanceType: json["break_attendance_type"],
    resumeAttendanceType: json["resume_attendance_type"],
    isActive: json["is_active"],
    breakLatitude: json["break_latitude"]?.toDouble(),
    breakLongitude: json["break_longitude"]?.toDouble(),
    resumeLatitude: json["resume_latitude"]?.toDouble(),
    resumeLongitude: json["resume_longitude"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "break_time": breakTime?.toIso8601String(),
    "resume_time": resumeTime?.toIso8601String(),
    "break_attendance_type": breakAttendanceType,
    "resume_attendance_type": resumeAttendanceType,
    "is_active": isActive,
    "break_latitude": breakLatitude,
    "break_longitude": breakLongitude,
    "resume_latitude": resumeLatitude,
    "resume_longitude": resumeLongitude,
  };
}

class WorkPeriod {
  dynamic punchInTime;
  dynamic punchOutTime;
  bool? isOpen;
  String? punchInAttendanceType;
  String? punchOutAttendanceType;
  double? punchInLatitude;
    double? punchInLongitude;
     double? punchOutLatitude;
    double? punchOutLongitude;

  WorkPeriod({
    this.punchInTime,
    this.punchOutTime,
    this.isOpen,
    this.punchInAttendanceType,
    this.punchOutAttendanceType,
     required this.punchInLatitude,
        required this.punchInLongitude,
         required this.punchOutLatitude,
        required this.punchOutLongitude,
  });

  factory WorkPeriod.fromJson(Map<String, dynamic> json) => WorkPeriod(
    punchInTime: json["punch_in_time"] is String 
        ? (DateTime.tryParse(json["punch_in_time"]) ?? json["punch_in_time"])
        : json["punch_in_time"],
    punchOutTime: json["punch_out_time"] is String 
        ? (DateTime.tryParse(json["punch_out_time"]) ?? json["punch_out_time"])
        : json["punch_out_time"],
    isOpen: json["is_open"],
    punchInAttendanceType: json["punch_in_attendance_type"],
    punchOutAttendanceType: json["punch_out_attendance_type"],
     punchInLatitude: json["punch_in_latitude"]?.toDouble(),
        punchInLongitude: json["punch_in_longitude"]?.toDouble(),
         punchOutLatitude: json["punch_out_latitude"]?.toDouble(),
        punchOutLongitude: json["punch_out_longitude"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "punch_in_time": punchInTime is DateTime ? punchInTime.toIso8601String() : punchInTime,
    "punch_out_time": punchOutTime is DateTime ? punchOutTime.toIso8601String() : punchOutTime,
    "is_open": isOpen,
    "punch_in_attendance_type": punchInAttendanceType,
    "punch_out_attendance_type": punchOutAttendanceType,
      "punch_in_latitude": punchInLatitude,
        "punch_in_longitude": punchInLongitude,
         "punch_out_latitude": punchOutLatitude,
        "punch_out_longitude": punchOutLongitude,
  };
}