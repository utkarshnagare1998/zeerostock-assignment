// To parse this JSON data, do
//
//     final getAllResultsModel = getAllResultsModelFromJson(jsonString);

import 'dart:convert';

List<GetAllResultsModel> getAllResultsModelFromJson(String str) => List<GetAllResultsModel>.from(json.decode(str).map((x) => GetAllResultsModel.fromJson(x)));

String getAllResultsModelToJson(List<GetAllResultsModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class GetAllResultsModel {
    String classId;
    String className;
    String examType;
    String examTitle;
    int totalSubjects;
    int obtainedMarks;
    int totalMarks;
    double percentage;
    String? grade;

    GetAllResultsModel({
        required this.classId,
        required this.className,
        required this.examType,
        required this.examTitle,
        required this.totalSubjects,
        required this.obtainedMarks,
        required this.totalMarks,
        required this.percentage,
        this.grade,
    });

    factory GetAllResultsModel.fromJson(Map<String, dynamic> json) => GetAllResultsModel(
        classId: json["class_id"],
        className: json["class_name"],
        examType: json["exam_type"],
        examTitle: json["exam_title"],
        totalSubjects: json["total_subjects"],
        obtainedMarks: json["obtained_marks"],
        totalMarks: json["total_marks"],
        percentage: json["percentage"]?.toDouble(),
        grade: json["grade"],
    );

    Map<String, dynamic> toJson() => {
        "class_id": classId,
        "class_name": className,
        "exam_type": examType,
        "exam_title": examTitle,
        "total_subjects": totalSubjects,
        "obtained_marks": obtainedMarks,
        "total_marks": totalMarks,
        "percentage": percentage,
        "grade": grade,
    };
}
