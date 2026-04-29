
class GetOutdoorDutyRequestsModel {
    bool? success;
    String? message;
    List<Datum>? data;
    Pagination? pagination;

    GetOutdoorDutyRequestsModel({
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory GetOutdoorDutyRequestsModel.fromJson(Map<String, dynamic>? json) {
        if (json == null) return GetOutdoorDutyRequestsModel();
        return GetOutdoorDutyRequestsModel(
            success: json["success"],
            message: json["message"]?.toString(),
            data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
            pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Datum {
    String? id;
    String? userId;
    String? clientId;
    DateTime? workStartDate;
    DateTime? workEndDate;
    String? requestType;
    String? workflowTriggerId;
    String? status;
    String? reason;
    dynamic rejectedReason;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;

    Datum({
        this.id,
        this.userId,
        this.clientId,
        this.workStartDate,
        this.workEndDate,
        this.requestType,
        this.workflowTriggerId,
        this.status,
        this.reason,
        this.rejectedReason,
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
    });

    factory Datum.fromJson(Map<String, dynamic>? json) {
        if (json == null) return Datum();
        return Datum(
            id: json["id"]?.toString(),
            userId: json["user_id"]?.toString(),
            clientId: json["client_id"]?.toString(),
            workStartDate: json["work_start_date"] == null ? null : DateTime.tryParse(json["work_start_date"].toString()),
            workEndDate: json["work_end_date"] == null ? null : DateTime.tryParse(json["work_end_date"].toString()),
            requestType: json["request_type"]?.toString(),
            workflowTriggerId: json["workflow_trigger_id"]?.toString(),
            status: json["status"]?.toString(),
            reason: json["reason"]?.toString(),
            rejectedReason: json["rejected_reason"],
            isDeleted: json["is_deleted"],
            createdBy: json["created_by"]?.toString(),
            updatedBy: json["updated_by"]?.toString(),
            createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"].toString()),
            updatedAt: json["updated_at"] == null ? null : DateTime.tryParse(json["updated_at"].toString()),
            user: json["user"] == null ? null : User.fromJson(json["user"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "work_start_date": workStartDate?.toIso8601String(),
        "work_end_date": workEndDate?.toIso8601String(),
        "request_type": requestType,
        "workflow_trigger_id": workflowTriggerId,
        "status": status,
        "reason": reason,
        "rejected_reason": rejectedReason,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
    };
}

class User {
    String? id;
    String? firstName;
    String? lastName;
    String? email;

    User({
        this.id,
        this.firstName,
        this.lastName,
        this.email,
    });

    factory User.fromJson(Map<String, dynamic>? json) {
        if (json == null) return User();
        return User(
            id: json["id"]?.toString(),
            firstName: json["first_name"]?.toString(),
            lastName: json["last_name"]?.toString(),
            email: json["email"]?.toString(),
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
    };
}

class Pagination {
    int? total;
    int? page;
    int? limit;
    int? totalPages;

    Pagination({
        this.total,
        this.page,
        this.limit,
        this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic>? json) {
        if (json == null) return Pagination();
        return Pagination(
            total: json["total"] is int ? json["total"] : int.tryParse(json["total"]?.toString() ?? ''),
            page: json["page"] is int ? json["page"] : int.tryParse(json["page"]?.toString() ?? ''),
            limit: json["limit"] is int ? json["limit"] : int.tryParse(json["limit"]?.toString() ?? ''),
            totalPages: json["totalPages"] is int ? json["totalPages"] : int.tryParse(json["totalPages"]?.toString() ?? ''),
        );
    }

    Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}
