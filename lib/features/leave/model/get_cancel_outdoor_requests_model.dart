
class GetCancelOutdoorDutyRequestsModel {
    bool success;
    Data data;

    GetCancelOutdoorDutyRequestsModel({
        required this.success,
        required this.data,
    });

    factory GetCancelOutdoorDutyRequestsModel.fromJson(Map<String, dynamic> json) => GetCancelOutdoorDutyRequestsModel(
        success: json["success"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data.toJson(),
    };
}

class Data {
    String id;
    String userId;
    String clientId;
    DateTime workStartDate;
    DateTime workEndDate;
    String requestType;
    String workflowTriggerId;
    String status;
    String reason;
    dynamic rejectedReason;
    bool isDeleted;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    User user;

    Data({
        required this.id,
        required this.userId,
        required this.clientId,
        required this.workStartDate,
        required this.workEndDate,
        required this.requestType,
        required this.workflowTriggerId,
        required this.status,
        required this.reason,
        required this.rejectedReason,
        required this.isDeleted,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.user,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        workStartDate: DateTime.parse(json["work_start_date"]),
        workEndDate: DateTime.parse(json["work_end_date"]),
        requestType: json["request_type"],
        workflowTriggerId: json["workflow_trigger_id"],
        status: json["status"],
        reason: json["reason"],
        rejectedReason: json["rejected_reason"],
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
        "work_start_date": "${workStartDate.year.toString().padLeft(4, '0')}-${workStartDate.month.toString().padLeft(2, '0')}-${workStartDate.day.toString().padLeft(2, '0')}",
        "work_end_date": "${workEndDate.year.toString().padLeft(4, '0')}-${workEndDate.month.toString().padLeft(2, '0')}-${workEndDate.day.toString().padLeft(2, '0')}",
        "request_type": requestType,
        "workflow_trigger_id": workflowTriggerId,
        "status": status,
        "reason": reason,
        "rejected_reason": rejectedReason,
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
    String firstName;
    String lastName;
    String email;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
    };
}
