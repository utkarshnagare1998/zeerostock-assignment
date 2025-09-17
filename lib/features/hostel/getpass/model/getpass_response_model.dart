
class GatepassResponse {
    bool? success;
    String? message;
    List<Gatepass>? gatepasses;
    int? totalGatepasses;
    int? totalPages;
    int? currentPage;
    String? userId;

    GatepassResponse({
        this.success,
        this.message,
        this.gatepasses,
        this.totalGatepasses,
        this.totalPages,
        this.currentPage,
        this.userId,
    });

    factory GatepassResponse.fromJson(Map<String, dynamic> json) => GatepassResponse(
        success: json["success"],
        message: json["message"],
        gatepasses: json["gatepasses"] == null ? [] : List<Gatepass>.from(json["gatepasses"]!.map((x) => Gatepass.fromJson(x))),
        totalGatepasses: json["totalGatepasses"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
        userId: json["user_id"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "gatepasses": gatepasses == null ? [] : List<dynamic>.from(gatepasses!.map((x) => x.toJson())),
        "totalGatepasses": totalGatepasses,
        "totalPages": totalPages,
        "currentPage": currentPage,
        "user_id": userId,
    };
}

class Gatepass {
    String? gatepassId;
    String? clientId;
    String? gatepassRequester;
    String? reason;
    DateTime? startDate;
    DateTime? returnDate;
    DateTime? returnedDate;
    bool? isDeleted;
    int? fineAmount;
    String? status;
    dynamic fineCancelReason;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    GatepassUser? gatepassUser;
    List<GatepassApproval>? gatepassApprovals;
    HostelPayment? hostelPayment;
    String? fineStatus;
    String? paidStatus;

    Gatepass({
        this.gatepassId,
        this.clientId,
        this.gatepassRequester,
        this.reason,
        this.startDate,
        this.returnDate,
        this.returnedDate,
        this.isDeleted,
        this.fineAmount,
        this.status,
        this.fineCancelReason,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.gatepassUser,
        this.gatepassApprovals,
        this.hostelPayment,
        this.fineStatus,
        this.paidStatus,
    });

    factory Gatepass.fromJson(Map<String, dynamic> json) => Gatepass(
        gatepassId: json["gatepass_id"],
        clientId: json["client_id"],
        gatepassRequester: json["gatepass_requester"],
        reason: json["reason"],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        returnDate: json["return_date"] == null ? null : DateTime.parse(json["return_date"]),
        returnedDate: json["returned_date"] == null ? null : DateTime.parse(json["returned_date"]),
        isDeleted: json["is_deleted"],
        fineAmount: json["fine_amount"],
        status: json["status"],
        fineCancelReason: json["fine_cancel_reason"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        gatepassUser: json["gatepass_user"] == null ? null : GatepassUser.fromJson(json["gatepass_user"]),
        gatepassApprovals: json["gatepass_approvals"] == null ? [] : List<GatepassApproval>.from(json["gatepass_approvals"]!.map((x) => GatepassApproval.fromJson(x))),
        hostelPayment: json["hostel_payment"] == null ? null : HostelPayment.fromJson(json["hostel_payment"]),
        fineStatus: json["fine_status"],
        paidStatus: json["paid_status"],
    );

    Map<String, dynamic> toJson() => {
        "gatepass_id": gatepassId,
        "client_id": clientId,
        "gatepass_requester": gatepassRequester,
        "reason": reason,
        "start_date": startDate?.toIso8601String(),
        "return_date": returnDate?.toIso8601String(),
        "returned_date": returnedDate?.toIso8601String(),
        "is_deleted": isDeleted,
        "fine_amount": fineAmount,
        "status": status,
        "fine_cancel_reason": fineCancelReason,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "gatepass_user": gatepassUser?.toJson(),
        "gatepass_approvals": gatepassApprovals == null ? [] : List<dynamic>.from(gatepassApprovals!.map((x) => x.toJson())),
        "hostel_payment": hostelPayment?.toJson(),
        "fine_status": fineStatus,
        "paid_status": paidStatus,
    };
}

class GatepassApproval {
    String? gatepassApprovalId;
    String? approverId;
    String? action;
    dynamic rejectedReason;
    String? actionTakenBy;

    GatepassApproval({
        this.gatepassApprovalId,
        this.approverId,
        this.action,
        this.rejectedReason,
        this.actionTakenBy,
    });

    factory GatepassApproval.fromJson(Map<String, dynamic> json) => GatepassApproval(
        gatepassApprovalId: json["gatepass_approval_id"],
        approverId: json["approver_id"],
        action: json["action"],
        rejectedReason: json["rejected_reason"],
        actionTakenBy: json["action_taken_by"],
    );

    Map<String, dynamic> toJson() => {
        "gatepass_approval_id": gatepassApprovalId,
        "approver_id": approverId,
        "action": action,
        "rejected_reason": rejectedReason,
        "action_taken_by": actionTakenBy,
    };
}

class GatepassUser {
    String? id;
    String? firstName;
    String? lastName;

    GatepassUser({
        this.id,
        this.firstName,
        this.lastName,
    });

    factory GatepassUser.fromJson(Map<String, dynamic> json) => GatepassUser(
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

class HostelPayment {
    String? id;
    String? referenceId;
    String? paymentStatus;

    HostelPayment({
        this.id,
        this.referenceId,
        this.paymentStatus,
    });

    factory HostelPayment.fromJson(Map<String, dynamic> json) => HostelPayment(
        id: json["id"],
        referenceId: json["reference_id"],
        paymentStatus: json["payment_status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "reference_id": referenceId,
        "payment_status": paymentStatus,
    };
}
