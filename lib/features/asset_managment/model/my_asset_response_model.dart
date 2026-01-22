
class MyAssetResponseModel {
  bool success;
  String message;
  List<Datum> data;
  int totalRecord;
  int totalPages;
  int page;
  int limit;

  MyAssetResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.totalRecord,
    required this.totalPages,
    required this.page,
    required this.limit,
  });

  factory MyAssetResponseModel.fromJson(Map<String, dynamic> json) => 
      MyAssetResponseModel(
        success: json["success"] ?? false,
        message: json["message"] ?? "",
        data: json["data"] != null 
            ? List<Datum>.from(json["data"].map((x) => Datum.fromJson(x)))
            : [],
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
  String clientId;
  String userId;
  String assetRequestId;
  DateTime assignedDate;
  DateTime? returnDate;
  bool isActive;
  bool isDeleted;
  dynamic metadata;
  String notes;
  String? imageUrl;
  String status; 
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
    this.returnDate,
    required this.isActive,
    required this.isDeleted,
    this.metadata,
    required this.notes,
    this.imageUrl,
    required this.status,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.asset,
    required this.user,
    this.presignedImageUrl,
  });

  factory Datum.fromJson(Map<String, dynamic> json) {
    
      return Datum(
        id: json["id"] ?? "",
        assetId: json["asset_id"] ?? "",
        clientId: json["client_id"] ?? "",
        userId: json["user_id"] ?? "",
        assetRequestId: json["asset_request_id"] ?? "",
        assignedDate: json["assigned_date"] != null 
            ? DateTime.parse(json["assigned_date"])
            : DateTime.now(),
        returnDate: json["return_date"] != null 
            ? DateTime.parse(json["return_date"])
            : null,
        isActive: json["is_active"] ?? false,
        isDeleted: json["is_deleted"] ?? false,
        metadata: json["metadata"],
        notes: json["notes"] ?? "",
        imageUrl: json["image_url"],
        status: json["status"] ?? "unknown",
        createdBy: json["created_by"] ?? "",
        updatedBy: json["updated_by"] ?? "",
        createdAt: json["created_at"] != null 
            ? DateTime.parse(json["created_at"])
            : DateTime.now(),
        updatedAt: json["updated_at"] != null 
            ? DateTime.parse(json["updated_at"])
            : DateTime.now(),
        asset: Asset.fromJson(json["asset"] ?? {}),
        user: User.fromJson(json["user"] ?? {}),
        presignedImageUrl: json["presigned_image_url"],
      );
   
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "asset_id": assetId,
    "client_id": clientId,
    "user_id": userId,
    "asset_request_id": assetRequestId,
    "assigned_date": "${assignedDate.year.toString().padLeft(4, '0')}-${assignedDate.month.toString().padLeft(2, '0')}-${assignedDate.day.toString().padLeft(2, '0')}",
    "return_date": returnDate?.toIso8601String(),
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
  String status; 
  String? serialNumber;
  String uniqueIdentifier;
  DateTime createdAt;
  DateTime updatedAt;
  AssetCategory assetCategory;

  Asset({
    required this.status,
    this.serialNumber,
    required this.uniqueIdentifier,
    required this.createdAt,
    required this.updatedAt,
    required this.assetCategory,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
      return Asset(
        status: json["status"] ?? "unknown",
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"] ?? "",
        createdAt: json["created_at"] != null 
            ? DateTime.parse(json["created_at"])
            : DateTime.now(),
        updatedAt: json["updated_at"] != null 
            ? DateTime.parse(json["updated_at"])
            : DateTime.now(),
        assetCategory: AssetCategory.fromJson(json["asset_category"] ?? {}),
      );
   
  }

  Map<String, dynamic> toJson() => {
    "status": status,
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
  String subType;

  AssetCategory({
    required this.assetCategoryId,
    required this.name,
    required this.code,
    required this.isActive,
    required this.subType,
  });

  factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
    assetCategoryId: json["asset_category_id"] ?? "",
    name: json["name"] ?? "",
    code: json["code"] ?? "",
    isActive: json["is_active"] ?? false,
    subType: json["sub_type"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "asset_category_id": assetCategoryId,
    "name": name,
    "code": code,
    "is_active": isActive,
    "sub_type": subType,
  };
}

class User {
  String firstName;
  String middleName; 
  String lastName; 
  String email; 

  User({
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    firstName: json["first_name"] ?? "",
    middleName: json["middle_name"] ?? "",
    lastName: json["last_name"] ?? "",
    email: json["email"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "first_name": firstName,
    "middle_name": middleName,
    "last_name": lastName,
    "email": email,
  };
}