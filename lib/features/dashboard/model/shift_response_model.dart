class ShiftResponseModel {
    bool? success;
    String? message;
    List<Shift>? shifts;

    ShiftResponseModel({
        this.success,
        this.message,
        this.shifts,
    });

    factory ShiftResponseModel.fromJson(Map<String, dynamic> json) => ShiftResponseModel(
        success: json["success"],
        message: json["message"],
        shifts: json["shifts"] == null ? [] : List<Shift>.from(json["shifts"]!.map((x) => Shift.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "shifts": shifts == null ? [] : List<dynamic>.from(shifts!.map((x) => x.toJson())),
    };
}

class Shift {
    String? id;
    String? shiftType;
    String? inTime;
    String? outTime;
    bool? isCurrent;
    bool? isOvernight;

    Shift({
        this.id,
        this.shiftType,
        this.inTime,
        this.outTime,
        this.isCurrent,
        this.isOvernight,
    });

    factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"],
        shiftType: json["shift_type"],
        inTime: json["in_time"],
        outTime: json["out_time"],
        isCurrent: json["is_current"],
        isOvernight: json["is_overnight"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType,
        "in_time": inTime,
        "out_time": outTime,
        "is_current": isCurrent,
        "is_overnight": isOvernight,
    };
}

