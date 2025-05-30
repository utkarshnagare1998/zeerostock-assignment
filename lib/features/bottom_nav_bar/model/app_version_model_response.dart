
class AppVersionModelResponse {
    bool? success;
    List<Datum>? data;

    AppVersionModelResponse({
        this.success,
        this.data,
    });

    factory AppVersionModelResponse.fromJson(Map<String, dynamic> json) => AppVersionModelResponse(
        success: json["success"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class Datum {
    String? id;
    String? appName;
    String? platform;
    String? latestVersion;
    String? minSupportedVersion;
    bool? updateRequired;
    String? storeUrl;

    Datum({
        this.id,
        this.appName,
        this.platform,
        this.latestVersion,
        this.minSupportedVersion,
        this.updateRequired,
        this.storeUrl,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        appName: json["app_name"],
        platform: json["platform"],
        latestVersion: json["latest_version"],
        minSupportedVersion: json["min_supported_version"],
        updateRequired: json["updateRequired"],
        storeUrl: json["storeUrl"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "app_name": appName,
        "platform": platform,
        "latest_version": latestVersion,
        "min_supported_version": minSupportedVersion,
        "updateRequired": updateRequired,
        "storeUrl": storeUrl,
    };
}
