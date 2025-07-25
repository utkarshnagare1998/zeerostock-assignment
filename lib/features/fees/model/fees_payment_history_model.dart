class FeesPaymentHistoryResponse {
  bool? success;
  String? message;
  List<Payment>? payments;
  Pagination? pagination;

  FeesPaymentHistoryResponse({
    this.success,
    this.message,
    this.payments,
    this.pagination,
  });

  factory FeesPaymentHistoryResponse.fromJson(Map<String, dynamic> json) =>
      FeesPaymentHistoryResponse(
        success: json["success"],
        message: json["message"],
        payments: json["payments"] == null
            ? []
            : List<Payment>.from(
                json["payments"]!.map((x) => Payment.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "payments": payments == null
            ? []
            : List<dynamic>.from(payments!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class Pagination {
  int? totalRecords;
  int? totalPages;
  int? currentPage;
  int? limit;

  Pagination({
    this.totalRecords,
    this.totalPages,
    this.currentPage,
    this.limit,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        totalRecords: json["total_records"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
        limit: json["limit"],
      );

  Map<String, dynamic> toJson() => {
        "total_records": totalRecords,
        "total_pages": totalPages,
        "current_page": currentPage,
        "limit": limit,
      };
}

class Payment {
  String? id;
  String? feesDetailsId;
  String? installmentId;
  String? academicSessionId;
  String? clientId;
  String? userId;
  String? addmissionId;
  DateTime? date;
  dynamic upiId;
  dynamic chequeDate;
  dynamic ddDate;
  String? paidAmount;
  String? received;
  dynamic receivedBy;
  dynamic remarks;
  String? modeOfPayment;
  String? typeOfMode;
  String? status;
  int? feesPaymentNumber;
  String? type;
  String? paymentCredentialId;
  dynamic providerResponse;
  String? createdBy;
  dynamic updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;

  Payment({
    this.id,
    this.feesDetailsId,
    this.installmentId,
    this.academicSessionId,
    this.clientId,
    this.userId,
    this.addmissionId,
    this.date,
    this.upiId,
    this.chequeDate,
    this.ddDate,
    this.paidAmount,
    this.received,
    this.receivedBy,
    this.remarks,
    this.modeOfPayment,
    this.typeOfMode,
    this.status,
    this.feesPaymentNumber,
    this.type,
    this.paymentCredentialId,
    this.providerResponse,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json["id"],
        feesDetailsId: json["fees_details_id"],
        installmentId: json["installment_id"],
        academicSessionId: json["academic_session_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        addmissionId: json["addmission_id"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        upiId: json["upi_id"],
        chequeDate: json["cheque_date"],
        ddDate: json["dd_date"],
        paidAmount: json["paid_amount"],
        received: json["received"],
        receivedBy: json["received_by"],
        remarks: json["remarks"],
        modeOfPayment: json["mode_of_payment"],
        typeOfMode: json["type_of_mode"],
        status: json["status"],
        feesPaymentNumber: json["fees_payment_number"],
        type: json["type"],
        paymentCredentialId: json["payment_credential_id"],
        providerResponse: json["provider_response"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "fees_details_id": feesDetailsId,
        "installment_id": installmentId,
        "academic_session_id": academicSessionId,
        "client_id": clientId,
        "user_id": userId,
        "addmission_id": addmissionId,
        "date": date?.toIso8601String(),
        "upi_id": upiId,
        "cheque_date": chequeDate,
        "dd_date": ddDate,
        "paid_amount": paidAmount,
        "received": received,
        "received_by": receivedBy,
        "remarks": remarks,
        "mode_of_payment": modeOfPayment,
        "type_of_mode": typeOfMode,
        "status": status,
        "fees_payment_number": feesPaymentNumber,
        "type": type,
        "payment_credential_id": paymentCredentialId,
        "provider_response": providerResponse,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
