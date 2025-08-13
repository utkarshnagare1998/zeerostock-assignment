
class LeaveApproveRejectModel {
    bool? success;
    String? message;
    List<LeaveRequest>? leaveRequests;
    int? totalLeaveRequests;
    int? totalPages;
    int? currentPage;

    LeaveApproveRejectModel({
        this.success,
        this.message,
        this.leaveRequests,
        this.totalLeaveRequests,
        this.totalPages,
        this.currentPage,
    });

    factory LeaveApproveRejectModel.fromJson(Map<String, dynamic> json) => LeaveApproveRejectModel(
        success: json["success"],
        message: json["message"],
        leaveRequests: json["leaveRequests"] == null ? [] : List<LeaveRequest>.from(json["leaveRequests"]!.map((x) => LeaveRequest.fromJson(x))),
        totalLeaveRequests: json["totalLeaveRequests"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "leaveRequests": leaveRequests == null ? [] : List<dynamic>.from(leaveRequests!.map((x) => x.toJson())),
        "totalLeaveRequests": totalLeaveRequests,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class LeaveRequest {
    String? id;
    String? leaveType;
    DateTime? dateFrom;
    DateTime? dateTo;
    String? leaveReason;
    Status? status;
    String? clientId;
    String? userId;
    dynamic actionTakenBy;
    String? createdBy;
    dynamic updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;
    List<LeaveRequestElement>? leaveRequest;
    int? noOfDays;

    LeaveRequest({
        this.id,
        this.leaveType,
        this.dateFrom,
        this.dateTo,
        this.leaveReason,
        this.status,
        this.clientId,
        this.userId,
        this.actionTakenBy,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.leaveRequest,
        this.noOfDays,
    });

    factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json["id"],
        leaveType: json["leave_type"],
        dateFrom: json["date_from"] == null ? null : DateTime.parse(json["date_from"]),
        dateTo: json["date_to"] == null ? null : DateTime.parse(json["date_to"]),
        leaveReason: json["leave_reason"],
        status: statusValues.map[json["status"]]!,
        clientId: json["client_id"],
        userId: json["user_id"],
        actionTakenBy: json["action_taken_by"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        leaveRequest: json["leave_request"] == null ? [] : List<LeaveRequestElement>.from(json["leave_request"]!.map((x) => LeaveRequestElement.fromJson(x))),
        noOfDays: json["no_of_days"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_type": leaveType,
        "date_from": "${dateFrom!.year.toString().padLeft(4, '0')}-${dateFrom!.month.toString().padLeft(2, '0')}-${dateFrom!.day.toString().padLeft(2, '0')}",
        "date_to": "${dateTo!.year.toString().padLeft(4, '0')}-${dateTo!.month.toString().padLeft(2, '0')}-${dateTo!.day.toString().padLeft(2, '0')}",
        "leave_reason": leaveReason,
        "status": statusValues.reverse[status],
        "client_id": clientId,
        "user_id": userId,
        "action_taken_by": actionTakenBy,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "leave_request": leaveRequest == null ? [] : List<dynamic>.from(leaveRequest!.map((x) => x.toJson())),
        "no_of_days": noOfDays,
    };
}

class LeaveRequestElement {
    String? id;
    String? leaveRequestId;
    String? approverId;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    LeaveRequestElement({
        this.id,
        this.leaveRequestId,
        this.approverId,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
    });

    factory LeaveRequestElement.fromJson(Map<String, dynamic> json) => LeaveRequestElement(
        id: json["id"],
        leaveRequestId: json["leave_request_id"],
        approverId: json["approver_id"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_request_id": leaveRequestId,
        "approver_id": approverId,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}

enum Status {
    PENDING
}

final statusValues = EnumValues({
    "pending": Status.PENDING
});

class User {
    String? id;
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;
    String? phone;
    String? profileImage;

    User({
        this.id,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
        this.profileImage,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "profile_image": profileImage,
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
