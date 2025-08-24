// To parse this JSON data, do
//
//     final feesDetailsModelResponse = feesDetailsModelResponseFromJson(jsonString);

import 'dart:convert';

FeesDetailsModelResponse feesDetailsModelResponseFromJson(String str) => FeesDetailsModelResponse.fromJson(json.decode(str));

String feesDetailsModelResponseToJson(FeesDetailsModelResponse data) => json.encode(data.toJson());

class FeesDetailsModelResponse {
    bool? success;
    String? message;
    List<FeesDetail>? feesDetails;
    Pagination? pagination;

    FeesDetailsModelResponse({
        this.success,
        this.message,
        this.feesDetails,
        this.pagination,
    });

    factory FeesDetailsModelResponse.fromJson(Map<String, dynamic> json) => FeesDetailsModelResponse(
        success: json["success"],
        message: json["message"],
        feesDetails: json["fees_details"] == null ? [] : List<FeesDetail>.from(json["fees_details"]!.map((x) => FeesDetail.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "fees_details": feesDetails == null ? [] : List<dynamic>.from(feesDetails!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class FeesDetail {
    String? id;
    String? clientId;
    String? addmissionId;
    bool? isPaid;
    String? status;
    int? installmentsNo;
    String? templateId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? discount;
    List<Installment>? installments;
    String? templateName;
    int? templateTotal;
    int? totalPaid;
    int? installmentAmount;
    int? totalDiscount;
    int? remainingAmount;
    bool? isFullyPaid;

    FeesDetail({
        this.id,
        this.clientId,
        this.addmissionId,
        this.isPaid,
        this.status,
        this.installmentsNo,
        this.templateId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.discount,
        this.installments,
        this.templateName,
        this.templateTotal,
        this.totalPaid,
        this.installmentAmount,
        this.totalDiscount,
        this.remainingAmount,
        this.isFullyPaid,
    });

    factory FeesDetail.fromJson(Map<String, dynamic> json) => FeesDetail(
        id: json["id"],
        clientId: json["client_id"],
        addmissionId: json["addmission_id"],
        isPaid: json["is_paid"],
        status: json["status"],
        installmentsNo: json["installments_no"],
        templateId: json["template_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        discount: json["discount"],
        installments: json["installments"] == null ? [] : List<Installment>.from(json["installments"]!.map((x) => Installment.fromJson(x))),
        templateName: json["template_name"],
        templateTotal: json["template_total"],
        totalPaid: json["total_paid"],
        installmentAmount: json["installment_amount"],
        totalDiscount: json["total_discount"],
        remainingAmount: json["remaining_amount"],
        isFullyPaid: json["is_fully_paid"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "addmission_id": addmissionId,
        "is_paid": isPaid,
        "status": status,
        "installments_no": installmentsNo,
        "template_id": templateId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "discount": discount,
        "installments": installments == null ? [] : List<dynamic>.from(installments!.map((x) => x.toJson())),
        "template_name": templateName,
        "template_total": templateTotal,
        "total_paid": totalPaid,
        "installment_amount": installmentAmount,
        "total_discount": totalDiscount,
        "remaining_amount": remainingAmount,
        "is_fully_paid": isFullyPaid,
    };
}

class Installment {
    String? id;
    int? installmentNumber;
    String? amount;
    String? totalAmount;
    String? discount;
    DateTime? dueDate;
    String? feesDetailsId;
    String? status;
    String? createdBy;
    dynamic updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    List<FeesInstallmentComponent>? feesInstallmentComponent;

    Installment({
        this.id,
        this.installmentNumber,
        this.amount,
        this.totalAmount,
        this.discount,
        this.dueDate,
        this.feesDetailsId,
        this.status,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.feesInstallmentComponent,
    });

    factory Installment.fromJson(Map<String, dynamic> json) => Installment(
        id: json["id"],
        installmentNumber: json["installment_number"],
        amount: json["amount"],
        totalAmount: json["total_amount"],
        discount: json["discount"],
        dueDate: json["due_date"] == null ? null : DateTime.parse(json["due_date"]),
        feesDetailsId: json["fees_details_id"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        feesInstallmentComponent: json["fees_installment_component"] == null ? [] : List<FeesInstallmentComponent>.from(json["fees_installment_component"]!.map((x) => FeesInstallmentComponent.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "installment_number": installmentNumber,
        "amount": amount,
        "total_amount": totalAmount,
        "discount": discount,
        "due_date": dueDate?.toIso8601String(),
        "fees_details_id": feesDetailsId,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "fees_installment_component": feesInstallmentComponent == null ? [] : List<dynamic>.from(feesInstallmentComponent!.map((x) => x.toJson())),
    };
}

class FeesInstallmentComponent {
    String? id;
    String? componentId;
    String? feesInstallmentId;
    String? amount;
    String? feesDetailsId;
    String? createdBy;
    dynamic updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    FeesInstallmentComponent({
        this.id,
        this.componentId,
        this.feesInstallmentId,
        this.amount,
        this.feesDetailsId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
    });

    factory FeesInstallmentComponent.fromJson(Map<String, dynamic> json) => FeesInstallmentComponent(
        id: json["id"],
        componentId: json["component_id"],
        feesInstallmentId: json["fees_installment_id"],
        amount: json["amount"],
        feesDetailsId: json["fees_details_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "component_id": componentId,
        "fees_installment_id": feesInstallmentId,
        "amount": amount,
        "fees_details_id": feesDetailsId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}

class Pagination {
    String? totalRecords;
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
