class ComOffResponseModel {
    bool? success;
    String? message;
    List<CompensatoryOffRequest>? compensatoryOffRequest;
    int? totalCompensatoryOffRequest;
    int? totalPages;
    int? currentPage;

    ComOffResponseModel({
        this.success,
        this.message,
        this.compensatoryOffRequest,
        this.totalCompensatoryOffRequest,
        this.totalPages,
        this.currentPage,
    });

    factory ComOffResponseModel.fromJson(Map<String, dynamic> json) => ComOffResponseModel(
        success: json["success"],
        message: json["message"],
        compensatoryOffRequest: json["compensatoryOffRequest"] == null ? [] : List<CompensatoryOffRequest>.from(json["compensatoryOffRequest"]!.map((x) => CompensatoryOffRequest.fromJson(x))),
        totalCompensatoryOffRequest: json["totalCompensatoryOffRequest"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "compensatoryOffRequest": compensatoryOffRequest == null ? [] : List<dynamic>.from(compensatoryOffRequest!.map((x) => x.toJson())),
        "totalCompensatoryOffRequest": totalCompensatoryOffRequest,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class CompensatoryOffRequest {
    String? id;
    String? clientId;
    String? userId;
    DateTime? date;
    String? reason;
    String? cancelReason;  
    String? status;
    String? createdBy;
    dynamic updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;

    CompensatoryOffRequest({
        this.id,
        this.clientId,
        this.userId,
        this.date,
        this.reason,
        this.cancelReason,  
        this.status,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
    });

    factory CompensatoryOffRequest.fromJson(Map<String, dynamic> json) => CompensatoryOffRequest(
        id: json["id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        reason: json["reason"],
        cancelReason: json["cancel_reason"],  
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "user_id": userId,
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "reason": reason,
        "cancel_reason": cancelReason,  
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
    };
}

class User {
    String? name;
    String? profileImage;

    User({
        this.name,
        this.profileImage,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "profile_image": profileImage,
    };
}