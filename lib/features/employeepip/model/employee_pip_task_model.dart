// To parse this JSON data, do
//
//     final employeePipTaskModel = employeePipTaskModelFromJson(jsonString);

import 'dart:convert';

EmployeePipTaskModel employeePipTaskModelFromJson(String str) => EmployeePipTaskModel.fromJson(json.decode(str));

String employeePipTaskModelToJson(EmployeePipTaskModel data) => json.encode(data.toJson());

class EmployeePipTaskModel {
    bool success;
    Data data;
    Pagination pagination;

    EmployeePipTaskModel({
        required this.success,
        required this.data,
        required this.pagination,
    });

    factory EmployeePipTaskModel.fromJson(Map<String, dynamic> json) => EmployeePipTaskModel(
        success: json["success"],
        data: Data.fromJson(json["data"]),
        pagination: Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data.toJson(),
        "pagination": pagination.toJson(),
    };
}

class Data {
    String id;
    String clientId;
    String userId;
    String reason;
    List<dynamic> attachments;
    String improvementPlan;
    DateTime startDate;
    DateTime endDate;
    int pipDurationDays;
    String status;
    bool isDeleted;
    bool isActive;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    List<Task> tasks;

    Data({
        required this.id,
        required this.clientId,
        required this.userId,
        required this.reason,
        required this.attachments,
        required this.improvementPlan,
        required this.startDate,
        required this.endDate,
        required this.pipDurationDays,
        required this.status,
        required this.isDeleted,
        required this.isActive,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.tasks,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        reason: json["reason"],
        attachments: List<dynamic>.from(json["attachments"].map((x) => x)),
        improvementPlan: json["improvement_plan"],
        startDate: DateTime.parse(json["start_date"]),
        endDate: DateTime.parse(json["end_date"]),
        pipDurationDays: json["pip_duration_days"],
        status: json["status"],
        isDeleted: json["is_deleted"],
        isActive: json["is_active"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        tasks: List<Task>.from(json["tasks"].map((x) => Task.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "user_id": userId,
        "reason": reason,
        "attachments": List<dynamic>.from(attachments.map((x) => x)),
        "improvement_plan": improvementPlan,
        "start_date": "${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}",
        "end_date": "${endDate.year.toString().padLeft(4, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}",
        "pip_duration_days": pipDurationDays,
        "status": status,
        "is_deleted": isDeleted,
        "is_active": isActive,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "tasks": List<dynamic>.from(tasks.map((x) => x.toJson())),
    };
}

class Task {
    String id;
    String title;
    String taskstatusId;
    String tasktypeId;
    String taskDetails;
    DateTime startDate;
    DateTime dueDate;
    String validatorId;
    List<Feedback>? feedback;
    TaskType taskType;
    TaskStatus taskStatus;

    Task({
        required this.id,
        required this.title,
        required this.taskstatusId,
        required this.tasktypeId,
        required this.taskDetails,
        required this.startDate,
        required this.dueDate,
        required this.validatorId,
        required this.feedback,
        required this.taskType,
        required this.taskStatus,
    });

    factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json["id"],
        title: json["title"],
        taskstatusId: json["taskstatus_id"],
        tasktypeId: json["tasktype_id"],
        taskDetails: json["task_details"],
        startDate: DateTime.parse(json["start_date"]),
        dueDate: DateTime.parse(json["due_date"]),
        validatorId: json["validator_id"],
        feedback: json["feedback"] == null ? [] : List<Feedback>.from(json["feedback"]!.map((x) => Feedback.fromJson(x))),
        taskType: TaskType.fromJson(json["task_type"]),
        taskStatus: TaskStatus.fromJson(json["task_status"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "taskstatus_id": taskstatusId,
        "tasktype_id": tasktypeId,
        "task_details": taskDetails,
        "start_date": startDate.toIso8601String(),
        "due_date": dueDate.toIso8601String(),
        "validator_id": validatorId,
        "feedback": feedback == null ? [] : List<dynamic>.from(feedback!.map((x) => x.toJson())),
        "task_type": taskType.toJson(),
        "task_status": taskStatus.toJson(),
    };
}

class Feedback {
    String userId;
    String comment;
    DateTime createdAt;

    Feedback({
        required this.userId,
        required this.comment,
        required this.createdAt,
    });

    factory Feedback.fromJson(Map<String, dynamic> json) => Feedback(
        userId: json["user_id"],
        comment: json["comment"],
        createdAt: DateTime.parse(json["created_at"]),
    );

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "comment": comment,
        "created_at": createdAt.toIso8601String(),
    };
}

class TaskStatus {
    String id;
    String name;
    String statusCategory;
    String colorCode;

    TaskStatus({
        required this.id,
        required this.name,
        required this.statusCategory,
        required this.colorCode,
    });

    factory TaskStatus.fromJson(Map<String, dynamic> json) => TaskStatus(
        id: json["id"],
        name: json["name"],
        statusCategory: json["status_category"],
        colorCode: json["color_code"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "status_category": statusCategory,
        "color_code": colorCode,
    };
}

class TaskType {
    String id;
    String name;

    TaskType({
        required this.id,
        required this.name,
    });

    factory TaskType.fromJson(Map<String, dynamic> json) => TaskType(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class Pagination {
    int total;
    int page;
    int limit;
    int totalPages;

    Pagination({
        required this.total,
        required this.page,
        required this.limit,
        required this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}
