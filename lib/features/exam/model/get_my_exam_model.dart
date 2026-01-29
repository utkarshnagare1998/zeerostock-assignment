// To parse this JSON data, do
//
//     final getMyExamModel = getMyExamModelFromJson(jsonString);

import 'dart:convert';

GetMyExamModel getMyExamModelFromJson(String str) => GetMyExamModel.fromJson(json.decode(str));

String getMyExamModelToJson(GetMyExamModel data) => json.encode(data.toJson());

class GetMyExamModel {
    bool success;
    String message;
    List<Datum> data;

    GetMyExamModel({
        required this.success,
        required this.message,
        required this.data,
    });

    factory GetMyExamModel.fromJson(Map<String, dynamic> json) => GetMyExamModel(
        success: json["success"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    String examScheduleId;
    String examDetailId;
    String examSlotMappingId;
    String studentId;
    String clientId;
    String status;
    DateTime bookedAt;
    DateTime cancelledAt;
    String reason;
    ExamSlotsQuestionnaireMappings examSlotsQuestionnaireMappings;
    ExamDetails examDetails;

    Datum({
        required this.examScheduleId,
        required this.examDetailId,
        required this.examSlotMappingId,
        required this.studentId,
        required this.clientId,
        required this.status,
        required this.bookedAt,
        required this.cancelledAt,
        required this.reason,
        required this.examSlotsQuestionnaireMappings,
        required this.examDetails,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        examScheduleId: json["exam_schedule_id"],
        examDetailId: json["exam_detail_id"],
        examSlotMappingId: json["exam_slot_mapping_id"],
        studentId: json["student_id"],
        clientId: json["client_id"],
        status: json["status"],
        bookedAt: DateTime.parse(json["booked_at"]),
        cancelledAt: DateTime.parse(json["cancelled_at"]),
        reason: json["reason"],
        examSlotsQuestionnaireMappings: ExamSlotsQuestionnaireMappings.fromJson(json["exam_slots_questionnaire_mappings"]),
        examDetails: ExamDetails.fromJson(json["exam_details"]),
    );

    Map<String, dynamic> toJson() => {
        "exam_schedule_id": examScheduleId,
        "exam_detail_id": examDetailId,
        "exam_slot_mapping_id": examSlotMappingId,
        "student_id": studentId,
        "client_id": clientId,
        "status": status,
        "booked_at": bookedAt.toIso8601String(),
        "cancelled_at": cancelledAt.toIso8601String(),
        "reason": reason,
        "exam_slots_questionnaire_mappings": examSlotsQuestionnaireMappings.toJson(),
        "exam_details": examDetails.toJson(),
    };
}

class ExamDetails {
    String id;
    String examId;
    String clientId;
    String classId;
    String courseId;
    String? divisionId;
    String subjectId;
    String academicSessionId;
    DateTime resultDeclarationDate;
    int examDuration;
    int totalMarks;
    bool allowMultipleSlots;
    List<dynamic> examSubjectResults;
    Classes classes;
    Courses courses;
    Division? division;
    Subject subject;
    AcademicSession academicSession;
    Exam exam;

    ExamDetails({
        required this.id,
        required this.examId,
        required this.clientId,
        required this.classId,
        required this.courseId,
        required this.divisionId,
        required this.subjectId,
        required this.academicSessionId,
        required this.resultDeclarationDate,
        required this.examDuration,
        required this.totalMarks,
        required this.allowMultipleSlots,
        required this.examSubjectResults,
        required this.classes,
        required this.courses,
        required this.division,
        required this.subject,
        required this.academicSession,
        required this.exam,
    });

    factory ExamDetails.fromJson(Map<String, dynamic> json) => ExamDetails(
        id: json["id"],
        examId: json["exam_id"],
        clientId: json["client_id"],
        classId: json["class_id"],
        courseId: json["course_id"],
        divisionId: json["division_id"],
        subjectId: json["subject_id"],
        academicSessionId: json["academic_session_id"],
        resultDeclarationDate: DateTime.parse(json["result_declaration_date"]),
        examDuration: json["exam_duration"],
        totalMarks: json["total_marks"],
        allowMultipleSlots: json["allow_multiple_slots"],
        examSubjectResults: List<dynamic>.from(json["exam_subject_results"].map((x) => x)),
        classes: Classes.fromJson(json["classes"]),
        courses: Courses.fromJson(json["courses"]),
        division: json["division"] == null ? null : Division.fromJson(json["division"]),
        subject: Subject.fromJson(json["subject"]),
        academicSession: AcademicSession.fromJson(json["academic_session"]),
        exam: Exam.fromJson(json["exam"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "exam_id": examId,
        "client_id": clientId,
        "class_id": classId,
        "course_id": courseId,
        "division_id": divisionId,
        "subject_id": subjectId,
        "academic_session_id": academicSessionId,
        "result_declaration_date": "${resultDeclarationDate.year.toString().padLeft(4, '0')}-${resultDeclarationDate.month.toString().padLeft(2, '0')}-${resultDeclarationDate.day.toString().padLeft(2, '0')}",
        "exam_duration": examDuration,
        "total_marks": totalMarks,
        "allow_multiple_slots": allowMultipleSlots,
        "exam_subject_results": List<dynamic>.from(examSubjectResults.map((x) => x)),
        "classes": classes.toJson(),
        "courses": courses.toJson(),
        "division": division?.toJson(),
        "subject": subject.toJson(),
        "academic_session": academicSession.toJson(),
        "exam": exam.toJson(),
    };
}

class AcademicSession {
    String id;
    String session;

    AcademicSession({
        required this.id,
        required this.session,
    });

    factory AcademicSession.fromJson(Map<String, dynamic> json) => AcademicSession(
        id: json["id"],
        session: json["session"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "session": session,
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

class Courses {
    String id;
    String courseName;

    Courses({
        required this.id,
        required this.courseName,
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
    String id;
    String division;

    Division({
        required this.id,
        required this.division,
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

class Exam {
    String examId;
    String clientId;
    String title;
    dynamic description;
    bool isDeleted;
    String examMode;
    String examType;

    Exam({
        required this.examId,
        required this.clientId,
        required this.title,
        required this.description,
        required this.isDeleted,
        required this.examMode,
        required this.examType,
    });

    factory Exam.fromJson(Map<String, dynamic> json) => Exam(
        examId: json["exam_id"],
        clientId: json["client_id"],
        title: json["title"],
        description: json["description"],
        isDeleted: json["is_deleted"],
        examMode: json["exam_mode"],
        examType: json["exam_type"],
    );

    Map<String, dynamic> toJson() => {
        "exam_id": examId,
        "client_id": clientId,
        "title": title,
        "description": description,
        "is_deleted": isDeleted,
        "exam_mode": examMode,
        "exam_type": examType,
    };
}

class Subject {
    String id;
    String name;

    Subject({
        required this.id,
        required this.name,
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

class ExamSlotsQuestionnaireMappings {
    String id;
    String slotId;
    String questionnaireId;
    ExamSlots examSlots;

    ExamSlotsQuestionnaireMappings({
        required this.id,
        required this.slotId,
        required this.questionnaireId,
        required this.examSlots,
    });

    factory ExamSlotsQuestionnaireMappings.fromJson(Map<String, dynamic> json) => ExamSlotsQuestionnaireMappings(
        id: json["id"],
        slotId: json["slot_id"],
        questionnaireId: json["questionnaire_id"],
        examSlots: ExamSlots.fromJson(json["exam_slots"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "slot_id": slotId,
        "questionnaire_id": questionnaireId,
        "exam_slots": examSlots.toJson(),
    };
}

class ExamSlots {
    String examSlotId;
    String examDateId;
    String examStartTime;
    String examEndTime;
    bool isExpired;
    ExamDates examDates;
    bool isEnable;
    bool isCancelled;

    ExamSlots({
        required this.examSlotId,
        required this.examDateId,
        required this.examStartTime,
        required this.examEndTime,
        required this.isExpired,
        required this.examDates,
        required this.isEnable,
        required this.isCancelled,
    });

    factory ExamSlots.fromJson(Map<String, dynamic> json) => ExamSlots(
        examSlotId: json["exam_slot_id"],
        examDateId: json["exam_date_id"],
        examStartTime: json["exam_start_time"],
        examEndTime: json["exam_end_time"],
        isExpired: json["is_expired"],
        examDates: ExamDates.fromJson(json["exam_dates"]),
        isEnable: json["is_enable"],
        isCancelled: json["is_cancelled"],
    );

    Map<String, dynamic> toJson() => {
        "exam_slot_id": examSlotId,
        "exam_date_id": examDateId,
        "exam_start_time": examStartTime,
        "exam_end_time": examEndTime,
        "is_expired": isExpired,
        "exam_dates": examDates.toJson(),
        "is_enable": isEnable,
        "is_cancelled": isCancelled,
    };
}

class ExamDates {
    String examDateId;
    bool isDeleted;
    DateTime examSlotDate;
    bool isExpired;

    ExamDates({
        required this.examDateId,
        required this.isDeleted,
        required this.examSlotDate,
        required this.isExpired,
    });

    factory ExamDates.fromJson(Map<String, dynamic> json) => ExamDates(
        examDateId: json["exam_date_id"],
        isDeleted: json["is_deleted"],
        examSlotDate: DateTime.parse(json["exam_slot_date"]),
        isExpired: json["is_expired"],
    );

    Map<String, dynamic> toJson() => {
        "exam_date_id": examDateId,
        "is_deleted": isDeleted,
        "exam_slot_date": "${examSlotDate.year.toString().padLeft(4, '0')}-${examSlotDate.month.toString().padLeft(2, '0')}-${examSlotDate.day.toString().padLeft(2, '0')}",
        "is_expired": isExpired,
    };
}
