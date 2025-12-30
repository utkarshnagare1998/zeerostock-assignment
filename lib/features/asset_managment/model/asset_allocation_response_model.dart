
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
        success: json["success"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        totalRecord: json["total_record"],
        totalPages: json["total_pages"],
        page: json["page"],
        limit: json["limit"],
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
    String? assetRequestId;
    DateTime assignedDate;
    DateTime? returnDate;
    bool isActive;
    bool isDeleted;
    dynamic metadata;
    String? notes;
    String? imageUrl;
    Status status;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    Asset asset;
    User user;
    String? presignedImageUrl;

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
        id: json["id"],
        assetId: json["asset_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        assetRequestId: json["asset_request_id"],
        assignedDate: DateTime.parse(json["assigned_date"]),
        returnDate: json["return_date"] == null ? null : DateTime.parse(json["return_date"]),
        isActive: json["is_active"],
        isDeleted: json["is_deleted"],
        metadata: json["metadata"],
        notes: json["notes"],
        imageUrl: json["image_url"],
        status: statusValues.map[json["status"]]!,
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
        "return_date": "${returnDate!.year.toString().padLeft(4, '0')}-${returnDate!.month.toString().padLeft(2, '0')}-${returnDate!.day.toString().padLeft(2, '0')}",
        "is_active": isActive,
        "is_deleted": isDeleted,
        "metadata": metadata,
        "notes": notes,
        "image_url": imageUrl,
        "status": statusValues.reverse[status],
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
    Status status;
    String? serialNumber;
    String uniqueIdentifier;
    DateTime createdAt;
    DateTime updatedAt;
    AssetCategory assetCategory;

    Asset({
        required this.status,
        required this.serialNumber,
        required this.uniqueIdentifier,
        required this.createdAt,
        required this.updatedAt,
        required this.assetCategory,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        status: statusValues.map[json["status"]]!,
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        assetCategory: AssetCategory.fromJson(json["asset_category"]),
    );

    Map<String, dynamic> toJson() => {
        "status": statusValues.reverse[status],
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "asset_category": assetCategory.toJson(),
    };
}

class AssetCategory {
    String assetCategoryId;
    String name;
    String code;
    bool isActive;
    String? subType;

    AssetCategory({
        required this.assetCategoryId,
        required this.name,
        required this.code,
        required this.isActive,
        required this.subType,
    });

    factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        code: json["code"],
        isActive: json["is_active"],
        subType: json["sub_type"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "is_active": isActive,
        "sub_type": subType,
    };
}

enum Status {
    ALLOCATED,
    IN_MAINTENANCE
}

final statusValues = EnumValues({
    "allocated": Status.ALLOCATED,
    "in_maintenance": Status.IN_MAINTENANCE
});

class User {
    FirstName firstName;
    LastName lastName;
    Email email;

    User({
        required this.firstName,
        required this.lastName,
        required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        firstName: firstNameValues.map[json["first_name"]]!,
        lastName: lastNameValues.map[json["last_name"]]!,
        email: emailValues.map[json["email"]]!,
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstNameValues.reverse[firstName],
        "last_name": lastNameValues.reverse[lastName],
        "email": emailValues.reverse[email],
    };
}

enum Email {
    RAO_GHUGE_GMAIL_COM
}

final emailValues = EnumValues({
    "rao.ghuge@gmail.com": Email.RAO_GHUGE_GMAIL_COM
});

enum FirstName {
    RAO
}

final firstNameValues = EnumValues({
    "Rao": FirstName.RAO
});

enum LastName {
    GHUGE
}

final lastNameValues = EnumValues({
    "Ghuge": LastName.GHUGE
});

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
