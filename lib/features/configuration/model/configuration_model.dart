import 'dart:convert';

ConfigurationsModel configurationsModelFromJson(String str) => 
    ConfigurationsModel.fromJson(json.decode(str));

String configurationsModelToJson(ConfigurationsModel data) => 
    json.encode(data.toJson());

class ConfigurationsModel {
  String? message;
  List<ConfigurationData>? data;

  ConfigurationsModel({
    this.message,
    this.data,
  });

  factory ConfigurationsModel.fromJson(Map<String, dynamic> json) => 
      ConfigurationsModel(
        message: json["message"],
        data: json["data"] == null 
            ? [] 
            : List<ConfigurationData>.from(
                json["data"]!.map((x) => ConfigurationData.fromJson(x))
              ),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null 
            ? [] 
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class ConfigurationData {
  String? id;
  String? type;
  String? subType;
  String? value;
  String? locationId;
  String? departmentId;
  String? clientId;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  dynamic locations;
  dynamic departments;

  ConfigurationData({
    this.id,
    this.type,
    this.subType,
    this.value,
    this.locationId,
    this.departmentId,
    this.clientId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.locations,
    this.departments,
  });

  factory ConfigurationData.fromJson(Map<String, dynamic> json) => 
      ConfigurationData(
        id: json["id"],
        type: json["type"],
        subType: json["sub_type"],
        value: json["value"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        locations: json["locations"],
        departments: json["departments"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "sub_type": subType,
        "value": value,
        "location_id": locationId,
        "department_id": departmentId,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "locations": locations,
        "departments": departments,
      };
}