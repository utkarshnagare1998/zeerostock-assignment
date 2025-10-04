class LeaveApproveRejectModel {
  bool? success;
  String? message;
  List<LeaveRequest>? leaveRequests;
  int? totalRecords;
  int? totalPages;
  int? currentPage;
 
  LeaveApproveRejectModel({
    this.success,
    this.message,
    this.leaveRequests,
    this.totalRecords,
    this.totalPages,
    this.currentPage,
  });
 
  factory LeaveApproveRejectModel.fromJson(Map<String, dynamic> json) => 
      LeaveApproveRejectModel(
        success: json["success"],
        message: json["message"],
        leaveRequests: json["leave_requests"] == null 
            ? [] 
            : List<LeaveRequest>.from(
                json["leave_requests"]!.map((x) => LeaveRequest.fromJson(x))),
        totalRecords: json["total_records"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
      );
 
  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "leave_requests": leaveRequests == null
            ? []
            : List<dynamic>.from(leaveRequests!.map((x) => x.toJson())),
        "total_records": totalRecords,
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
  String? cancelReason;
  String? status;
  String? clientId;
  String? userId;
  String? actionTakenBy;
  bool? isHalfDay;
  String? halfDayType;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  User? user;
  ApprovedBy? approvedBy;
  double? noOfDays;
 
  LeaveRequest({
    this.id,
    this.leaveType,
    this.dateFrom,
    this.dateTo,
    this.leaveReason,
    this.cancelReason,
    this.status,
    this.clientId,
    this.userId,
    this.actionTakenBy,
    this.isHalfDay,
    this.halfDayType,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.approvedBy,
    this.noOfDays,
  });
 
  factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json["id"],
        leaveType: json["leave_type"],
        dateFrom: json["date_from"] == null 
            ? null 
            : DateTime.parse(json["date_from"]),
        dateTo: json["date_to"] == null 
            ? null 
            : DateTime.parse(json["date_to"]),
        leaveReason: json["leave_reason"],
        cancelReason: json["cancel_reason"],
        status: json["status"],
        clientId: json["client_id"],
        userId: json["user_id"],
        actionTakenBy: json["action_taken_by"],
        isHalfDay: json["is_half_day"],
        halfDayType: json["half_day_type"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null 
            ? null 
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null 
            ? null 
            : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        approvedBy: json["approved_by"] == null 
            ? null 
            : ApprovedBy.fromJson(json["approved_by"]),
        noOfDays: json["no_of_days"]?.toDouble(),
      );
 
  Map<String, dynamic> toJson() => {
        "id": id,
        "leave_type": leaveType,
        "date_from": dateFrom == null
            ? null
            : "${dateFrom!.year.toString().padLeft(4, '0')}-${dateFrom!.month.toString().padLeft(2, '0')}-${dateFrom!.day.toString().padLeft(2, '0')}",
        "date_to": dateTo == null
            ? null
            : "${dateTo!.year.toString().padLeft(4, '0')}-${dateTo!.month.toString().padLeft(2, '0')}-${dateTo!.day.toString().padLeft(2, '0')}",
        "leave_reason": leaveReason,
        "cancel_reason": cancelReason,
        "status": status,
        "client_id": clientId,
        "user_id": userId,
        "action_taken_by": actionTakenBy,
        "is_half_day": isHalfDay,
        "half_day_type": halfDayType,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "approved_by": approvedBy?.toJson(),
        "no_of_days": noOfDays,
      };
}
 
class ApprovedBy {
  String? firstName;
  String? lastName;
 
  ApprovedBy({
    this.firstName,
    this.lastName,
  });
 
  factory ApprovedBy.fromJson(Map<String, dynamic> json) => ApprovedBy(
        firstName: json["first_name"],
        lastName: json["last_name"],
      );
 
  Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
      };
}
 
class User {
  String? firstName;
  String? lastName;
  String? profileImage;
  List<UserMapping>? userMappings;
 
  User({
    this.firstName,
    this.lastName,
    this.profileImage,
    this.userMappings,
  });
 
  factory User.fromJson(Map<String, dynamic> json) => User(
        firstName: json["first_name"],
        lastName: json["last_name"],
        profileImage: json["profile_image"],
        userMappings: json["user_mappings"] == null ? [] : List<UserMapping>.from(json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
      );
 
  Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
        "profile_image": profileImage,
        "user_mappings": userMappings == null ? [] : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
      };
}
 
class UserMapping {
  String? designation;
 
  UserMapping({
    this.designation,
  });
 
  factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        designation: json["designation"],
      );
 
  Map<String, dynamic> toJson() => {
        "designation": designation,
      };
}
