
class AssetListResponse {
    bool? success;
    String? message;
    List<Datum>? data;
    int? page;
    int? limit;
    int? totalCount;
    int? totalPages;

    AssetListResponse({
        this.success,
        this.message,
        this.data,
        this.page,
        this.limit,
        this.totalCount,
        this.totalPages,
    });

    factory AssetListResponse.fromJson(Map<String, dynamic> json) => AssetListResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalCount: json["total_count"],
        totalPages: json["total_pages"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "total_count": totalCount,
        "total_pages": totalPages,
    };
}

class Datum {
    String? assetCategoryId;
    String? name;
    String? clientId;
    String? code;
    String? description;
    Metadata? metadata;
    bool? isActive;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? createdBy;
    String? updatedBy;
    String? subType;

    Datum({
        this.assetCategoryId,
        this.name,
        this.subType,
        this.clientId,
        this.code,
        this.description,
        this.metadata,
        this.isActive,
        this.createdAt,
        this.updatedAt,
        this.createdBy,
        this.updatedBy,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        subType: json["sub_type"],
        clientId: json["client_id"],
        code: json["code"],
        description: json["description"],
        metadata: json["metadata"] == null ? null : Metadata.fromJson(json["metadata"]),
        isActive: json["is_active"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "sub_type": subType,
        "client_id": clientId,
        "code": code,
        "description": description,
        "metadata": metadata?.toJson(),
        "is_active": isActive,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "created_by": createdBy,
        "updated_by": updatedBy,
    };
}

class Metadata {
    Metadata();

    factory Metadata.fromJson(Map<String, dynamic> json) => Metadata(
    );

    Map<String, dynamic> toJson() => {
    };
}
