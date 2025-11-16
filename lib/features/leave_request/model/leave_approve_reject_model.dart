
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
  DateTime? leaveFrom;
  DateTime? leaveTill;
  String? leaveReason;
  String? cancelReason;
  String? status;
  String? clientId;
  String? userId;
  String? actionTakenBy;
  bool? isHalfDay;
  String? startHalfDayType;
  String? endHalfDayType;
  dynamic noOfDays;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  User? user;
  ApprovedBy? approvedBy;
       List<LeaveAttachmentMapping> leaveAttachmentMapping;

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
    this.isHalfDay,
    this.startHalfDayType,
    this.endHalfDayType,
    this.noOfDays,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.approvedBy,
    required this.leaveAttachmentMapping,
  });
  factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json["id"],
        leaveType: json["leave_type"],
        leaveFrom: json["leave_from"] == null
            ? null
            : DateTime.parse(json["leave_from"]),
        leaveTill: json["leave_till"] == null
            ? null
            : DateTime.parse(json["leave_till"]),
        leaveReason: json["leave_reason"],
        cancelReason: json["cancel_reason"],
        status: json["status"],
        clientId: json["client_id"],
        userId: json["user_id"],
        actionTakenBy: json["action_taken_by"],
        isHalfDay: json["is_half_day"],
        startHalfDayType: json["start_half_day_type"],
        endHalfDayType: json["end_half_day_type"],
        noOfDays: json["no_of_days"],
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
        leaveAttachmentMapping: List<LeaveAttachmentMapping>.from(json["leave_attachment_mapping"].map((x) => LeaveAttachmentMapping.fromJson(x))),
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
        "status": status,
        "client_id": clientId,
        "user_id": userId,
        "action_taken_by": actionTakenBy,
        "is_half_day": isHalfDay,
        "start_half_day_type": startHalfDayType,
        "end_half_day_type": endHalfDayType,
        "no_of_days": noOfDays,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "approved_by": approvedBy?.toJson(),
  "leave_attachment_mapping": List<dynamic>.from(leaveAttachmentMapping.map((x) => x.toJson())),      };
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
        userMappings: json["user_mappings"] == null
            ? []
            : List<UserMapping>.from(json["user_mappings"]!
                .map((x) => UserMapping.fromJson(x))),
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

class LeaveAttachmentMapping {
    String? leaveAttachment;

    LeaveAttachmentMapping({
        this.leaveAttachment,
    });

    factory LeaveAttachmentMapping.fromJson(Map<String, dynamic> json) => LeaveAttachmentMapping(
        leaveAttachment: json["leave_attachment"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "leave_attachment": leaveAttachment,
    };
}
