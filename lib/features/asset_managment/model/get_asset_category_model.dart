
class AssetCategoryResponceModel {
    bool? success;
    String? message;
    List<Asset>? assets;
    int? totalRecord;
    int? totalPages;
    int? page;
    int? limit;

    AssetCategoryResponceModel({
        this.success,
        this.message,
        this.assets,
        this.totalRecord,
        this.totalPages,
        this.page,
        this.limit,
    });

    factory AssetCategoryResponceModel.fromJson(Map<String, dynamic> json) => AssetCategoryResponceModel(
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
    String? assetCategoryId;
    dynamic serialNumber;
    String? clientId;
    dynamic departmentId;
    dynamic description;
    String? uniqueIdentifier;
    dynamic vendorId;
    String? status;
    dynamic purchaseOrderId;
    dynamic warrantyExpirationDate;
    bool? isDeleted;
    dynamic customFields;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    dynamic department;
    Category? category;
    dynamic vendor;
    dynamic purchaseOrder;

    Asset({
        this.id,
        this.assetCategoryId,
        this.serialNumber,
        this.clientId,
        this.departmentId,
        this.description,
        this.uniqueIdentifier,
        this.vendorId,
        this.status,
        this.purchaseOrderId,
        this.warrantyExpirationDate,
        this.isDeleted,
        this.customFields,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.department,
        this.category,
        this.vendor,
        this.purchaseOrder,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        assetCategoryId: json["asset_category_id"],
        serialNumber: json["serial_number"],
        clientId: json["client_id"],
        departmentId: json["department_id"],
        description: json["description"],
        uniqueIdentifier: json["unique_identifier"],
        vendorId: json["vendor_id"],
        status: json["status"],
        purchaseOrderId: json["purchase_order_id"],
        warrantyExpirationDate: json["warranty_expiration_date"],
        isDeleted: json["is_deleted"],
        customFields: json["custom_fields"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        department: json["department"],
        category: json["category"] == null ? null : Category.fromJson(json["category"]),
        vendor: json["vendor"],
        purchaseOrder: json["purchase_order"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "asset_category_id": assetCategoryId,
        "serial_number": serialNumber,
        "client_id": clientId,
        "department_id": departmentId,
        "description": description,
        "unique_identifier": uniqueIdentifier,
        "vendor_id": vendorId,
        "status": status,
        "purchase_order_id": purchaseOrderId,
        "warranty_expiration_date": warrantyExpirationDate,
        "is_deleted": isDeleted,
        "custom_fields": customFields,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "department": department,
        "category": category?.toJson(),
        "vendor": vendor,
        "purchase_order": purchaseOrder,
    };
}

class Category {
    String? assetCategoryId;
    String? name;
    String? code;
    dynamic description;
    String? subType;

    Category({
        this.assetCategoryId,
        this.name,
        this.code,
        this.description,
        this.subType,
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
