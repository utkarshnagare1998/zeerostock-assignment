class GetAssetInOutLogsModel {
  bool? success;
  String? message;
  List<Datum>? data;

  GetAssetInOutLogsModel({this.success, this.message, this.data});

  GetAssetInOutLogsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      if (json['data'] is List) {
        data = <Datum>[];
        json['data'].forEach((v) {
          data!.add(Datum.fromJson(v));
        });
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Datum {
  String? id;
  String? assetId;
  String? userId;
  String? action;
  String? checkInTime;
  String? checkOutTime;
  Asset? asset;
  User? user;

  Datum(
      {this.id,
      this.assetId,
      this.userId,
      this.action,
      this.checkInTime,
      this.checkOutTime,
      this.asset,
      this.user});

  Datum.fromJson(Map<String, dynamic> json) {
    id = json['_id'] ?? json['id'];
    assetId = json['asset_id'];
    userId = json['user_id'];
    action = json['action'];
    checkInTime = json['check_in_time'];
    checkOutTime = json['check_out_time'];
    asset = json['asset'] != null ? Asset.fromJson(json['asset']) : null;
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['asset_id'] = assetId;
    data['user_id'] = userId;
    data['action'] = action;
    data['check_in_time'] = checkInTime;
    data['check_out_time'] = checkOutTime;
    if (asset != null) {
      data['asset'] = asset!.toJson();
    }
    if (user != null) {
      data['user'] = user!.toJson();
    }
    return data;
  }
}

class Asset {
  String? id;
  String? uniqueIdentifier;
  AssetCategory? assetCategory;

  Asset({this.id, this.uniqueIdentifier, this.assetCategory});

  Asset.fromJson(Map<String, dynamic> json) {
    id = json['_id'] ?? json['id'];
    uniqueIdentifier = json['unique_identifier'];
    assetCategory = json['asset_category'] != null
        ? AssetCategory.fromJson(json['asset_category'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['unique_identifier'] = uniqueIdentifier;
    if (assetCategory != null) {
      data['asset_category'] = assetCategory!.toJson();
    }
    return data;
  }
}

class AssetCategory {
  String? id;
  String? name;
  String? subType;

  AssetCategory({this.id, this.name, this.subType});

  AssetCategory.fromJson(Map<String, dynamic> json) {
    id = json['_id'] ?? json['id'] ?? json['asset_category_id'];
    name = json['name'];
    subType = json['sub_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['name'] = name;
    data['sub_type'] = subType;
    return data;
  }
}

class User {
  String? id;
  String? firstName;
  String? lastName;

  User({this.id, this.firstName, this.lastName});

  User.fromJson(Map<String, dynamic> json) {
    id = json['_id'] ?? json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    return data;
  }
}
