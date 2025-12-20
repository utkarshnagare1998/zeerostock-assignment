// To parse this JSON data, do
//
//     final paymentSummaryModel = paymentSummaryModelFromJson(jsonString);

import 'dart:convert';

PaymentSummaryModel paymentSummaryModelFromJson(String str) => PaymentSummaryModel.fromJson(json.decode(str));

String paymentSummaryModelToJson(PaymentSummaryModel data) => json.encode(data.toJson());

class PaymentSummaryModel {
    String? message;
    Summary? summary;

    PaymentSummaryModel({
        this.message,
        this.summary,
    });

    factory PaymentSummaryModel.fromJson(Map<String, dynamic> json) => PaymentSummaryModel(
        message: json["message"],
        summary: json["summary"] == null ? null : Summary.fromJson(json["summary"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "summary": summary?.toJson(),
    };
}

class Summary {
    int? totalFees;
    int? totalPaid;
    int? remainingAmount;

    Summary({
        this.totalFees,
        this.totalPaid,
        this.remainingAmount,
    });

    factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        totalFees: json["total_fees"],
        totalPaid: json["total_paid"],
        remainingAmount: json["remaining_amount"],
    );

    Map<String, dynamic> toJson() => {
        "total_fees": totalFees,
        "total_paid": totalPaid,
        "remaining_amount": remainingAmount,
    };
}
