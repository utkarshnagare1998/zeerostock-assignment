
class LoginResponse {
    String? accessToken;
    String? refreshToken;
    int? expiresIn;
    User? user;

    LoginResponse({
        this.accessToken,
        this.refreshToken,
        this.expiresIn,
        this.user,
    });

    factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken: json["access_token"],
        refreshToken: json["refresh_token"],
        expiresIn: json["expires_in"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "access_token": accessToken,
        "refresh_token": refreshToken,
        "expires_in": expiresIn,
        "user": user?.toJson(),
    };
}

class User {
    String? id;
    String? firstName;
    String? lastName;
    String? email;
    String? phone;
    String? status;

    User({
        this.id,
        this.firstName,
        this.lastName,
        this.email,
        this.phone,
        this.status,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status,
    };
}
