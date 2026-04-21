
class GetAssetInOutLogsModel {
    bool success;
    String message;
    List<Datum> data;
    int totalRecord;
    int totalPages;
    int page;
    int limit;

    GetAssetInOutLogsModel({
        required this.success,
        required this.message,
        required this.data,
        required this.totalRecord,
        required this.totalPages,
        required this.page,
        required this.limit,
    });

    factory GetAssetInOutLogsModel.fromJson(Map<String, dynamic> json) => GetAssetInOutLogsModel(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        data: json["data"] != null ? List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))) : [],
        totalRecord: json["total_record"] ?? 0,
        totalPages: json["total_pages"] ?? 0,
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
    String? checkoutId;
    String userId;
    String clientId;
    String? action;
    DateTime? checkInTime;
    DateTime? checkOutTime;
    String? status;
    dynamic remarks;
    bool isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Asset? asset;
    User? user;
    String inBy;
    String outBy;

    Datum({
        required this.id,
        required this.assetId,
        this.checkoutId,
        required this.userId,
        required this.clientId,
        this.action,
        this.checkInTime,
        this.checkOutTime,
        this.status,
        this.remarks,
        required this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.asset,
        this.user,
        required this.inBy,
        required this.outBy,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"]?.toString() ?? "",
        assetId: json["asset_id"]?.toString() ?? "",
        checkoutId: json["checkout_id"]?.toString(),
        userId: json["user_id"]?.toString() ?? "",
        clientId: json["client_id"]?.toString() ?? "",
        action: json["action"],
        checkInTime: json["check_in_time"] != null ? DateTime.tryParse(json["check_in_time"]) : null,
        checkOutTime: json["check_out_time"] != null ? DateTime.tryParse(json["check_out_time"]) : null,
        status: json["status"],
        remarks: json["remarks"],
        isDeleted: json["is_deleted"] ?? false,
        createdBy: json["created_by"]?.toString(),
        updatedBy: json["updated_by"]?.toString(),
        createdAt: json["created_at"] != null ? DateTime.tryParse(json["created_at"]) : null,
        updatedAt: json["updated_at"] != null ? DateTime.tryParse(json["updated_at"]) : null,
        asset: json["asset"] != null ? Asset.fromJson(json["asset"]) : null,
        user: json["user"] != null ? User.fromJson(json["user"]) : null,
        inBy: json["in_by"] ?? "",
        outBy: json["out_by"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "asset_id": assetId,
        "checkout_id": checkoutId,
        "user_id": userId,
        "client_id": clientId,
        "action": action,
        "check_in_time": checkInTime?.toIso8601String(),
        "check_out_time": checkOutTime?.toIso8601String(),
        "status": status,
        "remarks": remarks,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "asset": asset?.toJson(),
        "user": user?.toJson(),
        "in_by": inBy,
        "out_by": outBy,
    };
}

class Asset {
    String? serialNumber;
    String? uniqueIdentifier;
    AssetCategory? assetCategory;

    Asset({
        this.serialNumber,
        this.uniqueIdentifier,
        this.assetCategory,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"],
        assetCategory: json["asset_category"] != null ? AssetCategory.fromJson(json["asset_category"]) : null,
    );

    Map<String, dynamic> toJson() => {
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
        "asset_category": assetCategory?.toJson(),
    };
}

class AssetCategory {
    String? name;
    String? subType;

    AssetCategory({
        this.name,
        this.subType,
    });

    factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
        name: json["name"],
        subType: json["sub_type"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "sub_type": subType,
    };
}

class User {
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;

    User({
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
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
