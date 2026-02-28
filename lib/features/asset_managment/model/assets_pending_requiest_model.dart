// To parse this JSON data, do
//
//     final assetsPendingRequiersResponseModel = assetsPendingRequiersResponseModelFromJson(jsonString);

import 'dart:convert';

AssetsPendingRequiersResponseModel assetsPendingRequiersResponseModelFromJson(String str) => AssetsPendingRequiersResponseModel.fromJson(json.decode(str));

String assetsPendingRequiersResponseModelToJson(AssetsPendingRequiersResponseModel data) => json.encode(data.toJson());

class AssetsPendingRequiersResponseModel {
    String? message;
    List<Request>? requests;
    int? totalCount;
    int? page;
    int? limit;
    int? offset;

    AssetsPendingRequiersResponseModel({
        this.message,
        this.requests,
        this.totalCount,
        this.page,
        this.limit,
        this.offset,
    });

    factory AssetsPendingRequiersResponseModel.fromJson(Map<String, dynamic> json) => AssetsPendingRequiersResponseModel(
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
    dynamic description;
    String? status;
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
    dynamic asset;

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
    });

    factory Request.fromJson(Map<String, dynamic> json) => Request(
        assetRequestId: json["asset_request_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        assetCategoryId: json["asset_category_id"],
        requestType: json["request_type"],
        description: json["description"],
        status: json["status"],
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
        asset: json["asset"],
    );

    Map<String, dynamic> toJson() => {
        "asset_request_id": assetRequestId,
        "client_id": clientId,
        "user_id": userId,
        "asset_category_id": assetCategoryId,
        "request_type": requestType,
        "description": description,
        "status": status,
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
        "asset": asset,
    };
}

class Approver {
    String? id;
    String? approverId;
    int? approvalOrder;
    String? status;
    dynamic remarks;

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
        status: json["status"],
        remarks: json["remarks"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "approver_id": approverId,
        "approval_order": approvalOrder,
        "status": status,
        "remarks": remarks,
    };
}

class AssetCategory {
    String? assetCategoryId;
    String? name;
    String? code;
    dynamic subType;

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

class User {
    String? id;
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;
    String? phone;

    User({
        this.id,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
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
