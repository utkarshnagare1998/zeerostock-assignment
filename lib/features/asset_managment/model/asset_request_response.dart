// To parse this JSON data, do
//
//     final assetRequestResponse = assetRequestResponseFromJson(jsonString);

import 'dart:convert';

AssetRequestResponse assetRequestResponseFromJson(String str) => AssetRequestResponse.fromJson(json.decode(str));

String assetRequestResponseToJson(AssetRequestResponse data) => json.encode(data.toJson());

class AssetRequestResponse {
    String? message;
    List<Request>? requests;
    int? totalCount;
    int? page;
    int? limit;
    int? offset;

    AssetRequestResponse({
        this.message,
        this.requests,
        this.totalCount,
        this.page,
        this.limit,
        this.offset,
    });

    factory AssetRequestResponse.fromJson(Map<String, dynamic> json) => AssetRequestResponse(
        message: json["message"],
        requests: json["requests"] == null ? [] : List<Request>.from(json["requests"]!.map((x) => Request.fromJson(x))),
        totalCount: json["totalCount"],
        page: json["page"],
        limit: json["limit"],
        offset: json["offset"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "requests": requests == null ? [] : List<dynamic>.from(requests!.map((x) => x.toJson())),
        "totalCount": totalCount,
        "page": page,
        "limit": limit,
        "offset": offset,
    };
}

class Request {
    String? assetRequestId;
    String? clientId;
    String? userId;
    String? assetCategoryId;
    String? requestType;
    String? description;
    RequestStatus? status;
    String? priority;
    String? assignedTo;
    String? resolutionNotes;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;
    AssetCategory? assetCategory;
    List<Approver>? approvers;
    Asset? asset;
    DateTime? assignedDate;
    DateTime? returnDate;

    Request({
        this.assetRequestId,
        this.clientId,
        this.userId,
        this.assetCategoryId,
        this.requestType,
        this.description,
        this.status,
        this.priority,
        this.assignedTo,
        this.resolutionNotes,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.assetCategory,
        this.approvers,
        this.asset,
        this.assignedDate,
        this.returnDate,
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        assetRequestId: json["asset_request_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        assetCategoryId: json["asset_category_id"],
        requestType: json["request_type"],
        description: json["description"],
        status: requestStatusValues.map[json["status"]]!,
        priority: json["priority"],
        assignedTo: json["assigned_to"],
        resolutionNotes: json["resolution_notes"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        assetCategory: json["asset_category"] == null ? null : AssetCategory.fromJson(json["asset_category"]),
        approvers: json["approvers"] == null ? [] : List<Approver>.from(json["approvers"]!.map((x) => Approver.fromJson(x))),
        asset: json["asset"] == null ? null : Asset.fromJson(json["asset"]),
        assignedDate: json["assigned_date"] == null ? null : DateTime.parse(json["assigned_date"]),
        returnDate: json["return_date"] == null ? null : DateTime.parse(json["return_date"]),
    );

    Map<String, dynamic> toJson() => {
        "asset_request_id": assetRequestId,
        "client_id": clientId,
        "user_id": userId,
        "asset_category_id": assetCategoryId,
        "request_type": requestType,
        "description": description,
        "status": requestStatusValues.reverse[status],
        "priority": priority,
        "assigned_to": assignedTo,
        "resolution_notes": resolutionNotes,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "asset_category": assetCategory?.toJson(),
        "approvers": approvers == null ? [] : List<dynamic>.from(approvers!.map((x) => x.toJson())),
        "asset": asset?.toJson(),
        "assigned_date": "${assignedDate!.year.toString().padLeft(4, '0')}-${assignedDate!.month.toString().padLeft(2, '0')}-${assignedDate!.day.toString().padLeft(2, '0')}",
        "return_date": "${returnDate!.year.toString().padLeft(4, '0')}-${returnDate!.month.toString().padLeft(2, '0')}-${returnDate!.day.toString().padLeft(2, '0')}",
    };
}

class Approver {
    String? id;
    String? approverId;
    int? approvalOrder;
    ApproverStatus? status;
    String? remarks;

    Approver({
        this.id,
        this.approverId,
        this.approvalOrder,
        this.status,
        this.remarks,
    });

    factory Approver.fromJson(Map<String, dynamic> json) => Approver(
        id: json["id"],
        approverId: json["approver_id"],
        approvalOrder: json["approval_order"],
        status: approverStatusValues.map[json["status"]]!,
        remarks: json["remarks"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "approver_id": approverId,
        "approval_order": approvalOrder,
        "status": approverStatusValues.reverse[status],
        "remarks": remarks,
    };
}

enum ApproverStatus {
    APPROVED,
    PENDING,
    REJECTED
}

final approverStatusValues = EnumValues({
    "approved": ApproverStatus.APPROVED,
    "pending": ApproverStatus.PENDING,
    "rejected": ApproverStatus.REJECTED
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
        serialNumber: json["serial_number"],
        uniqueIdentifier: json["unique_identifier"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "serial_number": serialNumber,
        "unique_identifier": uniqueIdentifier,
    };
}

class AssetCategory {
    String? assetCategoryId;
    String? name;
    String? code;
    String? subType;

    AssetCategory({
        this.assetCategoryId,
        this.name,
        this.code,
        this.subType,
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

enum RequestStatus {
    ALLOCATED,
    PENDING,
    REJECTED
}

final requestStatusValues = EnumValues({
    "allocated": RequestStatus.ALLOCATED,
    "pending": RequestStatus.PENDING,
    "rejected": RequestStatus.REJECTED
});

class User {
    String? id;
    FirstName? firstName;
    LastName? lastName;
    Email? email;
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
        firstName: firstNameValues.map[json["first_name"]]!,
        lastName: lastNameValues.map[json["last_name"]]!,
        email: emailValues.map[json["email"]]!,
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstNameValues.reverse[firstName],
        "last_name": lastNameValues.reverse[lastName],
        "email": emailValues.reverse[email],
        "phone": phone,
    };
}

enum Email {
    RAO_GHUGE_GMAIL_COM
}

final emailValues = EnumValues({
    "rao.ghuge@gmail.com": Email.RAO_GHUGE_GMAIL_COM
});

enum FirstName {
    RAO
}

final firstNameValues = EnumValues({
    "Rao": FirstName.RAO
});

enum LastName {
    GHUGE
}

final lastNameValues = EnumValues({
    "Ghuge": LastName.GHUGE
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
