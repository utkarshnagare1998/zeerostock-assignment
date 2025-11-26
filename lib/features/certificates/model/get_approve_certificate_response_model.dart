
class GetApproveCertificateResponse {
    bool? success;
    String? message;
    List<CertificateElement>? certificates;
    int? totalCertificates;
    int? totalPages;
    int? currentPage;

    GetApproveCertificateResponse({
        this.success,
        this.message,
        this.certificates,
        this.totalCertificates,
        this.totalPages,
        this.currentPage,
    });

    factory GetApproveCertificateResponse.fromJson(Map<String, dynamic> json) => GetApproveCertificateResponse(
        success: json["success"],
        message: json["message"],
        certificates: json["certificates"] == null ? [] : List<CertificateElement>.from(json["certificates"]!.map((x) => CertificateElement.fromJson(x))),
        totalCertificates: json["totalCertificates"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "certificates": certificates == null ? [] : List<dynamic>.from(certificates!.map((x) => x.toJson())),
        "totalCertificates": totalCertificates,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class CertificateElement {
    String? id;
    CertificateCertificate? certificate;
    DateTime? requestedOn;
    String? requestedBy;
    ActionTakenBy? actionTakenBy;
    String? status;
    String? clientId;
    int? serialNumber;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    CertificatePayment? certificatePayment;
    String? certificateId;
     DateTime? validTill;

    CertificateElement({
        this.id,
        this.certificate,
        this.requestedOn,
        this.requestedBy,
        this.actionTakenBy,
        this.status,
        this.clientId,
        this.serialNumber,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.certificatePayment,
        this.certificateId,
        this.validTill,
    });

    factory CertificateElement.fromJson(Map<String, dynamic> json) => CertificateElement(
        id: json["id"],
        certificate: json["certificate"] == null ? null : CertificateCertificate.fromJson(json["certificate"]),
        requestedOn: json["requested_on"] == null ? null : DateTime.parse(json["requested_on"]),
        requestedBy: json["requested_by"],
        actionTakenBy: json["action_taken_by"] == null ? null : ActionTakenBy.fromJson(json["action_taken_by"]),
        status: json["status"],
        clientId: json["client_id"],
        serialNumber: json["serial_number"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        certificatePayment: json["certificate_payment"] == null ? null : CertificatePayment.fromJson(json["certificate_payment"]),
        certificateId: json["certificate_id"],
         validTill: json["valid_till"] == null ? null : DateTime.parse(json["valid_till"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "certificate": certificate?.toJson(),
        "requested_on": requestedOn?.toIso8601String(),
        "requested_by": requestedBy,
        "action_taken_by": actionTakenBy?.toJson(),
        "status": status,
        "client_id": clientId,
        "serial_number": serialNumber,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "certificate_payment": certificatePayment?.toJson(),
        "certificate_id": certificateId,
         "valid_till": validTill == null ? null : "${validTill!.year.toString().padLeft(4, '0')}-${validTill!.month.toString().padLeft(2, '0')}-${validTill!.day.toString().padLeft(2, '0')}",
    };
}

class ActionTakenBy {
    String? role;
    String? username;

    ActionTakenBy({
        this.role,
        this.username,
    });

    factory ActionTakenBy.fromJson(Map<String, dynamic> json) => ActionTakenBy(
        role: json["role"],
        username: json["username"],
    );

    Map<String, dynamic> toJson() => {
        "role": role,
        "username": username,
    };
}

class CertificateCertificate {
    String? id;
    String? name;

    CertificateCertificate({
        this.id,
        this.name,
    });

    factory CertificateCertificate.fromJson(Map<String, dynamic> json) => CertificateCertificate(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class CertificatePayment {
    String? id;
    String? requestId;
    String? paymentStatus;

    CertificatePayment({
        this.id,
        this.requestId,
        this.paymentStatus,
    });

    factory CertificatePayment.fromJson(Map<String, dynamic> json) => CertificatePayment(
        id: json["id"],
        requestId: json["request_id"],
        paymentStatus: json["payment_status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "request_id": requestId,
        "payment_status": paymentStatus,
    };
}
