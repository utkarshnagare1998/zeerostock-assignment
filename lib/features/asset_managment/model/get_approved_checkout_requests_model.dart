
class GetApprovedCheckoutRequestsModel {
    bool success;
    String message;
    List<Datum> data;
    int totalRecord;
    int totalPages;
    int page;
    int limit;

    GetApprovedCheckoutRequestsModel({
        required this.success,
        required this.message,
        required this.data,
        required this.totalRecord,
        required this.totalPages,
        required this.page,
        required this.limit,
    });

    factory GetApprovedCheckoutRequestsModel.fromJson(Map<String, dynamic> json) => GetApprovedCheckoutRequestsModel(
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
    String userId;
    String clientId;
    DateTime validFrom;
    dynamic validTill;
    String assetId;
    String status;
    bool isDeleted;
    dynamic description;
    DateTime createdAt;
    DateTime updatedAt;
    Asset asset;
    User user;
      bool assetInFlag;
    bool assetOutFlag;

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
         required this.assetInFlag,
        required this.assetOutFlag,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        validFrom: DateTime.parse(json["valid_from"]),
        validTill: json["valid_till"],
        assetId: json["asset_id"],
        status: json["status"],
        isDeleted: json["is_deleted"],
        description: json["description"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        asset: Asset.fromJson(json["asset"]),
        user: User.fromJson(json["user"]),
         assetInFlag: json["asset_in_flag"],
        assetOutFlag: json["asset_out_flag"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "valid_from": validFrom.toIso8601String(),
        "valid_till": validTill,
        "asset_id": assetId,
        "status": status,
        "is_deleted": isDeleted,
        "description": description,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "asset": asset.toJson(),
        "user": user.toJson(),
        "asset_in_flag": assetInFlag,
        "asset_out_flag": assetOutFlag,
    };
}

class Asset {
    String id;
    String uniqueIdentifier;
    String assetCategoryId;
    AssetCategory assetCategory;

    Asset({
        required this.id,
        required this.uniqueIdentifier,
        required this.assetCategoryId,
        required this.assetCategory,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        uniqueIdentifier: json["unique_identifier"],
        assetCategoryId: json["asset_category_id"],
        assetCategory: AssetCategory.fromJson(json["asset_category"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "unique_identifier": uniqueIdentifier,
        "asset_category_id": assetCategoryId,
        "asset_category": assetCategory.toJson(),
    };
}

class AssetCategory {
    String assetCategoryId;
    String name;
    String? subType;

    AssetCategory({
        required this.assetCategoryId,
        required this.name,
        required this.subType,
    });

    factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        subType: json["sub_type"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "sub_type": subType,
    };
}

class User {
    String id;
    String firstName;
    dynamic middleName;
    String lastName;
    String phone;
    String email;

    User({
        required this.id,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.phone,
        required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        phone: json["phone"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "phone": phone,
        "email": email,
    };
}
