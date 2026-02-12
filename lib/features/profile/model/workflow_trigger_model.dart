
class WorkflowTriggerModel {
    bool success;
    String message;
    List<Datum> data;

    WorkflowTriggerModel({
        required this.success,
        required this.message,
        required this.data,
    });

    factory WorkflowTriggerModel.fromJson(Map<String, dynamic> json) => WorkflowTriggerModel(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    String workflowTriggerId;
    String workflowId;
    String moduleId;
    String clientId;
    String status;
    String referenceId;
    String referenceTable;
    Workflow workflow;
    List<Level> levels;

    Datum({
        required this.workflowTriggerId,
        required this.workflowId,
        required this.moduleId,
        required this.clientId,
        required this.status,
        required this.referenceId,
        required this.referenceTable,
        required this.workflow,
        required this.levels,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        workflowTriggerId: json["workflow_trigger_id"] ?? "",
        workflowId: json["workflow_id"] ?? "",
        moduleId: json["module_id"] ?? "",
        clientId: json["client_id"] ?? "",
        status: json["status"] ?? "",
        referenceId: json["reference_id"] ?? "",
        referenceTable: json["reference_table"] ?? "",
        workflow: json["workflow"] == null ? Workflow(workflowId: "", workflowTitle: "") : Workflow.fromJson(json["workflow"]),
        levels: json["levels"] == null ? [] : List<Level>.from(json["levels"]!.map((x) => Level.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "workflow_trigger_id": workflowTriggerId,
        "workflow_id": workflowId,
        "module_id": moduleId,
        "client_id": clientId,
        "status": status,
        "reference_id": referenceId,
        "reference_table": referenceTable,
        "workflow": workflow.toJson(),
        "levels": List<dynamic>.from(levels.map((x) => x.toJson())),
    };
}

class Level {
    String id;
    String levelId;
    String status;
    int placementOrder;
    String approvalCompletionRule;
    RecipientType recipientType;
    Role? role;
    List<Approver> approvers;

    Level({
        required this.id,
        required this.levelId,
        required this.status,
        required this.placementOrder,
        required this.approvalCompletionRule,
        required this.recipientType,
        this.role,
        required this.approvers,
    });

    factory Level.fromJson(Map<String, dynamic> json) => Level(
        id: json["id"] ?? "",
        levelId: json["level_id"] ?? "",
        status: json["status"] ?? "",
        placementOrder: json["placement_order"] ?? 0,
        approvalCompletionRule: json["approval_completion_rule"] ?? "",
        recipientType: json["recipient_type"] == null ? RecipientType(id: "", name: "", eventId: "", moduleId: "", methodId: "") : RecipientType.fromJson(json["recipient_type"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        approvers: json["approvers"] == null ? [] : List<Approver>.from(json["approvers"]!.map((x) => Approver.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "level_id": levelId,
        "status": status,
        "placement_order": placementOrder,
        "approval_completion_rule": approvalCompletionRule,
        "recipient_type": recipientType.toJson(),
        "role": role?.toJson(),
        "approvers": List<dynamic>.from(approvers.map((x) => x.toJson())),
    };
}

class Approver {
    String id;
    String levelId;
    String status;
    String userId;
    dynamic reason;
    DateTime createdAt;
    DateTime updatedAt;
    LevelApprover levelApprover;
    Approve approvedBy;
    bool canApprove;

    Approver({
        required this.id,
        required this.levelId,
        required this.status,
        required this.userId,
        this.reason,
        required this.createdAt,
        required this.updatedAt,
        required this.levelApprover,
        required this.approvedBy,
        required this.canApprove,
    });

    factory Approver.fromJson(Map<String, dynamic> json) => Approver(
        id: json["id"] ?? "",
        levelId: json["level_id"] ?? "",
        status: json["status"] ?? "",
        userId: json["user_id"] ?? "",
        reason: json["reason"],
        createdAt: json["created_at"] == null ? DateTime.now() : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? DateTime.now() : DateTime.parse(json["updated_at"]),
        levelApprover: json["level_approver"] == null ? LevelApprover(id: "", levelId: "", approverType: "", value: "", isDeleted: false, approverUser: Approve(id: "", firstName: "", lastName: "", phone: "", profileImage: null)) : LevelApprover.fromJson(json["level_approver"]),
        approvedBy: json["approved_by"] == null ? Approve(id: "", firstName: "", lastName: "", phone: "", profileImage: null) : Approve.fromJson(json["approved_by"]),
        canApprove: json["can_approve"] ?? false,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "level_id": levelId,
        "status": status,
        "user_id": userId,
        "reason": reason,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "level_approver": levelApprover.toJson(),
        "approved_by": approvedBy.toJson(),
        "can_approve": canApprove,
    };
}

class Approve {
    String id;
    String firstName;
    String lastName;
    String phone;
    String? profileImage;

    Approve({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.phone,
        this.profileImage,
    });

    factory Approve.fromJson(Map<String, dynamic> json) => Approve(
        id: json["id"] ?? "",
        firstName: json["first_name"] ?? "",
        lastName: json["last_name"] ?? "",
        phone: json["phone"] ?? "",
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "phone": phone,
        "profile_image": profileImage,
    };
}

class LevelApprover {
    String id;
    String levelId;
    String approverType;
    String value;
    bool isDeleted;
    Approve approverUser;

    LevelApprover({
        required this.id,
        required this.levelId,
        required this.approverType,
        required this.value,
        required this.isDeleted,
        required this.approverUser,
    });

    factory LevelApprover.fromJson(Map<String, dynamic> json) => LevelApprover(
        id: json["id"] ?? "",
        levelId: json["level_id"] ?? "",
        approverType: json["approver_type"] ?? "",
        value: json["value"]?.toString() ?? "",
        isDeleted: json["is_deleted"] ?? false,
        approverUser: json["approver_user"] == null ? Approve(id: "", firstName: "", lastName: "", phone: "", profileImage: null) : Approve.fromJson(json["approver_user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "level_id": levelId,
        "approver_type": approverType,
        "value": value,
        "is_deleted": isDeleted,
        "approver_user": approverUser.toJson(),
    };
}

class RecipientType {
    String id;
    String name;
    String eventId;
    String moduleId;
    String methodId;

    RecipientType({
        required this.id,
        required this.name,
        required this.eventId,
        required this.moduleId,
        required this.methodId,
    });

    factory RecipientType.fromJson(Map<String, dynamic> json) => RecipientType(
        id: json["id"] ?? "",
        name: json["name"] ?? "",
        eventId: json["event_id"] ?? "",
        moduleId: json["module_id"] ?? "",
        methodId: json["method_id"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "event_id": eventId,
        "module_id": moduleId,
        "method_id": methodId,
    };
}

class Role {
    String id;
    String name;

    Role({
        required this.id,
        required this.name,
    });

    factory Role.fromJson(Map<String, dynamic> json) => Role(
        id: json["id"] ?? "",
        name: json["name"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class Workflow {
    String workflowId;
    String workflowTitle;

    Workflow({
        required this.workflowId,
        required this.workflowTitle,
    });

    factory Workflow.fromJson(Map<String, dynamic> json) => Workflow(
        workflowId: json["workflow_id"] ?? "",
        workflowTitle: json["workflow_title"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "workflow_id": workflowId,
        "workflow_title": workflowTitle,
    };
}