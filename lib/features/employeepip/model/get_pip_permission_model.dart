
class GetPipPermissionModel {
  bool success;
  Hostel hostel;
  Pip pip;

  GetPipPermissionModel({
    required this.success,
    required this.hostel,
    required this.pip,
  });

  factory GetPipPermissionModel.fromJson(Map<String, dynamic> json) =>
      GetPipPermissionModel(
        success: json["success"],
        hostel: Hostel.fromJson(json["hostel"]),
        pip: Pip.fromJson(json["pip"]),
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

class Pip {
  bool hasPermission;
  String message;

  Pip({
    required this.hasPermission,
    required this.message,
  });

  factory Pip.fromJson(Map<String, dynamic> json) => Pip(
        hasPermission: json["hasPermission"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "hasPermission": hasPermission,
        "message": message,
      };
}