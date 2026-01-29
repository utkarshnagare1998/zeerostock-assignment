
class GetAllUsersResponseModel {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;

    GetAllUsersResponseModel({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory GetAllUsersResponseModel.fromJson(Map<String, dynamic> json) => GetAllUsersResponseModel(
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
    String userId;
    DateTime dateInIsoFormat;
    dynamic inTime;
    dynamic outTime;
    bool isLate;
    String status;
    String totalBreak;
    int totalBreakCount;
    User user;

    Datum({
        required this.userId,
        required this.dateInIsoFormat,
        required this.inTime,
        required this.outTime,
        required this.isLate,
        required this.status,
        required this.totalBreak,
        required this.totalBreakCount,
        required this.user,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        userId: json["user_id"],
        dateInIsoFormat: DateTime.parse(json["date_in_iso_format"]),
        inTime: json["in_time"],
        outTime: json["out_time"],
        isLate: json["is_late"],
        status: json["status"] ?? "",
        totalBreak: json["total_break"],
        totalBreakCount: json["total_break_count"],
        user: User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "date_in_iso_format": "${dateInIsoFormat.year.toString().padLeft(4, '0')}-${dateInIsoFormat.month.toString().padLeft(2, '0')}-${dateInIsoFormat.day.toString().padLeft(2, '0')}",
        "in_time": inTime,
        "out_time": outTime,
        "is_late": isLate,
        "status": status,
        "total_break": totalBreak,
        "total_break_count": totalBreakCount,
        "user": user.toJson(),
    };
}

class User {
    String id;
    String firstName;
    String? middleName;
    String lastName;
    dynamic userAvailability;

    User({
        required this.id,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.userAvailability,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        userAvailability: json["user_availability"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "user_availability": userAvailability,
    };
}

class Pagination {
    int limit;
    int totalPages;
    int totalCount;

    Pagination({
        required this.limit,
        required this.totalPages,
        required this.totalCount,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        limit: json["limit"],
        totalPages: json["totalPages"],
        totalCount: json["totalCount"],
    );

    Map<String, dynamic> toJson() => {
        "limit": limit,
        "totalPages": totalPages,
        "totalCount": totalCount,
    };
}

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
