
class StudentAttendenceModel {
    bool success;
    String message;
    List<Datum> data;
    Pagination pagination;

    StudentAttendenceModel({
        required this.success,
        required this.message,
        required this.data,
        required this.pagination,
    });

    factory StudentAttendenceModel.fromJson(Map<String, dynamic> json) => StudentAttendenceModel(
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
    String id;
    String firstName;
    String? middleName;
    String lastName;
    String email;
    String phone;
    String attendanceStatus;
    String displayStatus;

    Datum({
        required this.id,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
        required this.phone,
        required this.attendanceStatus,
        required this.displayStatus,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        attendanceStatus: json["attendance_status"],
        displayStatus: json["display_status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "attendance_status": attendanceStatus,
        "display_status": displayStatus,
    };
}

class Pagination {
    int total;
    int page;
    int limit;
    int totalPages;

    Pagination({
        required this.total,
        required this.page,
        required this.limit,
        required this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}
