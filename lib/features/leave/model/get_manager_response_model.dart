
class GetManagerResponseModel {
    List<UserElement>? users;

    GetManagerResponseModel({
        this.users,
    });

    factory GetManagerResponseModel.fromJson(Map<String, dynamic> json) => GetManagerResponseModel(
        users: json["users"] == null ? [] : List<UserElement>.from(json["users"]!.map((x) => UserElement.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "users": users == null ? [] : List<dynamic>.from(users!.map((x) => x.toJson())),
    };
}

class UserElement {
    String? id;
    String? clientId;
    String? employeeId;
    String? position;
    DateTime? joiningDate;
    DateTime? lastActiveAt;
    String? status;
    UserUser? user;
    Role? role;
    Department? department;

    UserElement({
        this.id,
        this.clientId,
        this.employeeId,
        this.position,
        this.joiningDate,
        this.lastActiveAt,
        this.status,
        this.user,
        this.role,
        this.department,
    });

    factory UserElement.fromJson(Map<String, dynamic> json) => UserElement(
        id: json["id"],
        clientId: json["client_id"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: json["joining_date"] == null ? null : DateTime.parse(json["joining_date"]),
        lastActiveAt: json["last_active_at"] == null ? null : DateTime.parse(json["last_active_at"]),
        status: json["status"],
        user: json["user"] == null ? null : UserUser.fromJson(json["user"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "employee_id": employeeId,
        "position": position,
        "joining_date": joiningDate?.toIso8601String(),
        "last_active_at": lastActiveAt?.toIso8601String(),
        "status": status,
        "user": user?.toJson(),
        "role": role?.toJson(),
        "department": department?.toJson(),
    };
}

class Department {
    String? id;
    String? name;
    String? code;

    Department({
        this.id,
        this.name,
        this.code,
    });

    factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
        code: json["code"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "code": code,
    };
}

class Role {
    String? id;
    String? name;
    String? description;
    bool? isDefault;

    Role({
        this.id,
        this.name,
        this.description,
        this.isDefault,
    });

    factory Role.fromJson(Map<String, dynamic> json) => Role(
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
    String? title;
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;
    String? phone;
    String? status;

    UserUser({
        this.id,
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
        this.status,
    });

    factory UserUser.fromJson(Map<String, dynamic> json) => UserUser(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status,
    };
}
