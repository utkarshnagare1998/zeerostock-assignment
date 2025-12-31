// To parse this JSON data, do
//
//     final assetRequestResponse = assetRequestResponseFromJson(jsonString);

import 'dart:convert';

AssetRequestResponse assetRequestResponseFromJson(String str) => AssetRequestResponse.fromJson(json.decode(str));

String assetRequestResponseToJson(AssetRequestResponse data) => json.encode(data.toJson());

class AssetRequestResponse {
    String message;
    List<Request> requests;
    int totalCount;
    int page;
    int limit;
    int offset;

    AssetRequestResponse({
        required this.message,
        required this.requests,
        required this.totalCount,
        required this.page,
        required this.limit,
        required this.offset,
    });

    factory AssetRequestResponse.fromJson(Map<String, dynamic> json) => AssetRequestResponse(
        message: json["message"],
        requests: List<Request>.from(json["requests"].map((x) => Request.fromJson(x))),
        totalCount: json["totalCount"],
        page: json["page"],
        limit: json["limit"],
        offset: json["offset"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "requests": List<dynamic>.from(requests.map((x) => x.toJson())),
        "totalCount": totalCount,
        "page": page,
        "limit": limit,
        "offset": offset,
    };
}

class Request {
    String assetRequestId;
    String clientId;
    String userId;
    RequestType requestType;
    String? description;
    Status status;
    String priority;
    String? resolutionNotes;
    dynamic totalEstimatedCost;
    String requesterId;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    User user;
    List<Item> items;
    Asset? asset;
    int allocatedCount;
    DateTime? assignedDate;
    dynamic returnDate;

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
        required this.asset,
        required this.allocatedCount,
        this.assignedDate,
        this.returnDate,
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        assetRequestId: json["asset_request_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        requestType: requestTypeValues.map[json["request_type"]]!,
        description: json["description"],
        status: statusValues.map[json["status"]]!,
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
        asset: json["asset"] == null ? null : Asset.fromJson(json["asset"]),
        allocatedCount: json["allocated_count"],
        assignedDate: json["assigned_date"] == null ? null : DateTime.parse(json["assigned_date"]),
        returnDate: json["return_date"],
    );

    Map<String, dynamic> toJson() => {
        "asset_request_id": assetRequestId,
        "client_id": clientId,
        "user_id": userId,
        "request_type": requestTypeValues.reverse[requestType],
        "description": description,
        "status": statusValues.reverse[status],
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
        "asset": asset?.toJson(),
        "allocated_count": allocatedCount,
        "assigned_date": "${assignedDate!.year.toString().padLeft(4, '0')}-${assignedDate!.month.toString().padLeft(2, '0')}-${assignedDate!.day.toString().padLeft(2, '0')}",
        "return_date": returnDate,
    };
}

class Asset {
    String id;
    dynamic serialNumber;
    String uniqueIdentifier;

    Asset({
        required this.id,
        required this.serialNumber,
        required this.uniqueIdentifier,
    });

    factory Asset.fromJson(Map<String, dynamic> json) => Asset(
        id: json["id"],
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
    };
}

class Item {
    String id;
    String requestId;
    int? quantity;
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
    String? subType;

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

enum RequestType {
    NEW,
    REPAIR
}

final requestTypeValues = EnumValues({
    "new": RequestType.NEW,
    "repair": RequestType.REPAIR
});

enum Status {
    ALLOCATED,
    APPROVED,
    REPAIRED
}

final statusValues = EnumValues({
    "allocated": Status.ALLOCATED,
    "approved": Status.APPROVED,
    "repaired": Status.REPAIRED
});

class User {
    String id;
    FirstName firstName;
    LastName lastName;
    Email email;
    Phone phone;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.email,
        required this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: firstNameValues.map[json["first_name"]]!,
        lastName: lastNameValues.map[json["last_name"]]!,
        email: emailValues.map[json["email"]]!,
        phone: phoneValues.map[json["phone"]]!,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstNameValues.reverse[firstName],
        "last_name": lastNameValues.reverse[lastName],
        "email": emailValues.reverse[email],
        "phone": phoneValues.reverse[phone],
    };
}

enum Email {
    DHANASHRI_1_BAAPCOMPANY_COM
}

final emailValues = EnumValues({
    "dhanashri+1@baapcompany.com": Email.DHANASHRI_1_BAAPCOMPANY_COM
});

enum FirstName {
    DHANASHRI
}

final firstNameValues = EnumValues({
    "Dhanashri": FirstName.DHANASHRI
});

enum LastName {
    GUNJAL
}

final lastNameValues = EnumValues({
    "Gunjal": LastName.GUNJAL
});

enum Phone {
    THE_70208048771
}

final phoneValues = EnumValues({
    "7020804877+1": Phone.THE_70208048771
});

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
