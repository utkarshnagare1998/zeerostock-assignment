

class ResignationConfigurationModel {
    String message;
    List<Datum> data;
    Pagination pagination;

    ResignationConfigurationModel({
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory ResignationConfigurationModel.fromJson(Map<String, dynamic> json) => ResignationConfigurationModel(
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        pagination: Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "pagination": pagination.toJson(),
    };
}

class Datum {
    String id;
    String type;
    String subType;
    String value;
    dynamic locationId;
    dynamic departmentId;
    String clientId;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    dynamic locations;
    dynamic departments;
    List<dynamic> data;

    Datum({
        required this.id,
        required this.type,
        required this.subType,
        required this.value,
        required this.locationId,
        required this.departmentId,
        required this.clientId,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.locations,
        required this.departments,
        required this.data,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        type: json["type"],
        subType: json["sub_type"],
        value: json["value"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        locations: json["locations"],
        departments: json["departments"],
        data: List<dynamic>.from(json["data"].map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "sub_type": subType,
        "value": value,
        "location_id": locationId,
        "department_id": departmentId,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "locations": locations,
        "departments": departments,
        "data": List<dynamic>.from(data.map((x) => x)),
    };
}

class Pagination {
    int total;
    int page;
    int limit;
    int totalPages;

    Pagination({
        required this.total,
        required this.page,
        required this.limit,
        required this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}
