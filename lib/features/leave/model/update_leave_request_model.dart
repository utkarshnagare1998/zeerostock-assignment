
class UpdateLeaveRequestModel {
    bool? success;
    String? message;
    LeaveRequest? leaveRequest;

    UpdateLeaveRequestModel({
        this.success,
        this.message,
        this.leaveRequest,
    });

    factory UpdateLeaveRequestModel.fromJson(Map<String, dynamic> json) {
        bool? successValue;
        if (json["success"] is bool) {
            successValue = json["success"];
        } else if (json["success"] is int) {
            successValue = json["success"] == 1;
        } else if (json["success"] is String) {
            successValue = json["success"].toLowerCase() == 'true' || json["success"] == '1';
        }

        return UpdateLeaveRequestModel(
            success: successValue,
            message: json["message"] ?? json["msg"] ?? json["error"],
            leaveRequest: json["leaveRequest"] == null ? null : LeaveRequest.fromJson(json["leaveRequest"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "leaveRequest": leaveRequest?.toJson(),
    };
}

class LeaveRequest {
    String? id;
    String? leaveType;
    DateTime? leaveFrom;
    DateTime? leaveTill;
    String? leaveReason;
    dynamic cancelReason;
    String? status;
    String? clientId;
    String? userId;
    String? actionTakenBy;
    String? startHalfDayType;
    String? endHalfDayType;
    double? noOfDays;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? shiftId;
    List<dynamic> leaveAttachmentMapping;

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
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.shiftId,
        required this.leaveAttachmentMapping,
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
        noOfDays: json["no_of_days"]?.toDouble(),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        shiftId: json["shift_id"]?.toString(),
        leaveAttachmentMapping: List<dynamic>.from(json["leave_attachment_mapping"].map((x) => x)),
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
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "shift_id": shiftId,
         "leave_attachment_mapping": List<dynamic>.from(leaveAttachmentMapping.map((x) => x)),
    };
}
