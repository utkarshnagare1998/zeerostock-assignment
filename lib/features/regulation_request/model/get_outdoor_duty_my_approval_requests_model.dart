
class GetOutdoorDutyMyApprovalRequestsModel {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;

    GetOutdoorDutyMyApprovalRequestsModel({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory GetOutdoorDutyMyApprovalRequestsModel.fromJson(Map<String, dynamic> json) => GetOutdoorDutyMyApprovalRequestsModel(
        success: json["success"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        pagination: Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "pagination": pagination.toJson(),
    };
}

class Datum {
    String id;
    String userId;
    String clientId;
    DateTime workStartDate;
    DateTime workEndDate;
    String requestType;
    String workflowTriggerId;
    String status;
    String reason;
    String? rejectedReason;
    bool isDeleted;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    String workflowLevelStatus;
    User user;

    Datum({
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
        required this.workflowLevelStatus,
        required this.user,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"] ?? '',
        userId: json["user_id"] ?? '',
        clientId: json["client_id"] ?? '',
        workStartDate: json["work_start_date"] == null ? DateTime.now() : DateTime.parse(json["work_start_date"]),
        workEndDate: json["work_end_date"] == null ? DateTime.now() : DateTime.parse(json["work_end_date"]),
        requestType: json["request_type"]?.toString() ?? '',
        workflowTriggerId: json["workflow_trigger_id"] ?? '',
        status: json["status"]?.toString() ?? '',
        reason: json["reason"] ?? '',
        rejectedReason: json["rejected_reason"],
        isDeleted: json["is_deleted"] ?? false,
        createdBy: json["created_by"] ?? '',
        updatedBy: json["updated_by"] ?? '',
        createdAt: json["created_at"] == null ? DateTime.now() : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? DateTime.now() : DateTime.parse(json["updated_at"]),
        workflowLevelStatus: json["workflow_level_status"]?.toString() ?? '',
        user: User.fromJson(json["user"] ?? {}),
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
        "workflow_level_status": workflowLevelStatus,
        "user": user.toJson(),
    };
}

class User {
    String id;
    String firstName;
    String? middleName;
    String lastName;
    String email;

    User({
        required this.id,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
    };
}

enum WorkflowLevelStatus {
    PENDING
}

final workflowLevelStatusValues = EnumValues({
    "pending": WorkflowLevelStatus.PENDING
});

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

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
