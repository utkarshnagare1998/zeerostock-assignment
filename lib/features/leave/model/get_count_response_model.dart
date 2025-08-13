// To parse this JSON data, do
//
//     final leaveCountResponseModel = leaveCountResponseModelFromJson(jsonString);

import 'dart:convert';

LeaveCountResponseModel leaveCountResponseModelFromJson(String str) => LeaveCountResponseModel.fromJson(json.decode(str));

String leaveCountResponseModelToJson(LeaveCountResponseModel data) => json.encode(data.toJson());

class LeaveCountResponseModel {
    bool? success;
    String? message;
    List<LeaveStatistic>? leaveStatistics;
    LeaveCount? leaveCount;

    LeaveCountResponseModel({
        this.success,
        this.message,
        this.leaveStatistics,
        this.leaveCount,
    });

    factory LeaveCountResponseModel.fromJson(Map<String, dynamic> json) => LeaveCountResponseModel(
        success: json["success"],
        message: json["message"],
        leaveStatistics: json["leaveStatistics"] == null ? [] : List<LeaveStatistic>.from(json["leaveStatistics"]!.map((x) => LeaveStatistic.fromJson(x))),
        leaveCount: json["leaveCount"] == null ? null : LeaveCount.fromJson(json["leaveCount"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "leaveStatistics": leaveStatistics == null ? [] : List<dynamic>.from(leaveStatistics!.map((x) => x.toJson())),
        "leaveCount": leaveCount?.toJson(),
    };
}

class LeaveCount {
    int? paid;
    int? unpaid;
    int? total;

    LeaveCount({
        this.paid,
        this.unpaid,
        this.total,
    });

    factory LeaveCount.fromJson(Map<String, dynamic> json) => LeaveCount(
        paid: json["paid"],
        unpaid: json["unpaid"],
        total: json["total"],
    );

    Map<String, dynamic> toJson() => {
        "paid": paid,
        "unpaid": unpaid,
        "total": total,
    };
}

class LeaveStatistic {
    String? leaveType;
    int? total;
    int? taken;
    int? remaining;

    LeaveStatistic({
        this.leaveType,
        this.total,
        this.taken,
        this.remaining,
    });

    factory LeaveStatistic.fromJson(Map<String, dynamic> json) => LeaveStatistic(
        leaveType: json["leave_type"],
        total: json["total"],
        taken: json["taken"],
        remaining: json["remaining"],
    );

    Map<String, dynamic> toJson() => {
        "leave_type": leaveType,
        "total": total,
        "taken": taken,
        "remaining": remaining,
    };
}
