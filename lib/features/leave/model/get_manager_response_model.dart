
class GetManagerResponseModel {
    List<UserElement>? users;
    Pagination? pagination;

    GetManagerResponseModel({
        this.users,
        this.pagination,
    });

    factory GetManagerResponseModel.fromJson(Map<String, dynamic> json) => GetManagerResponseModel(
        users: json["users"] == null ? [] : List<UserElement>.from(json["users"]!.map((x) => UserElement.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "users": users == null ? [] : List<dynamic>.from(users!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Pagination {
    int? page;
    int? limit;
    int? totalCount;
    int? totalPages;

    Pagination({
        this.page,
        this.limit,
        this.totalCount,
        this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"],
        limit: json["limit"],
        totalCount: json["totalCount"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalCount": totalCount,
        "totalPages": totalPages,
    };
}

class UserElement {
    String? userMappingId;
    String? clientId;
    String? employeeId;
    String? position;
    DateTime? joiningDate;
    DateTime? lastActiveAt;
    String? mappingStatus;
    UserUser? user;
    Department? role;
    Department? department;

    UserElement({
        this.userMappingId,
        this.clientId,
        this.employeeId,
        this.position,
        this.joiningDate,
        this.lastActiveAt,
        this.mappingStatus,
        this.user,
        this.role,
        this.department,
    });

    factory UserElement.fromJson(Map<String, dynamic> json) => UserElement(
        userMappingId: json["user_mapping_id"],
        clientId: json["client_id"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: json["joining_date"] == null ? null : DateTime.parse(json["joining_date"]),
        lastActiveAt: json["last_active_at"] == null ? null : DateTime.parse(json["last_active_at"]),
        mappingStatus: json["mapping_status"],
        user: json["user"] == null ? null : UserUser.fromJson(json["user"]),
        role: json["role"] == null ? null : Department.fromJson(json["role"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
    );

    Map<String, dynamic> toJson() => {
        "user_mapping_id": userMappingId,
        "client_id": clientId,
        "employee_id": employeeId,
        "position": position,
        "joining_date": joiningDate?.toIso8601String(),
        "last_active_at": lastActiveAt?.toIso8601String(),
        "mapping_status": mappingStatus,
        "user": user?.toJson(),
        "role": role?.toJson(),
        "department": department?.toJson(),
    };
}

class Department {
    String? id;
    String? name;
    String? description;
    int? isDefault;

    Department({
        this.id,
        this.name,
        this.description,
        this.isDefault,
    });

    factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        isDefault: json["is_default"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "is_default": isDefault,
    };
}

class UserUser {
    String? id;
    String? email;
    String? phone;
    String? title;
    String? status;
    String? lastName;
    String? firstName;
    String? middleName;

    UserUser({
        this.id,
        this.email,
        this.phone,
        this.title,
        this.status,
        this.lastName,
        this.firstName,
        this.middleName,
    });

    factory UserUser.fromJson(Map<String, dynamic> json) => UserUser(
        id: json["id"],
        email: json["email"],
        phone: json["phone"],
        title: json["title"],
        status: json["status"],
        lastName: json["last_name"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "email": email,
        "phone": phone,
        "title": title,
        "status": status,
        "last_name": lastName,
        "first_name": firstName,
        "middle_name": middleName,
    };
}
