
class HostelPermissionResponseModel {
    bool success;
    bool hasPermission;
    String message;

    HostelPermissionResponseModel({
        required this.success,
        required this.hasPermission,
        required this.message,
    });

    factory HostelPermissionResponseModel.fromJson(Map<String, dynamic> json) => HostelPermissionResponseModel(
        success: json["success"],
        hasPermission: json["hasPermission"],
        message: json["message"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "hasPermission": hasPermission,
        "message": message,
    };
}
