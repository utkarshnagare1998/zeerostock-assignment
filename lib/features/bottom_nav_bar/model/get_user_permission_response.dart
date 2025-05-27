
class UserPermissionResponseModel {
    bool? success;
    String? message;
    List<PermissionElement>? permissions;
    int? count;

    UserPermissionResponseModel({
        this.success,
        this.message,
        this.permissions,
        this.count,
    });

    factory UserPermissionResponseModel.fromJson(Map<String, dynamic> json) => UserPermissionResponseModel(
        success: json["success"],
        message: json["message"],
        permissions: json["permissions"] == null ? [] : List<PermissionElement>.from(json["permissions"]!.map((x) => PermissionElement.fromJson(x))),
        count: json["count"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "permissions": permissions == null ? [] : List<dynamic>.from(permissions!.map((x) => x.toJson())),
        "count": count,
    };
}

class PermissionElement {
    String? id;
    String? permissionId;
    String? roleId;
    String? clientId;
    PermissionPermission? permission;
    Module? module;
    List<String>? actions;

    PermissionElement({
        this.id,
        this.permissionId,
        this.roleId,
        this.clientId,
        this.permission,
        this.module,
        this.actions,
    });

    factory PermissionElement.fromJson(Map<String, dynamic> json) => PermissionElement(
        id: json["id"],
        permissionId: json["permission_id"],
        roleId: json["role_id"],
        clientId: json["client_id"],
        permission: json["permission"] == null ? null : PermissionPermission.fromJson(json["permission"]),
        module: json["module"] == null ? null : Module.fromJson(json["module"]),
        actions: json["actions"] == null ? [] : List<String>.from(json["actions"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "permission_id": permissionId,
        "role_id": roleId,
        "client_id": clientId,
        "permission": permission?.toJson(),
        "module": module?.toJson(),
        "actions": actions == null ? [] : List<dynamic>.from(actions!.map((x) => x)),
    };
}

class Module {
    String? id;
    String? name;
    String? description;

    Module({
        this.id,
        this.name,
        this.description,
    });

    factory Module.fromJson(Map<String, dynamic> json) => Module(
        id: json["id"],
        name: json["name"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
    };
}

class PermissionPermission {
    String? id;
    String? name;
    String? code;
    String? description;
    String? category;
    String? moduleId;
    bool? isSystem;

    PermissionPermission({
        this.id,
        this.name,
        this.code,
        this.description,
        this.category,
        this.moduleId,
        this.isSystem,
    });

    factory PermissionPermission.fromJson(Map<String, dynamic> json) => PermissionPermission(
        id: json["id"],
        name: json["name"],
        code: json["code"],
        description: json["description"],
        category: json["category"],
        moduleId: json["module_id"],
        isSystem: json["is_system"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "code": code,
        "description": description,
        "category": category,
        "module_id": moduleId,
        "is_system": isSystem,
    };
}
