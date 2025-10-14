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

    factory LeaveRequestResponseModel.fromJson(Map<String, dynamic> json) =>
        LeaveRequestResponseModel(
          message: json["message"],
          leaveRequests: json["leave_requests"] == null
              ? []
              : List<LeaveRequest>.from(
                  json["leave_requests"]!.map((x) => LeaveRequest.fromJson(x))),
        totalLeaveRequests: json["total_leave_requests"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "leave_requests": leaveRequests == null
            ? []
            : List<dynamic>.from(leaveRequests!.map((x) => x.toJson())),
        "total_leave_requests": totalLeaveRequests,
        "total_pages": totalPages,
        "current_page": currentPage,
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
  dynamic actionTakenBy;
  String? createdBy;
  dynamic updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  User? user;
  dynamic approvedBy;
  num? noOfDays;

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
        leaveFrom: json["leave_from"] == null ? null : DateTime.parse(json["leave_from"]),
        leaveTill: json["leave_till"] == null ? null : DateTime.parse(json["leave_till"]),
        leaveReason: json["leave_reason"],
        cancelReason: json["cancel_reason"],
        status: json["status"],
        clientId: json["client_id"],
        userId: json["user_id"],
        actionTakenBy: json["action_taken_by"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        approvedBy: json["approved_by"],
        noOfDays: json["no_of_days"],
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
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "approved_by": approvedBy,
        "no_of_days": noOfDays,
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
        userMappings: json["user_mappings"] == null
            ? []
            : List<UserMapping>.from(
                json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
        "profile_image": profileImage,
        "user_mappings": userMappings == null
            ? []
            : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
      };
}

class UserMapping {
  String? designation;

  UserMapping({this.designation});

  factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        designation: json["designation"],
      );

  Map<String, dynamic> toJson() => {
        "designation": designation,
      };
}
