
class RepairAssetRequestDetailResponse {
    String message;
    Detail detail;

    RepairAssetRequestDetailResponse({
        required this.message,
        required this.detail,
    });

    factory RepairAssetRequestDetailResponse.fromJson(Map<String, dynamic> json) => RepairAssetRequestDetailResponse(
        message: json["message"],
        detail: Detail.fromJson(json["detail"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "detail": detail.toJson(),
    };
}

class Detail {
    String id;
    String assetRequestId;
    String description;
    String warrantyStatus;
    List<String> partsRequired;
    DateTime estimateTime;
    String assignedTo;
    String assetId;
    String estimateCost;
    String condition;
    String status;
    dynamic reason;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    AssetRequest assetRequest;
    List<Asset> asset;
    AssignedUser assignedUser;

    Detail({
        required this.id,
        required this.assetRequestId,
        required this.description,
        required this.warrantyStatus,
        required this.partsRequired,
        required this.estimateTime,
        required this.assignedTo,
        required this.assetId,
        required this.estimateCost,
        required this.condition,
        required this.status,
        required this.reason,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.assetRequest,
        required this.asset,
        required this.assignedUser,
    });

    factory Detail.fromJson(Map<String, dynamic> json) => Detail(
        id: json["id"] ?? '',
        assetRequestId: json["asset_request_id"] ?? '',
        description: json["description"] ?? '',
        warrantyStatus: json["warranty_status"] ?? '',
        partsRequired: json["parts_required"] != null 
            ? List<String>.from(json["parts_required"].map((x) => x.toString())) 
            : <String>[],
        estimateTime: json["estimate_time"] != null 
            ? DateTime.parse(json["estimate_time"]) 
            : DateTime.now(),
        assignedTo: json["assigned_to"] ?? '',
        assetId: json["asset_id"] ?? '',
        estimateCost: json["estimate_cost"] ?? '',
        condition: json["condition"]?.toString() ?? '',
        status: json["status"] ?? '',
        reason: json["reason"],
        createdBy: json["created_by"] ?? '',
        updatedBy: json["updated_by"] ?? '',
        createdAt: json["created_at"] != null 
            ? DateTime.parse(json["created_at"]) 
            : DateTime.now(),
        updatedAt: json["updated_at"] != null 
            ? DateTime.parse(json["updated_at"]) 
            : DateTime.now(),
        assetRequest: json["asset_request"] != null 
            ? AssetRequest.fromJson(json["asset_request"]) 
            : AssetRequest(
                assetRequestId: '',
                requestType: '',
                description: '',
                status: '',
                totalEstimatedCost: null,
              ),
        asset: json["asset"] != null 
            ? List<Asset>.from(json["asset"].map((x) => Asset.fromJson(x))) 
            : <Asset>[],
        assignedUser: json["assigned_user"] != null 
            ? AssignedUser.fromJson(json["assigned_user"]) 
            : AssignedUser(
                id: '',
                firstName: '',
                lastName: '',
                email: '',
              ),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "asset_request_id": assetRequestId,
        "description": description,
        "warranty_status": warrantyStatus,
        "parts_required": List<dynamic>.from(partsRequired.map((x) => x)),
        "estimate_time": estimateTime.toIso8601String(),
        "assigned_to": assignedTo,
        "asset_id": assetId,
        "estimate_cost": estimateCost,
        "condition": condition,
        "status": status,
        "reason": reason,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "asset_request": assetRequest.toJson(),
        "asset": List<dynamic>.from(asset.map((x) => x.toJson())),
        "assigned_user": assignedUser.toJson(),
    };
}

class Asset {
    String id;
    dynamic serialNumber;
    String uniqueIdentifier;
    String categoryName;
    String categorySubType;
    List<dynamic> media;

    Asset({
        required this.id,
        required this.serialNumber,
        required this.uniqueIdentifier,
        required this.categoryName,
        required this.categorySubType,
        required this.media,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"],
        categoryName: json["category_name"],
        categorySubType: json["category_sub_type"],
        media: List<dynamic>.from(json["media"].map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
        "category_name": categoryName,
        "category_sub_type": categorySubType,
        "media": List<dynamic>.from(media.map((x) => x)),
    };
}

class AssetRequest {
    String assetRequestId;
    String requestType;
    dynamic description;
    String status;
    dynamic totalEstimatedCost;

    AssetRequest({
        required this.assetRequestId,
        required this.requestType,
        required this.description,
        required this.status,
        required this.totalEstimatedCost,
    });

    factory AssetRequest.fromJson(Map<String, dynamic> json) => AssetRequest(
        assetRequestId: json["asset_request_id"] ?? '',
        requestType: json["request_type"] ?? '',
        description: json["description"],
        status: json["status"] ?? '',
        totalEstimatedCost: json["total_estimated_cost"],
    );

    Map<String, dynamic> toJson() => {
        "asset_request_id": assetRequestId,
        "request_type": requestType,
        "description": description,
        "status": status,
        "total_estimated_cost": totalEstimatedCost,
    };
}

class AssignedUser {
    String id;
    String firstName;
    String lastName;
    String email;

    AssignedUser({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.email,
    });

    factory AssignedUser.fromJson(Map<String, dynamic> json) => AssignedUser(
        id: json["id"] ?? '',
        firstName: json["first_name"] ?? '',
        lastName: json["last_name"] ?? '',
        email: json["email"] ?? '',
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
    };
}
