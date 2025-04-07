
class VisitorResponseModelById {
    bool? success;
    String? message;
    VisitorId? visitor;

    VisitorResponseModelById({
        this.success,
        this.message,
        this.visitor,
    });

    factory VisitorResponseModelById.fromJson(Map<String, dynamic> json) => VisitorResponseModelById(
        success: json["success"],
        message: json["message"],
        visitor: json["visitor"] == null ? null : VisitorId.fromJson(json["visitor"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "visitor": visitor?.toJson(),
    };
}

class VisitorId{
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

    VisitorId({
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

    factory VisitorId.fromJson(Map<String, dynamic> json) => VisitorId(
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
