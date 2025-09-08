
class AssetAllocateModel {
    bool? success;
    String? message;
    List<Asset>? assets;
    int? totalRecord;
    int? totalPages;
    int? page;
    int? limit;

    AssetAllocateModel({
        this.success,
        this.message,
        this.assets,
        this.totalRecord,
        this.totalPages,
        this.page,
        this.limit,
    });

    factory AssetAllocateModel.fromJson(Map<String, dynamic> json) => AssetAllocateModel(
        success: json["success"],
        message: json["message"],
        assets: json["assets"] == null ? [] : List<Asset>.from(json["assets"]!.map((x) => Asset.fromJson(x))),
        totalRecord: json["total_record"],
        totalPages: json["total_pages"],
        page: json["page"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "assets": assets == null ? [] : List<dynamic>.from(assets!.map((x) => x.toJson())),
        "total_record": totalRecord,
        "total_pages": totalPages,
        "page": page,
        "limit": limit,
    };
}

class Asset {
    String? id;
    String? assetName;
    dynamic vendorId;
    String? assetCategoryId;
    dynamic serialNumber;
    String? clientId;
    String? departmentId;
    dynamic description;
    String? uniqueIdentifier;
    dynamic purchaseDate;
    String? status;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Department? department;
    Category? category;
    dynamic vendor;

    Asset({
        this.id,
        this.assetName,
        this.vendorId,
        this.assetCategoryId,
        this.serialNumber,
        this.clientId,
        this.departmentId,
        this.description,
        this.uniqueIdentifier,
        this.purchaseDate,
        this.status,
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.department,
        this.category,
        this.vendor,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        assetName: json["asset_name"],
        vendorId: json["vendor_id"],
        assetCategoryId: json["asset_category_id"],
        serialNumber: json["serial_number"],
        clientId: json["client_id"],
        departmentId: json["department_id"],
        description: json["description"],
        uniqueIdentifier: json["unique_identifier"],
        purchaseDate: json["purchase_date"],
        status: json["status"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
        category: json["category"] == null ? null : Category.fromJson(json["category"]),
        vendor: json["vendor"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "asset_name": assetName,
        "vendor_id": vendorId,
        "asset_category_id": assetCategoryId,
        "serial_number": serialNumber,
        "client_id": clientId,
        "department_id": departmentId,
        "description": description,
        "unique_identifier": uniqueIdentifier,
        "purchase_date": purchaseDate,
        "status": status,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "department": department?.toJson(),
        "category": category?.toJson(),
        "vendor": vendor,
    };
}

class Category {
    String? assetCategoryId;
    String? name;
    String? code;
    dynamic description;

    Category({
        this.assetCategoryId,
        this.name,
        this.code,
        this.description,
    });

    factory Category.fromJson(Map<String, dynamic> json) => Category(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        code: json["code"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "description": description,
    };
}

class Department {
    String? id;
    String? name;

    Department({
        this.id,
        this.name,
    });

    factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}
