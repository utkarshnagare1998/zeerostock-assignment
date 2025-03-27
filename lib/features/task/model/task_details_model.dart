// To parse this JSON data, do
//
//     final taskDetailsModel = taskDetailsModelFromJson(jsonString);

import 'dart:convert';

TaskDetailsModel taskDetailsModelFromJson(String str) => TaskDetailsModel.fromJson(json.decode(str));

String taskDetailsModelToJson(TaskDetailsModel data) => json.encode(data.toJson());

class TaskDetailsModel {
    String? message;
    List<Task>? tasks;
    int? totalTasks;
    int? totalPages;
    int? currentPage;

    TaskDetailsModel({
        this.message,
        this.tasks,
        this.totalTasks,
        this.totalPages,
        this.currentPage,
    });

    factory TaskDetailsModel.fromJson(Map<String, dynamic> json) => TaskDetailsModel(
        message: json["message"],
        tasks: json["tasks"] == null ? [] : List<Task>.from(json["tasks"]!.map((x) => Task.fromJson(x))),
        totalTasks: json["totalTasks"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "tasks": tasks == null ? [] : List<dynamic>.from(tasks!.map((x) => x.toJson())),
        "totalTasks": totalTasks,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Task {
    String? id;
    String? title;
    String? taskType;
    String? taskDetails;
    String? assignedTo;
    DateTime? dueDate;
    String? status;
    String? project;
    String? milestone;
    String? parentTask;
    List<String>? tags;
    dynamic attachments;
    String? observers;
    String? clientId;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Task({
        this.id,
        this.title,
        this.taskType,
        this.taskDetails,
        this.assignedTo,
        this.dueDate,
        this.status,
        this.project,
        this.milestone,
        this.parentTask,
        this.tags,
        this.attachments,
        this.observers,
        this.clientId,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json["id"],
        title: json["title"],
        taskType: json["task_type"],
        taskDetails: json["task_details"],
        assignedTo: json["assigned_to"],
        dueDate: json["due_date"] == null ? null : DateTime.parse(json["due_date"]),
        status: json["status"],
        project: json["project"],
        milestone: json["milestone"],
        parentTask: json["parent_task"],
        tags: json["tags"] == null ? [] : List<String>.from(json["tags"]!.map((x) => x)),
        attachments: json["attachments"],
        observers: json["observers"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "task_type": taskType,
        "task_details": taskDetails,
        "assigned_to": assignedTo,
        "due_date": dueDate?.toIso8601String(),
        "status": status,
        "project": project,
        "milestone": milestone,
        "parent_task": parentTask,
        "tags": tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
        "attachments": attachments,
        "observers": observers,
        "client_id": clientId,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}
