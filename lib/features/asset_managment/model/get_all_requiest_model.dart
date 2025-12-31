
class GetAllRequiersResponseModel {
    String message;
    List<Request> requests;
    int totalCount;
    int page;
    int limit;
    int offset;

    GetAllRequiersResponseModel({
        required this.message,
        required this.requests,
        required this.totalCount,
        required this.page,
        required this.limit,
        required this.offset,
    });

    factory GetAllRequiersResponseModel.fromJson(Map<String, dynamic> json) => GetAllRequiersResponseModel(
        message: json["message"] ?? '',
        requests: json["requests"] != null ? List<Request>.from(json["requests"].map((x) => Request.fromJson(x))) : [],
        totalCount: json["totalCount"] ?? 0,
        page: json["page"] ?? 1,
        limit: json["limit"] ?? 0,
        offset: json["offset"] ?? 0,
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
    dynamic description;
    Status status;
    Priority priority;
    dynamic resolutionNotes;
    dynamic totalEstimatedCost;
    String requesterId;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    User user;
    List<Item> items;
    Asset? asset;
    DateTime? assignedDate;
    dynamic returnDate;
    int allocatedCount;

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
        this.assignedDate,
        this.returnDate,
        required this.allocatedCount,
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        assetRequestId: json["asset_request_id"] ?? '',
        clientId: json["client_id"] ?? '',
        userId: json["user_id"] ?? '',
        requestType: requestTypeValues.map[json["request_type"]] ?? RequestType.NEW,
        description: json["description"],
        status: statusValues.map[json["status"]] ?? Status.PENDING,
        priority: priorityValues.map[json["priority"]] ?? Priority.MEDIUM,
        resolutionNotes: json["resolution_notes"],
        totalEstimatedCost: json["total_estimated_cost"],
        requesterId: json["requester_id"] ?? '',
        createdBy: json["created_by"] ?? '',
        updatedBy: json["updated_by"] ?? '',
        createdAt: json["created_at"] != null ? DateTime.parse(json["created_at"]) : DateTime.now(),
        updatedAt: json["updated_at"] != null ? DateTime.parse(json["updated_at"]) : DateTime.now(),
        user: json["user"] != null ? User.fromJson(json["user"]) : User.fromJson({"id": "", "first_name": "", "last_name": "", "email": "", "phone": ""}),
        items: json["items"] != null ? List<Item>.from(json["items"].map((x) => Item.fromJson(x))) : [],
        asset: json["asset"] == null ? null : Asset.fromJson(json["asset"]),
        assignedDate: json["assigned_date"] == null ? null : DateTime.parse(json["assigned_date"]),
        returnDate: json["return_date"],
        allocatedCount: json["allocated_count"] ?? 0,
    );

    Map<String, dynamic> toJson() => {
        "asset_request_id": assetRequestId,
        "client_id": clientId,
        "user_id": userId,
        "request_type": requestTypeValues.reverse[requestType],
        "description": description,
        "status": statusValues.reverse[status],
        "priority": priorityValues.reverse[priority],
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
        "assigned_date": "${assignedDate!.year.toString().padLeft(4, '0')}-${assignedDate!.month.toString().padLeft(2, '0')}-${assignedDate!.day.toString().padLeft(2, '0')}",
        "return_date": returnDate,
        "allocated_count": allocatedCount,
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
        id: json["id"] ?? '',
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"] ?? '',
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
        id: json["id"] ?? '',
        requestId: json["request_id"] ?? '',
        quantity: json["quantity"] ?? 0,
        estimatedUnitCost: json["estimated_unit_cost"],
        estimatedTotalCost: json["estimated_total_cost"],
        assetCategory: json["asset_category"] != null ? AssetCategory.fromJson(json["asset_category"]) : AssetCategory.fromJson({"asset_category_id": "", "name": "", "code": "", "sub_type": null}),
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
        assetCategoryId: json["asset_category_id"] ?? '',
        name: json["name"] ?? '',
        code: json["code"] ?? '',
        subType: json["sub_type"],
    );

    Map<String, dynamic> toJson() => {
        "asset_category_id": assetCategoryId,
        "name": name,
        "code": code,
        "sub_type": subType,
    };
}

enum Priority {
    HIGH,
    LOW,
    MEDIUM
}

final priorityValues = EnumValues({
    "high": Priority.HIGH,
    "low": Priority.LOW,
    "medium": Priority.MEDIUM
});

enum RequestType {
    NEW,
    RETIRED,
    REPAIR
}

final requestTypeValues = EnumValues({
    "new": RequestType.NEW,
    "retired": RequestType.RETIRED
});

enum Status {
    ALLOCATED,
    APPROVED,
    PENDING,
    PENDING_APPROVAL,
    REJECTED,
    IN_PROGRESS,
    RESOLVED,
    REPAIRED,
    DISALLOCATED,
    RETURNED,
    REPLACED
}

final statusValues = EnumValues({
    "allocated": Status.ALLOCATED,
    "approved": Status.APPROVED,
    "pending": Status.PENDING,
    "pending_approval": Status.PENDING_APPROVAL,
    "rejected": Status.REJECTED,
    "in_progress": Status.IN_PROGRESS,
    "resolved": Status.RESOLVED,
    "repaired": Status.REPAIRED,
    "disallocated": Status.DISALLOCATED,
    "returned": Status.RETURNED,
    "replaced": Status.REPLACED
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

    factory User.fromJson(Map<String, dynamic> json) {
      // Handle firstName - can be enum, string, or null
      FirstName firstName;
      if (json["first_name"] == null) {
        firstName = FirstName.DHANASHRI;
      } else if (json["first_name"] is String) {
        final nameStr = json["first_name"] as String;
        firstName = firstNameValues.map[nameStr] ?? FirstName.DHANASHRI;
      } else {
        firstName = firstNameValues.map[json["first_name"]] ?? FirstName.DHANASHRI;
      }
      
      // Handle lastName - can be enum, string, or null
      LastName lastName;
      if (json["last_name"] == null) {
        lastName = LastName.GHUGE;
      } else if (json["last_name"] is String) {
        final nameStr = json["last_name"] as String;
        lastName = lastNameValues.map[nameStr] ?? LastName.GHUGE;
      } else {
        lastName = lastNameValues.map[json["last_name"]] ?? LastName.GHUGE;
      }
      
      // Handle email - can be enum, string, or null
      Email email;
      if (json["email"] == null) {
        email = Email.DHANASHRI_1_BAAPCOMPANY_COM;
      } else if (json["email"] is String) {
        final emailStr = json["email"] as String;
        email = emailValues.map[emailStr] ?? Email.DHANASHRI_1_BAAPCOMPANY_COM;
      } else {
        email = emailValues.map[json["email"]] ?? Email.DHANASHRI_1_BAAPCOMPANY_COM;
      }
      
      // Handle phone - can be enum, string, or null
      Phone phone;
      if (json["phone"] == null) {
        phone = Phone.THE_70208048771;
      } else if (json["phone"] is String) {
        final phoneStr = json["phone"] as String;
        phone = phoneValues.map[phoneStr] ?? Phone.THE_70208048771;
      } else {
        phone = phoneValues.map[json["phone"]] ?? Phone.THE_70208048771;
      }
      
      return User(
        id: json["id"] ?? '',
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
      );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstNameValues.reverse[firstName],
        "last_name": lastNameValues.reverse[lastName],
        "email": emailValues.reverse[email],
        "phone": phoneValues.reverse[phone],
    };
}

enum Email {
    DHANASHRI_1_BAAPCOMPANY_COM,
    RAO_GHUGE_GMAIL_COM
}

final emailValues = EnumValues({
    "dhanashri+1@baapcompany.com": Email.DHANASHRI_1_BAAPCOMPANY_COM,
    "rao.ghuge@gmail.com": Email.RAO_GHUGE_GMAIL_COM
});

enum FirstName {
    DHANASHRI,
    RAO
}

final firstNameValues = EnumValues({
    "Dhanashri": FirstName.DHANASHRI,
    "Rao": FirstName.RAO
});

enum LastName {
    GHUGE,
    GUNJAL
}

final lastNameValues = EnumValues({
    "Ghuge": LastName.GHUGE,
    "Gunjal": LastName.GUNJAL
});

enum Phone {
    THE_70208048771,
    THE_8689988686
}

final phoneValues = EnumValues({
    "7020804877+1": Phone.THE_70208048771,
    "8689988686": Phone.THE_8689988686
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
