class GetNextStopModel {
  bool? success;
  String? message;
  Route? route;

  GetNextStopModel({
    this.success,
    this.message,
    this.route,
  });

  factory GetNextStopModel.fromJson(Map<String, dynamic> json) =>
      GetNextStopModel(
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
  int? routeNumber;
  String? boardingPoint;
  String? droppingPoint;
  bool? isActive;
  String? createdAt;
  List<RouteDetail>? routeDetails;

  Route({
    this.id,
    this.routeNumber,
    this.boardingPoint,
    this.droppingPoint,
    this.isActive,
    this.createdAt,
    this.routeDetails,
  });

  factory Route.fromJson(Map<String, dynamic> json) => Route(
        id: json["id"],
        routeNumber: json["route_number"],
        boardingPoint: json["boarding_point"],
        droppingPoint: json["dropping_point"],
        isActive: json["is_active"],
        createdAt: json["created_at"],
        routeDetails: json["route_details"] == null
            ? []
            : List<RouteDetail>.from(
                json["route_details"]!.map((x) => RouteDetail.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "route_number": routeNumber,
        "boarding_point": boardingPoint,
        "dropping_point": droppingPoint,
        "is_active": isActive,
        "created_at": createdAt,
        "route_details": routeDetails == null
            ? []
            : List<dynamic>.from(routeDetails!.map((x) => x.toJson())),
      };
}

class RouteDetail {
  String? id;
  String? boardingPoint;
  int? boardingId;
  Coordinates? coordinates;
  String? createdAt;

  RouteDetail({
    this.id,
    this.boardingPoint,
    this.boardingId,
    this.coordinates,
    this.createdAt,
  });

  factory RouteDetail.fromJson(Map<String, dynamic> json) => RouteDetail(
        id: json["id"],
        boardingPoint: json["boarding_point"],
        boardingId: json["boarding_id"],
        coordinates: json["coordinates"] == null
            ? null
            : Coordinates.fromJson(json["coordinates"]),
        createdAt: json["created_at"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "boarding_point": boardingPoint,
        "boarding_id": boardingId,
        "coordinates": coordinates?.toJson(),
        "created_at": createdAt,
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
