
class FeesDetailsModelResponseComponents {
    bool? success;
    String? message;
    List<FeesTemplate>? feesTemplates;
    int? totalRecords;

    FeesDetailsModelResponseComponents({
        this.success,
        this.message,
        this.feesTemplates,
        this.totalRecords,
    });

    factory FeesDetailsModelResponseComponents.fromJson(Map<String, dynamic> json) => FeesDetailsModelResponseComponents(
        success: json["success"],
        message: json["message"],
        feesTemplates: json["fees_templates"] == null ? [] : List<FeesTemplate>.from(json["fees_templates"]!.map((x) => FeesTemplate.fromJson(x))),
        totalRecords: json["total_records"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "fees_templates": feesTemplates == null ? [] : List<dynamic>.from(feesTemplates!.map((x) => x.toJson())),
        "total_records": totalRecords,
    };
}

class FeesTemplate {
    String? id;
    String? name;
    String? templateTypeId;
    String? clientId;
    String? sessionId;
    int? allowDiscount;
    int? allowInstallments;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    int? private;
    TemplateType? templateType;
    AcademicSession? academicSession;
    List<Component>? components;

    FeesTemplate({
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

    factory FeesTemplate.fromJson(Map<String, dynamic> json) => FeesTemplate(
        id: json["id"],
        name: json["name"],
        templateTypeId: json["template_type_id"],
        clientId: json["client_id"],
        sessionId: json["session_id"],
        allowDiscount: json["allow_discount"],
        allowInstallments: json["allow_installments"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        private: json["private"],
        templateType: json["template_type"] == null ? null : TemplateType.fromJson(json["template_type"]),
        academicSession: json["academic_session"] == null ? null : AcademicSession.fromJson(json["academic_session"]),
        components: json["components"] == null ? [] : List<Component>.from(json["components"]!.map((x) => Component.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "template_type_id": templateTypeId,
        "client_id": clientId,
        "session_id": sessionId,
        "allow_discount": allowDiscount,
        "allow_installments": allowInstallments,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "private": private,
        "template_type": templateType?.toJson(),
        "academic_session": academicSession?.toJson(),
        "components": components == null ? [] : List<dynamic>.from(components!.map((x) => x.toJson())),
    };
}

class AcademicSession {
    String? id;
    String? session;

    AcademicSession({
        this.id,
        this.session,
    });

    factory AcademicSession.fromJson(Map<String, dynamic> json) => AcademicSession(
        id: json["id"],
        session: json["session"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "session": session,
    };
}

class Component {
    String? id;
    String? name;
    int? amount;
    int? taxable;
    int? tax;
    int? totalAmount;
    String? templateId;

    Component({
        this.id,
        this.name,
        this.amount,
        this.taxable,
        this.tax,
        this.totalAmount,
        this.templateId,
    });

    factory Component.fromJson(Map<String, dynamic> json) => Component(
        id: json["id"],
        name: json["name"],
        amount: json["amount"],
        taxable: json["taxable"],
        tax: json["tax"],
        totalAmount: json["total_amount"],
        templateId: json["template_id"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "amount": amount,
        "taxable": taxable,
        "tax": tax,
        "total_amount": totalAmount,
        "template_id": templateId,
    };
}

class TemplateType {
    String? id;
    String? templateType;

    TemplateType({
        this.id,
        this.templateType,
    });

    factory TemplateType.fromJson(Map<String, dynamic> json) => TemplateType(
        id: json["id"],
        templateType: json["template_type"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "template_type": templateType,
    };
}
