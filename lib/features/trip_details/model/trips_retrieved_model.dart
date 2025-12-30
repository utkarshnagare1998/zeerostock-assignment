// To parse this JSON data, do
//
//     final tripsRetrievedModel = tripsRetrievedModelFromJson(jsonString);

import 'dart:convert';

TripsRetrievedModel tripsRetrievedModelFromJson(String str) => TripsRetrievedModel.fromJson(json.decode(str));

String tripsRetrievedModelToJson(TripsRetrievedModel data) => json.encode(data.toJson());

class TripsRetrievedModel {
    bool? success;
    String? message;
    List<Datum>? data;
    Pagination? pagination;

    TripsRetrievedModel({
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory TripsRetrievedModel.fromJson(Map<String, dynamic> json) => TripsRetrievedModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Datum {
    String? tripsId;
    DateTime? startDate;
    dynamic endDate;
    String? startTime;
    dynamic endTime;
    String? routeId;
    String? vehicleId;
    String? driverId;
    dynamic caretakerId;
    String? type;
    String? status;
    bool? isDeleted;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Route? route;
    Driver? driver;
    Vehicle? vehicle;
    Caretaker? caretaker;
    IngPoint? boardingPoint;
    IngPoint? droppingPoint;
    int? participantsCount;

    Datum({
        this.tripsId,
        this.startDate,
        this.endDate,
        this.startTime,
        this.endTime,
        this.routeId,
        this.vehicleId,
        this.driverId,
        this.caretakerId,
        this.type,
        this.status,
        this.isDeleted,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.route,
        this.driver,
        this.vehicle,
        this.caretaker,
        this.boardingPoint,
        this.droppingPoint,
        this.participantsCount,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        tripsId: json["trips_id"],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        endDate: json["end_date"],
        startTime: json["start_time"],
        endTime: json["end_time"],
        routeId: json["route_id"],
        vehicleId: json["vehicle_id"],
        driverId: json["driver_id"],
        caretakerId: json["caretaker_id"],
        type: json["type"],
        status: json["status"],
        isDeleted: json["is_deleted"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
        driver: json["driver"] == null ? null : Driver.fromJson(json["driver"]),
        vehicle: json["vehicle"] == null ? null : Vehicle.fromJson(json["vehicle"]),
        caretaker: json["caretaker"] == null ? null : Caretaker.fromJson(json["caretaker"]),
        boardingPoint: json["boarding_point"] == null ? null : IngPoint.fromJson(json["boarding_point"]),
        droppingPoint: json["dropping_point"] == null ? null : IngPoint.fromJson(json["dropping_point"]),
        participantsCount: json["participants_count"],
    );

    Map<String, dynamic> toJson() => {
        "trips_id": tripsId,
        "start_date": startDate?.toIso8601String(),
        "end_date": endDate,
        "start_time": startTime,
        "end_time": endTime,
        "route_id": routeId,
        "vehicle_id": vehicleId,
        "driver_id": driverId,
        "caretaker_id": caretakerId,
        "type": type,
        "status": status,
        "is_deleted": isDeleted,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "route": route?.toJson(),
        "driver": driver?.toJson(),
        "vehicle": vehicle?.toJson(),
        "caretaker": caretaker?.toJson(),
        "boarding_point": boardingPoint?.toJson(),
        "dropping_point": droppingPoint?.toJson(),
        "participants_count": participantsCount,
    };
}

class Driver {
    String? id;
    String? title;
    String? firstName;
    String? lastName;
    String? phone;

    Driver({
        this.id,
        this.title,
        this.firstName,
        this.lastName,
        this.phone,
    });

    factory Driver.fromJson(Map<String, dynamic> json) => Driver(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "last_name": lastName,
        "phone": phone,
    };
}

class Route {
    String? id;
    int? routeNumber;
    String? boardingPoint;
    String? droppingPoint;

    Route({
        this.id,
        this.routeNumber,
        this.boardingPoint,
        this.droppingPoint,
    });

    factory Route.fromJson(Map<String, dynamic> json) => Route(
        id: json["id"],
        routeNumber: json["route_number"],
        boardingPoint: json["boarding_point"],
        droppingPoint: json["dropping_point"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "route_number": routeNumber,
        "boarding_point": boardingPoint,
        "dropping_point": droppingPoint,
    };
}

class Vehicle {
    String? id;
    String? vehicleNumber;
    String? vehicleType;
    int? capacity;
    dynamic insuranceNumber;
    dynamic insuranceExpiryDate;

    Vehicle({
        this.id,
        this.vehicleNumber,
        this.vehicleType,
        this.capacity,
        this.insuranceNumber,
        this.insuranceExpiryDate,
    });

    factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        id: json["id"],
        vehicleNumber: json["vehicle_number"],
        vehicleType: json["vehicle_type"],
        capacity: json["capacity"],
        insuranceNumber: json["insurance_number"],
        insuranceExpiryDate: json["insurance_expiry_date"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "vehicle_number": vehicleNumber,
        "vehicle_type": vehicleType,
        "capacity": capacity,
        "insurance_number": insuranceNumber,
        "insurance_expiry_date": insuranceExpiryDate,
    };
}

class Pagination {
    int? total;
    int? totalPage;
    int? currentPage;

    Pagination({
        this.total,
        this.totalPage,
        this.currentPage,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        totalPage: json["totalPage"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "totalPage": totalPage,
        "currentPage": currentPage,
    };
}

class IngPoint {
    String? id;
    int? boardingId;
    String? boardingPoint;
    Coordinates? coordinates;

    IngPoint({
        this.id,
        this.boardingId,
        this.boardingPoint,
        this.coordinates,
    });

    factory IngPoint.fromJson(Map<String, dynamic> json) => IngPoint(
        id: json["id"],
        boardingId: json["boarding_id"],
        boardingPoint: json["boarding_point"],
        coordinates: json["coordinates"] == null ? null : Coordinates.fromJson(json["coordinates"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "boarding_id": boardingId,
        "boarding_point": boardingPoint,
        "coordinates": coordinates?.toJson(),
    };
}

class Coordinates {
    double? lat;
    double? lng;

    Coordinates({
        this.lat,
        this.lng,
    });

    factory Coordinates.fromJson(Map<String, dynamic> json) => Coordinates(
        lat: json["lat"]?.toDouble(),
        lng: json["lng"]?.toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "lat": lat,
        "lng": lng,
    };
}

class Caretaker {
    String? id;
    String? firstName;
    String? lastName;

    Caretaker({
        this.id,
        this.firstName,
        this.lastName,
    });

    factory Caretaker.fromJson(Map<String, dynamic> json) => Caretaker(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
    };
}
