// To parse this JSON data, do
//
//     final paymentHistoryModel = paymentHistoryModelFromJson(jsonString);

import 'dart:convert';

PaymentHistoryModel paymentHistoryModelFromJson(String str) => PaymentHistoryModel.fromJson(json.decode(str));

String paymentHistoryModelToJson(PaymentHistoryModel data) => json.encode(data.toJson());

class PaymentHistoryModel {
    bool? success;
    String? message;
    List<Payment>? payments;
    Pagination? pagination;

    PaymentHistoryModel({
        this.success,
        this.message,
        this.payments,
        this.pagination,
    });

    factory PaymentHistoryModel.fromJson(Map<String, dynamic> json) => PaymentHistoryModel(
        success: json["success"],
        message: json["message"],
        payments: json["payments"] == null ? [] : List<Payment>.from(json["payments"]!.map((x) => Payment.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "payments": payments == null ? [] : List<dynamic>.from(payments!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Pagination {
    int? page;
    int? limit;
    int? totalRecords;
    int? totalPages;

    Pagination({
        this.page,
        this.limit,
        this.totalRecords,
        this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"],
        limit: json["limit"],
        totalRecords: json["totalRecords"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalRecords": totalRecords,
        "totalPages": totalPages,
    };
}

class Payment {
    String? id;
    String? paymentId;
    String? clientId;
    DateTime? date;
    int? amount;
    String? type;
    String? transactionId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? paymentMode;
    String? paymentStatus;

    Payment({
        this.id,
        this.paymentId,
        this.clientId,
        this.date,
        this.amount,
        this.type,
        this.transactionId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.paymentMode,
        this.paymentStatus,
    });

    factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json["id"],
        paymentId: json["payment_id"],
        clientId: json["client_id"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        amount: json["amount"],
        type: json["type"],
        transactionId: json["transaction_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        paymentMode: json["payment_mode"],
        paymentStatus: json["payment_status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "payment_id": paymentId,
        "client_id": clientId,
        "date": date?.toIso8601String(),
        "amount": amount,
        "type": type,
        "transaction_id": transactionId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "payment_mode": paymentMode,
        "payment_status": paymentStatus,
    };
}
