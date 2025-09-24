
class TimeTableLectureData {
    bool? success;
    String? message;
    Lecture? lecture;

    TimeTableLectureData({
        this.success,
        this.message,
        this.lecture,
    });

    factory TimeTableLectureData.fromJson(Map<String, dynamic> json) => TimeTableLectureData(
        success: json["success"],
        message: json["message"],
        lecture: json["lecture"] == null ? null : Lecture.fromJson(json["lecture"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "lecture": lecture?.toJson(),
    };
}

class Lecture {
    String? id;
    String? timetableId;
    String? subjectId;
    String? teacherId;
    dynamic chapterId;
    dynamic title;
    String? status;
    String? startTime;
    String? endTime;
    String? clientId;
    dynamic notes;
    String? startedAt;
    String? completedAt;
    String? startedBy;
    String? completedBy;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Subject? subject;
    Teacher? teacher;
    String? lectureDuration;

    Lecture({
        this.id,
        this.timetableId,
        this.subjectId,
        this.teacherId,
        this.chapterId,
        this.title,
        this.status,
        this.startTime,
        this.endTime,
        this.clientId,
        this.notes,
        this.startedAt,
        this.completedAt,
        this.startedBy,
        this.completedBy,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.subject,
        this.teacher,
        this.lectureDuration,
    });

    factory Lecture.fromJson(Map<String, dynamic> json) => Lecture(
        id: json["id"],
        timetableId: json["timetable_id"],
        subjectId: json["subject_id"],
        teacherId: json["teacher_id"],
        chapterId: json["chapter_id"],
        title: json["title"],
        status: json["status"],
        startTime: json["start_time"],
        endTime: json["end_time"],
        clientId: json["client_id"],
        notes: json["notes"],
        startedAt: json["started_at"],
        completedAt: json["completed_at"],
        startedBy: json["started_by"],
        completedBy: json["completed_by"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        subject: json["subject"] == null ? null : Subject.fromJson(json["subject"]),
        teacher: json["teacher"] == null ? null : Teacher.fromJson(json["teacher"]),
        lectureDuration: json["lectureDuration"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "timetable_id": timetableId,
        "subject_id": subjectId,
        "teacher_id": teacherId,
        "chapter_id": chapterId,
        "title": title,
        "status": status,
        "start_time": startTime,
        "end_time": endTime,
        "client_id": clientId,
        "notes": notes,
        "started_at": startedAt,
        "completed_at": completedAt,
        "started_by": startedBy,
        "completed_by": completedBy,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "subject": subject?.toJson(),
        "teacher": teacher?.toJson(),
        "lectureDuration": lectureDuration,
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
