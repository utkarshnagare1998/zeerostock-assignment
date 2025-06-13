
class RouteResponseModel {
    String? message;
    List<RouteData>? data;
    int? count;
    int? page;
    int? limit;

    RouteResponseModel({
        this.message,
        this.data,
        this.count,
        this.page,
        this.limit,
    });

    factory RouteResponseModel.fromJson(Map<String, dynamic> json) => RouteResponseModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<RouteData>.from(json["data"]!.map((x) => RouteData.fromJson(x))),
        count: json["count"],
        page: json["page"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "count": count,
        "page": page,
        "limit": limit,
    };
}

class RouteData {
    String? id;
    String? clientId;
    String? vehicleId;
    String? driverId;
    String? routeId;
    String? caretakerId;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Vehicle? vehicle;
    Caretaker? driver;
    Caretaker? caretaker;
    Route? route;

    RouteData({
        this.id,
        this.clientId,
        this.vehicleId,
        this.driverId,
        this.routeId,
        this.caretakerId,
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.vehicle,
        this.driver,
        this.caretaker,
        this.route,
    });

    factory RouteData.fromJson(Map<String, dynamic> json) => RouteData(
        id: json["id"],
        clientId: json["client_id"],
        vehicleId: json["vehicle_id"],
        driverId: json["driver_id"],
        routeId: json["route_id"],
        caretakerId: json["caretaker_id"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        vehicle: json["vehicle"] == null ? null : Vehicle.fromJson(json["vehicle"]),
        driver: json["driver"] == null ? null : Caretaker.fromJson(json["driver"]),
        caretaker: json["caretaker"] == null ? null : Caretaker.fromJson(json["caretaker"]),
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "vehicle_id": vehicleId,
        "driver_id": driverId,
        "route_id": routeId,
        "caretaker_id": caretakerId,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "vehicle": vehicle?.toJson(),
        "driver": driver?.toJson(),
        "caretaker": caretaker?.toJson(),
        "route": route?.toJson(),
    };
}

class Caretaker {
    String? id;
    String? title;
    String? firstName;
    String? lastName;
    String? phone;

    Caretaker({
        this.id,
        this.title,
        this.firstName,
        this.lastName,
        this.phone,
    });

    factory Caretaker.fromJson(Map<String, dynamic> json) => Caretaker(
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
