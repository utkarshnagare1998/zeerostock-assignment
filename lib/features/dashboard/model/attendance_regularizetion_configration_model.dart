
class RegularizetionConfigrationResponseModel {
    bool? success;
    String? message;
    List<Datum>? data;
    int? totalRecords;
    int? currentPage;
    int? currentLimit;
    int? totalPages;

    RegularizetionConfigrationResponseModel({
        this.success,
        this.message,
        this.data,
        this.totalRecords,
        this.currentPage,
        this.currentLimit,
        this.totalPages,
    });

    factory RegularizetionConfigrationResponseModel.fromJson(Map<String, dynamic> json) => RegularizetionConfigrationResponseModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        totalRecords: json["totalRecords"],
        currentPage: json["currentPage"],
        currentLimit: json["currentLimit"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "totalRecords": totalRecords,
        "currentPage": currentPage,
        "currentLimit": currentLimit,
        "totalPages": totalPages,
    };
}

class Datum {
    String? id;
    String? type;
    String? clientId;
    dynamic locationId;
    dynamic departmentId;
    bool?   regularizationRequestEnabled;
    List<RegularizationFrequency>? regularizationFrequency;
    int? regularizationAllowedUptoDay;
    int? regularizationLastDateForPastMonth;
    int? regularizationLastDateForCurrentMonth;
    bool? attendanceAdjustmentAllowed;
    bool? regularizationReasonRequired;
    bool? isDeleted;
    bool? isActive;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    dynamic location;
    dynamic department;

    Datum({
        this.id,
        this.type,
        this.clientId,
        this.locationId,
        this.departmentId,
        this.regularizationRequestEnabled,
        this.regularizationFrequency,
        this.regularizationAllowedUptoDay,
        this.regularizationLastDateForPastMonth,
        this.regularizationLastDateForCurrentMonth,
        this.attendanceAdjustmentAllowed,
        this.regularizationReasonRequired,
        this.isDeleted,
        this.isActive,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.location,
        this.department,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        type: json["type"],
        clientId: json["client_id"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        regularizationRequestEnabled: json["regularization_request_enabled"],
        regularizationFrequency: json["regularization_frequency"] == null ? [] : List<RegularizationFrequency>.from(json["regularization_frequency"]!.map((x) => RegularizationFrequency.fromJson(x))),
        regularizationAllowedUptoDay: json["regularization_allowed_upto_day"],
        regularizationLastDateForPastMonth: json["regularization_last_date_for_past_month"],
        regularizationLastDateForCurrentMonth: json["regularization_last_date_for_current_month"],
        attendanceAdjustmentAllowed: json["attendance_adjustment_allowed"],
        regularizationReasonRequired: json["regularization_reason_required"],
        isDeleted: json["is_deleted"],
        isActive: json["is_active"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        location: json["location"],
        department: json["department"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "client_id": clientId,
        "location_id": locationId,
        "department_id": departmentId,
        "regularization_request_enabled": regularizationRequestEnabled,
        "regularization_frequency": regularizationFrequency == null ? [] : List<dynamic>.from(regularizationFrequency!.map((x) => x.toJson())),
        "regularization_allowed_upto_day": regularizationAllowedUptoDay,
        "regularization_last_date_for_past_month": regularizationLastDateForPastMonth,
        "regularization_last_date_for_current_month": regularizationLastDateForCurrentMonth,
        "attendance_adjustment_allowed": attendanceAdjustmentAllowed,
        "regularization_reason_required": regularizationReasonRequired,
        "is_deleted": isDeleted,
        "is_active": isActive,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "location": location,
        "department": department,
    };
}

class RegularizationFrequency {
    int? days;
    String? frequencyType;

    RegularizationFrequency({
        this.days,
        this.frequencyType,
    });

    factory RegularizationFrequency.fromJson(Map<String, dynamic> json) => RegularizationFrequency(
        days: json["days"],
        frequencyType: json["frequency_type"],
    );

    Map<String, dynamic> toJson() => {
        "days": days,
        "frequency_type": frequencyType,
    };
}
