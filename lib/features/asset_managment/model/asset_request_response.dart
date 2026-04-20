
class AssetRequestResponse {
  bool? success;
  String? message;
  List<Request>? requests;
  int? totalCount;
  int? page;
  int? limit;
  int? offset;
  int? totalPages;

  AssetRequestResponse({
    this.success,
    this.message,
    this.requests,
    this.totalCount,
    this.page,
    this.limit,
    this.offset,
    this.totalPages,
  });

  factory AssetRequestResponse.fromJson(Map<String, dynamic> json) =>
      AssetRequestResponse(
        success: json["success"],
        message: json["message"],
        requests: json["requests"] == null
            ? []
            : List<Request>.from(
                json["requests"].map((x) => Request.fromJson(x))),
        totalCount: json["totalCount"] ?? json["total_count"],
        page: json["page"],
        limit: json["limit"],
        offset: json["offset"],
        totalPages: json["totalPages"] ?? json["total_pages"],
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "requests": requests == null
            ? []
            : List<dynamic>.from(requests!.map((x) => x.toJson())),
        "totalCount": totalCount,
        "page": page,
        "limit": limit,
        "offset": offset,
        "totalPages": totalPages,
      };
}

class Request {
  String? assetRequestId;
  String? clientId;
  String? userId;
  RequestType requestType;
  String? description;
  String? status;
  String? priority;
  String? resolutionNotes;
  dynamic totalEstimatedCost;
  String? requesterId;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  User? user;
  List<Item> items;
  Asset? asset;
  List<Detail> details;
  int? allocatedCount;
  DateTime? assignedDate;
  DateTime? returnDate;

  Request({
    this.assetRequestId,
    this.clientId,
    this.userId,
    required this.requestType,
    this.description,
    this.status,
    this.priority,
    this.resolutionNotes,
    this.totalEstimatedCost,
    this.requesterId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.user,
    required this.items,
    this.asset,
    required this.details,
    this.allocatedCount,
    this.assignedDate,
    this.returnDate,
  });

  factory Request.fromJson(Map<String, dynamic> json) {
    return Request(
      assetRequestId: json["asset_request_id"],
      clientId: json["client_id"],
      userId: json["user_id"],
      requestType: json["request_type"] == null
          ? RequestType.NEW
          : (requestTypeValues.map[json["request_type"]] ?? RequestType.NEW),
      description: json["description"],
      status: json["status"] ?? 'Unknown',
      priority: json["priority"] ?? 'Low',
      resolutionNotes: json["resolution_notes"],
      totalEstimatedCost: json["total_estimated_cost"],
      requesterId: json["requester_id"],
      createdBy: json["created_by"],
      updatedBy: json["updated_by"],
      createdAt: json["created_at"] == null
          ? null
          : DateTime.tryParse(json["created_at"]),
      updatedAt: json["updated_at"] == null
          ? null
          : DateTime.tryParse(json["updated_at"]),
      user: json["user"] == null ? null : User.fromJson(json["user"]),
      items: json["items"] == null
          ? []
          : List<Item>.from(json["items"].map((x) => Item.fromJson(x))),
      asset: json["asset"] == null ? null : Asset.fromJson(json["asset"]),
      details: json["details"] == null
          ? []
          : List<Detail>.from(json["details"].map((x) => Detail.fromJson(x))),
      allocatedCount: json["allocated_count"],
      assignedDate: json["assigned_date"] == null
          ? null
          : DateTime.tryParse(json["assigned_date"]),
      returnDate: json["return_date"] == null
          ? null
          : DateTime.tryParse(json["return_date"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "asset_request_id": assetRequestId,
        "client_id": clientId,
        "user_id": userId,
        "request_type": requestTypeValues.reverse[requestType],
        "description": description,
        "status": status,
        "priority": priority,
        "resolution_notes": resolutionNotes,
        "total_estimated_cost": totalEstimatedCost,
        "requester_id": requesterId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "items": List<dynamic>.from(items.map((x) => x.toJson())),
        "details": List<dynamic>.from(details.map((x) => x.toJson())),
        "asset": asset?.toJson(),
        "allocated_count": allocatedCount,
        "assigned_date": assignedDate?.toIso8601String(),
        "return_date": returnDate?.toIso8601String(),
      };
}

enum RequestType { NEW, REPAIR, RETIRED, RETURN, REPLACEMENT, REPLACE }

final requestTypeValues = EnumValues({
  "new": RequestType.NEW,
  "repair": RequestType.REPAIR,
  "retired": RequestType.RETIRED,
  "return": RequestType.RETURN,
  "replacement": RequestType.REPLACEMENT,
  "replace": RequestType.REPLACE,
});

class Asset {
  String? id;
  String? serialNumber;
  String? uniqueIdentifier;

  Asset({
    this.id,
    this.serialNumber,
    this.uniqueIdentifier,
  });

  factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        serialNumber: json["serial_number"]?.toString(),
        uniqueIdentifier: json["unique_identifier"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
      };
}

class Detail {
  Asset? asset;

  Detail({this.asset});

  factory Detail.fromJson(Map<String, dynamic> json) => Detail(
        asset: json["asset"] == null ? null : Asset.fromJson(json["asset"]),
      );

  Map<String, dynamic> toJson() => {
        "asset": asset?.toJson(),
      };
}

class Item {
  String? id;
  String? requestId;
  int? quantity;
  String? estimatedUnitCost;
  String? estimatedTotalCost;
  AssetCategory assetCategory;

  Item({
    this.id,
    this.requestId,
    this.quantity,
    this.estimatedUnitCost,
    this.estimatedTotalCost,
    required this.assetCategory,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json["id"],
        requestId: json["request_id"],
        quantity: json["quantity"],
        estimatedUnitCost: json["estimated_unit_cost"]?.toString(),
        estimatedTotalCost: json["estimated_total_cost"]?.toString(),
        assetCategory: json["asset_category"] == null
            ? AssetCategory()
            : AssetCategory.fromJson(json["asset_category"]),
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
  String? assetCategoryId;
  String? name;
  String? code;
  String? subType;
  String? clientId;
  String? description;
  Map<String, dynamic>? metadata;
  bool? isActive;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? createdBy;
  String? updatedBy;

  AssetCategory({
    this.assetCategoryId,
    this.name,
    this.code,
    this.subType,
    this.clientId,
    this.description,
    this.metadata,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
  });

  factory AssetCategory.fromJson(Map<String, dynamic> json) => AssetCategory(
        assetCategoryId: json["asset_category_id"],
        name: json["name"],
        code: json["code"],
        subType: json["sub_type"],
        clientId: json["client_id"],
        description: json["description"],
        metadata: json["metadata"] as Map<String, dynamic>?,
        isActive: json["is_active"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.tryParse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.tryParse(json["updated_at"]),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
      );

  Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "sub_type": subType,
        "client_id": clientId,
        "description": description,
        "metadata": metadata,
        "is_active": isActive,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "created_by": createdBy,
        "updated_by": updatedBy,
      };
}

class User {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;

  User({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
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

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}