
class TimeTableResponseModel {
    bool? success;
    String? message;
    List<Timetable>? timetables;

    TimeTableResponseModel({
        this.success,
        this.message,
        this.timetables,
    });

    factory TimeTableResponseModel.fromJson(Map<String, dynamic> json) => TimeTableResponseModel(
        success: json["success"],
        message: json["message"],
        timetables: json["timetables"] == null ? [] : List<Timetable>.from(json["timetables"]!.map((x) => Timetable.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "timetables": timetables == null ? [] : List<dynamic>.from(timetables!.map((x) => x.toJson())),
    };
}

class Timetable {
    String? id;
    String? courseId;
    String? classId;
    String? divisionId;
    DateTime? date;
    String? clientId;
    String? status;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Courses? courses;
    Classes? classes;
    Division? division;
    List<Lecture>? lectures;

    Timetable({
        this.id,
        this.courseId,
        this.classId,
        this.divisionId,
        this.date,
        this.clientId,
        this.status,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.courses,
        this.classes,
        this.division,
        this.lectures,
    });

    factory Timetable.fromJson(Map<String, dynamic> json) => Timetable(
        id: json["id"],
        courseId: json["course_id"],
        classId: json["class_id"],
        divisionId: json["division_id"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        clientId: json["client_id"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        courses: json["courses"] == null ? null : Courses.fromJson(json["courses"]),
        classes: json["classes"] == null ? null : Classes.fromJson(json["classes"]),
        division: json["division"] == null ? null : Division.fromJson(json["division"]),
        lectures: json["lectures"] == null ? [] : List<Lecture>.from(json["lectures"]!.map((x) => Lecture.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "course_id": courseId,
        "class_id": classId,
        "division_id": divisionId,
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "client_id": clientId,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "courses": courses?.toJson(),
        "classes": classes?.toJson(),
        "division": division?.toJson(),
        "lectures": lectures == null ? [] : List<dynamic>.from(lectures!.map((x) => x.toJson())),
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

class Division {
    String? id;
    String? division;

    Division({
        this.id,
        this.division,
    });

    factory Division.fromJson(Map<String, dynamic> json) => Division(
        id: json["id"],
        division: json["division"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "division": division,
    };
}

class Lecture {
    String? id;
    dynamic title;
    String? startTime;
    String? endTime;
    String? status;
    Subject? subject;
    Teacher? teacher;

    Lecture({
        this.id,
        this.title,
        this.startTime,
        this.endTime,
        this.status,
        this.subject,
        this.teacher,
    });

    factory Lecture.fromJson(Map<String, dynamic> json) => Lecture(
        id: json["id"],
        title: json["title"],
        startTime: json["start_time"],
        endTime: json["end_time"],
        status: json["status"],
        subject: json["subject"] == null ? null : Subject.fromJson(json["subject"]),
        teacher: json["teacher"] == null ? null : Teacher.fromJson(json["teacher"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "start_time": startTime,
        "end_time": endTime,
        "status": status,
        "subject": subject?.toJson(),
        "teacher": teacher?.toJson(),
    };
}

class Subject {
    String? id;
    String? name;

    Subject({
        this.id,
        this.name,
    });

    factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class Teacher {
    String? id;
    String? firstName;
    String? lastName;

    Teacher({
        this.id,
        this.firstName,
        this.lastName,
    });

    factory Teacher.fromJson(Map<String, dynamic> json) => Teacher(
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
