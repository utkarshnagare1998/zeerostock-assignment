
class GetResignationRequestModel {
    bool success;
    String message;
    List<Datum> data;

    GetResignationRequestModel({
        required this.success,
        required this.message,
        required this.data,
    });

    factory GetResignationRequestModel.fromJson(Map<String, dynamic> json) => GetResignationRequestModel(
        success: json["success"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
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
    String status;
    String? rejectedReason;
    dynamic revokedReason;
    bool isDeleted;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    User user;
    bool allowedRevoke;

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
        required this.allowedRevoke,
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
        status: json["status"],
        rejectedReason: json["rejected_reason"],
        revokedReason: json["revoked_reason"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        user: User.fromJson(json["user"]),
        allowedRevoke: json["allowed_revoke"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "is_manager_notified": isManagerNotified,
        "resignation_date": "${resignationDate.year.toString().padLeft(4, '0')}-${resignationDate.month.toString().padLeft(2, '0')}-${resignationDate.day.toString().padLeft(2, '0')}",
        "last_working_date": "${lastWorkingDate.year.toString().padLeft(4, '0')}-${lastWorkingDate.month.toString().padLeft(2, '0')}-${lastWorkingDate.day.toString().padLeft(2, '0')}",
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
        "allowed_revoke": allowedRevoke,
    };
}

class User {
    String id;
    String title;
    String firstName;
    dynamic middleName;
    String lastName;
    String email;
    String phone;

    User({
        required this.id,
        required this.title,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
        required this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}
