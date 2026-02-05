
class GetManagerIdModel {
    String message;
    User user;

    GetManagerIdModel({
        required this.message,
        required this.user,
    });

    factory GetManagerIdModel.fromJson(Map<String, dynamic> json) => GetManagerIdModel(
        message: json["message"],
        user: User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "user": user.toJson(),
    };
}

class User {
    String id;
    String firstName;
    String lastName;
    String middleName;
    String email;
    String phone;

    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.middleName,
        required this.email,
        required this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        middleName: json["middle_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "middle_name": middleName,
        "email": email,
        "phone": phone,
    };
}
