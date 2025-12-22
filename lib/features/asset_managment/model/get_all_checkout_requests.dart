
class GetAllCheckoutRequest {
    bool success;
    List<Datum> data;
    int totalRecord;
    int totalPages;
    int page;
    int limit;

    GetAllCheckoutRequest({
        required this.success,
        required this.data,
        required this.totalRecord,
        required this.totalPages,
        required this.page,
        required this.limit,
    });

    factory GetAllCheckoutRequest.fromJson(Map<String, dynamic> json) => GetAllCheckoutRequest(
        success: json["success"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        totalRecord: json["total_record"],
        totalPages: json["total_pages"],
        page: json["page"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "total_record": totalRecord,
        "total_pages": totalPages,
        "page": page,
        "limit": limit,
    };
}

class Datum {
    String id;
    String userId;
    String clientId;
    DateTime validFrom;
    DateTime? validTill;
    String assetId;
    String status;
    bool isDeleted;
    String? description;
    DateTime createdAt;
    DateTime updatedAt;
    Asset asset;
    User user;

    Datum({
        required this.id,
        required this.userId,
        required this.clientId,
        required this.validFrom,
        required this.validTill,
        required this.assetId,
        required this.status,
        required this.isDeleted,
        required this.description,
        required this.createdAt,
        required this.updatedAt,
        required this.asset,
        required this.user,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        validFrom: DateTime.parse(json["valid_from"]),
        validTill: json["valid_till"] == null ? null : DateTime.parse(json["valid_till"]),
        assetId: json["asset_id"],
        status: json["status"],
        isDeleted: json["is_deleted"],
        description: json["description"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        asset: Asset.fromJson(json["asset"]),
        user: User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "valid_from": validFrom.toIso8601String(),
        "valid_till": validTill?.toIso8601String(),
        "asset_id": assetId,
        "status": status,
        "is_deleted": isDeleted,
        "description": description,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "asset": asset.toJson(),
        "user": user.toJson(),
    };
}

class Asset {
    String id;
    String? serialNumber;
    String uniqueIdentifier;
    String assetCategoryId;
    AssetCategory assetCategory;

    Asset({
        required this.id,
        required this.serialNumber,
        required this.uniqueIdentifier,
        required this.assetCategoryId,
        required this.assetCategory,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"],
        assetCategoryId: json["asset_category_id"],
        assetCategory: AssetCategory.fromJson(json["asset_category"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
        "asset_category_id": assetCategoryId,
        "asset_category": assetCategory.toJson(),
    };
}

class AssetCategory {
    String assetCategoryId;
    String name;
    String code;
    String? subType;
    bool isActive;

    AssetCategory({
        required this.assetCategoryId,
        required this.name,
        required this.code,
        required this.subType,
        required this.isActive,
    });

    factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        code: json["code"],
        subType: json["sub_type"],
        isActive: json["is_active"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "sub_type": subType,
        "is_active": isActive,
    };
}

class User {
    String id;
    FirstName firstName;
    LastName lastName;
    Phone phone;
    Email email;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.phone,
        required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: firstNameValues.map[json["first_name"]]!,
        lastName: lastNameValues.map[json["last_name"]]!,
        phone: phoneValues.map[json["phone"]]!,
        email: emailValues.map[json["email"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstNameValues.reverse[firstName],
        "last_name": lastNameValues.reverse[lastName],
        "phone": phoneValues.reverse[phone],
        "email": emailValues.reverse[email],
    };
}

enum Email {
    DHANASHRI_1_BAAPCOMPANY_COM,
    RAO_GHUGE_GMAIL_COM
}

final emailValues = EnumValues({
    "dhanashri+1@baapcompany.com": Email.DHANASHRI_1_BAAPCOMPANY_COM,
    "rao.ghuge@gmail.com": Email.RAO_GHUGE_GMAIL_COM
});

enum FirstName {
    DHANASHRI,
    RAO
}

final firstNameValues = EnumValues({
    "Dhanashri": FirstName.DHANASHRI,
    "Rao": FirstName.RAO
});

enum LastName {
    GHUGE,
    GUNJAL
}

final lastNameValues = EnumValues({
    "Ghuge": LastName.GHUGE,
    "Gunjal": LastName.GUNJAL
});

enum Phone {
    THE_70208048771,
    THE_8689988686
}

final phoneValues = EnumValues({
    "7020804877+1": Phone.THE_70208048771,
    "8689988686": Phone.THE_8689988686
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
