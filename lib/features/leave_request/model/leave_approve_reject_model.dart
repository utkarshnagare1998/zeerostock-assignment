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
        message: json["message"],
        data: json["data"] == null ? [] : List<LeaveRequest>.from(json["data"]!.map((x) => LeaveRequest.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );
 
    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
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
    String? status;
    String? clientId;
    String? userId;
    String? actionTakenBy;
    String? startHalfDayType;
    String? endHalfDayType;
    String? noOfDays;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;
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
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.leaveAttachmentMapping,
    });
 
    factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json["id"],
        leaveType: json["leave_type"],
        leaveFrom: json["leave_from"] == null ? null : DateTime.parse(json["leave_from"]),
        leaveTill: json["leave_till"] == null ? null : DateTime.parse(json["leave_till"]),
        leaveReason: json["leave_reason"],
        cancelReason: json["cancel_reason"],
        status: json["status"],
        clientId: json["client_id"],
        userId: json["user_id"],
        actionTakenBy: json["action_taken_by"],
        startHalfDayType: json["start_half_day_type"],
        endHalfDayType: json["end_half_day_type"],
        noOfDays: json["no_of_days"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        leaveAttachmentMapping: json["leave_attachment_mapping"] == null ? [] : List<LeaveAttachmentMapping>.from(json["leave_attachment_mapping"]!.map((x) => LeaveAttachmentMapping.fromJson(x))),
    );
 
    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_type": leaveType,
        "leave_from": "${leaveFrom!.year.toString().padLeft(4, '0')}-${leaveFrom!.month.toString().padLeft(2, '0')}-${leaveFrom!.day.toString().padLeft(2, '0')}",
        "leave_till": "${leaveTill!.year.toString().padLeft(4, '0')}-${leaveTill!.month.toString().padLeft(2, '0')}-${leaveTill!.day.toString().padLeft(2, '0')}",
        "leave_reason": leaveReason,
        "cancel_reason": cancelReason,
        "status": status,
        "client_id": clientId,
        "user_id": userId,
        "action_taken_by": actionTakenBy,
        "start_half_day_type": startHalfDayType,
        "end_half_day_type": endHalfDayType,
        "no_of_days": noOfDays,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "leave_attachment_mapping": leaveAttachmentMapping == null ? [] : List<dynamic>.from(leaveAttachmentMapping!.map((x) => x.toJson())),
    };
}
 
class LeaveAttachmentMapping {
    String? id;
    String? leaveId;
    String? leaveAttachment;
    String? s3Key;
 
    LeaveAttachmentMapping({
        this.id,
        this.leaveId,
        this.leaveAttachment,
        this.s3Key,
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
 
class User {
    Title? title;
    String? firstName;
    String? middleName;
    String? lastName;
    String? phone;
    String? email;
 
    User({
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.phone,
        this.email,
    });
 
    factory User.fromJson(Map<String, dynamic> json) => User(
        title: titleValues.map[json["title"]]!,
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        phone: json["phone"],
        email: json["email"],
    );
 
    Map<String, dynamic> toJson() => {
        "title": titleValues.reverse[title],
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "phone": phone,
        "email": email,
    };
}
 
enum Title {
    MISS,
    MR
}
 
final titleValues = EnumValues({
    "Miss": Title.MISS,
    "Mr": Title.MR
});
 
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