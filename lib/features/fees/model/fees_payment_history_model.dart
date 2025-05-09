class FeesPaymentHistoryResponse {
  final bool? success;
  final String? message;
  final List<PaymentHistory>? payments;
  final Pagination? pagination;

  FeesPaymentHistoryResponse({
    this.success,
    this.message,
    this.payments,
    this.pagination,
  });

  factory FeesPaymentHistoryResponse.fromJson(Map<String, dynamic> json) {
    return FeesPaymentHistoryResponse(
      success: json['success'],
      message: json['message'],
      payments: json['payments'] != null
          ? List<PaymentHistory>.from(
              json['payments'].map((x) => PaymentHistory.fromJson(x)))
          : null,
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'])
          : null,
    );
  }
}

class PaymentHistory {
  final String? id;
  final String? feesDetailsId;
  final String? installmentId;
  final String? academicSessionId;
  final String? clientId;
  final DateTime? date;
  final String? upiId;
  final DateTime? chequeDate;
  final DateTime? ddDate;
  final String? otherAmount;
  final String? received;
  final String? remarks;
  final String? modeOfPayment;
  final String? status;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PaymentHistory({
    this.id,
    this.feesDetailsId,
    this.installmentId,
    this.academicSessionId,
    this.clientId,
    this.date,
    this.upiId,
    this.chequeDate,
    this.ddDate,
    this.otherAmount,
    this.received,
    this.remarks,
    this.modeOfPayment,
    this.status,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory PaymentHistory.fromJson(Map<String, dynamic> json) {
    return PaymentHistory(
      id: json['id'],
      feesDetailsId: json['fees_details_id'],
      installmentId: json['installment_id'],
      academicSessionId: json['academic_session_id'],
      clientId: json['client_id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      upiId: json['upi_id'],
      chequeDate: json['cheque_date'] != null ? DateTime.parse(json['cheque_date']) : null,
      ddDate: json['dd_date'] != null ? DateTime.parse(json['dd_date']) : null,
      otherAmount: json['other_amount'],
      received: json['received'],
      remarks: json['remarks'],
      modeOfPayment: json['mode_of_payment'],
      status: json['status'],
      createdBy: json['created_by'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}

class Pagination {
  final int? totalRecords;

  Pagination({
    this.totalRecords,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      totalRecords: json['total_records'],
    );
  }
}