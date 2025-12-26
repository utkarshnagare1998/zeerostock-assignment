// To parse this JSON data, do
//
//     final activeTripModel = activeTripModelFromJson(jsonString);

import 'dart:convert';

ActiveTripModel activeTripModelFromJson(String str) => ActiveTripModel.fromJson(json.decode(str));

String activeTripModelToJson(ActiveTripModel data) => json.encode(data.toJson());

class ActiveTripModel {
    bool? success;
    String? message;
    List<Datum>? data;
    int? total;

    ActiveTripModel({
        this.success,
        this.message,
        this.data,
        this.total,
    });

    factory ActiveTripModel.fromJson(Map<String, dynamic> json) => ActiveTripModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        total: json["total"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total": total,
    };
}

class Datum {
    String? id;
    String? tripId;
    Coordinates? coordinates;

    Datum({
        this.id,
        this.tripId,
        this.coordinates,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        tripId: json["trip_id"],
        coordinates: json["coordinates"] == null ? null : Coordinates.fromJson(json["coordinates"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "trip_id": tripId,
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
