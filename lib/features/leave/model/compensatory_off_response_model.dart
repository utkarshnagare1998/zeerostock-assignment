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
   List<ValidityMapping>? validityMapping;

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
    this.validityMapping,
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
      validityMapping: json['validity_mapping'] != null
          ? List<ValidityMapping>.from(
              json['validity_mapping'].map((x) => ValidityMapping.fromJson(x)))
          : null,
    );
  }


}

class ValidityMapping {
    String id;
    DateTime workedOnDate;
    DateTime earnedOnDate;
    DateTime validTill;

    ValidityMapping({
        required this.id,
        required this.workedOnDate,
        required this.earnedOnDate,
        required this.validTill,
    });

    factory ValidityMapping.fromJson(Map<String, dynamic> json) {
        return ValidityMapping(
            id: json['id'],
            workedOnDate: DateTime.parse(json['worked_on_date']),
            earnedOnDate: DateTime.parse(json['earned_on_date']),
            validTill: DateTime.parse(json['valid_till']),
        );
    }

}