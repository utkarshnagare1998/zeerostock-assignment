import 'dart:convert';

UserHostelAttendanceModel userHostelAttendanceModelFromJson(String str) => UserHostelAttendanceModel.fromJson(json.decode(str));

String userHostelAttendanceModelToJson(UserHostelAttendanceModel data) => json.encode(data.toJson());

class UserHostelAttendanceModel {
    bool? success;
    String? message;
    Data? data;

    UserHostelAttendanceModel({
        this.success,
        this.message,
        this.data,
    });

    factory UserHostelAttendanceModel.fromJson(Map<String, dynamic> json) => UserHostelAttendanceModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    User? user;
    HostelBuilding? hostelBuilding;
    HostelFloor? hostelFloor;
    HostelRoom? hostelRoom;
    List<Attendance>? attendance;

    Data({
        this.user,
        this.hostelBuilding,
        this.hostelFloor,
        this.hostelRoom,
        this.attendance,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        hostelBuilding: json["hostel_building"] == null ? null : HostelBuilding.fromJson(json["hostel_building"]),
        hostelFloor: json["hostel_floor"] == null ? null : HostelFloor.fromJson(json["hostel_floor"]),
        hostelRoom: json["hostel_room"] == null ? null : HostelRoom.fromJson(json["hostel_room"]),
        attendance: json["attendance"] == null ? [] : List<Attendance>.from(json["attendance"]!.map((x) => Attendance.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "hostel_building": hostelBuilding?.toJson(),
        "hostel_floor": hostelFloor?.toJson(),
        "hostel_room": hostelRoom?.toJson(),
        "attendance": attendance == null ? [] : List<dynamic>.from(attendance!.map((x) => x.toJson())),
    };
}

class Attendance {
    String? id;
    String? userId;
    DateTime? attendanceDate;
    Status? status;

    Attendance({
        this.id,
        this.userId,
        this.attendanceDate,
        this.status,
    });

    factory Attendance.fromJson(Map<String, dynamic> json) {
        final statusString = json["status"];
        Status? parsedStatus;
        if (statusString != null && statusValues.map.containsKey(statusString)) {
            parsedStatus = statusValues.map[statusString];
        } else if (statusString == "Present") {
            parsedStatus = Status.P;
        } else if (statusString == "Absent") {
            parsedStatus = Status.A;
        }
        
        return Attendance(
            id: json["id"],
            userId: json["user_id"],
            attendanceDate: json["attendance_date"] == null ? null : DateTime.parse(json["attendance_date"]),
            status: parsedStatus,
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "attendance_date": "${attendanceDate!.year.toString().padLeft(4, '0')}-${attendanceDate!.month.toString().padLeft(2, '0')}-${attendanceDate!.day.toString().padLeft(2, '0')}",
        "status": statusValues.reverse[status],
    };
}

enum Status {
    P,
    A,
    FH,
    SH,
    OFF
}

final statusValues = EnumValues({
    "P": Status.P,
    "A": Status.A,
    "FH": Status.FH,
    "SH": Status.SH,
    "OFF": Status.OFF
});

class HostelBuilding {
    String? hostelBuildingId;
    String? name;

    HostelBuilding({
        this.hostelBuildingId,
        this.name,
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
    String? hostelFloorId;
    String? name;

    HostelFloor({
        this.hostelFloorId,
        this.name,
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
    int? hostelRoomId;
    String? roomName;

    HostelRoom({
        this.hostelRoomId,
        this.roomName,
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

class User {
    String? firstName;
    dynamic middleName;
    String? lastName;
    String? email;
    dynamic profileImage;

    User({
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.profileImage,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "profile_image": profileImage,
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