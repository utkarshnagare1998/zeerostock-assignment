class InvalidAttendanceResponseModel {
  bool? success;
  String? message;
  List<InvalidAttendanceData>? data;
  Pagination? pagination;

  InvalidAttendanceResponseModel({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory InvalidAttendanceResponseModel.fromJson(Map<String, dynamic> json) {
    return InvalidAttendanceResponseModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? List<InvalidAttendanceData>.from(
              json['data'].map((x) => InvalidAttendanceData.fromJson(x)))
          : null,
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'success': success,
        'message': message,
        'data': data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        'pagination': pagination?.toJson(),
      };
}

class InvalidAttendanceData {
  String? id;
  String? attendanceId;
  String? date;
  String? reason;
  String? cancelReason;
  String? status;
  String? approverBy;
  String? clientId;
  String? createdBy;
  DateTime? createdAt;
  DateTime? updatedAt;

  InvalidAttendanceData({
    this.id,
    this.attendanceId,
    this.date,
    this.reason,
    this.cancelReason,
    this.status,
    this.approverBy,
    this.clientId,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory InvalidAttendanceData.fromJson(Map<String, dynamic> json) {
    return InvalidAttendanceData(
      id: json['id'],
      attendanceId: json['attendance_id'],
      date: json['date'],
      reason: json['reason'],
      cancelReason: json['cancel_reason'] ??
          json['rejection_reason'] ??
          json['remarks'] ??
          json['reject_reason'] ??
          json['rejection_remarks'] ??
          json['reject_remarks'] ??
          json['approver_reason'],
      status: json['status'],
      approverBy: json['approver_by'],
      clientId: json['client_id'],
      createdBy: json['created_by'],
      createdAt:
          json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt:
          json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'attendance_id': attendanceId,
      'date': date,
      'reason': reason,
      'cancel_reason': cancelReason,
      'status': status,
      'approver_by': approverBy,
      'client_id': clientId,
      'created_by': createdBy,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class Pagination {
  int? currentPage;
  int? totalPages;
  int? totalItems;
  int? pageSize;

  Pagination({
    this.currentPage,
    this.totalPages,
    this.totalItems,
    this.pageSize,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] ?? json['page'],
      totalPages: json['total_pages'] ?? json['totalPages'],
      totalItems: json['total_items'] ?? json['total_records'] ?? json['total'],
      pageSize: json['page_size'] ?? json['limit'],
    );
  }

  Map<String, dynamic> toJson() => {
        'current_page': currentPage,
        'total_pages': totalPages,
        'total_items': totalItems,
        'page_size': pageSize,
      };
}