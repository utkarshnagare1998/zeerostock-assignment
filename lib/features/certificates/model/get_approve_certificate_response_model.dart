class GetApproveCertificateResponse {
    bool? success;
    String? message;
    List<Request>? requests;
    int? totalRequests;
    int? totalPages;
    int? currentPage;

    GetApproveCertificateResponse({
        this.success,
        this.message,
        this.requests,
        this.totalRequests,
        this.totalPages,
        this.currentPage,
    });

    factory GetApproveCertificateResponse.fromJson(Map<String, dynamic> json) => GetApproveCertificateResponse(
        success: json["success"],
        message: json["message"],
        requests: json["requests"] == null ? [] : List<Request>.from(json["requests"]!.map((x) => Request.fromJson(x))),
        totalRequests: json["totalRequests"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "requests": requests == null ? [] : List<dynamic>.from(requests!.map((x) => x.toJson())),
        "totalRequests": totalRequests,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Request {
    String? id;
    Certificate? certificate;
    DateTime? requestedOn;
    String? requestedBy;
    String? actionTakenBy;
    String? status;
    String? clientId;
    int? serialNumber;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    dynamic certificatePayment;

    Request({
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
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        id: json["id"],
        certificate: json["certificate"] == null ? null : Certificate.fromJson(json["certificate"]),
        requestedOn: json["requested_on"] == null ? null : DateTime.parse(json["requested_on"]),
        requestedBy: json["requested_by"],
        actionTakenBy: json["action_taken_by"],
        status: json["status"],
        clientId: json["client_id"],
        serialNumber: json["serial_number"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        certificatePayment: json["certificate_payment"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "certificate": certificate?.toJson(),
        "requested_on": requestedOn?.toIso8601String(),
        "requested_by": requestedBy,
        "action_taken_by": actionTakenBy,
        "status": status,
        "client_id": clientId,
        "serial_number": serialNumber,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "certificate_payment": certificatePayment,
    };
}

class Certificate {
    String? certificateId;
    String? certificateName;

    Certificate({
        this.certificateId,
        this.certificateName,
    });

    factory Certificate.fromJson(Map<String, dynamic> json) => Certificate(
        certificateId: json["certificate_id"],
        certificateName: json["certificate_name"],
    );

    Map<String, dynamic> toJson() => {
        "certificate_id": certificateId,
        "certificate_name": certificateName,
    };
}
