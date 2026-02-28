// To parse this JSON data, do
//
//     final getCheckoutsByIdResponse = getCheckoutsByIdResponseFromJson(jsonString);

import 'dart:convert';

GetCheckoutsByIdResponse getCheckoutsByIdResponseFromJson(String str) => GetCheckoutsByIdResponse.fromJson(json.decode(str));

String getCheckoutsByIdResponseToJson(GetCheckoutsByIdResponse data) => json.encode(data.toJson());

class GetCheckoutsByIdResponse {
    bool? success;
    Data? data;

    GetCheckoutsByIdResponse({
        this.success,
        this.data,
    });

    factory GetCheckoutsByIdResponse.fromJson(Map<String, dynamic> json) => GetCheckoutsByIdResponse(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
    };
}

class Data {
    String? id;
    String? userId;
    String? clientId;
    DateTime? validFrom;
    DateTime? validTill;
    String? assetId;
    String? status;
    bool? isDeleted;
    String? description;
    DateTime? createdAt;
    DateTime? updatedAt;
    Asset? asset;
    User? user;

    Data({
        this.id,
        this.userId,
        this.clientId,
        this.validFrom,
        this.validTill,
        this.assetId,
        this.status,
        this.isDeleted,
        this.description,
        this.createdAt,
        this.updatedAt,
        this.asset,
        this.user,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        validFrom: json["valid_from"] == null ? null : DateTime.parse(json["valid_from"]),
        validTill: json["valid_till"] == null ? null : DateTime.parse(json["valid_till"]),
        assetId: json["asset_id"],
        status: json["status"],
        isDeleted: json["is_deleted"],
        description: json["description"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        asset: json["asset"] == null ? null : Asset.fromJson(json["asset"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "valid_from": validFrom?.toIso8601String(),
        "valid_till": validTill?.toIso8601String(),
        "asset_id": assetId,
        "status": status,
        "is_deleted": isDeleted,
        "description": description,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "asset": asset?.toJson(),
        "user": user?.toJson(),
    };
}

class Asset {
    String? id;
    String? serialNumber;
    String? uniqueIdentifier;
    String? assetCategoryId;
    AssetCategory? assetCategory;

    Asset({
        this.id,
        this.serialNumber,
        this.uniqueIdentifier,
        this.assetCategoryId,
        this.assetCategory,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"],
        assetCategoryId: json["asset_category_id"],
        assetCategory: json["asset_category"] == null ? null : AssetCategory.fromJson(json["asset_category"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
        "asset_category_id": assetCategoryId,
        "asset_category": assetCategory?.toJson(),
    };
}

class AssetCategory {
    String? assetCategoryId;
    String? name;
    String? code;
    String? subType;
    bool? isActive;

    AssetCategory({
        this.assetCategoryId,
        this.name,
        this.code,
        this.subType,
        this.isActive,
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
    String? id;
    String? firstName;
    String? middleName;
    String? lastName;
    String? phone;
    String? email;

    User({
        this.id,
        this.firstName,
        this.lastName,
        this.middleName,
        this.phone,
        this.email,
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
