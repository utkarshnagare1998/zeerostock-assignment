
class GetHybridWorkApprovalRequestModel {
    bool success;
    String message;
    List<HybridApprovalRequest> data;
    Pagination pagination;

    GetHybridWorkApprovalRequestModel({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory GetHybridWorkApprovalRequestModel.fromJson(Map<String, dynamic> json) => GetHybridWorkApprovalRequestModel(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        data: json["data"] != null ? List<HybridApprovalRequest>.from(json["data"].map((x) => HybridApprovalRequest.fromJson(x))) : [],
        pagination: Pagination.fromJson(json["pagination"] ?? {}),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "pagination": pagination.toJson(),
    };
}

class HybridApprovalRequest {
    String id;
    String userId;
    String clientId;
    DateTime workStartDate;
    DateTime workEndDate;
    String workflowTriggerId;
    String status;
    String? workflowLevelStatus;
    String reason;
    String overideMode;
    bool isDeleted;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    User user;

    HybridApprovalRequest({
        required this.id,
        required this.userId,
        required this.clientId,
        required this.workStartDate,
        required this.workEndDate,
        required this.workflowTriggerId,
        required this.status,
        this.workflowLevelStatus,
        required this.reason,
        required this.overideMode,
        required this.isDeleted,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.user,
    });

    factory HybridApprovalRequest.fromJson(Map<String, dynamic> json) => HybridApprovalRequest(
        id: json["id"] ?? "",
        userId: json["user_id"] ?? "",
        clientId: json["client_id"] ?? "",
        workStartDate: DateTime.parse(json["work_start_date"] ?? DateTime.now().toIso8601String()),
        workEndDate: DateTime.parse(json["work_end_date"] ?? DateTime.now().toIso8601String()),
        workflowTriggerId: json["workflow_trigger_id"] ?? "",
        status: json["status"] ?? "",
        workflowLevelStatus: json["workflow_level_status"],
        reason: json["reason"] ?? "",
        overideMode: json["overide_mode"] ?? "",
        isDeleted: json["is_deleted"] ?? false,
        createdBy: json["created_by"] ?? "",
        updatedBy: json["updated_by"] ?? "",
        createdAt: DateTime.parse(json["created_at"] ?? DateTime.now().toIso8601String()),
        updatedAt: DateTime.parse(json["updated_at"] ?? DateTime.now().toIso8601String()),
        user: User.fromJson(json["user"] ?? {}),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "work_start_date": workStartDate.toIso8601String(),
        "work_end_date": workEndDate.toIso8601String(),
        "workflow_trigger_id": workflowTriggerId,
        "status": status,
        "workflow_level_status": workflowLevelStatus,
        "reason": reason,
        "overide_mode": overideMode,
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
    dynamic middleName;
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
        id: json["id"] ?? "",
        firstName: json["first_name"] ?? "",
        middleName: json["middle_name"],
        lastName: json["last_name"] ?? "",
        email: json["email"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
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
        total: json["total"] ?? 0,
        page: json["page"] ?? 0,
        limit: json["limit"] ?? 0,
        totalPages: json["totalPages"] ?? 0,
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}

