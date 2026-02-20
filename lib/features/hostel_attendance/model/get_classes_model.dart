
class GetClassesModel {
    bool success;
    String message;
    int page;
    int limit;
    List<Classroom> classrooms;
    int totalClassrooms;

    GetClassesModel({
        required this.success,
        required this.message,
        required this.page,
        required this.limit,
        required this.classrooms,
        required this.totalClassrooms,
    });

    factory GetClassesModel.fromJson(Map<String, dynamic> json) => GetClassesModel(
        success: json["success"],
        message: json["message"],
        page: json["page"],
        limit: json["limit"],
        classrooms: List<Classroom>.from(json["classrooms"].map((x) => Classroom.fromJson(x))),
        totalClassrooms: json["totalClassrooms"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "page": page,
        "limit": limit,
        "classrooms": List<dynamic>.from(classrooms.map((x) => x.toJson())),
        "totalClassrooms": totalClassrooms,
    };
}

class Classroom {
    String id;
    String title;
    String className;
    String? detailedInfo;
    dynamic course;
    String? classTeacher;
    int? maxStudents;
    bool isEnabled;
    String clientId;
    String createdBy;
    String? updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    Users? users;
    dynamic courses;

    Classroom({
        required this.id,
        required this.title,
        required this.className,
        required this.detailedInfo,
        required this.course,
        required this.classTeacher,
        required this.maxStudents,
        required this.isEnabled,
        required this.clientId,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.users,
        required this.courses,
    });

    factory Classroom.fromJson(Map<String, dynamic> json) => Classroom(
        id: json["id"],
        title: json["title"],
        className: json["class_name"],
        detailedInfo: json["detailed_info"],
        course: json["course"],
        classTeacher: json["class_teacher"],
        maxStudents: json["max_students"],
        isEnabled: json["is_enabled"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        users: json["users"] == null ? null : Users.fromJson(json["users"]),
        courses: json["courses"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "class_name": className,
        "detailed_info": detailedInfo,
        "course": course,
        "class_teacher": classTeacher,
        "max_students": maxStudents,
        "is_enabled": isEnabled,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "users": users?.toJson(),
        "courses": courses,
    };
}

class Users {
    String id;
    String firstName;
    String lastName;

    Users({
        required this.id,
        required this.firstName,
        required this.lastName,
    });

    factory Users.fromJson(Map<String, dynamic> json) => Users(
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
