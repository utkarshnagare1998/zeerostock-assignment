import 'package:office_book_app/features/assignment/model/assignment_model.dart';

class CompensatoryOffResponseModel {
  bool? success;
  String? message;
  List<CompensatoryOffData>? data;
  Pagination? pagination;

  CompensatoryOffResponseModel({
    this.success,
    this.message,
    this.data,
    this.pagination,
  });

  factory CompensatoryOffResponseModel.fromJson(Map<String, dynamic> json) {
    return CompensatoryOffResponseModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? List<CompensatoryOffData>.from(
              json['data'].map((x) => CompensatoryOffData.fromJson(x)))
          : null,
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : null,
    );
  }
}

class CompensatoryOffData {
  String? id;
  String? date;
  String? reason;
  String? cancelReason;
  String? status;
  List<String>? approverNames;
  String? clientId;
  String? userId;
  DateTime? createdAt;
  DateTime? updatedAt;

  CompensatoryOffData({
    this.id,
    this.date,
    this.reason,
    this.cancelReason,
    this.status,
    this.approverNames,
    this.clientId,
    this.userId,
    this.createdAt,
    this.updatedAt,
  });

  factory CompensatoryOffData.fromJson(Map<String, dynamic> json) {
    return CompensatoryOffData(
      id: json['id'],
      date: json['date'],
      reason: json['reason'],
      cancelReason: json['cancel_reason'] ?? json['cancelReason'],
      status: json['status'],
      approverNames: json['approver_names'] != null 
          ? List<String>.from(json['approver_names'])
          : null,
      clientId: json['client_id'],
      userId: json['user_id'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
    );
  }
}
