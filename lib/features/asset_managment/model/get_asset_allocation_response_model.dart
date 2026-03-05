
class GetAssetAllocationResponseModel {
    bool success;
    String message;
    Data data;

    GetAssetAllocationResponseModel({
        required this.success,
        required this.message,
        required this.data,
    });

    factory GetAssetAllocationResponseModel.fromJson(Map<String, dynamic> json) => GetAssetAllocationResponseModel(
        success: json["success"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.toJson(),
    };
}

class Data {
    String id;
    String assetId;
    String clientId;
    String userId;
    String assetRequestId;
    DateTime assignedDate;
    dynamic returnDate;
    bool isActive;
    bool isDeleted;
    dynamic metadata;
    String notes;
    dynamic imageUrl;
    String status;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    Asset asset;
    User user;
    dynamic presignedImageUrl;

    Data({
        required this.id,
        required this.assetId,
        required this.clientId,
        required this.userId,
        required this.assetRequestId,
        required this.assignedDate,
        required this.returnDate,
        required this.isActive,
        required this.isDeleted,
        required this.metadata,
        required this.notes,
        required this.imageUrl,
        required this.status,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.asset,
        required this.user,
        required this.presignedImageUrl,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        assetId: json["asset_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        assetRequestId: json["asset_request_id"],
        assignedDate: DateTime.parse(json["assigned_date"]),
        returnDate: json["return_date"],
        isActive: json["is_active"],
        isDeleted: json["is_deleted"],
        metadata: json["metadata"],
        notes: json["notes"],
        imageUrl: json["image_url"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        asset: Asset.fromJson(json["asset"]),
        user: User.fromJson(json["user"]),
        presignedImageUrl: json["presigned_image_url"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "asset_id": assetId,
        "client_id": clientId,
        "user_id": userId,
        "asset_request_id": assetRequestId,
        "assigned_date": "${assignedDate.year.toString().padLeft(4, '0')}-${assignedDate.month.toString().padLeft(2, '0')}-${assignedDate.day.toString().padLeft(2, '0')}",
        "return_date": returnDate,
        "is_active": isActive,
        "is_deleted": isDeleted,
        "metadata": metadata,
        "notes": notes,
        "image_url": imageUrl,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "asset": asset.toJson(),
        "user": user.toJson(),
        "presigned_image_url": presignedImageUrl,
    };
}

class Asset {
    String id;
    String status;
    String uniqueIdentifier;
    dynamic serialNumber;
    DateTime createdAt;
    DateTime updatedAt;
    Category category;

    Asset({
        required this.id,
        required this.status,
        required this.uniqueIdentifier,
        required this.serialNumber,
        required this.createdAt,
        required this.updatedAt,
        required this.category,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        status: json["status"],
        uniqueIdentifier: json["unique_identifier"],
        serialNumber: json["serial_number"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        category: Category.fromJson(json["category"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "unique_identifier": uniqueIdentifier,
        "serial_number": serialNumber,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "category": category.toJson(),
    };
}

class Category {
    String assetCategoryId;
    String name;
    String code;
    dynamic description;
    dynamic subType;

    Category({
        required this.assetCategoryId,
        required this.name,
        required this.code,
        required this.description,
        required this.subType,
    });

    factory Category.fromJson(Map<String, dynamic> json) => Category(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        code: json["code"],
        description: json["description"],
        subType: json["sub_type"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "description": description,
        "sub_type": subType,
    };
}

class User {
    String id;
    String firstName;
    String lastName;
    String email;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
    };
}
