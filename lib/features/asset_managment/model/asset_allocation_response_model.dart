
class AssetAllocationResponseModel {
    bool success;
    String message;
    List<Datum> data;
    int totalRecord;
    int totalPages;
    int page;
    int limit;

    AssetAllocationResponseModel({
        required this.success,
        required this.message,
        required this.data,
        required this.totalRecord,
        required this.totalPages,
        required this.page,
        required this.limit,
    });

    factory AssetAllocationResponseModel.fromJson(Map<String, dynamic> json) => AssetAllocationResponseModel(
        success: json["success"] ?? false,
        message: json["message"]?.toString() ?? "",
        data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        totalRecord: json["total_record"] ?? json["totalRecord"] ?? 0,
        totalPages: json["total_pages"] ?? json["totalPages"] ?? 0,
        page: json["page"] ?? 1,
        limit: json["limit"] ?? 10,
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "total_record": totalRecord,
        "total_pages": totalPages,
        "page": page,
        "limit": limit,
    };
}

class Datum {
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

    Datum({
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

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"]?.toString() ?? "",
        assetId: json["asset_id"]?.toString() ?? "",
        clientId: json["client_id"]?.toString() ?? "",
        userId: json["user_id"]?.toString() ?? "",
        assetRequestId: json["asset_request_id"]?.toString() ?? "",
        assignedDate: json["assigned_date"] != null ? DateTime.tryParse(json["assigned_date"]) ?? DateTime.now() : DateTime.now(),
        returnDate: json["return_date"],
        isActive: json["is_active"] ?? false,
        isDeleted: json["is_deleted"] ?? false,
        metadata: json["metadata"],
        notes: json["notes"]?.toString() ?? "",
        imageUrl: json["image_url"],
        status: json["status"]?.toString() ?? "",
        createdBy: json["created_by"]?.toString() ?? "",
        updatedBy: json["updated_by"]?.toString() ?? "",
        createdAt: json["created_at"] != null ? DateTime.tryParse(json["created_at"]) ?? DateTime.now() : DateTime.now(),
        updatedAt: json["updated_at"] != null ? DateTime.tryParse(json["updated_at"]) ?? DateTime.now() : DateTime.now(),
        asset: json["asset"] != null ? Asset.fromJson(json["asset"]) : Asset(status: "", serialNumber: null, uniqueIdentifier: "", createdAt: DateTime.now(), updatedAt: DateTime.now(), assetCategory: AssetCategory(assetCategoryId: "", name: "", code: "", isActive: true, subType: null, allowAssetCheckout: false)),
        user: json["user"] != null ? User.fromJson(json["user"]) : User(firstName: "", middleName: null, lastName: "", email: ""),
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
    String? status;
    dynamic serialNumber;
    String? uniqueIdentifier;
    DateTime? createdAt;
    DateTime? updatedAt;
    AssetCategory? assetCategory;

    Asset({
        required this.status,
        required this.serialNumber,
        required this.uniqueIdentifier,
        required this.createdAt,
        required this.updatedAt,
        required this.assetCategory,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        status: json["status"]?.toString(),
        serialNumber: json["serial_number"],
        uniqueIdentifier: (json["unique_identifier"] ?? json["uniqueIdentifier"])?.toString(),
        createdAt: json["created_at"] != null ? DateTime.tryParse(json["created_at"].toString()) : null,
        updatedAt: json["updated_at"] != null ? DateTime.tryParse(json["updated_at"].toString()) : null,
        assetCategory: json["asset_category"] != null ? AssetCategory.fromJson(json["asset_category"]) : null,
    );

    Map<String, dynamic> toJson() => {
        "status": status,
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "asset_category": assetCategory?.toJson(),
    };
}

class AssetCategory {
    String assetCategoryId;
    String name;
    String code;
    bool isActive;
    dynamic subType;
    bool allowAssetCheckout;

    AssetCategory({
        required this.assetCategoryId,
        required this.name,
        required this.code,
        required this.isActive,
        required this.subType,
        required this.allowAssetCheckout,
    });

    factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
        assetCategoryId: json["asset_category_id"]?.toString() ?? "",
        name: json["name"]?.toString() ?? "",
        code: json["code"]?.toString() ?? "",
        isActive: json["is_active"] ?? true,
        subType: json["sub_type"],
        allowAssetCheckout: json["allow_asset_checkout"] ?? false,
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "is_active": isActive,
        "sub_type": subType,
        "allow_asset_checkout": allowAssetCheckout,
    };
}

class User {
    String firstName;
    dynamic middleName;
    String lastName;
    String email;

    User({
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
    };
}
