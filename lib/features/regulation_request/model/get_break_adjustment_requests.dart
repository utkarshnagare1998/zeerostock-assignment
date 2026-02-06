
class GetBreakAdjustmentsRequests {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;

    GetBreakAdjustmentsRequests({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory GetBreakAdjustmentsRequests.fromJson(Map<String, dynamic> json) => GetBreakAdjustmentsRequests(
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
    CreatedByUser createdByUser;
    List<Proof> proofs;
    List<ExistingLog> existingLogs;
    AdjustLog adjustLog;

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
        required this.createdByUser,
        required this.proofs,
        required this.existingLogs,
        required this.adjustLog,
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
        createdByUser: CreatedByUser.fromJson(json["createdByUser"]),
        proofs: List<Proof>.from(json["proofs"].map((x) => Proof.fromJson(x))),
        existingLogs: List<ExistingLog>.from(json["existing_logs"].map((x) => ExistingLog.fromJson(x))),
        adjustLog: AdjustLog.fromJson(json["adjust_log"]),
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
        "createdByUser": createdByUser.toJson(),
        "proofs": List<dynamic>.from(proofs.map((x) => x.toJson())),
        "existing_logs": List<dynamic>.from(existingLogs.map((x) => x.toJson())),
        "adjust_log": adjustLog.toJson(),
    };
}

class AdjustLog {
    String adjustmentId;
    String requestedBy;
    DateTime breakStartTime;
    DateTime resumedTime;
    DateTime date;
    String reason;
    String status;
    Period adjustmentPeriod;

    AdjustLog({
        required this.adjustmentId,
        required this.requestedBy,
        required this.breakStartTime,
        required this.resumedTime,
        required this.date,
        required this.reason,
        required this.status,
        required this.adjustmentPeriod,
    });

    factory AdjustLog.fromJson(Map<String, dynamic> json) => AdjustLog(
        adjustmentId: json["adjustment_id"],
        requestedBy: json["requested_by"],
        breakStartTime: DateTime.parse(json["break_start_time"]),
        resumedTime: DateTime.parse(json["resumed_time"]),
        date: DateTime.parse(json["date"]),
        reason: json["reason"],
        status: json["status"],
        adjustmentPeriod: Period.fromJson(json["adjustment_period"]),
    );

    Map<String, dynamic> toJson() => {
        "adjustment_id": adjustmentId,
        "requested_by": requestedBy,
        "break_start_time": breakStartTime.toIso8601String(),
        "resumed_time": resumedTime.toIso8601String(),
        "date": "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
        "reason": reason,
        "status": status,
        "adjustment_period": adjustmentPeriod.toJson(),
    };
}

class Period {
    DateTime start;
    DateTime end;
    int durationMs;
    String durationFormatted;

    Period({
        required this.start,
        required this.end,
        required this.durationMs,
        required this.durationFormatted,
    });

    factory Period.fromJson(Map<String, dynamic> json) => Period(
        start: DateTime.parse(json["start"]),
        end: DateTime.parse(json["end"]),
        durationMs: json["duration_ms"],
        durationFormatted: json["duration_formatted"],
    );

    Map<String, dynamic> toJson() => {
        "start": start.toIso8601String(),
        "end": end.toIso8601String(),
        "duration_ms": durationMs,
        "duration_formatted": durationFormatted,
    };
}

class CreatedByUser {
    String id;
    String firstName;
    String lastName;
    String email;
    String phone;

    CreatedByUser({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.email,
        required this.phone,
    });

    factory CreatedByUser.fromJson(Map<String, dynamic> json) => CreatedByUser(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}

class ExistingLog {
    Log breakLog;
    Log resumedLog;
    Period breakPeriod;
    bool willBeArchived;
    String auditAction;

    ExistingLog({
        required this.breakLog,
        required this.resumedLog,
        required this.breakPeriod,
        required this.willBeArchived,
        required this.auditAction,
    });

    factory ExistingLog.fromJson(Map<String, dynamic> json) => ExistingLog(
        breakLog: Log.fromJson(json["break_log"]),
        resumedLog: Log.fromJson(json["resumed_log"]),
        breakPeriod: Period.fromJson(json["break_period"]),
        willBeArchived: json["will_be_archived"],
        auditAction: json["audit_action"],
    );

    Map<String, dynamic> toJson() => {
        "break_log": breakLog.toJson(),
        "resumed_log": resumedLog.toJson(),
        "break_period": breakPeriod.toJson(),
        "will_be_archived": willBeArchived,
        "audit_action": auditAction,
    };
}

class Log {
    String id;
    Action action;
    DateTime punchInTime;
    Status status;
    CurrentStatus currentStatus;

    Log({
        required this.id,
        required this.action,
        required this.punchInTime,
        required this.status,
        required this.currentStatus,
    });

    factory Log.fromJson(Map<String, dynamic> json) => Log(
        id: json["id"],
        action: actionValues.map[json["action"]]!,
        punchInTime: DateTime.parse(json["punch_in_time"]),
        status: statusValues.map[json["status"]]!,
        currentStatus: currentStatusValues.map[json["current_status"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "action": actionValues.reverse[action],
        "punch_in_time": punchInTime.toIso8601String(),
        "status": statusValues.reverse[status],
        "current_status": currentStatusValues.reverse[currentStatus],
    };
}

enum Action {
    BREAK,
    RESUMED
}

final actionValues = EnumValues({
    "break": Action.BREAK,
    "resumed": Action.RESUMED
});

enum CurrentStatus {
    ARCHIVED
}

final currentStatusValues = EnumValues({
    "archived": CurrentStatus.ARCHIVED
});

enum Status {
    OB,
    W
}

final statusValues = EnumValues({
    "OB": Status.OB,
    "W": Status.W
});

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

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
