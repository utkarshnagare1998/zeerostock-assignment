
class VisitorResponseModel {
    String? message;
    List<Visitor>? visitors;
    int? totalVisitors;
    int? totalPages;
    int? currentPage;

    VisitorResponseModel({
        this.message,
        this.visitors,
        this.totalVisitors,
        this.totalPages,
        this.currentPage,
    });

    factory VisitorResponseModel.fromJson(Map<String, dynamic> json) => VisitorResponseModel(
        message: json["message"],
        visitors: json["visitors"] == null ? [] : List<Visitor>.from(json["visitors"]!.map((x) => Visitor.fromJson(x))),
        totalVisitors: json["totalVisitors"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "visitors": visitors == null ? [] : List<dynamic>.from(visitors!.map((x) => x.toJson())),
        "totalVisitors": totalVisitors,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Visitor {
    String? id;
    String? name;
    String? profile;
    String? designation;
    String? reason;
    String? approverBy;
    String? phone;
    String? email;
    String? clientId;
    List<String>? whomToMeet;
    String? status;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Visitor({
        this.id,
        this.name,
        this.profile,
        this.designation,
        this.reason,
        this.approverBy,
        this.phone,
        this.email,
        this.clientId,
        this.whomToMeet,
        this.status,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Visitor.fromJson(Map<String, dynamic> json) => Visitor(
        id: json["id"],
        name: json["name"],
        profile: json["profile"],
        designation: json["designation"],
        reason: json["reason"],
        approverBy: json["approver_by"],
        phone: json["phone"],
        email: json["email"],
        clientId: json["client_id"],
        whomToMeet: json["whom_to_meet"] == null ? [] : List<String>.from(json["whom_to_meet"]!.map((x) => x)),
        status: json["status"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "profile": profile,
        "designation": designation,
        "reason": reason,
        "approver_by": approverBy,
        "phone": phone,
        "email": email,
        "client_id": clientId,
        "whom_to_meet": whomToMeet == null ? [] : List<dynamic>.from(whomToMeet!.map((x) => x)),
        "status": status,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}
