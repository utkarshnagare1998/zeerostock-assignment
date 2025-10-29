class RegularizationResponseModel {
  bool? success;
  String? message;
  List<RegularizationData>? data;
  Pagination? pagination;

  RegularizationResponseModel({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory RegularizationResponseModel.fromJson(Map<String, dynamic> json) {
    return RegularizationResponseModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? List<RegularizationData>.from(
              json['data'].map((x) => RegularizationData.fromJson(x)))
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

class RegularizationData {
  String? id;
  String? date;
  String? inTime;
  String? outTime;
  String? reason;
  String? cancelReason;
  String? status;
  List<String>? approverNames;
  String? clientId;
  String? userId;
  String? shiftId;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<Log>? logs; 

  RegularizationData({
    this.id,
    this.date,
    this.inTime,
    this.outTime,
    this.reason,
    this.cancelReason,
    this.status,
    this.approverNames,
    this.clientId,
    this.userId,
    this.shiftId,
    this.createdAt,
    this.updatedAt,
    this.logs,
  });

  factory RegularizationData.fromJson(Map<String, dynamic> json) {
    return RegularizationData(
      id: json['id'],
      date: json['date'],
      inTime: json['in_time'],
      outTime: json['out_time'],
      reason: json['reason'],
      cancelReason: json['cancel_reason'],
      status: json['status'],
      approverNames: json['approver_names'] != null
          ? List<String>.from(json['approver_names'])
          : null,
      clientId: json['client_id'],
      userId: json['user_id'],
      shiftId: json['shift_id'] is List
          ? (json['shift_id']?.isNotEmpty == true
              ? json['shift_id'][0]?.toString()
              : null)
          : json['shift_id']?.toString(),
      createdAt:
          json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt:
          json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      logs: json['logs'] != null
          ? List<Log>.from(json['logs'].map((x) => Log.fromJson(x))) // ✅ Added parsing for logs
          : null,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'in_time': inTime,
      'out_time': outTime,
      'reason': reason,
      'cancel_reason': cancelReason,
      'status': status,
      'approver_names': approverNames,
      'client_id': clientId,
      'user_id': userId,
      'shift_id': shiftId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'logs': logs == null
          ? []
          : List<dynamic>.from(logs!.map((x) => x.toJson())), // ✅ Added logs to toJson
    };
  }
}


class Log {
  String? inTime;
  String? outTime;
  String? breakTime;
  String? totalHours;

  Log({
    this.inTime,
    this.outTime,
    this.breakTime,
    this.totalHours,
  });

  factory Log.fromJson(Map<String, dynamic> json) {
    return Log(
      inTime: json['in_time'],
      outTime: json['out_time'],
      breakTime: json['break_time'],
      totalHours: json['total_hours'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'in_time': inTime,
      'out_time': outTime,
      'break_time': breakTime,
      'total_hours': totalHours,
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
      currentPage: json['current_page'],
      totalPages: json['total_pages'],
      totalItems: json['total_items'] ?? json['total_records'],
      pageSize: json['page_size'],
    );
  }

  Map<String, dynamic> toJson() => {
        'current_page': currentPage,
        'total_pages': totalPages,
        'total_items': totalItems,
        'page_size': pageSize,
      };
}