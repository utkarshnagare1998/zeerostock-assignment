class GatepassRequestResponse {
  final bool success;
  final String message;
  final List<GatepassRequest> gatepass;
  final int totalGatepass;
  final int totalPages;
  final int currentPage;
  
  GatepassRequestResponse({
    required this.success,
    required this.message,
    required this.gatepass,
    required this.totalGatepass,
    required this.totalPages,
    required this.currentPage,
  });
  
  factory GatepassRequestResponse.fromJson(Map<String, dynamic> json) {
    return GatepassRequestResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      gatepass: (json['gatepass'] as List<dynamic>?)
          ?.map((item) => GatepassRequest.fromJson(item))
          .toList() ?? [],
      totalGatepass: json['totalGatepass'] ?? 0,
      totalPages: json['totalPages'] ?? 1,
      currentPage: json['currentPage'] ?? 1,
    );
  }
}

class GatepassRequest {
  final String? gatepassId;
  final String? clientId;
  final String? gatepassRequester;
  final String? reason;
  final DateTime? startDate;
  final DateTime? returnDate;
  final DateTime? returnedDate;
  final bool isDeleted;
  final int? fineAmount;
  final String? status;
  final String? fineCancelReason;
  final GatepassUser? gatepassUser;
  final List<GatepassApproval>? gatepassApprovals;
  final bool paidStatus;
  
  GatepassRequest({
    this.gatepassId,
    this.clientId,
    this.gatepassRequester,
    this.reason,
    this.startDate,
    this.returnDate,
    this.returnedDate,
    this.isDeleted = false,
    this.fineAmount,
    this.status,
    this.fineCancelReason,
    this.gatepassUser,
    this.gatepassApprovals,
    this.paidStatus = false,
  });
  
  factory GatepassRequest.fromJson(Map<String, dynamic> json) {
    return GatepassRequest(
      gatepassId: json['gatepass_id'],
      clientId: json['client_id'],
      gatepassRequester: json['gatepass_requester'],
      reason: json['reason'],
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : null,
      returnDate: json['return_date'] != null ? DateTime.parse(json['return_date']) : null,
      returnedDate: json['returned_date'] != null ? DateTime.parse(json['returned_date']) : null,
      isDeleted: json['is_deleted'] ?? false,
      fineAmount: json['fine_amount'],
      status: json['status'],
      fineCancelReason: json['fine_cancel_reason'],
      gatepassUser: json['gatepass_user'] != null ? GatepassUser.fromJson(json['gatepass_user']) : null,
      gatepassApprovals: (json['gatepass_approvals'] as List<dynamic>?)
          ?.map((item) => GatepassApproval.fromJson(item))
          .toList(),
      paidStatus: json['paid_status'] ?? false,
    );
  }
}

class GatepassUser {
  final String? id;
  final String? firstName;
  final String? lastName;
  
  GatepassUser({
    this.id,
    this.firstName,
    this.lastName,
  });
  
  factory GatepassUser.fromJson(Map<String, dynamic> json) {
    return GatepassUser(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
    );
  }
}

class GatepassApproval {
  final String? gatepassApprovalId;
  final String? approverId;
  final String? action;
  final String? rejectedReason;
  final String? actionTakenBy;
  
  GatepassApproval({
    this.gatepassApprovalId,
    this.approverId,
    this.action,
    this.rejectedReason,
    this.actionTakenBy,
  });
  
  factory GatepassApproval.fromJson(Map<String, dynamic> json) {
    return GatepassApproval(
      gatepassApprovalId: json['gatepass_approval_id'],
      approverId: json['approver_id'],
      action: json['action'],
      rejectedReason: json['rejected_reason'],
      actionTakenBy: json['action_taken_by'],
    );
  }
}