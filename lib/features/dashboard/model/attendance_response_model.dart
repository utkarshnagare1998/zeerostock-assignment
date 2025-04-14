
class AttendenaceResponseModel {
    bool? success;
    String? message;
    List<Attendance>? attendances;

    AttendenaceResponseModel({
        this.success,
        this.message,
        this.attendances,
    });

    factory AttendenaceResponseModel.fromJson(Map<String, dynamic> json) => AttendenaceResponseModel(
        success: json["success"],
        message: json["message"],
        attendances: json["attendances"] == null ? [] : List<Attendance>.from(json["attendances"]!.map((x) => Attendance.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "attendances": attendances == null ? [] : List<dynamic>.from(attendances!.map((x) => x.toJson())),
    };
}

class Attendance {
    String? dateInIsoFormat; // Changed from DateTime to String
    Status? status;
    String? clientId;
    String? createdBy;
    List<Break>? breaks;
    String? id;
    DateTime? inTime;
    DateTime? outTime;
    String? totalBreak;
    String? totalHours;
    dynamic approverBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Attendance({
        this.dateInIsoFormat,
        this.status,
        this.clientId,
        this.createdBy,
        this.breaks,
        this.id,
        this.inTime,
        this.outTime,
        this.totalBreak,
        this.totalHours,
        this.approverBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
        dateInIsoFormat: json["date_in_iso_format"],  // Store as String
        status: json["status"] == null ? null : statusValues.map[json["status"]],  // Handle null case properly
        clientId: json["client_id"],
        createdBy: json["created_by"],
        breaks: json["breaks"] == null ? [] : List<Break>.from(json["breaks"]!.map((x) => Break.fromJson(x))),
        id: json["id"],
        inTime: json["in_time"] == null ? null : DateTime.parse(json["in_time"]),
        outTime: json["out_time"] == null ? null : DateTime.parse(json["out_time"]),
        totalBreak: json["total_break"],
        totalHours: json["total_hours"],
        approverBy: json["approver_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "date_in_iso_format": dateInIsoFormat,  // No need for complex formatting
        "status": status == null ? null : statusValues.reverse[status],
        "client_id": clientId,
        "created_by": createdBy,
        "breaks": breaks == null ? [] : List<dynamic>.from(breaks!.map((x) => x.toJson())),
        "id": id,
        "in_time": inTime?.toIso8601String(),
        "out_time": outTime?.toIso8601String(),
        "total_break": totalBreak,
        "total_hours": totalHours,
        "approver_by": approverBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}
class Break {
    DateTime? breakTime;
    DateTime? resumeTime;

    Break({
        this.breakTime,
        this.resumeTime,
    });

    factory Break.fromJson(Map<String, dynamic> json) => Break(
        breakTime: json["break_time"] == null ? null : DateTime.parse(json["break_time"]),
        resumeTime: json["resume_time"] == null ? null : DateTime.parse(json["resume_time"]),
    );

    Map<String, dynamic> toJson() => {
        "break_time": breakTime?.toIso8601String(),
        "resume_time": resumeTime?.toIso8601String(),
    };
}

enum Status {
    ABSENT,
    PENDING
}

final statusValues = EnumValues({
    "absent": Status.ABSENT,
    "pending": Status.PENDING
});

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
