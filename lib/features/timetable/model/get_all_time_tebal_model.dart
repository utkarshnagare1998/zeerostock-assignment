import 'dart:convert';

class TimeTableResponseModel {
  final bool? success;
  final String? message;
  final List<Timetable> timetables;

  TimeTableResponseModel({
    this.success,
    this.message,
    this.timetables = const [],
  });

  TimeTableResponseModel copyWith({
    bool? success,
    String? message,
    List<Timetable>? timetables,
  }) {
    return TimeTableResponseModel(
      success: success ?? this.success,
      message: message ?? this.message,
      timetables: timetables ?? this.timetables,
    );
  }

  factory TimeTableResponseModel.fromJson(Map<String, dynamic> json) {
    return TimeTableResponseModel(
      success: json["success"],
      message: json["message"],
      timetables: json["timetables"] == null
          ? []
          : List<Timetable>.from(
              json["timetables"].map((x) => Timetable.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "timetables": timetables.map((x) => x.toJson()).toList(),
      };

  @override
  String toString() => jsonEncode(toJson());
}

class Timetable {
  final String? id;
  final String? courseId;
  final String? classId;
  final String? divisionId;
  final DateTime? date;
  final String? clientId;
  final String? status;
  final String? createdBy;
  final String? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Courses? courses;
  final Classes? classes;
  final DivisionClass? division;
  final List<Lecture> lectures;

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
    this.lectures = const [],
  });

  Timetable copyWith({
    String? id,
    String? courseId,
    String? classId,
    String? divisionId,
    DateTime? date,
    String? clientId,
    String? status,
    String? createdBy,
    String? updatedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    Courses? courses,
    Classes? classes,
    DivisionClass? division,
    List<Lecture>? lectures,
  }) {
    return Timetable(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      classId: classId ?? this.classId,
      divisionId: divisionId ?? this.divisionId,
      date: date ?? this.date,
      clientId: clientId ?? this.clientId,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      courses: courses ?? this.courses,
      classes: classes ?? this.classes,
      division: division ?? this.division,
      lectures: lectures ?? this.lectures,
    );
  }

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
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        courses:
            json["courses"] == null ? null : Courses.fromJson(json["courses"]),
        classes:
            json["classes"] == null ? null : Classes.fromJson(json["classes"]),
        division: json["division"] == null
            ? null
            : DivisionClass.fromJson(json["division"]),
        lectures: json["lectures"] == null
            ? []
            : List<Lecture>.from(
                json["lectures"].map((x) => Lecture.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "course_id": courseId,
        "class_id": classId,
        "division_id": divisionId,
        "date": date?.toIso8601String(),
        "client_id": clientId,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "courses": courses?.toJson(),
        "classes": classes?.toJson(),
        "division": division?.toJson(),
        "lectures": lectures.map((x) => x.toJson()).toList(),
      };
}

class Classes {
  final String? id;
  final String? className;

  Classes({this.id, this.className});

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
  final String? id;
  final String? courseName;

  Courses({this.id, this.courseName});

  factory Courses.fromJson(Map<String, dynamic> json) => Courses(
        id: json["id"],
        courseName: json["course_name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "course_name": courseName,
      };
}

class DivisionClass {
  final String? id;
  final String? division;

  DivisionClass({this.id, this.division});

  factory DivisionClass.fromJson(Map<String, dynamic> json) => DivisionClass(
        id: json["id"],
        division: json["division"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "division": division,
      };
}

class Lecture {
  final String? id;
  final String? title;
  final String? startTime;
  final String? endTime;
  final String? status;
  final Subject? subject;
  final Teacher? teacher;

  Lecture({
    this.id,
    this.title,
    this.startTime,
    this.endTime,
    this.status,
    this.subject,
    this.teacher,
  });

  Lecture copyWith({
    String? id,
    String? title,
    String? startTime,
    String? endTime,
    String? status,
    Subject? subject,
    Teacher? teacher,
  }) {
    return Lecture(
      id: id ?? this.id,
      title: title ?? this.title,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      subject: subject ?? this.subject,
      teacher: teacher ?? this.teacher,
    );
  }

  factory Lecture.fromJson(Map<String, dynamic> json) => Lecture(
        id: json["id"],
        title: json["title"],
        startTime: json["start_time"],
        endTime: json["end_time"],
        status: json["status"],
        subject:
            json["subject"] == null ? null : Subject.fromJson(json["subject"]),
        teacher:
            json["teacher"] == null ? null : Teacher.fromJson(json["teacher"]),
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
  final String? id;
  final String? name;

  Subject({this.id, this.name});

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
  final String? id;
  final String? firstName;
  final String? lastName;

  Teacher({this.id, this.firstName, this.lastName});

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

  String get fullName => "${firstName ?? ''} ${lastName ?? ''}".trim();
}
