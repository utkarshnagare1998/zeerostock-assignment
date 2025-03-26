// To parse this JSON data, do
//
//     final leaveModel = leaveModelFromJson(jsonString);

import 'dart:convert';

LeaveModel leaveModelFromJson(String str) => LeaveModel.fromJson(json.decode(str));

String leaveModelToJson(LeaveModel data) => json.encode(data.toJson());

class LeaveModel {
    String? message;
    List<LeaveConfig>? leaveConfigs;
    int? totalLeaveConfigs;
    int? totalPages;
    int? currentPage;

    LeaveModel({
        this.message,
        this.leaveConfigs,
        this.totalLeaveConfigs,
        this.totalPages,
        this.currentPage,
    });

    factory LeaveModel.fromJson(Map<String, dynamic> json) => LeaveModel(
        message: json["message"],
        leaveConfigs: json["leaveConfigs"] == null ? [] : List<LeaveConfig>.from(json["leaveConfigs"]!.map((x) => LeaveConfig.fromJson(x))),
        totalLeaveConfigs: json["totalLeaveConfigs"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "leaveConfigs": leaveConfigs == null ? [] : List<dynamic>.from(leaveConfigs!.map((x) => x.toJson())),
        "totalLeaveConfigs": totalLeaveConfigs,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class LeaveConfig {
    String? id;
    String? name;
    int? total;
    String? department;
    String? location;
    bool? carryForward;
    String? clientId;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    LeaveConfig({
        this.id,
        this.name,
        this.total,
        this.department,
        this.location,
        this.carryForward,
        this.clientId,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
    });

    factory LeaveConfig.fromJson(Map<String, dynamic> json) => LeaveConfig(
        id: json["id"],
        name: json["name"],
        total: json["total"],
        department: json["department"],
        location: json["location"],
        carryForward: json["carry_forward"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "total": total,
        "department": department,
        "location": location,
        "carry_forward": carryForward,
        "client_id": clientId,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}
