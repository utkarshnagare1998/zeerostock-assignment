class RegulationRequestResponseModel {
    bool? success;
    String? message;
    List<RegularizationRequest>? regularizationRequest;
    int? totalRegularizationRequest;
    int? totalPages;
    int? currentPage;

    RegulationRequestResponseModel({
        this.success,
        this.message,
        this.regularizationRequest,
        this.totalRegularizationRequest,
        this.totalPages,
        this.currentPage,
    });

    factory RegulationRequestResponseModel.fromJson(Map<String, dynamic> json) => RegulationRequestResponseModel(
        success: json["success"],
        message: json["message"],
        regularizationRequest: json["regularizationRequest"] == null ? [] : List<RegularizationRequest>.from(json["regularizationRequest"]!.map((x) => RegularizationRequest.fromJson(x))),
        totalRegularizationRequest: json["totalRegularizationRequest"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "regularizationRequest": regularizationRequest == null ? [] : List<dynamic>.from(regularizationRequest!.map((x) => x.toJson())),
        "totalRegularizationRequest": totalRegularizationRequest,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class RegularizationRequest {
    String? id;
    String? clientId;
    String? approverBy;
    String? createdBy;
    dynamic updatedBy;
    DateTime? inTime;
    DateTime? outTime;
    DateTime? date;
    String? reason;
    String? cancelReason;  
    List<dynamic>? logs;
    String? type;
    String? status;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? userId;
    Shift? shift;
    User? user; 
    Attendance? attendance;

    RegularizationRequest({
        this.id,
        this.clientId,
        this.approverBy,
        this.createdBy,
        this.updatedBy,
        this.inTime,
        this.outTime,
        this.date,
        this.reason,
        this.cancelReason,  
        this.logs, 
        this.type,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.userId,
        this.shift, 
        this.user,
         required this.attendance,
    });

    factory RegularizationRequest.fromJson(Map<String, dynamic> json) => RegularizationRequest(
        id: json["id"],
        clientId: json["client_id"],
        approverBy: json["approver_by"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        inTime: json["in_time"] == null ? null : DateTime.parse(json["in_time"]),
        outTime: json["out_time"] == null ? null : DateTime.parse(json["out_time"]),
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        reason: json["reason"],
        logs: json["logs"], 
        cancelReason: json["cancel_reason"],
        type: json["type"],
        status: json["status"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        userId: json["user_id"],
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
 attendance: json["attendance"] == null ? null : Attendance.fromJson(json["attendance"]),    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "approver_by": approverBy,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "in_time": inTime?.toIso8601String(),
        "out_time": outTime?.toIso8601String(),
        "date": date?.toIso8601String(),
        "reason": reason,
        "cancel_reason": cancelReason,  
        "logs": logs, 
        "type": type,
        "status": status,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user_id": userId,
        "shift": shift?.toJson(),
        "user": user?.toJson(),
         "attendance": attendance?.toJson(),
    };
}
class Attendance {
    dynamic attendanceInTime;
    dynamic attendanceOutTime;
    String? attendanceTotalHours;
    String attendanceStatus;

    Attendance({
        required this.attendanceInTime,
        required this.attendanceOutTime,
        required this.attendanceTotalHours,
        required this.attendanceStatus,
    });

    factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
        attendanceInTime: json["attendance_in_time"],
        attendanceOutTime: json["attendance_out_time"],
        attendanceTotalHours: json["attendance_total_hours"],
        attendanceStatus: json["attendance_status"],
    );

    Map<String, dynamic> toJson() => {
        "attendance_in_time": attendanceInTime,
        "attendance_out_time": attendanceOutTime,
        "attendance_total_hours": attendanceTotalHours,
        "attendance_status": attendanceStatus,
    };
}
class Shift {
    String? inTime;
    String? outTime;
    String? shiftType;
    String? location;
    String? department;
    String? totalTime;

    Shift({
        this.inTime,
        this.outTime,
        this.shiftType,
        this.location,
        this.department,
        this.totalTime,
    });

    factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        inTime: json["in_time"],
        outTime: json["out_time"],
        shiftType: json["shift_type"],
        location: json["location"],
        department: json["department"],
        totalTime: json["total_time"],
    );

    Map<String, dynamic> toJson() => {
        "in_time": inTime,
        "out_time": outTime,
        "shift_type": shiftType,
        "location": location,
        "department": department,
        "total_time": totalTime,
    };
}

class User {
    String? name;
    String? profileImage;

    User({
        this.name,
        this.profileImage,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "profile_image": profileImage,
    };
}