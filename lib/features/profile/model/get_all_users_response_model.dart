
class GetAllUsersResponseModel {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;
    List<Shift>? shifts;

    GetAllUsersResponseModel({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
        this.shifts,
    });

    factory GetAllUsersResponseModel.fromJson(Map<String, dynamic> json) =>
        GetAllUsersResponseModel(
          success: json["success"],
          message: json["message"],
          data: List<Datum>.from(
            (json["data"] as List).map((x) => Datum.fromJson(x)),
          ),
          pagination: Pagination.fromJson(json["pagination"]),
          shifts: null,
        );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "pagination": pagination.toJson(),
        "shifts": shifts == null ? null : List<dynamic>.from(shifts!.map((x) => x.toJson())),
    };
}

class Shift {
    String id;
    String shiftType;
     bool isCurrent;

    Shift({
        required this.id,
        required this.shiftType,
         required this.isCurrent,
    });

    factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"],
        shiftType: json["shift_type"] ?? "",
        isCurrent: json["is_current"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType,
         "is_current": isCurrent,
    };
}

class Datum {
    String userId;
    DateTime dateInIsoFormat;
    dynamic inTime;
    dynamic outTime;
    bool isLate;
    String status; 
    String? startHalfDayType;
    String? endHalfDayType;
    String totalBreak;
    int totalBreakCount;
    User user;
    Leave leave;
     AttendanceShift? attendanceShift;

    Datum({
        required this.userId,
        required this.dateInIsoFormat,
        required this.inTime,
        required this.outTime,
        required this.isLate,
        required this.status,
        this.startHalfDayType,
        this.endHalfDayType,
        required this.totalBreak,
        required this.totalBreakCount,
        required this.user,
        required this.leave,
         required this.attendanceShift,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        userId: json["user_id"],
        dateInIsoFormat: DateTime.parse(json["date_in_iso_format"]),
        inTime: json["in_time"],
        outTime: json["out_time"],
        isLate: json["is_late"],
        status: json["status"],
        startHalfDayType: json["start_half_day_type"] ?? json["leave"]?["start_half_day_type"],
        endHalfDayType: json["end_half_day_type"] ?? json["leave"]?["end_half_day_type"],
        totalBreak: json["total_break"],
        totalBreakCount: json["total_break_count"],
        user: User.fromJson(json["user"]),
        leave: Leave.fromJson(json["leave"]),
          attendanceShift: json["attendance_shift"] == null ? null : AttendanceShift.fromJson(json["attendance_shift"]),
    );

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "date_in_iso_format": "${dateInIsoFormat.year.toString().padLeft(4, '0')}-${dateInIsoFormat.month.toString().padLeft(2, '0')}-${dateInIsoFormat.day.toString().padLeft(2, '0')}",
        "in_time": inTime,
        "out_time": outTime,
        "is_late": isLate,
        "status": status, 
        "start_half_day_type": startHalfDayType,
        "end_half_day_type": endHalfDayType,
        "total_break": totalBreak,
        "total_break_count": totalBreakCount,
        "user": user.toJson(),
        "leave": leave.toJson(),
         "attendance_shift": attendanceShift?.toJson(),
    };
}

class AttendanceShift {
    String id;
    String name;

    AttendanceShift({
        required this.id,
        required this.name,
    });

    factory AttendanceShift.fromJson(Map<String, dynamic> json) => AttendanceShift(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class Leave {
    String? id;
    String? leaveType;
    DateTime? leaveFrom;
    DateTime? leaveTill;
    String? startHalfDayType;
    dynamic endHalfDayType;

    Leave({
        this.id,
        this.leaveType,
        this.leaveFrom,
        this.leaveTill,
        this.startHalfDayType,
        this.endHalfDayType,
    });

    factory Leave.fromJson(Map<String, dynamic> json) => Leave(
        id: json["id"],
        leaveType: json["leave_type"],
        leaveFrom: json["leave_from"] == null ? null : DateTime.parse(json["leave_from"]),
        leaveTill: json["leave_till"] == null ? null : DateTime.parse(json["leave_till"]),
        startHalfDayType: json["start_half_day_type"],
        endHalfDayType: json["end_half_day_type"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "leave_type": leaveType,
        "leave_from": "${leaveFrom!.year.toString().padLeft(4, '0')}-${leaveFrom!.month.toString().padLeft(2, '0')}-${leaveFrom!.day.toString().padLeft(2, '0')}",
        "leave_till": "${leaveTill!.year.toString().padLeft(4, '0')}-${leaveTill!.month.toString().padLeft(2, '0')}-${leaveTill!.day.toString().padLeft(2, '0')}",
        "start_half_day_type": startHalfDayType,
        "end_half_day_type": endHalfDayType,
    };
}

class User {
    String id;
    String firstName;
    String? middleName;
    String lastName;
    int? userAvailability;
    List<Shift>? shifts;

    User({
        required this.id,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.userAvailability,
        this.shifts,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        userAvailability: json["user_availability"],
        shifts: (json["shifts"] is List)
            ? List<Shift>.from(
                (json["shifts"] as List)
                    .map((x) => Shift.fromJson(x as Map<String, dynamic>)),
              )
            : null,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "user_availability": userAvailability,
        "shifts":
            shifts == null ? null : List<dynamic>.from(shifts!.map((x) => x.toJson())),
    };
}

class Pagination {
    int limit;
    int totalPages;
    int totalCount;

    Pagination({
        required this.limit,
        required this.totalPages,
        required this.totalCount,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        limit: json["limit"],
        totalPages: json["totalPages"],
        totalCount: json["totalCount"],
    );

    Map<String, dynamic> toJson() => {
        "limit": limit,
        "totalPages": totalPages,
        "totalCount": totalCount,
    };
}