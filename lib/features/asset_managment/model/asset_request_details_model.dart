
class AssetRequestDetailsModel {
    String message;
    Request request;

    AssetRequestDetailsModel({
        required this.message,
        required this.request,
    });

    factory AssetRequestDetailsModel.fromJson(Map<String, dynamic> json) => AssetRequestDetailsModel(
        message: json["message"],
        request: Request.fromJson(json["request"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "request": request.toJson(),
    };
}

class Request {
    String assetRequestId;
    String clientId;
    String userId;
    String requestType;
    dynamic description;
    String status;
    String priority;
    dynamic resolutionNotes;
    dynamic totalEstimatedCost;
    String requesterId;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    User user;
    List<Item> items;
    List<dynamic> allocations;
    List<Detail> details;

    Request({
        required this.assetRequestId,
        required this.clientId,
        required this.userId,
        required this.requestType,
        required this.description,
        required this.status,
        required this.priority,
        required this.resolutionNotes,
        required this.totalEstimatedCost,
        required this.requesterId,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.user,
        required this.items,
        required this.allocations,
            required this.details,
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        assetRequestId: json["asset_request_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        requestType: json["request_type"],
        description: json["description"],
        status: json["status"],
        priority: json["priority"],
        resolutionNotes: json["resolution_notes"],
        totalEstimatedCost: json["total_estimated_cost"],
        requesterId: json["requester_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        user: User.fromJson(json["user"]),
        items: List<Item>.from(json["items"].map((x) => Item.fromJson(x))),
        allocations: List<dynamic>.from(json["allocations"].map((x) => x)),
         details: List<Detail>.from(json["details"].map((x) => Detail.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "asset_request_id": assetRequestId,
        "client_id": clientId,
        "user_id": userId,
        "request_type": requestType,
        "description": description,
        "status": status,
        "priority": priority,
        "resolution_notes": resolutionNotes,
        "total_estimated_cost": totalEstimatedCost,
        "requester_id": requesterId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "user": user.toJson(),
        "items": List<dynamic>.from(items.map((x) => x.toJson())),
        "allocations": List<dynamic>.from(allocations.map((x) => x)),
          "details": List<dynamic>.from(details.map((x) => x.toJson())),
    };
}
class Detail {
    Asset asset;

    Detail({
        required this.asset,
    });

    factory Detail.fromJson(Map<String, dynamic> json) => Detail(
        asset: Asset.fromJson(json["asset"]),
    );

    Map<String, dynamic> toJson() => {
        "asset": asset.toJson(),
    };
}
class Asset {
    String id;
    dynamic serialNumber;
    String status;
    String uniqueIdentifier;

    Asset({
        required this.id,
        required this.serialNumber,
        required this.status,
        required this.uniqueIdentifier,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        serialNumber: json["serial_number"],
        status: json["status"],
        uniqueIdentifier: json["unique_identifier"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "status": status,
        "unique_identifier": uniqueIdentifier,
    };
}


class Item {
    String id;
    String requestId;
    int quantity;
    dynamic estimatedUnitCost;
    dynamic estimatedTotalCost;
    AssetCategory assetCategory;

    Item({
        required this.id,
        required this.requestId,
        required this.quantity,
        required this.estimatedUnitCost,
        required this.estimatedTotalCost,
        required this.assetCategory,
    });

    factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json["id"],
        requestId: json["request_id"],
        quantity: json["quantity"],
        estimatedUnitCost: json["estimated_unit_cost"],
        estimatedTotalCost: json["estimated_total_cost"],
        assetCategory: AssetCategory.fromJson(json["asset_category"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "request_id": requestId,
        "quantity": quantity,
        "estimated_unit_cost": estimatedUnitCost,
        "estimated_total_cost": estimatedTotalCost,
        "asset_category": assetCategory.toJson(),
    };
}

class AssetCategory {
    String assetCategoryId;
    String name;
    String code;
    dynamic subType;

    AssetCategory({
        required this.assetCategoryId,
        required this.name,
        required this.code,
        required this.subType,
    });

    factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        code: json["code"],
        subType: json["sub_type"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "sub_type": subType,
    };
}

class User {
    String id;
    String firstName;
    String lastName;
    String email;
    String phone;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.email,
        required this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}
