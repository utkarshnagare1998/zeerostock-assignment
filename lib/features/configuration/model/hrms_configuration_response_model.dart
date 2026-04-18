
class HrmsConfigurationResponseModel {
    bool success;
    Config config;

    HrmsConfigurationResponseModel({
        required this.success,
        required this.config,
    });

    factory HrmsConfigurationResponseModel.fromJson(Map<String, dynamic> json) => HrmsConfigurationResponseModel(
        success: json["success"],
        config: Config.fromJson(json["config"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "config": config.toJson(),
    };
}

class Config {
    String id;
    String name;
    String clientId;
    String departmentId;
    String locationId;
    dynamic shiftId;
    String workingHoursPerDay;
    int noOfWorkingDaysPerWeek;
    String weeklyWorkingDaysList;
    String weeklyWorkingHours;
    String monthlyWorkingHours;
    int probationPeriodDurationInDays;
    bool leaveAllowedDuringProbation;
    bool applyWfhToExistingUsers;
    String halfDayHoursThreshold;
    int lateMarkAllowanceMinutes;
    int maxLateMarksAllowedPerMonth;
    bool isSandwichLeaveApplicable;
    int maxBreakAdjustmentPerDay;
    int maxBreakAdjustmentDaysLimit;
    bool isAttendanceBreakAdjustmentEnabled;
    dynamic breakAdjustmentFrequency;
    int totalWfoDays;
    int totalWfhDays;
    String hybridCycleType;
    bool isHybrid;
    bool allowRemoteWithGeofencing;
    bool isEnabled;
    bool isDeleted;
    bool isActive;
    List<String> attendanceType;
    DateTime effectiveFrom;
    dynamic effectiveTo;
    bool isFlexibleWeeklyOff;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;

    Config({
        required this.id,
        required this.name,
        required this.clientId,
        required this.departmentId,
        required this.locationId,
        required this.shiftId,
        required this.workingHoursPerDay,
        required this.noOfWorkingDaysPerWeek,
        required this.weeklyWorkingDaysList,
        required this.weeklyWorkingHours,
        required this.monthlyWorkingHours,
        required this.probationPeriodDurationInDays,
        required this.leaveAllowedDuringProbation,
        required this.applyWfhToExistingUsers,
        required this.halfDayHoursThreshold,
        required this.lateMarkAllowanceMinutes,
        required this.maxLateMarksAllowedPerMonth,
        required this.isSandwichLeaveApplicable,
        required this.maxBreakAdjustmentPerDay,
        required this.maxBreakAdjustmentDaysLimit,
        required this.isAttendanceBreakAdjustmentEnabled,
        required this.breakAdjustmentFrequency,
        required this.totalWfoDays,
        required this.totalWfhDays,
        required this.hybridCycleType,
        required this.isHybrid,
        required this.allowRemoteWithGeofencing,
        required this.isEnabled,
        required this.isDeleted,
        required this.isActive,
        required this.attendanceType,
        required this.effectiveFrom,
        required this.effectiveTo,
        required this.isFlexibleWeeklyOff,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Config.fromJson(Map<String, dynamic> json) => Config(
        id: json["id"],
        name: json["name"],
        clientId: json["client_id"],
        departmentId: json["department_id"],
        locationId: json["location_id"],
        shiftId: json["shift_id"],
        workingHoursPerDay: json["working_hours_per_day"],
        noOfWorkingDaysPerWeek: json["no_of_working_days_per_week"],
        weeklyWorkingDaysList: json["weekly_working_days_list"],
        weeklyWorkingHours: json["weekly_working_hours"],
        monthlyWorkingHours: json["monthly_working_hours"],
        probationPeriodDurationInDays: json["probation_period_duration_in_days"],
        leaveAllowedDuringProbation: json["leave_allowed_during_probation"],
        applyWfhToExistingUsers: json["apply_wfh_to_existing_users"],
        halfDayHoursThreshold: json["half_day_hours_threshold"],
        lateMarkAllowanceMinutes: json["late_mark_allowance_minutes"],
        maxLateMarksAllowedPerMonth: json["max_late_marks_allowed_per_month"],
        isSandwichLeaveApplicable: json["is_sandwich_leave_applicable"],
        maxBreakAdjustmentPerDay: json["max_break_adjustment_per_day"],
        maxBreakAdjustmentDaysLimit: json["max_break_adjustment_days_limit"],
        isAttendanceBreakAdjustmentEnabled: json["is_attendance_break_adjustment_enabled"],
        breakAdjustmentFrequency: json["break_adjustment_frequency"],
        totalWfoDays: json["total_wfo_days"],
        totalWfhDays: json["total_wfh_days"],
        hybridCycleType: json["hybrid_cycle_type"],
        isHybrid: json["is_hybrid"] == true || json["is_hybrid"] == "true" || json["is_hybrid"].toString() == "1",
        allowRemoteWithGeofencing: json["allow_remote_with_geofencing"] == true || json["allow_remote_with_geofencing"] == "true" || json["allow_remote_with_geofencing"].toString() == "1",
        isEnabled: json["is_enabled"] == true || json["is_enabled"] == "true" || json["is_enabled"].toString() == "1",
        isDeleted: json["is_deleted"] == true || json["is_deleted"] == "true" || json["is_deleted"].toString() == "1",
        isActive: json["is_active"] == true || json["is_active"] == "true" || json["is_active"].toString() == "1",
        attendanceType: List<String>.from(json["attendance_type"].map((x) => x)),
        effectiveFrom: DateTime.parse(json["effective_from"]),
        effectiveTo: json["effective_to"],
        isFlexibleWeeklyOff: json["is_flexible_weekly_off"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "client_id": clientId,
        "department_id": departmentId,
        "location_id": locationId,
        "shift_id": shiftId,
        "working_hours_per_day": workingHoursPerDay,
        "no_of_working_days_per_week": noOfWorkingDaysPerWeek,
        "weekly_working_days_list": weeklyWorkingDaysList,
        "weekly_working_hours": weeklyWorkingHours,
        "monthly_working_hours": monthlyWorkingHours,
        "probation_period_duration_in_days": probationPeriodDurationInDays,
        "leave_allowed_during_probation": leaveAllowedDuringProbation,
        "apply_wfh_to_existing_users": applyWfhToExistingUsers,
        "half_day_hours_threshold": halfDayHoursThreshold,
        "late_mark_allowance_minutes": lateMarkAllowanceMinutes,
        "max_late_marks_allowed_per_month": maxLateMarksAllowedPerMonth,
        "is_sandwich_leave_applicable": isSandwichLeaveApplicable,
        "max_break_adjustment_per_day": maxBreakAdjustmentPerDay,
        "max_break_adjustment_days_limit": maxBreakAdjustmentDaysLimit,
        "is_attendance_break_adjustment_enabled": isAttendanceBreakAdjustmentEnabled,
        "break_adjustment_frequency": breakAdjustmentFrequency,
        "total_wfo_days": totalWfoDays,
        "total_wfh_days": totalWfhDays,
        "hybrid_cycle_type": hybridCycleType,
        "is_hybrid": isHybrid,
        "allow_remote_with_geofencing": allowRemoteWithGeofencing,
        "is_enabled": isEnabled,
        "is_deleted": isDeleted,
        "is_active": isActive,
        "attendance_type": List<dynamic>.from(attendanceType.map((x) => x)),
        "effective_from": effectiveFrom.toIso8601String(),
        "effective_to": effectiveTo,
        "is_flexible_weekly_off": isFlexibleWeeklyOff,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
    };
}

