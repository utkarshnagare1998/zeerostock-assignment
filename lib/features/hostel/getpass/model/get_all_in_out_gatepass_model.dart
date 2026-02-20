
class GetAllInOutGatepassModule {
  bool success;
  String message;
  List<Gatepass> gatepass;
  int totalGatepass;
  int totalPages;
  int currentPage;

  GetAllInOutGatepassModule({
    required this.success,
    required this.message,
    required this.gatepass,
    required this.totalGatepass,
    required this.totalPages,
    required this.currentPage,
  });

  factory GetAllInOutGatepassModule.fromJson(Map<String, dynamic> json) =>
      GetAllInOutGatepassModule(
        success: json["success"],
        message: json["message"],
        gatepass: List<Gatepass>.from(
            json["gatepass"].map((x) => Gatepass.fromJson(x))),
        totalGatepass: json["totalGatepass"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "gatepass": List<dynamic>.from(gatepass.map((x) => x.toJson())),
        "totalGatepass": totalGatepass,
        "totalPages": totalPages,
        "currentPage": currentPage,
      };
}

class Gatepass {
  String gatepassId;
  String clientId;
  String gatepassRequester;
  String reason;
  DateTime startDate;
  DateTime returnDate;
  DateTime? returnedDate;
  DateTime? outTime;
  bool isDeleted;
  int fineAmount;
  String status;
  dynamic fineCancelReason;
  String? rejectedReason;
  String createdBy;
  String updatedBy;
  DateTime createdAt;
  DateTime updatedAt;
  GatepassUser gatepassUser;
  List<GatepassApproval> gatepassApprovals;
  HostelPayment? hostelPayment;
  bool paidStatus;

  Gatepass({
    required this.gatepassId,
    required this.clientId,
    required this.gatepassRequester,
    required this.reason,
    required this.startDate,
    required this.returnDate,
    required this.returnedDate,
    required this.outTime,
    required this.isDeleted,
    required this.fineAmount,
    required this.status,
    required this.fineCancelReason,
    required this.rejectedReason,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.gatepassUser,
    required this.gatepassApprovals,
    this.hostelPayment,
    required this.paidStatus,
  });

  factory Gatepass.fromJson(Map<String, dynamic> json) => Gatepass(
        gatepassId: json["gatepass_id"],
        clientId: json["client_id"],
        gatepassRequester: json["gatepass_requester"],
        reason: json["reason"],
        startDate: DateTime.parse(json["start_date"]),
        returnDate: DateTime.parse(json["return_date"]),
        returnedDate: json["returned_date"] == null
            ? null
            : DateTime.parse(json["returned_date"]),
        outTime:
            json["out_time"] == null ? null : DateTime.parse(json["out_time"]),
        isDeleted: json["is_deleted"],
        fineAmount: json["fine_amount"],
        status: json["status"],
        fineCancelReason: json["fine_cancel_reason"],
        rejectedReason: json["rejected_reason"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        gatepassUser: GatepassUser.fromJson(json["gatepass_user"]),
        gatepassApprovals: List<GatepassApproval>.from(
            json["gatepass_approvals"]
                .map((x) => GatepassApproval.fromJson(x))),
        hostelPayment: json["hostel_payment"] == null ? null : HostelPayment.fromJson(json["hostel_payment"]),
        paidStatus: json["paid_status"],
      );

  Map<String, dynamic> toJson() => {
        "gatepass_id": gatepassId,
        "client_id": clientId,
        "gatepass_requester": gatepassRequester,
        "reason": reason,
        "start_date": startDate.toIso8601String(),
        "return_date": returnDate.toIso8601String(),
        "returned_date": returnedDate?.toIso8601String(),
        "out_time": outTime?.toIso8601String(),
        "is_deleted": isDeleted,
        "fine_amount": fineAmount,
        "status": status,
        "fine_cancel_reason": fineCancelReason,
        "rejected_reason": rejectedReason,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "gatepass_user": gatepassUser.toJson(),
        "gatepass_approvals":
            List<dynamic>.from(gatepassApprovals.map((x) => x.toJson())),
        "hostel_payment": hostelPayment?.toJson(),
        "paid_status": paidStatus,
      };
}
class HostelPayment {
    String id;
    String referenceId;
    String paymentStatus;

    HostelPayment({
        required this.id,
        required this.referenceId,
        required this.paymentStatus,
    });

    factory HostelPayment.fromJson(Map<String, dynamic> json) => HostelPayment(
        id: json["id"]?.toString() ?? "",
        referenceId: json["reference_id"]?.toString() ?? "",
        paymentStatus: json["payment_status"]?.toString() ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "reference_id": referenceId,
        "payment_status": paymentStatus,
    };
}


class GatepassApproval {
  String gatepassApprovalId;
  String approverId;
  Action action;
  dynamic rejectedReason;
  String actionTakenBy;

  GatepassApproval({
    required this.gatepassApprovalId,
    required this.approverId,
    required this.action,
    required this.rejectedReason,
    required this.actionTakenBy,
  });

  factory GatepassApproval.fromJson(Map<String, dynamic> json) =>
      GatepassApproval(
        gatepassApprovalId: json["gatepass_approval_id"],
        approverId: json["approver_id"],
        action: actionValues.map[json["action"]]!,
        rejectedReason: json["rejected_reason"],
        actionTakenBy: json["action_taken_by"],
      );

  Map<String, dynamic> toJson() => {
        "gatepass_approval_id": gatepassApprovalId,
        "approver_id": approverId,
        "action": actionValues.reverse[action],
        "rejected_reason": rejectedReason,
        "action_taken_by": actionTakenBy,
      };
}

enum Action {
    APPROVED,
    PENDING,
    REJECTED
}

final actionValues = EnumValues({
    "approved": Action.APPROVED,
    "pending": Action.PENDING,
    "rejected":Action.REJECTED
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

class GatepassUser {
  String id;
  String firstName;
  String lastName;
  List<UserFamilyInformation> userFamilyInformation;


  GatepassUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.userFamilyInformation,
  });

  factory GatepassUser.fromJson(Map<String, dynamic> json) => GatepassUser(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        userFamilyInformation: List<UserFamilyInformation>.from(
            json["user_family_information"]
                .map((x) => UserFamilyInformation.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "user_family_information":
            List<dynamic>.from(userFamilyInformation.map((x) => x.toJson())),
      };
}

class UserFamilyInformation {
  String? firstName;
  dynamic lastName;
  String? phoneNo;
  String relation;

  UserFamilyInformation({
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.relation,
  });

  factory UserFamilyInformation.fromJson(Map<String, dynamic> json) =>
      UserFamilyInformation(
        firstName: json["first_name"],
        lastName: json["last_name"],
        phoneNo: json["phone_no"],
        relation: json["relation"],
      );

  Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
        "phone_no": phoneNo,
        "relation": relation,
      };
}