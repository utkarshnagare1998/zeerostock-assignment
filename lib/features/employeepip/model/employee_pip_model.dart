class EmployeePip {
  final bool success;
  final String message;
  final List<Pip> pip;
  final Pagination? pagination;

  EmployeePip({
    required this.success,
    required this.message,
    required this.pip,
    this.pagination,
  });

  factory EmployeePip.fromJson(Map<String, dynamic> json) => EmployeePip(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        pip: (json["pip"] as List? ?? []).map((x) => Pip.fromJson(x)).toList(),
        pagination: json["pagination"] != null
            ? Pagination.fromJson(json["pagination"])
            : null,
      );
}

class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"] ?? 0,
        page: json["page"] ?? 1,
        limit: json["limit"] ?? 10,
        totalPages: json["totalPages"] ?? 1,
      );
}

class Pip {
  final String id;
  final String clientId;
  final String userId;
  final String reason;
  final List<Attachment> attachments;
  final String improvementPlan;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? pipDurationDays;
  final String status;
  final bool isDeleted;
  final bool isActive;
  final String createdBy;
  final String updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<Task> tasks;

  Pip({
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

  factory Pip.fromJson(Map<String, dynamic> json) => Pip(
        id: json["id"] ?? "",
        clientId: json["client_id"] ?? "",
        userId: json["user_id"] ?? "",
        reason: json["reason"] ?? "",
        attachments: (json["attachments"] as List? ?? [])
            .map((x) => Attachment.fromJson(x))
            .toList(),
        improvementPlan: json["improvement_plan"] ?? "",
        startDate: json["start_date"] != null
            ? DateTime.tryParse(json["start_date"])
            : null,
        endDate: json["end_date"] != null
            ? DateTime.tryParse(json["end_date"])
            : null,
        pipDurationDays: json["pip_duration_days"] == null
            ? null
            : int.tryParse(json["pip_duration_days"].toString()),
        status: json["status"] ?? "",
        isDeleted: json["is_deleted"] ?? false,
        isActive: json["is_active"] ?? false,
        createdBy: json["created_by"] ?? "",
        updatedBy: json["updated_by"] ?? "",
        createdAt: json["created_at"] != null
            ? DateTime.tryParse(json["created_at"])
            : null,
        updatedAt: json["updated_at"] != null
            ? DateTime.tryParse(json["updated_at"])
            : null,
        tasks: (json["tasks"] as List? ?? [])
            .map((x) => Task.fromJson(x))
            .toList(),
      );
}

class Attachment {
  final String key;
  final String presignedUrl;

  Attachment({
    required this.key,
    required this.presignedUrl,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) => Attachment(
        key: json["key"] ?? "",
        presignedUrl: json["presigned_url"] ?? "",
      );
}

class Task {
  final String id;
  final String title;
  final String tasktypeId;
  final dynamic taskstatusId;
  final String taskDetails;
  final DateTime? startDate;
  final DateTime? dueDate;
  final String validatorId;
  final dynamic feedback;
  final dynamic feedbackStatus;
  final List<dynamic> attachments;
  final TaskType? taskType;
  final dynamic taskStatus;

  Task({
    required this.id,
    required this.title,
    required this.tasktypeId,
    required this.taskstatusId,
    required this.taskDetails,
    required this.startDate,
    required this.dueDate,
    required this.validatorId,
    required this.feedback,
    required this.feedbackStatus,
    required this.attachments,
    required this.taskType,
    required this.taskStatus,
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json["id"] ?? "",
        title: json["title"] ?? "",
        tasktypeId: json["tasktype_id"] ?? "",
        taskstatusId: json["taskstatus_id"],
        taskDetails: json["task_details"] ?? "",
        startDate: json["start_date"] != null
            ? DateTime.tryParse(json["start_date"])
            : null,
        dueDate: json["due_date"] != null
            ? DateTime.tryParse(json["due_date"])
            : null,
        validatorId: json["validator_id"] ?? "",
        feedback: json["feedback"],
        feedbackStatus: json["feedback_status"],
        attachments: (json["attachments"] as List? ?? []).toList(),
        taskType: json["task_type"] != null
            ? TaskType.fromJson(json["task_type"])
            : null,
        taskStatus: json["task_status"],
      );
}

class TaskType {
  final String id;
  final String name;

  TaskType({
    required this.id,
    required this.name,
  });

  factory TaskType.fromJson(Map<String, dynamic> json) => TaskType(
        id: json["id"] ?? "",
        name: json["name"] ?? "",
      );
}
