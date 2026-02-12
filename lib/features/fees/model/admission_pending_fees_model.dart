
class AdmissionPendingFeesModel {
    bool success;
    String message;
    List<PendingFee> pendingFees;
    Pagination pagination;

    AdmissionPendingFeesModel({
        required this.success,
        required this.message,
        required this.pendingFees,
        required this.pagination,
    });

    factory AdmissionPendingFeesModel.fromJson(Map<String, dynamic> json) => AdmissionPendingFeesModel(
        success: json["success"],
        message: json["message"],
        pendingFees: List<PendingFee>.from(json["pending_fees"].map((x) => PendingFee.fromJson(x))),
        pagination: Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "pending_fees": List<dynamic>.from(pendingFees.map((x) => x.toJson())),
        "pagination": pagination.toJson(),
    };
}

class Pagination {
    int totalRecords;
    int totalPages;
    int currentPage;
    int limit;

    Pagination({
        required this.totalRecords,
        required this.totalPages,
        required this.currentPage,
        required this.limit,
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

class PendingFee {
    String admissionId;
    String academicSessionId;
    String academicSession;
    int pendingAmount;

    PendingFee({
        required this.admissionId,
        required this.academicSessionId,
        required this.academicSession,
        required this.pendingAmount,
    });

    factory PendingFee.fromJson(Map<String, dynamic> json) => PendingFee(
        admissionId: json["admission_id"],
        academicSessionId: json["academic_session_id"],
        academicSession: json["academic_session"],
        pendingAmount: json["pending_amount"],
    );

    Map<String, dynamic> toJson() => {
        "admission_id": admissionId,
        "academic_session_id": academicSessionId,
        "academic_session": academicSession,
        "pending_amount": pendingAmount,
    };
}
