
class HostelPermissionResponseModel {
    bool success;
    Hostel hostel;
    Hostel pip;

    HostelPermissionResponseModel({
        required this.success,
        required this.hostel,
        required this.pip,
    });

    factory HostelPermissionResponseModel.fromJson(Map<String, dynamic> json) => HostelPermissionResponseModel(
        success: json["success"],
        hostel: Hostel.fromJson(json["hostel"]),
        pip: Hostel.fromJson(json["pip"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "hostel": hostel.toJson(),
        "pip": pip.toJson(),
    };
}

class Hostel {
    bool hasPermission;
    String message;

    Hostel({
        required this.hasPermission,
        required this.message,
    });

    factory Hostel.fromJson(Map<String, dynamic> json) => Hostel(
        hasPermission: json["hasPermission"],
        message: json["message"],
    );

    Map<String, dynamic> toJson() => {
        "hasPermission": hasPermission,
        "message": message,
    };
}
