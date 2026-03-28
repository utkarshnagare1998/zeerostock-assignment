
class GetLeaveRequestDetailsModel {
    bool? success;
    String? message;
    LeaveRequest? leaveRequest;

    GetLeaveRequestDetailsModel({
        this.success,
        this.message,
        this.leaveRequest,
    });

    factory GetLeaveRequestDetailsModel.fromJson(Map<String, dynamic> json) => GetLeaveRequestDetailsModel(
        success: json["success"],
        message: json["message"],
        leaveRequest: json["leaveRequest"] == null ? null : LeaveRequest.fromJson(json["leaveRequest"]),
    );
}

class LeaveRequest {
    String? id;
   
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
    String noOfDays;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
     Shift shift;
    List<dynamic>? leaveAttachmentMapping;
     LeaveTypeDetails leaveTypeDetails;

    LeaveRequest({
        this.id,
      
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
        this.noOfDays = "0",
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
       required this.shift,
        this.leaveAttachmentMapping,
          required this.leaveTypeDetails,
    });

    factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json["id"],
        leaveFrom: json["leave_from"] == null ? null : DateTime.tryParse(json["leave_from"]),
        leaveTill: json["leave_till"] == null ? null : DateTime.tryParse(json["leave_till"]),
        leaveReason: json["leave_reason"],
        cancelReason: json["cancel_reason"],
        status: json["status"],
        clientId: json["client_id"],
        userId: json["user_id"],
        actionTakenBy: json["action_taken_by"],
        startHalfDayType: json["start_half_day_type"],
        endHalfDayType: json["end_half_day_type"],
        noOfDays: json["no_of_days"]?.toString() ?? "0",
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.tryParse(json["updated_at"]),
        shift: Shift.fromJson(json["shift"]),
        leaveAttachmentMapping: json["leave_attachment_mapping"] == null ? [] : List<dynamic>.from(json["leave_attachment_mapping"].map((x) => x)),
         leaveTypeDetails: LeaveTypeDetails.fromJson(json["leave_type_details"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_from": leaveFrom?.toIso8601String(),
        "leave_till": leaveTill?.toIso8601String(),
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
         "shift": shift.toJson(),
          "leave_type_details": leaveTypeDetails.toJson(),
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

class Shift {
    String id;
    String shiftType;

    Shift({
        required this.id,
        required this.shiftType,
    });

    factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"],
        shiftType: json["shift_type"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType,
    };
}