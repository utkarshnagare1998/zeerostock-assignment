
class HostelAttendanceResponseModel {
    bool success;
    String message;
    List<Datum> data;

    HostelAttendanceResponseModel({
        required this.success,
        required this.message,
        required this.data,
    });

    factory HostelAttendanceResponseModel.fromJson(Map<String, dynamic> json) => HostelAttendanceResponseModel(
        success: json["success"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    DateTime attendanceDate;
    Status status;

    Datum({
        required this.attendanceDate,
        required this.status,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        attendanceDate: DateTime.parse(json["attendance_date"]),
        status: statusValues.map[json["status"]]!,
    );

    Map<String, dynamic> toJson() => {
        "attendance_date": "${attendanceDate.year.toString().padLeft(4, '0')}-${attendanceDate.month.toString().padLeft(2, '0')}-${attendanceDate.day.toString().padLeft(2, '0')}",
        "status": statusValues.reverse[status],
    };
}

enum Status {
    A,
    P,
    SH,
    FH,
    OFF
}

final statusValues = EnumValues({
    "A": Status.A,
    "P": Status.P,
    "SH": Status.SH,
    "FH": Status.FH,
    "OFF": Status.OFF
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
