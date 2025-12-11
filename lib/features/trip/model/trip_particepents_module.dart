
class TripParticepentsModule {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;

    TripParticepentsModule({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory TripParticepentsModule.fromJson(Map<String, dynamic> json) => TripParticepentsModule(
        success: json["success"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        pagination: Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "pagination": pagination.toJson(),
    };
}

class Datum {
    String tripMemberId;
    String tripsId;
    String boardingPointId;
    String droppingPointId;
    BoardingCoordinates boardingCoordinates;
    dynamic droppingCoordinates;
    String routeParticipantId;
    bool isDeleted;
    String clientId;
    String status;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    Trip trip;
    Participant participant;
    IngPoint boardingPoint;
    IngPoint droppingPoint;

    Datum({
        required this.tripMemberId,
        required this.tripsId,
        required this.boardingPointId,
        required this.droppingPointId,
        required this.boardingCoordinates,
        required this.droppingCoordinates,
        required this.routeParticipantId,
        required this.isDeleted,
        required this.clientId,
        required this.status,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.trip,
        required this.participant,
        required this.boardingPoint,
        required this.droppingPoint,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        tripMemberId: json["trip_member_id"],
        tripsId: json["trips_id"],
        boardingPointId: json["boarding_point_id"],
        droppingPointId: json["dropping_point_id"],
        boardingCoordinates: BoardingCoordinates.fromJson(json["boarding_coordinates"]),
        droppingCoordinates: json["dropping_coordinates"],
        routeParticipantId: json["route_participant_id"],
        isDeleted: json["is_deleted"],
        clientId: json["client_id"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        trip: Trip.fromJson(json["trip"]),
        participant: Participant.fromJson(json["participant"]),
        boardingPoint: IngPoint.fromJson(json["boarding_point"]),
        droppingPoint: IngPoint.fromJson(json["dropping_point"]),
    );

    Map<String, dynamic> toJson() => {
        "trip_member_id": tripMemberId,
        "trips_id": tripsId,
        "boarding_point_id": boardingPointId,
        "dropping_point_id": droppingPointId,
        "boarding_coordinates": boardingCoordinates.toJson(),
        "dropping_coordinates": droppingCoordinates,
        "route_participant_id": routeParticipantId,
        "is_deleted": isDeleted,
        "client_id": clientId,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "trip": trip.toJson(),
        "participant": participant.toJson(),
        "boarding_point": boardingPoint.toJson(),
        "dropping_point": droppingPoint.toJson(),
    };
}

class BoardingCoordinates {
    double latitude;
    double longitude;

    BoardingCoordinates({
        required this.latitude,
        required this.longitude,
    });

    factory BoardingCoordinates.fromJson(Map<String, dynamic> json) => BoardingCoordinates(
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
    };
}

class IngPoint {
    String id;
    String boardingPoint;
    Coordinates coordinates;

    IngPoint({
        required this.id,
        required this.boardingPoint,
        required this.coordinates,
    });

    factory IngPoint.fromJson(Map<String, dynamic> json) => IngPoint(
        id: json["id"],
        boardingPoint: json["boarding_point"],
        coordinates: Coordinates.fromJson(json["coordinates"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "boarding_point": boardingPoint,
        "coordinates": coordinates.toJson(),
    };
}

class Coordinates {
    double lat;
    double lng;

    Coordinates({
        required this.lat,
        required this.lng,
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

class Participant {
    String userId;
    User user;

    Participant({
        required this.userId,
        required this.user,
    });

    factory Participant.fromJson(Map<String, dynamic> json) => Participant(
        userId: json["user_id"],
        user: User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "user": user.toJson(),
    };
}

class User {
    String id;
    String firstName;
    String lastName;
    String email;
    String phone;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.email,
        required this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}

class Trip {
    String tripsId;
    DateTime startDate;
    DateTime endDate;

    Trip({
        required this.tripsId,
        required this.startDate,
        required this.endDate,
    });

    factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        tripsId: json["trips_id"],
        startDate: DateTime.parse(json["start_date"]),
        endDate: DateTime.parse(json["end_date"]),
    );

    Map<String, dynamic> toJson() => {
        "trips_id": tripsId,
        "start_date": startDate.toIso8601String(),
        "end_date": endDate.toIso8601String(),
    };
}

class Pagination {
    int total;
    int totalPages;
    int currentPage;

    Pagination({
        required this.total,
        required this.totalPages,
        required this.currentPage,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}
