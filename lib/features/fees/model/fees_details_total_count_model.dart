

class FeesDetailsTotalResponceModel {
    bool? success;
    String? message;
    Summary? summary;

    FeesDetailsTotalResponceModel({
        this.success,
        this.message,
        this.summary,
    });

    factory FeesDetailsTotalResponceModel.fromJson(Map<String, dynamic> json) => FeesDetailsTotalResponceModel(
        success: json["success"],
        message: json["message"],
        summary: json["summary"] == null ? null : Summary.fromJson(json["summary"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "summary": summary?.toJson(),
    };
}

class Summary {
    int? totalComponentAmount;
    int? totalTemplateAmount;
    int? totalPaidAmount;
    int? totalInstallmentAmount;
    int? totalRemainingAmount;
    int? totalDiscountAmount;

    Summary({
        this.totalComponentAmount,
        this.totalTemplateAmount,
        this.totalPaidAmount,
        this.totalInstallmentAmount,
        this.totalRemainingAmount,
        this.totalDiscountAmount,
    });

    factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        totalComponentAmount: json["total_component_amount"],
        totalTemplateAmount: json["total_template_amount"],
        totalPaidAmount: json["total_paid_amount"],
        totalInstallmentAmount: json["total_installment_amount"],
        totalRemainingAmount: json["total_remaining_amount"],
        totalDiscountAmount: json["total_discount_amount"],
    );

    Map<String, dynamic> toJson() => {
        "total_component_amount": totalComponentAmount,
        "total_template_amount": totalTemplateAmount,
        "total_paid_amount": totalPaidAmount,
        "total_installment_amount": totalInstallmentAmount,
        "total_remaining_amount": totalRemainingAmount,
        "total_discount_amount": totalDiscountAmount,
    };
}
