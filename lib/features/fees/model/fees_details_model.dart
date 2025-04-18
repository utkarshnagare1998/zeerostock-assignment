class FeesDetailsModelResponse {
  final String? message;
  final bool? status;
  final double? totalTemplateAmount;
  final List<FeesDetailItem>? feesDetails;

  FeesDetailsModelResponse({
    this.message,
    this.status,
    this.totalTemplateAmount,
    this.feesDetails,
  });

  factory FeesDetailsModelResponse.fromJson(Map<String, dynamic> json) {
    return FeesDetailsModelResponse(
      message: json['message'],
      status: json['status'],
      totalTemplateAmount: json['total_template_amount']?.toDouble(),
      feesDetails: json['fees_details'] != null
          ? List<FeesDetailItem>.from(
              json['fees_details'].map((x) => FeesDetailItem.fromJson(x)))
          : null,
    );
  }
}

class FeesDetailItem {
  final String? id;
  final String? templateName;
  final double? totalAmount;
  final double? templateTotal;
  final double? totalPaid;
  final double? remainingAmount;
  final bool? isFullyPaid;
  final List<Installment>? installments;

  FeesDetailItem({
    this.id,
    this.templateName,
    this.totalAmount,
    this.templateTotal,
    this.totalPaid,
    this.remainingAmount,
    this.isFullyPaid,
    this.installments,
  });

  factory FeesDetailItem.fromJson(Map<String, dynamic> json) {
    return FeesDetailItem(
      id: json['id'],
      templateName: json['template_name'],
      totalAmount: json['total_amount']?.toDouble(),
      templateTotal: json['template_total']?.toDouble(),
      totalPaid: json['total_paid']?.toDouble(),
      remainingAmount: json['remaining_amount']?.toDouble(),
      isFullyPaid: json['is_fully_paid'],
      installments: json['installments'] != null
          ? List<Installment>.from(
              json['installments'].map((x) => Installment.fromJson(x)))
          : null,
    );
  }
}

class Installment {
  final String? id;
  final int? installmentNumber;
  final String? amount;
  final String? status;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Installment({
    this.id,
    this.installmentNumber,
    this.amount,
    this.status,
    this.dueDate,
    this.createdAt,
    this.updatedAt,
  });

  factory Installment.fromJson(Map<String, dynamic> json) {
    return Installment(
      id: json['id'],
      installmentNumber: json['installment_number'],
      amount: json['amount'],
      status: json['status'],
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}