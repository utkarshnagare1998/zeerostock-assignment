
class GetDivisionModel {
    String message;
    List<Division> divisions;
    int totalDivisions;
    int page;
    int limit;
    int totalPages;

    GetDivisionModel({
        required this.message,
        required this.divisions,
        required this.totalDivisions,
        required this.page,
        required this.limit,
        required this.totalPages,
    });

    factory GetDivisionModel.fromJson(Map<String, dynamic> json) => GetDivisionModel(
        message: json["message"],
        divisions: List<Division>.from(json["divisions"].map((x) => Division.fromJson(x))),
        totalDivisions: json["totalDivisions"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "divisions": List<dynamic>.from(divisions.map((x) => x.toJson())),
        "totalDivisions": totalDivisions,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}

class Division {
    String id;
    String divisionClass;
    String division;
    dynamic detailedInfo;
    dynamic course;
    String? classTeacher;
    int maxStudent;
    bool enabled;
    String clientId;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    Classes classes;
    dynamic courses;
    User? user;

    Division({
        required this.id,
        required this.divisionClass,
        required this.division,
        required this.detailedInfo,
        required this.course,
        required this.classTeacher,
        required this.maxStudent,
        required this.enabled,
        required this.clientId,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.classes,
        required this.courses,
        required this.user,
    });

    factory Division.fromJson(Map<String, dynamic> json) => Division(
        id: json["id"],
        divisionClass: json["class"],
        division: json["division"],
        detailedInfo: json["detailed_info"],
        course: json["course"],
        classTeacher: json["class_teacher"],
        maxStudent: json["max_student"],
        enabled: json["enabled"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        classes: Classes.fromJson(json["classes"]),
        courses: json["courses"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "class": divisionClass,
        "division": division,
        "detailed_info": detailedInfo,
        "course": course,
        "class_teacher": classTeacher,
        "max_student": maxStudent,
        "enabled": enabled,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "classes": classes.toJson(),
        "courses": courses,
        "user": user?.toJson(),
    };
}

class Classes {
    String id;
    String className;

    Classes({
        required this.id,
        required this.className,
    });

    factory Classes.fromJson(Map<String, dynamic> json) => Classes(
        id: json["id"],
        className: json["class_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "class_name": className,
    };
}

class User {
    String id;
    String firstName;
    String lastName;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
    };
}
