
class InvalidAttendanceRequestModel {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;

    InvalidAttendanceRequestModel({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory InvalidAttendanceRequestModel.fromJson(Map<String, dynamic> json) => InvalidAttendanceRequestModel(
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
    String attendanceId;
    DateTime date;
    String reason;
    String status;
    String? workflowLevelStatus;
    bool isDeleted;
    dynamic deletedBy;
    dynamic deletedAt;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    User user;

    Datum({
        required this.id,
        required this.userId,
        required this.clientId,
        required this.attendanceId,
        required this.date,
        required this.reason,
        required this.status,
        this.workflowLevelStatus,
        required this.isDeleted,
        required this.deletedBy,
        required this.deletedAt,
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
        attendanceId: json["attendance_id"],
        date: DateTime.parse(json["date"]),
        reason: json["reason"],
        status: json["status"],
        workflowLevelStatus: json["workflow_level_status"],
        isDeleted: json["is_deleted"],
        deletedBy: json["deleted_by"],
        deletedAt: json["deleted_at"],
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
        "attendance_id": attendanceId,
        "date": "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
        "reason": reason,
        "status": status,
        "workflow_level_status": workflowLevelStatus,
        "is_deleted": isDeleted,
        "deleted_by": deletedBy,
        "deleted_at": deletedAt,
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
