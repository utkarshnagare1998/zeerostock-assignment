class LeaveApproveRejectModel {
    bool? success;
    String? message;
    List<LeaveRequest>? data;
    Pagination? pagination;

    LeaveApproveRejectModel({
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory LeaveApproveRejectModel.fromJson(Map<String, dynamic> json) => LeaveApproveRejectModel(
        success: json["success"],
        message: json["message"]?.toString(),
        data: json["data"] == null ? [] : List<LeaveRequest>.from(json["data"].map((x) => LeaveRequest.fromJson(x))),
        pagination: json["pagination"] == null ? Pagination() : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? null : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class LeaveRequest {
    String? id;
    String? leaveType;
    DateTime? leaveFrom;
    DateTime? leaveTill;
    String? leaveReason;
    String? cancelReason;
    Status? status;
    String? clientId;
    String? userId;
    String? actionTakenBy;
    String? startHalfDayType;
    dynamic endHalfDayType;
    String? noOfDays;
    String? shiftId;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Status? workflowStatus;
    User? user;
    LeaveTypeDetails leaveTypeDetails;
    List<LeaveAttachmentMapping>? leaveAttachmentMapping;

    LeaveRequest({
        this.id,
        this.leaveType,
        this.leaveFrom,
        this.leaveTill,
        this.leaveReason,
        this.cancelReason,
        this.status,
        this.clientId,
        this.userId,
        this.actionTakenBy,
        this.startHalfDayType,
        this.endHalfDayType,
        this.noOfDays,
        this.shiftId,
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.workflowStatus,
        this.user,
        required this.leaveTypeDetails,
        this.leaveAttachmentMapping,
    });

    factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json["id"]?.toString(),
        leaveType: json["leave_type"]?.toString(),
        leaveFrom: json["leave_from"] == null ? null : DateTime.parse(json["leave_from"]),
        leaveTill: json["leave_till"] == null ? null : DateTime.parse(json["leave_till"]),
        leaveReason: json["leave_reason"]?.toString(),
        cancelReason: json["cancel_reason"]?.toString(),
        status: json["status"] == null ? Status.PENDING : (statusValues.map[json["status"].toString().toLowerCase()] ?? Status.PENDING),
        clientId: json["client_id"]?.toString(),
        userId: json["user_id"]?.toString(),
        actionTakenBy: json["action_taken_by"]?.toString(),
        startHalfDayType: json["start_half_day_type"]?.toString(),
        endHalfDayType: json["end_half_day_type"],
        noOfDays: json["no_of_days"]?.toString(),
        shiftId: json["shift_id"]?.toString(),
        isDeleted: json["is_deleted"] is bool ? json["is_deleted"] : false,
        createdBy: json["created_by"]?.toString(),
        updatedBy: json["updated_by"]?.toString(),
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        workflowStatus: json["workflow_status"] == null ? Status.PENDING : (statusValues.map[json["workflow_status"].toString().toLowerCase()] ?? Status.PENDING),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        leaveTypeDetails: LeaveTypeDetails.fromJson(json["leave_type_details"]),
        leaveAttachmentMapping: json["leave_attachment_mapping"] == null 
            ? null 
            : List<LeaveAttachmentMapping>.from(json["leave_attachment_mapping"].map((x) => LeaveAttachmentMapping.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_type": leaveType,
        "leave_from": leaveFrom != null 
            ? "${leaveFrom!.year.toString().padLeft(4, '0')}-${leaveFrom!.month.toString().padLeft(2, '0')}-${leaveFrom!.day.toString().padLeft(2, '0')}"
            : null,
        "leave_till": leaveTill != null 
            ? "${leaveTill!.year.toString().padLeft(4, '0')}-${leaveTill!.month.toString().padLeft(2, '0')}-${leaveTill!.day.toString().padLeft(2, '0')}"
            : null,
        "leave_reason": leaveReason,
        "cancel_reason": cancelReason,
        "status": status != null ? statusValues.reverse[status!] : null,
        "client_id": clientId,
        "user_id": userId,
        "action_taken_by": actionTakenBy,
        "start_half_day_type": startHalfDayType,
        "end_half_day_type": endHalfDayType,
        "no_of_days": noOfDays,
        "shift_id": shiftId,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "workflow_status": workflowStatus != null ? statusValues.reverse[workflowStatus!] : null,
        "user": user?.toJson(),
        "leave_type_details": leaveTypeDetails.toJson(),
        "leave_attachment_mapping": leaveAttachmentMapping != null 
            ? List<dynamic>.from(leaveAttachmentMapping!.map((x) => x.toJson()))
            : null,
    };
}

class LeaveAttachmentMapping {
    String id;
    String leaveId;
    String leaveAttachment;
    String s3Key;

    LeaveAttachmentMapping({
        required this.id,
        required this.leaveId,
        required this.leaveAttachment,
        required this.s3Key,
    });

    factory LeaveAttachmentMapping.fromJson(Map<String, dynamic> json) => LeaveAttachmentMapping(
        id: json["id"],
        leaveId: json["leave_id"],
        leaveAttachment: json["leave_attachment"],
        s3Key: json["s3_key"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_id": leaveId,
        "leave_attachment": leaveAttachment,
        "s3_key": s3Key,
    };
}
class LeaveTypeDetails {
    String id;
    String name;

    LeaveTypeDetails({
        required this.id,
        required this.name,
    });

    factory LeaveTypeDetails.fromJson(Map<String, dynamic> json) => LeaveTypeDetails(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

enum Status {
    APPROVED,
    PENDING,
    REJECTED,
    CANCELLED,
    PENDING_FOR_CANCEL
}

final statusValues = EnumValues({
    "approved": Status.APPROVED,
    "pending": Status.PENDING,
    "rejected": Status.REJECTED,
    "cancelled": Status.CANCELLED,
    "canceled": Status.CANCELLED,
    "pending_for_cancel": Status.PENDING_FOR_CANCEL,
});

class User {
    Title? title;
    String? firstName;
    String? middleName;
    String? lastName;
    String? phone;
    String? email;
     List<UserMapping> userMapping;

    User({
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.phone,
        this.email,
          required this.userMapping,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        title: json["title"] == null ? Title.MR : (titleValues.map[json["title"]] ?? Title.MR),
        firstName: json["first_name"]?.toString(),
        middleName: json["middle_name"]?.toString(),
        lastName: json["last_name"]?.toString(),
        phone: json["phone"]?.toString(),
        email: json["email"]?.toString(),
        userMapping: List<UserMapping>.from(json["user_mapping"].map((x) => UserMapping.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "title": title != null ? titleValues.reverse[title!] : null,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "phone": phone,
        "email": email,
         "user_mapping": List<dynamic>.from(userMapping.map((x) => x.toJson())),
    };
}
class UserMapping {
    String id;
    LeaveTypeDetails role;

    UserMapping({
        required this.id,
        required this.role,
    });

    factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"],
        role: LeaveTypeDetails.fromJson(json["role"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "role": role.toJson(),
    };
}

enum Title {
    MISS,
    MR,
    MRS
}

final titleValues = EnumValues({
    "Miss": Title.MISS,
    "Mr": Title.MR,
    "Mrs": Title.MRS
});

class Pagination {
    int total;
    int page;
    int limit;
    int totalPages;

    Pagination({
        this.total = 0,
        this.page = 1,
        this.limit = 10,
        this.totalPages = 1,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"] ?? 0,
        page: json["page"] ?? 1,
        limit: json["limit"] ?? 10,
        totalPages: json["totalPages"] ?? 1,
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
