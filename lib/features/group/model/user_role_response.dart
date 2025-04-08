
class UserRoleResponseModel {
    String? id;
    String? name;
    String? description;
    String? clientId;
    bool? isSystem;
    bool? isDefault;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    List<dynamic>? permissions;

    UserRoleResponseModel({
        this.id,
        this.name,
        this.description,
        this.clientId,
        this.isSystem,
        this.isDefault,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
        this.permissions,
    });

    factory UserRoleResponseModel.fromJson(Map<String, dynamic> json) => UserRoleResponseModel(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        clientId: json["client_id"],
        isSystem: json["is_system"],
        isDefault: json["is_default"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        permissions: json["Permissions"] == null ? [] : List<dynamic>.from(json["Permissions"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "client_id": clientId,
        "is_system": isSystem,
        "is_default": isDefault,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "Permissions": permissions == null ? [] : List<dynamic>.from(permissions!.map((x) => x)),
    };
}
