
class GatepassRequestResponse {
    bool? success;
    String? message;
    List<Gatepass>? gatepass;
    int? totalGatepass;
    int? totalPages;
    int? currentPage;
    AppliedFilters? appliedFilters;

    GatepassRequestResponse({
        this.success,
        this.message,
        this.gatepass,
        this.totalGatepass,
        this.totalPages,
        this.currentPage,
        this.appliedFilters,
    });

    factory GatepassRequestResponse.fromJson(Map<String, dynamic> json) => GatepassRequestResponse(
        success: json["success"],
        message: json["message"],
        gatepass: json["gatepass"] == null ? [] : List<Gatepass>.from(json["gatepass"]!.map((x) => Gatepass.fromJson(x))),
        totalGatepass: json["totalGatepass"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
        appliedFilters: json["appliedFilters"] == null ? null : AppliedFilters.fromJson(json["appliedFilters"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "gatepass": gatepass == null ? [] : List<dynamic>.from(gatepass!.map((x) => x.toJson())),
        "totalGatepass": totalGatepass,
        "totalPages": totalPages,
        "currentPage": currentPage,
        "appliedFilters": appliedFilters?.toJson(),
    };
}

class AppliedFilters {
    String? status;

    AppliedFilters({
        this.status,
    });

    factory AppliedFilters.fromJson(Map<String, dynamic> json) => AppliedFilters(
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "status": status,
    };
}

class Gatepass {
    String? gatepassApprovalId;
    String? action;
    String? gatepassId;
    String? clientId;
    String? gatepassRequester;
    String? reason;
    DateTime? startDate;
    DateTime? returnDate;
    DateTime? outDate;
    DateTime? returnedDate;
    String? status;
    int? fineAmount;
    dynamic fineCancelReason;
    DateTime? createdAt;
    GatepassUser? gatepassUser;
    bool? paidStatus;
    HostelPayment? hostelPayment;

    Gatepass({
        this.gatepassApprovalId,
        this.gatepassId,
        this.clientId,
        this.gatepassRequester,
        this.reason,
        this.startDate,
        this.returnDate,
        this.outDate,
        this.returnedDate,
        this.status,
        this.fineAmount,
        this.fineCancelReason,
        this.createdAt,
        this.gatepassUser,
        this.paidStatus,
        this.hostelPayment,
    });

    factory Gatepass.fromJson(Map<String, dynamic> json) => Gatepass(
        gatepassApprovalId: json["gatepass_approval_id"],
        gatepassId: json["gatepass_id"],
        clientId: json["client_id"],
        gatepassRequester: json["gatepass_requester"],
        reason: json["reason"],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        returnDate: json["return_date"] == null ? null : DateTime.parse(json["return_date"]),
        outDate: json["out_time"] == null ? null : DateTime.parse(json["out_time"]),
        returnedDate: json["returned_date"] == null ? null : DateTime.parse(json["returned_date"]),
        status: json["status"],
        fineAmount: json["fine_amount"],
        fineCancelReason: json["fine_cancel_reason"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        gatepassUser: json["gatepass_user"] == null ? null : GatepassUser.fromJson(json["gatepass_user"]),
        paidStatus: json["paid_status"],
        hostelPayment: json["hostel_payment"] == null ? null : HostelPayment.fromJson(json["hostel_payment"]),
    );

    Map<String, dynamic> toJson() => {
        "gatepass_approval_id": gatepassApprovalId,
        "gatepass_id": gatepassId,
        "client_id": clientId,
        "gatepass_requester": gatepassRequester,
        "reason": reason,
        "start_date": startDate?.toIso8601String(),
        "return_date": returnDate?.toIso8601String(),
        "out_time": outDate?.toIso8601String(),
        "returned_date": returnedDate?.toIso8601String(),
        "status": status,
        "fine_amount": fineAmount,
        "fine_cancel_reason": fineCancelReason,
        "created_at": createdAt?.toIso8601String(),
        "gatepass_user": gatepassUser?.toJson(),
        "paid_status": paidStatus,
        "hostel_payment": hostelPayment?.toJson(),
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
        id: json["id"]?.toString(),
        referenceId: json["reference_id"]?.toString(),
        paymentStatus: json["payment_status"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "reference_id": referenceId,
        "payment_status": paymentStatus,
    };
}

class GatepassUser {
    String? firstName;
    String? lastName;

    GatepassUser({
        this.firstName,
        this.lastName,
    });

    factory GatepassUser.fromJson(Map<String, dynamic> json) => GatepassUser(
        firstName: json["first_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
    };
}
