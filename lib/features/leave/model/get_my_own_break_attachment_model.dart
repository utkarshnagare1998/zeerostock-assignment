
class GetMyOwnBreakAdjustmentModel {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;

    GetMyOwnBreakAdjustmentModel({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory GetMyOwnBreakAdjustmentModel.fromJson(Map<String, dynamic> json) => GetMyOwnBreakAdjustmentModel(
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
    DateTime breakStartTime;
    DateTime resumedTime;
    DateTime date;
    String reason;
    List<String> proof;
    String status;
    dynamic rejectedReason;
    String clientId;
    String actionTakenBy;
    bool isDeleted;
    String createdBy;
    String updatedBy;
    DateTime datumCreatedAt;
    DateTime datumUpdatedAt;
    DateTime createdAt;
    DateTime updatedAt;
    ActionTakenByUser actionTakenByUser;
    List<Proof> proofs;

    Datum({
        required this.id,
        required this.userId,
        required this.breakStartTime,
        required this.resumedTime,
        required this.date,
        required this.reason,
        required this.proof,
        required this.status,
        required this.rejectedReason,
        required this.clientId,
        required this.actionTakenBy,
        required this.isDeleted,
        required this.createdBy,
        required this.updatedBy,
        required this.datumCreatedAt,
        required this.datumUpdatedAt,
        required this.createdAt,
        required this.updatedAt,
        required this.actionTakenByUser,
        required this.proofs,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        breakStartTime: DateTime.parse(json["break_start_time"]),
        resumedTime: DateTime.parse(json["resumed_time"]),
        date: DateTime.parse(json["date"]),
        reason: json["reason"],
        proof: List<String>.from(json["proof"].map((x) => x)),
        status: json["status"],
        rejectedReason: json["rejected_reason"],
        clientId: json["client_id"],
        actionTakenBy: json["action_taken_by"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        datumCreatedAt: DateTime.parse(json["created_at"]),
        datumUpdatedAt: DateTime.parse(json["updated_at"]),
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        actionTakenByUser: ActionTakenByUser.fromJson(json["actionTakenByUser"]),
        proofs: List<Proof>.from(json["proofs"].map((x) => Proof.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "break_start_time": breakStartTime.toIso8601String(),
        "resumed_time": resumedTime.toIso8601String(),
        "date": "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
        "reason": reason,
        "proof": List<dynamic>.from(proof.map((x) => x)),
        "status": status,
        "rejected_reason": rejectedReason,
        "client_id": clientId,
        "action_taken_by": actionTakenBy,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": datumCreatedAt.toIso8601String(),
        "updated_at": datumUpdatedAt.toIso8601String(),
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "actionTakenByUser": actionTakenByUser.toJson(),
        "proofs": List<dynamic>.from(proofs.map((x) => x.toJson())),
    };
}

class ActionTakenByUser {
    String id;
    String firstName;
    String lastName;

    ActionTakenByUser({
        required this.id,
        required this.firstName,
        required this.lastName,
    });

    factory ActionTakenByUser.fromJson(Map<String, dynamic> json) => ActionTakenByUser(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
    };
}

class Proof {
    String key;
    String url;

    Proof({
        required this.key,
        required this.url,
    });

    factory Proof.fromJson(Map<String, dynamic> json) => Proof(
        key: json["key"],
        url: json["url"],
    );

    Map<String, dynamic> toJson() => {
        "key": key,
        "url": url,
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
