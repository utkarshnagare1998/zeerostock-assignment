
class LeaveCountResponseModel {
    bool? success;
    String? message;
    List<LeaveStatistic>? leaveStatistics;

    LeaveCountResponseModel({
        this.success,
        this.message,
        this.leaveStatistics,
    });

    factory LeaveCountResponseModel.fromJson(Map<String, dynamic> json) => LeaveCountResponseModel(
        success: json["success"],
        message: json["message"],
        leaveStatistics: json["leaveStatistics"] == null ? [] : List<LeaveStatistic>.from(json["leaveStatistics"]!.map((x) => LeaveStatistic.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "leaveStatistics": leaveStatistics == null ? [] : List<dynamic>.from(leaveStatistics!.map((x) => x.toJson())),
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
