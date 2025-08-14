// To parse this JSON data, do
//
//     final syllabusPlannerResponse = syllabusPlannerResponseFromJson(jsonString);

import 'dart:convert';

SyllabusPlannerResponse syllabusPlannerResponseFromJson(String str) => SyllabusPlannerResponse.fromJson(json.decode(str));

String syllabusPlannerResponseToJson(SyllabusPlannerResponse data) => json.encode(data.toJson());

class SyllabusPlannerResponse {
    bool? success;
    String? message;
    List<Chapter>? chapters;
    int? totalChapters;
    int? totalPages;
    int? currentPage;

    SyllabusPlannerResponse({
        this.success,
        this.message,
        this.chapters,
        this.totalChapters,
        this.totalPages,
        this.currentPage,
    });

    factory SyllabusPlannerResponse.fromJson(Map<String, dynamic> json) => SyllabusPlannerResponse(
        success: json["success"],
        message: json["message"],
        chapters: json["chapters"] == null ? [] : List<Chapter>.from(json["chapters"]!.map((x) => Chapter.fromJson(x))),
        totalChapters: json["totalChapters"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "chapters": chapters == null ? [] : List<dynamic>.from(chapters!.map((x) => x.toJson())),
        "totalChapters": totalChapters,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Chapter {
    String? chapterId;
    String? name;
    String? description;
    String? subject;
    String? teacher;
    String? academicSession;
    bool? isDeleted;
    String? status;
    String? clientId;
    DateTime? startedAt;
    String? startedBy;
    dynamic completedAt;
    dynamic completedBy;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Subjects? subjects;
    User? user;
    AcademicSessions? academicSessions;

    Chapter({
        this.chapterId,
        this.name,
        this.description,
        this.subject,
        this.teacher,
        this.academicSession,
        this.isDeleted,
        this.status,
        this.clientId,
        this.startedAt,
        this.startedBy,
        this.completedAt,
        this.completedBy,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.subjects,
        this.user,
        this.academicSessions,
    });

    factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        chapterId: json["chapter_id"],
        name: json["name"],
        description: json["description"],
        subject: json["subject"],
        teacher: json["teacher"],
        academicSession: json["academic_session"],
        isDeleted: json["is_deleted"],
        status: json["status"],
        clientId: json["client_id"],
        startedAt: json["started_at"] == null ? null : DateTime.parse(json["started_at"]),
        startedBy: json["started_by"],
        completedAt: json["completed_at"],
        completedBy: json["completed_by"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        subjects: json["subjects"] == null ? null : Subjects.fromJson(json["subjects"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        academicSessions: json["academic_sessions"] == null ? null : AcademicSessions.fromJson(json["academic_sessions"]),
    );

    Map<String, dynamic> toJson() => {
        "chapter_id": chapterId,
        "name": name,
        "description": description,
        "subject": subject,
        "teacher": teacher,
        "academic_session": academicSession,
        "is_deleted": isDeleted,
        "status": status,
        "client_id": clientId,
        "started_at": startedAt?.toIso8601String(),
        "started_by": startedBy,
        "completed_at": completedAt,
        "completed_by": completedBy,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "subjects": subjects?.toJson(),
        "user": user?.toJson(),
        "academic_sessions": academicSessions?.toJson(),
    };
}

class AcademicSessions {
    String? id;
    String? session;

    AcademicSessions({
        this.id,
        this.session,
    });

    factory AcademicSessions.fromJson(Map<String, dynamic> json) => AcademicSessions(
        id: json["id"],
        session: json["session"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "session": session,
    };
}

class Subjects {
    String? id;
    String? name;
    String? course;
    String? classId;
    String? division;
    Classes? classes;
    Courses? courses;
    Divisions? divisions;

    Subjects({
        this.id,
        this.name,
        this.course,
        this.classId,
        this.division,
        this.classes,
        this.courses,
        this.divisions,
    });

    factory Subjects.fromJson(Map<String, dynamic> json) => Subjects(
        id: json["id"],
        name: json["name"],
        course: json["course"],
        classId: json["class_id"],
        division: json["division"],
        classes: json["classes"] == null ? null : Classes.fromJson(json["classes"]),
        courses: json["courses"] == null ? null : Courses.fromJson(json["courses"]),
        divisions: json["divisions"] == null ? null : Divisions.fromJson(json["divisions"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "course": course,
        "class_id": classId,
        "division": division,
        "classes": classes?.toJson(),
        "courses": courses?.toJson(),
        "divisions": divisions?.toJson(),
    };
}

class Classes {
    String? id;
    String? className;

    Classes({
        this.id,
        this.className,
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

class Courses {
    String? id;
    String? courseName;

    Courses({
        this.id,
        this.courseName,
    });

    factory Courses.fromJson(Map<String, dynamic> json) => Courses(
        id: json["id"],
        courseName: json["course_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "course_name": courseName,
    };
}

class Divisions {
    String? id;
    String? division;

    Divisions({
        this.id,
        this.division,
    });

    factory Divisions.fromJson(Map<String, dynamic> json) => Divisions(
        id: json["id"],
        division: json["division"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "division": division,
    };
}

class User {
    String? id;
    String? firstName;
    String? lastName;
    String? email;

    User({
        this.id,
        this.firstName,
        this.lastName,
        this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
    };
}
