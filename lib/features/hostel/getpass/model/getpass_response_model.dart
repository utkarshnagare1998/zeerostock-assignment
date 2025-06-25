
class GatepassResponse {
    bool? success;
    String? message;
    List<Gatepass>? gatepass;
    int? totalGatepass;
    int? totalPages;
    int? currentPage;

    GatepassResponse({
        this.success,
        this.message,
        this.gatepass,
        this.totalGatepass,
        this.totalPages,
        this.currentPage,
    });

    factory GatepassResponse.fromJson(Map<String, dynamic> json) => GatepassResponse(
        success: json["success"],
        message: json["message"],
        gatepass: json["gatepass"] == null ? [] : List<Gatepass>.from(json["gatepass"]!.map((x) => Gatepass.fromJson(x))),
        totalGatepass: json["totalGatepass"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "gatepass": gatepass == null ? [] : List<dynamic>.from(gatepass!.map((x) => x.toJson())),
        "totalGatepass": totalGatepass,
        "totalPages": totalPages,
        "currentPage": currentPage,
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
    PaidStatus? status;
    dynamic fineCancelReason;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    GatepassUser? gatepassUser;
    List<GatepassApproval>? gatepassApprovals;
    HostelPayment? hostelPayment;
    FineStatus? fineStatus;
    PaidStatus? paidStatus;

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
        status: paidStatusValues.map[json["status"]]!,
        fineCancelReason: json["fine_cancel_reason"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        gatepassUser: json["gatepass_user"] == null ? null : GatepassUser.fromJson(json["gatepass_user"]),
        gatepassApprovals: json["gatepass_approvals"] == null ? [] : List<GatepassApproval>.from(json["gatepass_approvals"]!.map((x) => GatepassApproval.fromJson(x))),
        hostelPayment: json["hostel_payment"] == null ? null : HostelPayment.fromJson(json["hostel_payment"]),
        fineStatus: fineStatusValues.map[json["fine_status"]]!,
        paidStatus: paidStatusValues.map[json["paid_status"]]!,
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
        "status": paidStatusValues.reverse[status],
        "fine_cancel_reason": fineCancelReason,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "gatepass_user": gatepassUser?.toJson(),
        "gatepass_approvals": gatepassApprovals == null ? [] : List<dynamic>.from(gatepassApprovals!.map((x) => x.toJson())),
        "hostel_payment": hostelPayment?.toJson(),
        "fine_status": fineStatusValues.reverse[fineStatus],
        "paid_status": paidStatusValues.reverse[paidStatus],
    };
}

enum FineStatus {
    UNPAID
}

final fineStatusValues = EnumValues({
    "unpaid": FineStatus.UNPAID
});

class GatepassApproval {
    String? gatepassApprovalId;
    String? approverId;
    PaidStatus? action;
    String? rejectedReason;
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
        action: paidStatusValues.map[json["action"]]!,
        rejectedReason: json["rejected_reason"],
        actionTakenBy: json["action_taken_by"],
    );

    Map<String, dynamic> toJson() => {
        "gatepass_approval_id": gatepassApprovalId,
        "approver_id": approverId,
        "action": paidStatusValues.reverse[action],
        "rejected_reason": rejectedReason,
        "action_taken_by": actionTakenBy,
    };
}

enum PaidStatus {
    APPROVED,
    PENDING,
    REJECTED
}

final paidStatusValues = EnumValues({
    "approved": PaidStatus.APPROVED,
    "pending": PaidStatus.PENDING,
    "rejected": PaidStatus.REJECTED
});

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
    String? referenceId;
    String? paymentStatus;

    HostelPayment({
        this.referenceId,
        this.paymentStatus,
    });

    factory HostelPayment.fromJson(Map<String, dynamic> json) => HostelPayment(
        referenceId: json["reference_id"],
        paymentStatus: json["payment_status"],
    );

    Map<String, dynamic> toJson() => {
        "reference_id": referenceId,
        "payment_status": paymentStatus,
    };
}

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
