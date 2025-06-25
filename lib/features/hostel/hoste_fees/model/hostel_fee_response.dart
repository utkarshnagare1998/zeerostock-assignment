
class FeesDetailsModelResponseComponents {
    bool? success;
    String? message;
    Data? data;

    FeesDetailsModelResponseComponents({
        this.success,
        this.message,
        this.data,
    });

    factory FeesDetailsModelResponseComponents.fromJson(Map<String, dynamic> json) => FeesDetailsModelResponseComponents(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    String? id;
    String? name;
    String? templateTypeId;
    String? clientId;
    String? sessionId;
    bool? allowDiscount;
    bool? allowInstallments;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    bool? private;
    TemplateType? templateType;
    AcademicSession? academicSession;
    List<Component>? components;
    int? totalAmount;

    Data({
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
        this.totalAmount,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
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
        totalAmount: json["total_amount"],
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
        "total_amount": totalAmount,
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
    bool? taxable;
    int? tax;
    int? totalAmount;
    String? templateId;
    String? clientId;
    DateTime? createdAt;
    DateTime? updatedAt;

    Component({
        this.id,
        this.name,
        this.amount,
        this.taxable,
        this.tax,
        this.totalAmount,
        this.templateId,
        this.clientId,
        this.createdAt,
        this.updatedAt,
    });

    factory Component.fromJson(Map<String, dynamic> json) => Component(
        id: json["id"],
        name: json["name"],
        amount: json["amount"],
        taxable: json["taxable"],
        tax: json["tax"],
        totalAmount: json["total_amount"],
        templateId: json["template_id"],
        clientId: json["client_id"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "amount": amount,
        "taxable": taxable,
        "tax": tax,
        "total_amount": totalAmount,
        "template_id": templateId,
        "client_id": clientId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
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
