// To parse this JSON data, do
//
//     final routeParticipantsModel = routeParticipantsModelFromJson(jsonString);

import 'dart:convert';

RouteParticipantsModel routeParticipantsModelFromJson(String str) => RouteParticipantsModel.fromJson(json.decode(str));

String routeParticipantsModelToJson(RouteParticipantsModel data) => json.encode(data.toJson());

class RouteParticipantsModel {
    bool? success;
    String? message;
    List<Datum>? data;
    Pagination? pagination;

    RouteParticipantsModel({
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory RouteParticipantsModel.fromJson(Map<String, dynamic> json) => RouteParticipantsModel(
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
    String? id;
    String? clientId;
    String? userId;
    String? routeId;
    DateTime? startDate;
    DateTime? endDate;
    String? totalFees;
    String? boardingPointId;
    String? droppingPointId;
    String? tripType;
    dynamic academicSessionId;
    bool? allowInstallment;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;
    Route? route;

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
        this.tripType,
        this.academicSessionId,
        this.allowInstallment,
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.route,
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
        tripType: json["trip_type"],
        academicSessionId: json["academic_session_id"],
        allowInstallment: json["allow_installment"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        route: json["route"] == null ? null : Route.fromJson(json["route"]),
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
        "trip_type": tripType,
        "academic_session_id": academicSessionId,
        "allow_installment": allowInstallment,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "route": route?.toJson(),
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
    String? firstName;
    dynamic middleName;
    String? lastName;
    String? email;
    String? phone;

    User({
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}

class Pagination {
    int? totalRecords;
    int? limit;
    int? page;

    Pagination({
        this.totalRecords,
        this.limit,
        this.page,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        totalRecords: json["totalRecords"],
        limit: json["limit"],
        page: json["page"],
    );

    Map<String, dynamic> toJson() => {
        "totalRecords": totalRecords,
        "limit": limit,
        "page": page,
    };
}
