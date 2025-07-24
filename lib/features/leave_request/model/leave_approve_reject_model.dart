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
    List<String>? searchApproverArray;
    String? status;
    String? clientId;
    String? userId;
    double? noOfDays;
    double? paidLeave;
    double? unpaidLeave;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;

    LeaveRequest({
        this.id,
        this.leaveType,
        this.dateFrom,
        this.dateTo,
        this.leaveReason,
        this.searchApproverArray,
        this.status,
        this.clientId,
        this.userId,
        this.noOfDays,
        this.paidLeave,
        this.unpaidLeave,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
    });

    factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json["id"],
        leaveType: json["leave_type"],
        dateFrom: json["date_from"] == null ? null : DateTime.parse(json["date_from"]),
        dateTo: json["date_to"] == null ? null : DateTime.parse(json["date_to"]),
        leaveReason: json["leave_reason"],
        searchApproverArray: json["search_approver_array"] == null ? [] : List<String>.from(json["search_approver_array"]!.map((x) => x)),
        status: json["status"],
        clientId: json["client_id"],
        userId: json["user_id"],
        noOfDays: json["no_of_days"]?.toDouble(),
        paidLeave: json["paid_leave"]?.toDouble(),    // Added null-safe toDouble()
        unpaidLeave: json["unpaid_leave"]?.toDouble(),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_type": leaveType,
        "date_from": dateFrom == null ? null : "${dateFrom!.year.toString().padLeft(4, '0')}-${dateFrom!.month.toString().padLeft(2, '0')}-${dateFrom!.day.toString().padLeft(2, '0')}",
        "date_to": dateTo == null ? null : "${dateTo!.year.toString().padLeft(4, '0')}-${dateTo!.month.toString().padLeft(2, '0')}-${dateTo!.day.toString().padLeft(2, '0')}",
        "leave_reason": leaveReason,
        "search_approver_array": searchApproverArray == null ? [] : List<dynamic>.from(searchApproverArray!.map((x) => x)),
        "status": status,
        "client_id": clientId,
        "user_id": userId,
        "no_of_days": noOfDays,
        "paid_leave": paidLeave,
        "unpaid_leave": unpaidLeave,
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
    String? middleName;
    String? lastName;
    String? email;
    String? phone;

    User({
        this.id,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}