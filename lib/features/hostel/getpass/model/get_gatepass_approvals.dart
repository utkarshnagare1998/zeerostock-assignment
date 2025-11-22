
class GetGatepassApprovals {
    bool success;
    String message;
    Data data;

    GetGatepassApprovals({
        required this.success,
        required this.message,
        required this.data,
    });

    factory GetGatepassApprovals.fromJson(Map<String, dynamic> json) => GetGatepassApprovals(
        success: json["success"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.toJson(),
    };
}

class Data {
    String gatepassId;
    List<Approval> approvals;
    int totalApprovals;

    Data({
        required this.gatepassId,
        required this.approvals,
        required this.totalApprovals,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        gatepassId: json["gatepass_id"],
        approvals: List<Approval>.from(json["approvals"].map((x) => Approval.fromJson(x))),
        totalApprovals: json["total_approvals"],
    );

    Map<String, dynamic> toJson() => {
        "gatepass_id": gatepassId,
        "approvals": List<dynamic>.from(approvals.map((x) => x.toJson())),
        "total_approvals": totalApprovals,
    };
}

class Approval {
    String gatepassApprovalId;
    String action;
    dynamic rejectedReason;
    DateTime createdAt;
    DateTime updatedAt;
    ActionTaker approver;
    ActionTaker actionTaker;

    Approval({
        required this.gatepassApprovalId,
        required this.action,
        required this.rejectedReason,
        required this.createdAt,
        required this.updatedAt,
        required this.approver,
        required this.actionTaker,
    });

    factory Approval.fromJson(Map<String, dynamic> json) => Approval(
        gatepassApprovalId: json["gatepass_approval_id"],
        action: json["action"],
        rejectedReason: json["rejected_reason"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        approver: ActionTaker.fromJson(json["approver"]),
        actionTaker: ActionTaker.fromJson(json["action_taker"]),
    );

    Map<String, dynamic> toJson() => {
        "gatepass_approval_id": gatepassApprovalId,
        "action": action,
        "rejected_reason": rejectedReason,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "approver": approver.toJson(),
        "action_taker": actionTaker.toJson(),
    };
}

class ActionTaker {
    String name;
    String email;
    String phoneNumber;

    ActionTaker({
        required this.name,
        required this.email,
        required this.phoneNumber,
    });

    factory ActionTaker.fromJson(Map<String, dynamic> json) => ActionTaker(
        name: json["name"],
        email: json["email"],
        phoneNumber: json["phone_number"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "email": email,
        "phone_number": phoneNumber,
    };
}
