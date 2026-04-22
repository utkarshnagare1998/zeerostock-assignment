
class AssetRequestDetailsModel {
    String message;
    Request request;

    AssetRequestDetailsModel({
        required this.message,
        required this.request,
    });

    factory AssetRequestDetailsModel.fromJson(Map<String, dynamic> json) => AssetRequestDetailsModel(
        message: json["message"]?.toString() ?? "",
        request: Request.fromJson(json["request"] ?? {}),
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
    RequestedBy requestedBy;
    List<Item> items;
    List<Allocation> allocations;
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
        required this.requestedBy,
        required this.items,
        required this.allocations,
        required this.details,
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        assetRequestId: json["asset_request_id"]?.toString() ?? "",
        clientId: json["client_id"]?.toString() ?? "",
        userId: json["user_id"]?.toString() ?? "",
        requestType: json["request_type"]?.toString() ?? "",
        description: json["description"],
        status: json["status"]?.toString() ?? "",
        priority: json["priority"]?.toString() ?? "",
        resolutionNotes: json["resolution_notes"],
        totalEstimatedCost: json["total_estimated_cost"],
        requesterId: json["requester_id"]?.toString() ?? "",
        createdBy: json["created_by"]?.toString() ?? "",
        updatedBy: json["updated_by"]?.toString() ?? "",
        createdAt: json["created_at"] == null 
            ? DateTime.now() 
            : DateTime.tryParse(json["created_at"]) ?? DateTime.now(),
        updatedAt: json["updated_at"] == null 
            ? DateTime.now() 
            : DateTime.tryParse(json["updated_at"]) ?? DateTime.now(),
        user: User.fromJson(json["user"] ?? {}),  
        requestedBy: RequestedBy.fromJson(json["requested_by"] ?? {}),
        items: json["items"] == null 
            ? [] 
            : List<Item>.from(json["items"].map((x) => Item.fromJson(x))),
        allocations: json["allocations"] == null 
            ? [] 
            : List<Allocation>.from(json["allocations"].map((x) => Allocation.fromJson(x))),
        details: json["details"] == null ? [] : List<Detail>.from(json["details"].map((x) => Detail.fromJson(x))),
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
        "requested_by": requestedBy.toJson(),
        "items": List<dynamic>.from(items.map((x) => x.toJson())),
        "allocations": List<dynamic>.from(allocations.map((x) => x.toJson())),
        "details": List<dynamic>.from(details.map((x) => x.toJson())),
    };
}


class Allocation {
    String id;
    String assetId;
    DateTime assignedDate;
    dynamic returnDate;
    String status;
    Asset asset;

    Allocation({
        required this.id,
        required this.assetId,
        required this.assignedDate,
        required this.returnDate,
        required this.status,
        required this.asset,
    });

    factory Allocation.fromJson(Map<String, dynamic> json) => Allocation(
        id: json["id"]?.toString() ?? "",
        assetId: json["asset_id"]?.toString() ?? "",
        assignedDate: json["assigned_date"] == null 
            ? DateTime.now() 
            : DateTime.tryParse(json["assigned_date"]) ?? DateTime.now(),
        returnDate: json["return_date"],
        status: json["status"]?.toString() ?? "",
        asset: Asset.fromJson(json["asset"] ?? {}),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "asset_id": assetId,
        "assigned_date": "${assignedDate.year.toString().padLeft(4, '0')}-${assignedDate.month.toString().padLeft(2, '0')}-${assignedDate.day.toString().padLeft(2, '0')}",
        "return_date": returnDate,
        "status": status,
        "asset": asset.toJson(),
    };
}
class Detail {
    Asset asset;

    Detail({
        required this.asset,
    });

    factory Detail.fromJson(Map<String, dynamic> json) => Detail(
        asset: Asset.fromJson(json["asset"] ?? {}),
    );

    Map<String, dynamic> toJson() => {
        "asset": asset.toJson(),
    };
}

class Asset {
    String id;
    String? serialNumber;
    String status;
    String uniqueIdentifier;
    AssetCategory assetCategory;

    Asset({
        required this.id,
        required this.serialNumber,
        required this.status,
        required this.uniqueIdentifier,
        required this.assetCategory,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"]?.toString() ?? "",
        serialNumber: json["serial_number"]?.toString(),
        status: json["status"]?.toString() ?? "",
        uniqueIdentifier: json["unique_identifier"]?.toString() ?? "",
        assetCategory: AssetCategory.fromJson(json["asset_category"] ?? {}),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "status": status,
        "unique_identifier": uniqueIdentifier,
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
        assetCategoryId: json["asset_category_id"]?.toString() ?? "",
        name: json["name"]?.toString() ?? "",
        code: json["code"]?.toString() ?? "",
        subType: json["sub_type"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "sub_type": subType,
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
        id: json["id"]?.toString() ?? "",
        requestId: json["request_id"]?.toString() ?? "",
        quantity: json["quantity"] ?? 0,
        estimatedUnitCost: json["estimated_unit_cost"],
        estimatedTotalCost: json["estimated_total_cost"],
        assetCategory: AssetCategory.fromJson(json["asset_category"] ?? {}),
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
class User {
    String id;
    String firstName;
    dynamic middleName;
    String lastName;
    String email;
    String phone;

    User({
        required this.id,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
        required this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"]?.toString() ?? "",
        firstName: json["first_name"]?.toString() ?? "",
        middleName: json["middle_name"],
        lastName: json["last_name"]?.toString() ?? "",
        email: json["email"]?.toString() ?? "",
        phone: json["phone"]?.toString() ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}

class RequestedBy {
    String id;
    String firstName;
    dynamic middleName;
    String lastName;
    String email;
    String phone;

    RequestedBy({
        required this.id,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
        required this.phone,
    });

    factory RequestedBy.fromJson(Map<String, dynamic> json) => RequestedBy(
        id: json["id"]?.toString() ?? "",
        firstName: json["first_name"]?.toString() ?? "",
        middleName: json["middle_name"],
        lastName: json["last_name"]?.toString() ?? "",
        email: json["email"]?.toString() ?? "",
        phone: json["phone"]?.toString() ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}
