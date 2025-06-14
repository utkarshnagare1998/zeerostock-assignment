
class GetTripStaticsticsModel {
    String? message;
    Data? data;

    GetTripStaticsticsModel({
        this.message,
        this.data,
    });

    factory GetTripStaticsticsModel.fromJson(Map<String, dynamic> json) => GetTripStaticsticsModel(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    int? participantCount;
    int? onboarded;
    int? stopCount;

    Data({
        this.participantCount,
        this.onboarded,
        this.stopCount,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        participantCount: json["participant_count"],
        onboarded: json["onboarded"],
        stopCount: json["stop_count"],
    );

    Map<String, dynamic> toJson() => {
        "participant_count": participantCount,
        "onboarded": onboarded,
        "stop_count": stopCount,
    };
}
