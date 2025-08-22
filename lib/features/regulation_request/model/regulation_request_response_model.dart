// To parse this JSON data, do
//
//     final regulationRequestResponseModel = regulationRequestResponseModelFromJson(jsonString);

import 'dart:convert';

RegulationRequestResponseModel regulationRequestResponseModelFromJson(String str) => RegulationRequestResponseModel.fromJson(json.decode(str));

String regulationRequestResponseModelToJson(RegulationRequestResponseModel data) => json.encode(data.toJson());

class RegulationRequestResponseModel {
    bool? success;
    String? message;
    List<RegularizationRequest>? regularizationRequest;
    int? totalRegularizationRequest;
    int? totalPages;
    int? currentPage;

    RegulationRequestResponseModel({
        this.success,
        this.message,
        this.regularizationRequest,
        this.totalRegularizationRequest,
        this.totalPages,
        this.currentPage,
    });

    factory RegulationRequestResponseModel.fromJson(Map<String, dynamic> json) => RegulationRequestResponseModel(
        success: json["success"],
        message: json["message"],
        regularizationRequest: json["regularizationRequest"] == null ? [] : List<RegularizationRequest>.from(json["regularizationRequest"]!.map((x) => RegularizationRequest.fromJson(x))),
        totalRegularizationRequest: json["totalRegularizationRequest"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "regularizationRequest": regularizationRequest == null ? [] : List<dynamic>.from(regularizationRequest!.map((x) => x.toJson())),
        "totalRegularizationRequest": totalRegularizationRequest,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class RegularizationRequest {
    String? id;
    String? clientId;
    List<String>? approverBy;
    String? createdBy;
    dynamic updatedBy;
    DateTime? inTime;
    DateTime? outTime;
    DateTime? date;
    String? reason;
    String? status;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? userId;
    User? user;

    RegularizationRequest({
        this.id,
        this.clientId,
        this.approverBy,
        this.createdBy,
        this.updatedBy,
        this.inTime,
        this.outTime,
        this.date,
        this.reason,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.userId,
        this.user,
    });

    factory RegularizationRequest.fromJson(Map<String, dynamic> json) => RegularizationRequest(
        id: json["id"],
        clientId: json["client_id"],
        approverBy: json["approver_by"] == null ? [] : List<String>.from(json["approver_by"]!.map((x) => x)),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        inTime: json["in_time"] == null ? null : DateTime.parse(json["in_time"]),
        outTime: json["out_time"] == null ? null : DateTime.parse(json["out_time"]),
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        reason: json["reason"],
        status: json["status"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        userId: json["user_id"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "approver_by": approverBy == null ? [] : List<dynamic>.from(approverBy!.map((x) => x)),
        "created_by": createdBy,
        "updated_by": updatedBy,
        "in_time": inTime?.toIso8601String(),
        "out_time": outTime?.toIso8601String(),
        "date": date?.toIso8601String(),
        "reason": reason,
        "status": status,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user_id": userId,
        "user": user?.toJson(),
    };
}

class User {
    String? name;
    dynamic profileImage;

    User({
        this.name,
        this.profileImage,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "profile_image": profileImage,
    };
}
