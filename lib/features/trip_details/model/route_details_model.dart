// To parse this JSON data, do
//
//     final routeDetailsModel = routeDetailsModelFromJson(jsonString);

import 'dart:convert';

RouteDetailsModel routeDetailsModelFromJson(String str) => RouteDetailsModel.fromJson(json.decode(str));

String routeDetailsModelToJson(RouteDetailsModel data) => json.encode(data.toJson());

class RouteDetailsModel {
    bool? success;
    String? message;
    Route? route;

    RouteDetailsModel({
        this.success,
        this.message,
        this.route,
    });

    factory RouteDetailsModel.fromJson(Map<String, dynamic> json) => RouteDetailsModel(
        success: json["success"],
        message: json["message"],
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "route": route?.toJson(),
    };
}

class Route {
    String? id;
    String? totalFees;
    int? routeNumber;
    String? boardingPoint;
    String? droppingPoint;
    bool? isActive;
    DateTime? createdAt;
    List<RouteDetail>? routeDetails;

    Route({
        this.id,
        this.totalFees,
        this.routeNumber,
        this.boardingPoint,
        this.droppingPoint,
        this.isActive,
        this.createdAt,
        this.routeDetails,
    });

    factory Route.fromJson(Map<String, dynamic> json) => Route(
        id: json["id"],
        totalFees: json["total_fees"],
        routeNumber: json["route_number"],
        boardingPoint: json["boarding_point"],
        droppingPoint: json["dropping_point"],
        isActive: json["is_active"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        routeDetails: json["route_details"] == null ? [] : List<RouteDetail>.from(json["route_details"]!.map((x) => RouteDetail.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "total_fees": totalFees,
        "route_number": routeNumber,
        "boarding_point": boardingPoint,
        "dropping_point": droppingPoint,
        "is_active": isActive,
        "created_at": createdAt?.toIso8601String(),
        "route_details": routeDetails == null ? [] : List<dynamic>.from(routeDetails!.map((x) => x.toJson())),
    };
}

class RouteDetail {
    String? id;
    String? boardingPoint;
    int? boardingId;
    Coordinates? coordinates;
    DateTime? createdAt;
    String? totalFees;

    RouteDetail({
        this.id,
        this.boardingPoint,
        this.boardingId,
        this.coordinates,
        this.createdAt,
        this.totalFees,
    });

    factory RouteDetail.fromJson(Map<String, dynamic> json) => RouteDetail(
        id: json["id"],
        boardingPoint: json["boarding_point"],
        boardingId: json["boarding_id"],
        coordinates: json["coordinates"] == null ? null : Coordinates.fromJson(json["coordinates"]),
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        totalFees: json["total_fees"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "boarding_point": boardingPoint,
        "boarding_id": boardingId,
        "coordinates": coordinates?.toJson(),
        "created_at": createdAt?.toIso8601String(),
        "total_fees": totalFees,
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
