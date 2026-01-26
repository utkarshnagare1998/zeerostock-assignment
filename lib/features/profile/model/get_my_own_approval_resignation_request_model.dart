import 'dart:convert';

GetMyOwnApprovalResignationRequestModel
    getMyOwnApprovalResignationRequestModelFromJson(String str) =>
        GetMyOwnApprovalResignationRequestModel.fromJson(json.decode(str));

String getMyOwnApprovalResignationRequestModelToJson(
        GetMyOwnApprovalResignationRequestModel data) =>
    json.encode(data.toJson());

class GetMyOwnApprovalResignationRequestModel {
  bool success;
  List<Datum> data;
  Pagination pagination;

  GetMyOwnApprovalResignationRequestModel({
    required this.success,
    required this.data,
    required this.pagination,
  });

  factory GetMyOwnApprovalResignationRequestModel.fromJson(
          Map<String, dynamic> json) =>
      GetMyOwnApprovalResignationRequestModel(
        success: json["success"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        pagination: Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "pagination": pagination.toJson(),
      };
}

class Datum {
  String id;
  String userId;
  String clientId;
  bool isManagerNotified;
  DateTime resignationDate;
  DateTime lastWorkingDate;
  int noticePeriodDays;
  String? additionalComments;
  String resignationReason;
  String status; // ✅ STRING
  String? rejectedReason;
  dynamic revokedReason;
  bool isDeleted;
  String createdBy;
  String updatedBy;
  DateTime createdAt;
  DateTime updatedAt;
  User user;

  Datum({
    required this.id,
    required this.userId,
    required this.clientId,
    required this.isManagerNotified,
    required this.resignationDate,
    required this.lastWorkingDate,
    required this.noticePeriodDays,
    required this.additionalComments,
    required this.resignationReason,
    required this.status,
    required this.rejectedReason,
    required this.revokedReason,
    required this.isDeleted,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        isManagerNotified: json["is_manager_notified"],
        resignationDate: DateTime.parse(json["resignation_date"]),
        lastWorkingDate: DateTime.parse(json["last_working_date"]),
        noticePeriodDays: json["notice_period_days"],
        additionalComments: json["additional_comments"],
        resignationReason: json["resignation_reason"],
        status: json["status"] ?? "pending", // ✅ safe
        rejectedReason: json["rejected_reason"],
        revokedReason: json["revoked_reason"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        user: User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "is_manager_notified": isManagerNotified,
        "resignation_date":
            "${resignationDate.year.toString().padLeft(4, '0')}-${resignationDate.month.toString().padLeft(2, '0')}-${resignationDate.day.toString().padLeft(2, '0')}",
        "last_working_date":
            "${lastWorkingDate.year.toString().padLeft(4, '0')}-${lastWorkingDate.month.toString().padLeft(2, '0')}-${lastWorkingDate.day.toString().padLeft(2, '0')}",
        "notice_period_days": noticePeriodDays,
        "additional_comments": additionalComments,
        "resignation_reason": resignationReason,
        "status": status,
        "rejected_reason": rejectedReason,
        "revoked_reason": revokedReason,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "user": user.toJson(),
      };
}

class User {
  String id;
  String title; // ✅ STRING
  String firstName;
  String? middleName; // ✅ STRING
  String lastName;
  String? countryCode;
  String phone;
  String email;

  User({
    required this.id,
    required this.title,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.countryCode,
    required this.phone,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        title: json["title"] ?? "",
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        countryCode: json["country_code"],
        phone: json["phone"],
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "country_code": countryCode,
        "phone": phone,
        "email": email,
      };
}

class Pagination {
  int total;
  int page;
  int limit;
  int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
      };
}
