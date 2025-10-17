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
}

class RegularizationData {
  String? id;
  String? date;
  String? inTime;
  String? outTime;
  String? reason;
  String? status;
  List<String>? approverNames;
  String? clientId;
  String? userId;
  String? shiftId; 
  DateTime? createdAt;
  DateTime? updatedAt;

  RegularizationData({
    this.id,
    this.date,
    this.inTime,
    this.outTime,
    this.reason,
    this.status,
    this.approverNames,
    this.clientId,
    this.userId,
    this.shiftId,
    this.createdAt,
    this.updatedAt,
  });

  factory RegularizationData.fromJson(Map<String, dynamic> json) {
    return RegularizationData(
      id: json['id'],
      date: json['date'],
      inTime: json['in_time'],
      outTime: json['out_time'],
      reason: json['reason'],
      status: json['status'],
      approverNames: json['approver_names'] != null 
          ? List<String>.from(json['approver_names'])
          : null,
      clientId: json['client_id'],
      userId: json['user_id'],
      shiftId: json['shift_id'] is List
          ? (json['shift_id']?.isNotEmpty == true ? json['shift_id'][0]?.toString() : null)
          : json['shift_id']?.toString(),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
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
      totalItems: json['total_items'] ?? json['total_records'], // Support both field names
      pageSize: json['page_size'],
    );
  }
}
