class LeaveRequestResponseModel {
    String? message;
    List<LeaveRequest>? leaveRequests;
    int? totalLeaveRequests;
    int? totalPages;
    int? currentPage;

    LeaveRequestResponseModel({
        this.message,
        this.leaveRequests,
        this.totalLeaveRequests,
        this.totalPages,
        this.currentPage,
    });

    factory LeaveRequestResponseModel.fromJson(Map<String, dynamic> json) => LeaveRequestResponseModel(
        message: json["message"],
        leaveRequests: json["leave_requests"] == null ? [] : List<LeaveRequest>.from(json["leave_requests"]!.map((x) => LeaveRequest.fromJson(x))),
        totalLeaveRequests: json["total_leave_requests"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "leave_requests": leaveRequests == null ? [] : List<dynamic>.from(leaveRequests!.map((x) => x.toJson())),
        "total_leave_requests": totalLeaveRequests,
        "total_pages": totalPages,
        "current_page": currentPage,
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
    dynamic updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;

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
        paidLeave: json["paid_leave"]?.toDouble(),      // Added null-safe toDouble()
        unpaidLeave: json["unpaid_leave"]?.toDouble(),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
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
    };
}