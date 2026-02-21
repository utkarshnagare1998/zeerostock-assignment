  
class GetAcademicSessionModel {
    int statusCode;
    bool success;
    String message;
    List<Datum> data;

    GetAcademicSessionModel({
        required this.statusCode,
        required this.success,
        required this.message,
        required this.data,
    });

    factory GetAcademicSessionModel.fromJson(Map<String, dynamic> json) => GetAcademicSessionModel(
        statusCode: json["status_code"],
        success: json["success"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "status_code": statusCode,
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    String id;
    String userId;
    bool isActive;
    AcademicSessions academicSessions;

    Datum({
        required this.id,
        required this.userId,
        required this.isActive,
        required this.academicSessions,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        isActive: json["is_active"],
        academicSessions: AcademicSessions.fromJson(json["academic_sessions"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "is_active": isActive,
        "academic_sessions": academicSessions.toJson(),
    };
}

class AcademicSessions {
    String id;
    String session;
    DateTime startDate;
    DateTime endDate;
    bool isCurrent;

    AcademicSessions({
        required this.id,
        required this.session,
        required this.startDate,
        required this.endDate,
        required this.isCurrent,
    });

    factory AcademicSessions.fromJson(Map<String, dynamic> json) => AcademicSessions(
        id: json["id"],
        session: json["session"],
        startDate: DateTime.parse(json["start_date"]),
        endDate: DateTime.parse(json["end_date"]),
        isCurrent: json["is_current"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "session": session,
        "start_date": "${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}",
        "end_date": "${endDate.year.toString().padLeft(4, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}",
        "is_current": isCurrent,
    };
}
