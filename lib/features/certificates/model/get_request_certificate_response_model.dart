// To parse this JSON data, do
//
//     final getRequestCertificateResponse = getRequestCertificateResponseFromJson(jsonString);

import 'dart:convert';

GetRequestCertificateResponse getRequestCertificateResponseFromJson(String str) => GetRequestCertificateResponse.fromJson(json.decode(str));

String getRequestCertificateResponseToJson(GetRequestCertificateResponse data) => json.encode(data.toJson());

class GetRequestCertificateResponse {
    String? message;
    List<Certificate>? certificates;
    int? totalCertificates;
    int? totalPages;
    int? currentPage;

    GetRequestCertificateResponse({
        this.message,
        this.certificates,
        this.totalCertificates,
        this.totalPages,
        this.currentPage,
    });

    factory GetRequestCertificateResponse.fromJson(Map<String, dynamic> json) => GetRequestCertificateResponse(
        message: json["message"],
        certificates: json["certificates"] == null ? [] : List<Certificate>.from(json["certificates"]!.map((x) => Certificate.fromJson(x))),
        totalCertificates: json["totalCertificates"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "certificates": certificates == null ? [] : List<dynamic>.from(certificates!.map((x) => x.toJson())),
        "totalCertificates": totalCertificates,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Certificate {
    String? id;
    String? certificateName;
    List<Role>? roles;
    List<String>? approverRoles;
    String? template;
    String? signatureUrl;
    bool? availableInApp;
    bool? isPaid;
    int? fees;
    bool? enabled;
    String? clientId;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    int? roleCount;

    Certificate({
        this.id,
        this.certificateName,
        this.roles,
        this.approverRoles,
        this.template,
        this.signatureUrl,
        this.availableInApp,
        this.isPaid,
        this.fees,
        this.enabled,
        this.clientId,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
        this.roleCount,
    });

    factory Certificate.fromJson(Map<String, dynamic> json) => Certificate(
        id: json["id"],
        certificateName: json["certificate_name"],
        roles: json["roles"] == null ? [] : List<Role>.from(json["roles"]!.map((x) => Role.fromJson(x))),
        approverRoles: json["approver_roles"] == null ? [] : List<String>.from(json["approver_roles"]!.map((x) => x)),
        template: json["template"],
        signatureUrl: json["signature_url"],
        availableInApp: json["available_in_app"],
        isPaid: json["is_paid"],
        fees: json["fees"],
        enabled: json["enabled"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        roleCount: json["roleCount"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "certificate_name": certificateName,
        "roles": roles == null ? [] : List<dynamic>.from(roles!.map((x) => x.toJson())),
        "approver_roles": approverRoles == null ? [] : List<dynamic>.from(approverRoles!.map((x) => x)),
        "template": template,
        "signature_url": signatureUrl,
        "available_in_app": availableInApp,
        "is_paid": isPaid,
        "fees": fees,
        "enabled": enabled,
        "client_id": clientId,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "roleCount": roleCount,
    };
}

class Role {
    String? id;
    String? name;

    Role({
        this.id,
        this.name,
    });

    factory Role.fromJson(Map<String, dynamic> json) => Role(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}
