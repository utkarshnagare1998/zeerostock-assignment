// To parse this JSON data, do
//
//     final getAllSubjectResponseModel = getAllSubjectResponseModelFromJson(jsonString);

import 'dart:convert';

GetAllSubjectResponseModel getAllSubjectResponseModelFromJson(String str) => GetAllSubjectResponseModel.fromJson(json.decode(str));

String getAllSubjectResponseModelToJson(GetAllSubjectResponseModel data) => json.encode(data.toJson());

class GetAllSubjectResponseModel {
    bool success;
    String message;
    List<SubjectResult> subjectResults;

    GetAllSubjectResponseModel({
        required this.success,
        required this.message,
        required this.subjectResults,
    });

    factory GetAllSubjectResponseModel.fromJson(Map<String, dynamic> json) => GetAllSubjectResponseModel(
        success: json["success"],
        message: json["message"],
        subjectResults: List<SubjectResult>.from(json["subjectResults"].map((x) => SubjectResult.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "subjectResults": List<dynamic>.from(subjectResults.map((x) => x.toJson())),
    };
}

class SubjectResult {
    String subjectResultId;
    String examDetailId;
    String submissionId;
    String clientId;
    String studentId;
    int obtainedMarks;
    String percentage;
    int totalMarks;
    Status status;
    bool isResultDeclare;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    ExamDetails examDetails;
    User user;
    String? grade;

    SubjectResult({
        required this.subjectResultId,
        required this.examDetailId,
        required this.submissionId,
        required this.clientId,
        required this.studentId,
        required this.obtainedMarks,
        required this.percentage,
        required this.totalMarks,
        required this.status,
        required this.isResultDeclare,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.examDetails,
        required this.user,
        this.grade,
    });

    factory SubjectResult.fromJson(Map<String, dynamic> json) => SubjectResult(
        subjectResultId: json["subject_result_id"],
        examDetailId: json["exam_detail_id"],
        submissionId: json["submission_id"],
        clientId: json["client_id"],
        studentId: json["student_id"],
        obtainedMarks: json["obtained_marks"],
        percentage: json["percentage"],
        totalMarks: json["total_marks"],
        status: statusValues.map[json["status"]]!,
        isResultDeclare: json["is_result_declare"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        examDetails: ExamDetails.fromJson(json["exam_details"]),
        user: User.fromJson(json["user"]),
        grade: json["grade"],
    );

    Map<String, dynamic> toJson() => {
        "subject_result_id": subjectResultId,
        "exam_detail_id": examDetailId,
        "submission_id": submissionId,
        "client_id": clientId,
        "student_id": studentId,
        "obtained_marks": obtainedMarks,
        "percentage": percentage,
        "total_marks": totalMarks,
        "status": statusValues.reverse[status],
        "is_result_declare": isResultDeclare,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "exam_details": examDetails.toJson(),
        "user": user.toJson(),
        "grade": grade,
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
    Subject subject;
    Exam exam;
    Classes classes;
    Courses courses;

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
        required this.subject,
        required this.exam,
        required this.classes,
        required this.courses,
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
        subject: Subject.fromJson(json["subject"]),
        exam: Exam.fromJson(json["exam"]),
        classes: Classes.fromJson(json["classes"]),
        courses: Courses.fromJson(json["courses"]),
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
        "subject": subject.toJson(),
        "exam": exam.toJson(),
        "classes": classes.toJson(),
        "courses": courses.toJson(),
    };
}

class Classes {
    String id;
    ClassName className;

    Classes({
        required this.id,
        required this.className,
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
    MAYUR_BCA_F,
    MCA_FRIST,
    SAHIL_FY
}

final classNameValues = EnumValues({
    "mayur bca f": ClassName.MAYUR_BCA_F,
    "MCA FRIST": ClassName.MCA_FRIST,
    "sahil fy": ClassName.SAHIL_FY
});

class Courses {
    String id;
    CourseName courseName;

    Courses({
        required this.id,
        required this.courseName,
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
    MAYUR_BCA,
    MCA,
    SAHIL_FY
}

final courseNameValues = EnumValues({
    "mayur bca": CourseName.MAYUR_BCA,
    "MCA": CourseName.MCA,
    "sahil fy": CourseName.SAHIL_FY
});

class Exam {
    ExamType examType;
    ExamMode examMode;

    Exam({
        required this.examType,
        required this.examMode,
    });

    factory Exam.fromJson(Map<String, dynamic> json) => Exam(
        examType: examTypeValues.map[json["exam_type"]]!,
        examMode: examModeValues.map[json["exam_mode"]]!,
    );

    Map<String, dynamic> toJson() => {
        "exam_type": examTypeValues.reverse[examType],
        "exam_mode": examModeValues.reverse[examMode],
    };
}

enum ExamMode {
    OFFLINE,
    ONLINE
}

final examModeValues = EnumValues({
    "offline": ExamMode.OFFLINE,
    "online": ExamMode.ONLINE
});

enum ExamType {
    CLOSED_BOOK,
    WEEKLY_TEST
}

final examTypeValues = EnumValues({
    "closed_book": ExamType.CLOSED_BOOK,
    "weekly_test": ExamType.WEEKLY_TEST
});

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

enum Status {
    FAILED,
    PASSED,
    PENDING
}

final statusValues = EnumValues({
    "failed": Status.FAILED,
    "passed": Status.PASSED,
    "pending": Status.PENDING
});

class User {
    String id;
    List<Admission> admissions;

    User({
        required this.id,
        required this.admissions,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        admissions: List<Admission>.from(json["admissions"].map((x) => Admission.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "admissions": List<dynamic>.from(admissions.map((x) => x.toJson())),
    };
}

class Admission {
    String id;
    dynamic rollNo;
    FirstName firstName;
    dynamic middleName;
    LastName lastName;

    Admission({
        required this.id,
        required this.rollNo,
        required this.firstName,
        required this.middleName,
        required this.lastName,
    });

    factory Admission.fromJson(Map<String, dynamic> json) => Admission(
        id: json["id"],
        rollNo: json["roll_no"],
        firstName: firstNameValues.map[json["first_name"]]!,
        middleName: json["middle_name"],
        lastName: lastNameValues.map[json["last_name"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "roll_no": rollNo,
        "first_name": firstNameValues.reverse[firstName],
        "middle_name": middleName,
        "last_name": lastNameValues.reverse[lastName],
    };
}

enum FirstName {
    SATISH
}

final firstNameValues = EnumValues({
    "satish": FirstName.SATISH
});

enum LastName {
    SANAP
}

final lastNameValues = EnumValues({
    "sanap": LastName.SANAP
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
