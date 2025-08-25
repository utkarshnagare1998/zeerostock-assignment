// To parse this JSON data, do
//
//     final timeTableResponseModel = timeTableResponseModelFromJson(jsonString);

import 'dart:convert';

TimeTableResponseModel timeTableResponseModelFromJson(String str) => TimeTableResponseModel.fromJson(json.decode(str));

String timeTableResponseModelToJson(TimeTableResponseModel data) => json.encode(data.toJson());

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
    Status? status;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Courses? courses;
    Classes? classes;
    DivisionClass? division;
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
        status: statusValues.map[json["status"]]!,
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        courses: json["courses"] == null ? null : Courses.fromJson(json["courses"]),
        classes: json["classes"] == null ? null : Classes.fromJson(json["classes"]),
        division: json["division"] == null ? null : DivisionClass.fromJson(json["division"]),
        lectures: json["lectures"] == null ? [] : List<Lecture>.from(json["lectures"]!.map((x) => Lecture.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "course_id": courseId,
        "class_id": classId,
        "division_id": divisionId,
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "client_id": clientId,
        "status": statusValues.reverse[status],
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
    ClassName? className;

    Classes({
        this.id,
        this.className,
    });

    factory Classes.fromJson(Map<String, dynamic> json) => Classes(
        id: json["id"],
        className: classNameValues.map[json["class_name"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "class_name": classNameValues.reverse[className],
    };
}

enum ClassName {
    RD,
    THE_7_TH,
    WEDWWEFE
}

final classNameValues = EnumValues({
    "RD": ClassName.RD,
    "7th": ClassName.THE_7_TH,
    "wedwwefe": ClassName.WEDWWEFE
});

class Courses {
    String? id;
    CourseName? courseName;

    Courses({
        this.id,
        this.courseName,
    });

    factory Courses.fromJson(Map<String, dynamic> json) => Courses(
        id: json["id"],
        courseName: courseNameValues.map[json["course_name"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "course_name": courseNameValues.reverse[courseName],
    };
}

enum CourseName {
    BAA,
    B_COM,
    MAYUR
}

final courseNameValues = EnumValues({
    "BAA": CourseName.BAA,
    "B.com": CourseName.B_COM,
    "mayur": CourseName.MAYUR
});

class DivisionClass {
    String? id;
    DivisionEnum? division;

    DivisionClass({
        this.id,
        this.division,
    });

    factory DivisionClass.fromJson(Map<String, dynamic> json) => DivisionClass(
        id: json["id"],
        division: divisionEnumValues.map[json["division"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "division": divisionEnumValues.reverse[division],
    };
}

enum DivisionEnum {
    A,
    AA,
    D
}

final divisionEnumValues = EnumValues({
    "A": DivisionEnum.A,
    "AA": DivisionEnum.AA,
    "D": DivisionEnum.D
});

class Lecture {
    String? id;
    dynamic title;
    StartTime? startTime;
    EndTime? endTime;
    Status? status;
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
        startTime: startTimeValues.map[json["start_time"]]!,
        endTime: endTimeValues.map[json["end_time"]]!,
        status: statusValues.map[json["status"]]!,
        subject: json["subject"] == null ? null : Subject.fromJson(json["subject"]),
        teacher: json["teacher"] == null ? null : Teacher.fromJson(json["teacher"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "start_time": startTimeValues.reverse[startTime],
        "end_time": endTimeValues.reverse[endTime],
        "status": statusValues.reverse[status],
        "subject": subject?.toJson(),
        "teacher": teacher?.toJson(),
    };
}

enum EndTime {
    THE_1100,
    THE_1202,
    THE_1300,
    THE_1750
}

final endTimeValues = EnumValues({
    "11:00": EndTime.THE_1100,
    "12:02": EndTime.THE_1202,
    "13:00": EndTime.THE_1300,
    "17:50": EndTime.THE_1750
});

enum StartTime {
    THE_0000,
    THE_1000,
    THE_1101,
    THE_1700
}

final startTimeValues = EnumValues({
    "00:00": StartTime.THE_0000,
    "10:00": StartTime.THE_1000,
    "11:01": StartTime.THE_1101,
    "17:00": StartTime.THE_1700
});

enum Status {
    P
}

final statusValues = EnumValues({
    "P": Status.P
});

class Subject {
    String? id;
    Name? name;

    Subject({
        this.id,
        this.name,
    });

    factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        id: json["id"],
        name: nameValues.map[json["name"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": nameValues.reverse[name],
    };
}

enum Name {
    DOCKER,
    SADVAHDAD,
    SS
}

final nameValues = EnumValues({
    "Docker": Name.DOCKER,
    "Sadvahdad": Name.SADVAHDAD,
    "SS": Name.SS
});

class Teacher {
    String? id;
    FirstName? firstName;
    LastName? lastName;

    Teacher({
        this.id,
        this.firstName,
        this.lastName,
    });

    factory Teacher.fromJson(Map<String, dynamic> json) => Teacher(
        id: json["id"],
        firstName: firstNameValues.map[json["first_name"]]!,
        lastName: lastNameValues.map[json["last_name"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstNameValues.reverse[firstName],
        "last_name": lastNameValues.reverse[lastName],
    };
}

enum FirstName {
    PAYAL
}

final firstNameValues = EnumValues({
    "payal": FirstName.PAYAL
});

enum LastName {
    WAGHA
}

final lastNameValues = EnumValues({
    "wagha": LastName.WAGHA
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
