import 'dart:convert';

HostelAttedanceDataModel hostelAttedanceDataModelFromJson(String str) => HostelAttedanceDataModel.fromJson(json.decode(str));

String hostelAttedanceDataModelToJson(HostelAttedanceDataModel data) => json.encode(data.toJson());

class HostelAttedanceDataModel {
    String? message;
    List<Datum>? data;
    int? page;
    int? limit;
    int? total;
    int? totalPages;

    HostelAttedanceDataModel({
        this.message,
        this.data,
        this.page,
        this.limit,
        this.total,
        this.totalPages,
    });

    factory HostelAttedanceDataModel.fromJson(Map<String, dynamic> json) {
      try {
        List<Datum>? dataList;
        if (json["data"] != null) {
          if (json["data"] is List) {
            dataList = List<Datum>.from(
              (json["data"] as List).map((x) {
                try {
                  return Datum.fromJson(x as Map<String, dynamic>);
                } catch (e) {
                  print('Error parsing Datum item: $e');
                  return null;
                }
              }).whereType<Datum>(),
            );
          }
        }
        
        return HostelAttedanceDataModel(
          message: json["message"],
          data: dataList ?? [],
          page: json["page"],
          limit: json["limit"],
          total: json["total"],
          totalPages: json["totalPages"],
        );
      } catch (e) {
        print('Error parsing HostelAttedanceDataModel: $e');
        rethrow;
      }
    }

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "total": total,
        "totalPages": totalPages,
    };
}

class Datum {
    String? hostelAddmissionId;
    String? clientId;
    String? uniqueNo;
    String? userId;
    String? buildingId;
    String? floorId;
    String? roomId;
    String? gatepassApprover;
    DateTime? onboardedDate;
    DateTime? offboardedDate;
    bool? managerApprovalRequired;
    bool? familyApprovalRequired;
    bool? isDeleted;
    String? status;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    HostelBuilding? hostelBuilding;
    HostelFloor? hostelFloor;
    HostelRoom? hostelRoom;
    Approver? user;
    Approver? approver;
    HostelAttendance? hostelAttendance;
    List<HostelGatepass>? hostelGatepass;

    Datum({
        this.hostelAddmissionId,
        this.clientId,
        this.uniqueNo,
        this.userId,
        this.buildingId,
        this.floorId,
        this.roomId,
        this.gatepassApprover,
        this.onboardedDate,
        this.offboardedDate,
        this.managerApprovalRequired,
        this.familyApprovalRequired,
        this.isDeleted,
        this.status,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.hostelBuilding,
        this.hostelFloor,
        this.hostelRoom,
        this.user,
        this.approver,
        this.hostelAttendance,
        this.hostelGatepass,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        hostelAddmissionId: json["hostel_addmission_id"],
        clientId: json["client_id"],
        uniqueNo: json["unique_no"],
        userId: json["user_id"],
        buildingId: json["building_id"],
        floorId: json["floor_id"],
        roomId: json["room_id"],
        gatepassApprover: json["gatepass_approver"],
        onboardedDate: json["onboarded_date"] == null ? null : DateTime.parse(json["onboarded_date"]),
        offboardedDate: json["offboarded_date"] == null ? null : DateTime.parse(json["offboarded_date"]),
        managerApprovalRequired: json["manager_approval_required"],
        familyApprovalRequired: json["family_approval_required"],
        isDeleted: json["is_deleted"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        hostelBuilding: json["hostel_building"] == null ? null : HostelBuilding.fromJson(json["hostel_building"]),
        hostelFloor: json["hostel_floor"] == null ? null : HostelFloor.fromJson(json["hostel_floor"]),
        hostelRoom: json["hostel_room"] == null ? null : HostelRoom.fromJson(json["hostel_room"]),
        user: json["user"] == null ? null : Approver.fromJson(json["user"]),
        approver: json["approver"] == null ? null : Approver.fromJson(json["approver"]),
        hostelAttendance: json["hostel_attendance"] == null ? null : HostelAttendance.fromJson(json["hostel_attendance"]),
        hostelGatepass: json["hostel_gatepass"] == null ? [] : List<HostelGatepass>.from(json["hostel_gatepass"]!.map((x) => HostelGatepass.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "hostel_addmission_id": hostelAddmissionId,
        "client_id": clientId,
        "unique_no": uniqueNo,
        "user_id": userId,
        "building_id": buildingId,
        "floor_id": floorId,
        "room_id": roomId,
        "gatepass_approver": gatepassApprover,
        "onboarded_date": onboardedDate?.toIso8601String(),
        "offboarded_date": offboardedDate?.toIso8601String(),
        "manager_approval_required": managerApprovalRequired,
        "family_approval_required": familyApprovalRequired,
        "is_deleted": isDeleted,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "hostel_building": hostelBuilding?.toJson(),
        "hostel_floor": hostelFloor?.toJson(),
        "hostel_room": hostelRoom?.toJson(),
        "user": user?.toJson(),
        "approver": approver?.toJson(),
        "hostel_attendance": hostelAttendance?.toJson(),
        "hostel_gatepass": hostelGatepass == null ? [] : List<dynamic>.from(hostelGatepass!.map((x) => x.toJson())),
    };
}

class Approver {
    String? id;
    String? name;

    Approver({
        this.id,
        this.name,
    });

    factory Approver.fromJson(Map<String, dynamic> json) => Approver(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}

class HostelAttendance {
    String? status;

    HostelAttendance({
        this.status,
    });

    factory HostelAttendance.fromJson(Map<String, dynamic> json) => HostelAttendance(
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "status": status,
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

class HostelGatepass {
    Status? status;
    DateTime? startDate;
    DateTime? returnDate;
    DateTime? returnedDate;

    HostelGatepass({
        this.status,
        this.startDate,
        this.returnDate,
        this.returnedDate,
    });

    factory HostelGatepass.fromJson(Map<String, dynamic> json) => HostelGatepass(
        status: json["status"] == null ? null : statusValues.map[json["status"]],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        returnDate: json["return_date"] == null ? null : DateTime.parse(json["return_date"]),
        returnedDate: json["returned_date"] == null ? null : DateTime.parse(json["returned_date"]),
    );

    Map<String, dynamic> toJson() => {
        "status": statusValues.reverse[status],
        "start_date": startDate?.toIso8601String(),
        "return_date": returnDate?.toIso8601String(),
        "returned_date": returnedDate?.toIso8601String(),
    };
}

enum Status {
    APPROVED,
    IN,
    OUT,
    PENDING
}

final statusValues = EnumValues({
    "approved": Status.APPROVED,
    "in": Status.IN,
    "out": Status.OUT,
    "pending": Status.PENDING
});

class HostelRoom {
    String? hostelRoomUuid;
    int? hostelRoomId;
    String? roomName;

    HostelRoom({
        this.hostelRoomUuid,
        this.hostelRoomId,
        this.roomName,
    });

    factory HostelRoom.fromJson(Map<String, dynamic> json) => HostelRoom(
        hostelRoomUuid: json["hostel_room_uuid"],
        hostelRoomId: json["hostel_room_id"],
        roomName: json["room_name"],
    );

    Map<String, dynamic> toJson() => {
        "hostel_room_uuid": hostelRoomUuid,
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