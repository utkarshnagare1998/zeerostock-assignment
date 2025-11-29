
import 'dart:convert';

PayrollModel payrollModelFromJson(String str) => PayrollModel.fromJson(json.decode(str));

String payrollModelToJson(PayrollModel data) => json.encode(data.toJson());

class PayrollModel {
    bool? success;
    String? message;
    List<Datum>? data;
    Pagination? pagination;

    PayrollModel({
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory PayrollModel.fromJson(Map<String, dynamic> json) => PayrollModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Datum {
    String? id;
    String? clientId;
    String? employeeId;
    String? payrollId;
    String? payslipNumber;
    DateTime? payPeriodStart;
    DateTime? payPeriodEnd;
    DateTime? paymentDate;
    String? salaryMonth;
    String? annualCtc;
    String? monthlyCtc;
    String? grossEarnings;
    String? netPay;
    String? totalDeductions;
    String? bonusAmount;
    String? daysPayable;
    String? overtimeAmount;
    String? tdsAmount;
    String? professionalTax;
    dynamic pdfUrl;
    dynamic pdfGeneratedAt;
    String? status;
    bool? isDeleted;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? createdBy;
    String? updatedBy;

    Datum({
        this.id,
        this.clientId,
        this.employeeId,
        this.payrollId,
        this.payslipNumber,
        this.payPeriodStart,
        this.payPeriodEnd,
        this.paymentDate,
        this.salaryMonth,
        this.annualCtc,
        this.monthlyCtc,
        this.grossEarnings,
        this.netPay,
        this.totalDeductions,
        this.bonusAmount,
        this.daysPayable,
        this.overtimeAmount,
        this.tdsAmount,
        this.professionalTax,
        this.pdfUrl,
        this.pdfGeneratedAt,
        this.status,
        this.isDeleted,
        this.createdAt,
        this.updatedAt,
        this.createdBy,
        this.updatedBy,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        clientId: json["client_id"],
        employeeId: json["employee_id"],
        payrollId: json["payroll_id"],
        payslipNumber: json["payslip_number"],
        payPeriodStart: json["pay_period_start"] == null ? null : DateTime.parse(json["pay_period_start"]),
        payPeriodEnd: json["pay_period_end"] == null ? null : DateTime.parse(json["pay_period_end"]),
        paymentDate: json["payment_date"] == null ? null : DateTime.parse(json["payment_date"]),
        salaryMonth: json["salary_month"],
        annualCtc: json["annual_ctc"],
        monthlyCtc: json["monthly_ctc"],
        grossEarnings: json["gross_earnings"],
        netPay: json["net_pay"],
        totalDeductions: json["total_deductions"],
        bonusAmount: json["bonus_amount"],
        daysPayable: json["days_payable"],
        overtimeAmount: json["overtime_amount"],
        tdsAmount: json["tds_amount"],
        professionalTax: json["professional_tax"],
        pdfUrl: json["pdf_url"],
        pdfGeneratedAt: json["pdf_generated_at"],
        status: json["status"],
        isDeleted: json["is_deleted"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "employee_id": employeeId,
        "payroll_id": payrollId,
        "payslip_number": payslipNumber,
        "pay_period_start": payPeriodStart?.toIso8601String(),
        "pay_period_end": payPeriodEnd?.toIso8601String(),
        "payment_date": paymentDate?.toIso8601String(),
        "salary_month": salaryMonth,
        "annual_ctc": annualCtc,
        "monthly_ctc": monthlyCtc,
        "gross_earnings": grossEarnings,
        "net_pay": netPay,
        "total_deductions": totalDeductions,
        "bonus_amount": bonusAmount,
        "days_payable": daysPayable,
        "overtime_amount": overtimeAmount,
        "tds_amount": tdsAmount,
        "professional_tax": professionalTax,
        "pdf_url": pdfUrl,
        "pdf_generated_at": pdfGeneratedAt,
        "status": status,
        "is_deleted": isDeleted,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "created_by": createdBy,
        "updated_by": updatedBy,
    };
}

class Pagination {
    int? total;
    int? totalPages;
    int? currentPage;
    int? limit;

    Pagination({
        this.total,
        this.totalPages,
        this.currentPage,
        this.limit,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "totalPages": totalPages,
        "currentPage": currentPage,
        "limit": limit,
    };
}
