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

  Attendance({
    this.id,
    this.inTime,
    this.outTime,
    this.totalBreak,
    this.totalHours,
    this.clientId,
    this.createdBy,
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
  });

  factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
    id: json["id"],
    inTime: json["in_time"] == null ? null : DateTime.parse(json["in_time"]),
    outTime: json["out_time"] == null ? null : DateTime.parse(json["out_time"]),
    totalBreak: json["total_break"],
    totalHours: json["total_hours"],
    clientId: json["client_id"],
    createdBy: json["created_by"],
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
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "in_time": inTime?.toIso8601String(),
    "out_time": outTime?.toIso8601String(),
    "total_break": totalBreak,
    "total_hours": totalHours,
    "client_id": clientId,
    "created_by": createdBy,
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

  Break({
    this.breakTime,
    this.resumeTime,
  });

  factory Break.fromJson(Map<String, dynamic> json) => Break(
    breakTime: json["break_time"] == null ? null : DateTime.parse(json["break_time"]),
    resumeTime: json["resume_time"] == null ? null : DateTime.parse(json["resume_time"]),
  );

  Map<String, dynamic> toJson() => {
    "break_time": breakTime?.toIso8601String(),
    "resume_time": resumeTime?.toIso8601String(),
  };
}

class WorkPeriod {
  DateTime? punchInTime;
  DateTime? punchOutTime;
  bool? isOpen;

  WorkPeriod({
    this.punchInTime,
    this.punchOutTime,
    this.isOpen,
  });

  factory WorkPeriod.fromJson(Map<String, dynamic> json) => WorkPeriod(
    punchInTime: json["punch_in_time"] == null ? null : DateTime.parse(json["punch_in_time"]),
    punchOutTime: json["punch_out_time"] == null ? null : DateTime.parse(json["punch_out_time"]),
    isOpen: json["is_open"],
  );

  Map<String, dynamic> toJson() => {
    "punch_in_time": punchInTime?.toIso8601String(),
    "punch_out_time": punchOutTime?.toIso8601String(),
    "is_open": isOpen,
  };
}