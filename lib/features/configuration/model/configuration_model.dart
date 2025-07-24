// To parse this JSON data, do
//
//     final configurationsModel = configurationsModelFromJson(jsonString);

import 'dart:convert';

ConfigurationsModel configurationsModelFromJson(String str) => ConfigurationsModel.fromJson(json.decode(str));

String configurationsModelToJson(ConfigurationsModel data) => json.encode(data.toJson());

class ConfigurationsModel {
    String? message;
    List<Map<String, String?>>? data;

    ConfigurationsModel({
        this.message,
        this.data,
    });

    factory ConfigurationsModel.fromJson(Map<String, dynamic> json) => ConfigurationsModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Map<String, String?>>.from(json["data"]!.map((x) => Map.from(x).map((k, v) => MapEntry<String, String?>(k, v)))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => Map.from(x).map((k, v) => MapEntry<String, dynamic>(k, v)))),
    };
}
