class FeesDetailsModelResponseComponents {
  final bool? success;
  final String? message;
  final List<FeeTemplate>? feesTemplates;
  final int? totalRecords;
  final int? totalPages;
  final int? page;
  final int? limit;

  FeesDetailsModelResponseComponents({
    this.success,
    this.message,
    this.feesTemplates,
    this.totalRecords,
    this.totalPages,
    this.page,
    this.limit,
  });

  factory FeesDetailsModelResponseComponents.fromJson(Map<String, dynamic> json) {
    return FeesDetailsModelResponseComponents(
      success: json['success'],
      message: json['message'],
      feesTemplates: json['fees_templates'] != null
          ? List<FeeTemplate>.from(
              json['fees_templates'].map((x) => FeeTemplate.fromJson(x)))
          : null,
      totalRecords: json['total_records'],
      totalPages: json['total_pages'],
      page: json['page'],
      limit: json['limit'],
    );
  }
}

class FeeTemplate {
  final String? id;
  final String? name;
  final String? templateTypeId;
  final String? clientId;
  final String? sessionId;
  final int? allowDiscount;
  final int? allowInstallments;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? private;
  final TemplateType? templateType;
  final AcademicSession? academicSession;
  final List<FeeComponent>? components;

  FeeTemplate({
    this.id,
    this.name,
    this.templateTypeId,
    this.clientId,
    this.sessionId,
    this.allowDiscount,
    this.allowInstallments,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.private,
    this.templateType,
    this.academicSession,
    this.components,
  });

  factory FeeTemplate.fromJson(Map<String, dynamic> json) {
    return FeeTemplate(
      id: json['id'],
      name: json['name'],
      templateTypeId: json['template_type_id'],
      clientId: json['client_id'],
      sessionId: json['session_id'],
      allowDiscount: json['allow_discount'],
      allowInstallments: json['allow_installments'],
      createdBy: json['created_by'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      private: json['private'],
      templateType: json['template_type'] != null
          ? TemplateType.fromJson(json['template_type'])
          : null,
      academicSession: json['academic_session'] != null
          ? AcademicSession.fromJson(json['academic_session'])
          : null,
      components: json['components'] != null
          ? List<FeeComponent>.from(
              json['components'].map((x) => FeeComponent.fromJson(x)))
          : null,
    );
  }
}

class TemplateType {
  final String? id;
  final String? templateType;

  TemplateType({
    this.id,
    this.templateType,
  });

  factory TemplateType.fromJson(Map<String, dynamic> json) {
    return TemplateType(
      id: json['id'],
      templateType: json['template_type'],
    );
  }
}

class AcademicSession {
  final String? id;
  final String? session;

  AcademicSession({
    this.id,
    this.session,
  });

  factory AcademicSession.fromJson(Map<String, dynamic> json) {
    return AcademicSession(
      id: json['id'],
      session: json['session'],
    );
  }
}

class FeeComponent {
  final String? id;
  final String? name;
  final int? amount;
  final int? taxable;
  final int? tax;
  final int? totalAmount;
  final String? templateId;

  FeeComponent({
    this.id,
    this.name,
    this.amount,
    this.taxable,
    this.tax,
    this.totalAmount,
    this.templateId,
  });

  factory FeeComponent.fromJson(Map<String, dynamic> json) {
    return FeeComponent(
      id: json['id'],
      name: json['name'],
      amount: json['amount'],
      taxable: json['taxable'],
      tax: json['tax'],
      totalAmount: json['total_amount'],
      templateId: json['template_id'],
    );
  }
}