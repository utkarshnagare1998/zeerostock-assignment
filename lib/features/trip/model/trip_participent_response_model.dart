// To parse this JSON data, do
//
//     final tripParticipantsResponseModel = tripParticipantsResponseModelFromJson(jsonString);

import 'dart:convert';

TripParticipantsResponseModel tripParticipantsResponseModelFromJson(String str) => TripParticipantsResponseModel.fromJson(json.decode(str));

String tripParticipantsResponseModelToJson(TripParticipantsResponseModel data) => json.encode(data.toJson());

class TripParticipantsResponseModel {
    String? message;
    List<Datum>? data;
    int? count;
    int? totalPages;
    int? page;
    int? limit;

    TripParticipantsResponseModel({
        this.message,
        this.data,
        this.count,
        this.totalPages,
        this.page,
        this.limit,
    });

    factory TripParticipantsResponseModel.fromJson(Map<String, dynamic> json) => TripParticipantsResponseModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        count: json["count"],
        totalPages: json["totalPages"],
        page: json["page"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "count": count,
        "totalPages": totalPages,
        "page": page,
        "limit": limit,
    };
}

class Datum {
    String? id;
    String? clientId;
    String? userId;
    String? routeId;
    DateTime? startDate;
    DateTime? endDate;
    String? totalFees;
    String? boardingPointId;
    String? droppingPointId;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;
    Route? route;
    IngPoint? boardingPoint;
    IngPoint? droppingPoint;
    String? tripMemberId;
    String? status;
    DateTime? onboardedAt;
    dynamic offboardedAt;

    Datum({
        this.id,
        this.clientId,
        this.userId,
        this.routeId,
        this.startDate,
        this.endDate,
        this.totalFees,
        this.boardingPointId,
        this.droppingPointId,
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.route,
        this.boardingPoint,
        this.droppingPoint,
        this.tripMemberId,
        this.status,
        this.onboardedAt,
        this.offboardedAt,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        routeId: json["route_id"],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        endDate: json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        totalFees: json["total_fees"],
        boardingPointId: json["boarding_point_id"],
        droppingPointId: json["dropping_point_id"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
        boardingPoint: json["boarding_point"] == null ? null : IngPoint.fromJson(json["boarding_point"]),
        droppingPoint: json["dropping_point"] == null ? null : IngPoint.fromJson(json["dropping_point"]),
        tripMemberId: json["trip_member_id"],
        status: json["status"],
        onboardedAt: json["onboarded_at"] == null ? null : DateTime.parse(json["onboarded_at"]),
        offboardedAt: json["offboarded_at"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "user_id": userId,
        "route_id": routeId,
        "start_date": startDate?.toIso8601String(),
        "end_date": endDate?.toIso8601String(),
        "total_fees": totalFees,
        "boarding_point_id": boardingPointId,
        "dropping_point_id": droppingPointId,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "route": route?.toJson(),
        "boarding_point": boardingPoint?.toJson(),
        "dropping_point": droppingPoint?.toJson(),
        "trip_member_id": tripMemberId,
        "status": status,
        "onboarded_at": onboardedAt?.toIso8601String(),
        "offboarded_at": offboardedAt,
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
    int? lat;
    int? lng;

    Coordinates({
        this.lat,
        this.lng,
    });

    factory Coordinates.fromJson(Map<String, dynamic> json) => Coordinates(
        lat: json["lat"],
        lng: json["lng"],
    );

    Map<String, dynamic> toJson() => {
        "lat": lat,
        "lng": lng,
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

class User {
    String? id;
    String? title;
    String? firstName;
    String? lastName;
    String? phone;
    dynamic profileImage;

    User({
        this.id,
        this.title,
        this.firstName,
        this.lastName,
        this.phone,
        this.profileImage,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        phone: json["phone"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "last_name": lastName,
        "phone": phone,
        "profile_image": profileImage,
    };

    
    // Helper method to get full name
    String get fullName => "${title ?? ''} ${firstName ?? ''} ${lastName ?? ''}".trim();
}

// Keep EnumValues class for future use if needed
class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
        reverseMap = map.map((k, v) => MapEntry(v, k));
        return reverseMap;
    }
}
