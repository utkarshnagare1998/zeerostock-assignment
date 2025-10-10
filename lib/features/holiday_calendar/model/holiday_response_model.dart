
class HolidayResponse {
    int? statusCode;
    String? message;
    List<Holiday>? holidays;
    Pagination? pagination;

    HolidayResponse({
        this.statusCode,
        this.message,
        this.holidays,
        this.pagination,
    });

    factory HolidayResponse.fromJson(Map<String, dynamic> json) => HolidayResponse(
        statusCode: json["statusCode"],
        message: json["message"],
        holidays: json["holidays"] == null ? [] : List<Holiday>.from(json["holidays"]!.map((x) => Holiday.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "message": message,
        "holidays": holidays == null ? [] : List<dynamic>.from(holidays!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Holiday {
    String? id;
    String? name;
    DateTime? date;
    String? type;
    String? locationId;
    String? departmentId;
    String? description;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Department? location;
    Department? department;

    Holiday({
        this.id,
        this.name,
        this.date,
        this.type,
        this.locationId,
        this.departmentId,
        this.description,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.location,
        this.department,
    });

    factory Holiday.fromJson(Map<String, dynamic> json) => Holiday(
        id: json["id"],
        name: json["name"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        type: json["type"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        description: json["description"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        location: json["location"] == null ? null : Department.fromJson(json["location"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "type": type,
        "location_id": locationId,
        "department_id": departmentId,
        "description": description,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "location": location?.toJson(),
        "department": department?.toJson(),
    };
}

class Department {
    String? id;
    String? name;

    Department({
        this.id,
        this.name,
    });

    factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class Pagination {
    int? totalRecords;
    int? currentPage;
    int? perPage;
    int? totalPages;

    Pagination({
        this.totalRecords,
        this.currentPage,
        this.perPage,
        this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        totalRecords: json["totalRecords"],
        currentPage: json["currentPage"],
        perPage: json["perPage"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "totalRecords": totalRecords,
        "currentPage": currentPage,
        "perPage": perPage,
        "totalPages": totalPages,
    };
}
