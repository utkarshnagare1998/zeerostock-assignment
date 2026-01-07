import 'dart:convert';

HostelAttedanceStatusDataModel hostelAttedanceStatusDataModelFromJson(String str) => HostelAttedanceStatusDataModel.fromJson(json.decode(str));

String hostelAttedanceStatusDataModelToJson(HostelAttedanceStatusDataModel data) => json.encode(data.toJson());

class HostelAttedanceStatusDataModel {
    int? statusCode;
    bool? success;
    String? message;
    List<HostelAttendanceStatusDatum>? data;
    Pagination? pagination;

    HostelAttedanceStatusDataModel({
        this.statusCode,
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory HostelAttedanceStatusDataModel.fromJson(Map<String, dynamic> json) => HostelAttedanceStatusDataModel(
        statusCode: json["statusCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<HostelAttendanceStatusDatum>.from(json["data"]!.map((x) => HostelAttendanceStatusDatum.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class HostelAttendanceStatusDatum {
    String? userId;
    String? hostelAdmissionId;
    Approver? user;
    Approver? approver;
    HostelBuilding? hostelBuilding;
    HostelFloor? hostelFloor;
    HostelRoom? hostelRoom;
    List<Log>? logs;

    HostelAttendanceStatusDatum({
        this.userId,
        this.hostelAdmissionId,
        this.user,
        this.approver,
        this.hostelBuilding,
        this.hostelFloor,
        this.hostelRoom,
        this.logs,
    });

    factory HostelAttendanceStatusDatum.fromJson(Map<String, dynamic> json) => HostelAttendanceStatusDatum(
        userId: json["user_id"],
        hostelAdmissionId: json["hostel_admission_id"],
        user: json["user"] == null ? null : Approver.fromJson(json["user"]),
        approver: json["approver"] == null ? null : Approver.fromJson(json["approver"]),
        hostelBuilding: json["hostel_building"] == null ? null : HostelBuilding.fromJson(json["hostel_building"]),
        hostelFloor: json["hostel_floor"] == null ? null : HostelFloor.fromJson(json["hostel_floor"]),
        hostelRoom: json["hostel_room"] == null ? null : HostelRoom.fromJson(json["hostel_room"]),
        logs: json["logs"] == null ? [] : List<Log>.from(json["logs"]!.map((x) => Log.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "hostel_admission_id": hostelAdmissionId,
        "user": user?.toJson(),
        "approver": approver?.toJson(),
        "hostel_building": hostelBuilding?.toJson(),
        "hostel_floor": hostelFloor?.toJson(),
        "hostel_room": hostelRoom?.toJson(),
        "logs": logs == null ? [] : List<dynamic>.from(logs!.map((x) => x.toJson())),
    };
}

class Approver {
    String? id;
    String? firstName;
    dynamic middleName;
    String? lastName;

    Approver({
        this.id,
        this.firstName,
        this.middleName,
        this.lastName,
    });

    factory Approver.fromJson(Map<String, dynamic> json) => Approver(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
    };
}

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
    int? capacity;

    HostelRoom({
        this.hostelRoomId,
        this.roomName,
        this.capacity,
    });

    factory HostelRoom.fromJson(Map<String, dynamic> json) => HostelRoom(
        hostelRoomId: json["hostel_room_id"],
        roomName: json["room_name"],
        capacity: json["capacity"],
    );

    Map<String, dynamic> toJson() => {
        "hostel_room_id": hostelRoomId,
        "room_name": roomName,
        "capacity": capacity,
    };
}

class Log {
    DateTime? date;
    String? status;

    Log({
        this.date,
        this.status,
    });

    factory Log.fromJson(Map<String, dynamic> json) => Log(
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "status": status,
    };
}

class Pagination {
    int? totalUsers;
    int? page;
    int? limit;
    int? totalPages;

    Pagination({
        this.totalUsers,
        this.page,
        this.limit,
        this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        totalUsers: json["totalUsers"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "totalUsers": totalUsers,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}
