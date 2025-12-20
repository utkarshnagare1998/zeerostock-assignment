// To parse this JSON data, do
//
//     final transportInstallmentModel = transportInstallmentModelFromJson(jsonString);

import 'dart:convert';

TransportInstallmentModel transportInstallmentModelFromJson(String str) => TransportInstallmentModel.fromJson(json.decode(str));

String transportInstallmentModelToJson(TransportInstallmentModel data) => json.encode(data.toJson());

class TransportInstallmentModel {
    String? message;
    List<Datum>? data;
    Pagination? pagination;

    TransportInstallmentModel({
        this.message,
        this.data,
        this.pagination,
    });

    factory TransportInstallmentModel.fromJson(Map<String, dynamic> json) => TransportInstallmentModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Datum {
    String? id;
    String? routeParticipantId;
    int? installmentNumber;
    String? totalAmount;
    String? remainingAmount;
    DateTime? dueDate;
    String? status;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Datum({
        this.id,
        this.routeParticipantId,
        this.installmentNumber,
        this.totalAmount,
        this.remainingAmount,
        this.dueDate,
        this.status,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        routeParticipantId: json["route_participant_id"],
        installmentNumber: json["installment_number"],
        totalAmount: json["total_amount"],
        remainingAmount: json["remaining_amount"],
        dueDate: json["due_date"] == null ? null : DateTime.parse(json["due_date"]),
        status: json["status"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "route_participant_id": routeParticipantId,
        "installment_number": installmentNumber,
        "total_amount": totalAmount,
        "remaining_amount": remainingAmount,
        "due_date": "${dueDate!.year.toString().padLeft(4, '0')}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}",
        "status": status,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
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
