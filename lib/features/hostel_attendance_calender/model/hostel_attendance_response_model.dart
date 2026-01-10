
class HostelAttendanceResponseModel {
    bool success;
    String message;
    Data data;

    HostelAttendanceResponseModel({
        required this.success,
        required this.message,
        required this.data,
    });

    factory HostelAttendanceResponseModel.fromJson(Map<String, dynamic> json) => HostelAttendanceResponseModel(
        success: json["success"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.toJson(),
    };
}

class Data {
    HostelDetails hostelDetails;
    List<Attendance> attendance;

    Data({
        required this.hostelDetails,
        required this.attendance,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        hostelDetails: HostelDetails.fromJson(json["hostel_details"]),
        attendance: List<Attendance>.from(json["attendance"].map((x) => Attendance.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "hostel_details": hostelDetails.toJson(),
        "attendance": List<dynamic>.from(attendance.map((x) => x.toJson())),
    };
}

class Attendance {
    DateTime attendanceDate;
    Status status;

    Attendance({
        required this.attendanceDate,
        required this.status,
    });

    factory Attendance.fromJson(Map<String, dynamic> json) => Attendance(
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
    FH
}

final statusValues = EnumValues({
    "A": Status.A,
    "P": Status.P,
    "SH": Status.SH,
    "FH": Status.FH
});

class HostelDetails {
    HostelBuilding hostelBuilding;
    HostelFloor hostelFloor;
    HostelRoom hostelRoom;

    HostelDetails({
        required this.hostelBuilding,
        required this.hostelFloor,
        required this.hostelRoom,
    });

    factory HostelDetails.fromJson(Map<String, dynamic> json) => HostelDetails(
        hostelBuilding: HostelBuilding.fromJson(json["hostel_building"]),
        hostelFloor: HostelFloor.fromJson(json["hostel_floor"]),
        hostelRoom: HostelRoom.fromJson(json["hostel_room"]),
    );

    Map<String, dynamic> toJson() => {
        "hostel_building": hostelBuilding.toJson(),
        "hostel_floor": hostelFloor.toJson(),
        "hostel_room": hostelRoom.toJson(),
    };
}

class HostelBuilding {
    String hostelBuildingId;
    String name;

    HostelBuilding({
        required this.hostelBuildingId,
        required this.name,
    });

    factory HostelBuilding.fromJson(Map<String, dynamic> json) => HostelBuilding(
        hostelBuildingId: json["hostel_building_id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "hostel_building_id": hostelBuildingId,
        "name": name,
    };
}

class HostelFloor {
    String hostelFloorId;
    String name;

    HostelFloor({
        required this.hostelFloorId,
        required this.name,
    });

    factory HostelFloor.fromJson(Map<String, dynamic> json) => HostelFloor(
        hostelFloorId: json["hostel_floor_id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "hostel_floor_id": hostelFloorId,
        "name": name,
    };
}

class HostelRoom {
    int hostelRoomId;
    String roomName;

    HostelRoom({
        required this.hostelRoomId,
        required this.roomName,
    });

    factory HostelRoom.fromJson(Map<String, dynamic> json) => HostelRoom(
        hostelRoomId: json["hostel_room_id"],
        roomName: json["room_name"],
    );

    Map<String, dynamic> toJson() => {
        "hostel_room_id": hostelRoomId,
        "room_name": roomName,
    };
}

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
