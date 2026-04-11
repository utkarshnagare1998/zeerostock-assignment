
class GetUsersDataResponseModel {
    String message;
    List<Datum> data;
    int totalCount;
    int totalPages;
    int currentPage;

    GetUsersDataResponseModel({
        required this.message,
        required this.data,
        required this.totalCount,
        required this.totalPages,
        required this.currentPage,
    });

    factory GetUsersDataResponseModel.fromJson(Map<String, dynamic>? json) => GetUsersDataResponseModel(
        message: json?["message"] ?? "",
        data: json?["data"] != null ? List<Datum>.from(json!["data"].map((x) => Datum.fromJson(x))) : [],
        totalCount: json?["total_count"] ?? 0,
        totalPages: json?["total_pages"] ?? 0,
        currentPage: json?["current_page"] ?? 0,
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "total_count": totalCount,
        "total_pages": totalPages,
        "current_page": currentPage,
    };
}

class Datum {
    String id;
    String? title;
    String firstName;
    String? middleName;
    String lastName;
    String email;
    String phone;
    String? status;

    Datum({
        required this.id,
        required this.title,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
        required this.phone,
        required this.status,
    });

    factory Datum.fromJson(Map<String, dynamic>? json) => Datum(
        id: json?["id"]?.toString() ?? "",
        title: json?["title"]?.toString(),
        firstName: json?["first_name"]?.toString() ?? "",
        middleName: json?["middle_name"]?.toString(),
        lastName: json?["last_name"]?.toString() ?? "",
        email: json?["email"]?.toString() ?? "",
        phone: json?["phone"]?.toString() ?? "",
        status: json?["status"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status,
    };
}


