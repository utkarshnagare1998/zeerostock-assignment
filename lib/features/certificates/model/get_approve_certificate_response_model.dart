
class GetApproveCertificateResponse {
    bool? success;
    String? message;
    List<Certificate>? certificates;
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
        certificates: json["certificates"] == null ? [] : List<Certificate>.from(json["certificates"]!.map((x) => Certificate.fromJson(x))),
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

class Certificate {
    String? id;
    List<String>? certificates;
    DateTime? requestDate;
    String? requestFrom;
    bool? approved;
    bool? rejected;
    List<String>? approvedBy;
    String? status;
    String? clientId;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? certificateId;

    Certificate({
        this.id,
        this.certificates,
        this.requestDate,
        this.requestFrom,
        this.approved,
        this.rejected,
        this.approvedBy,
        this.status,
        this.clientId,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
        this.certificateId,
    });

    factory Certificate.fromJson(Map<String, dynamic> json) => Certificate(
        id: json["id"],
        certificates: json["certificates"] == null ? [] : List<String>.from(json["certificates"]!.map((x) => x)),
        requestDate: json["request_date"] == null ? null : DateTime.parse(json["request_date"]),
        requestFrom: json["request_from"],
        approved: json["approved"],
        rejected: json["rejected"],
        approvedBy: json["approved_by"] == null ? [] : List<String>.from(json["approved_by"]!.map((x) => x)),
        status: json["status"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        certificateId: json["certificate_id"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "certificates": certificates == null ? [] : List<dynamic>.from(certificates!.map((x) => x)),
        "request_date": requestDate?.toIso8601String(),
        "request_from": requestFrom,
        "approved": approved,
        "rejected": rejected,
        "approved_by": approvedBy == null ? [] : List<dynamic>.from(approvedBy!.map((x) => x)),
        "status": status,
        "client_id": clientId,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "certificate_id": certificateId,
    };
}
