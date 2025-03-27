// attendance_response_model.dart

class AttendenaceResponseModel {
  final bool? success;
  final String? message;
  final List<Attendance>? attendances;

  AttendenaceResponseModel({
    this.success,
    this.message,
    this.attendances,
  });

  factory AttendenaceResponseModel.fromJson(Map<String, dynamic> json) {
    return AttendenaceResponseModel(
      success: json['success'],
      message: json['message'],
      attendances: json['attendances'] != null
          ? List<Attendance>.from(
              json['attendances'].map((x) => Attendance.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'attendances': attendances?.map((x) => x.toJson()).toList(),
    };
  }
}

class Attendance {
  final String? id;
  final String? inTime;
  final String? outTime;
  final String? totalBreak;
  final String? totalHours;
  final String? clientId;
  final String? createdBy;
  final String? dateInIsoFormat;
  final String? approverBy;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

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
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'],
      inTime: json['in_time'],
      outTime: json['out_time'],
      totalBreak: json['total_break'],
      totalHours: json['total_hours'],
      clientId: json['client_id'],
      createdBy: json['created_by'],
      dateInIsoFormat: json['date_in_iso_format'],
      approverBy: json['approver_by'],
      status: json['status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'in_time': inTime,
      'out_time': outTime,
      'total_break': totalBreak,
      'total_hours': totalHours,
      'client_id': clientId,
      'created_by': createdBy,
      'date_in_iso_format': dateInIsoFormat,
      'approver_by': approverBy,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}