// asset_response_model.dart
class AssetResponse {
  final bool? success;
  final String? message;
  final List<AssetMapping>? data;
  final int? totalRecord;
  final int? totalPages;
  final int? page;
  final int? limit;

  AssetResponse({
    this.success,
    this.message,
    this.data,
    this.totalRecord,
    this.totalPages,
    this.page,
    this.limit,
  });

  factory AssetResponse.fromJson(Map<String, dynamic> json) {
    return AssetResponse(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? List<AssetMapping>.from(
              json['data'].map((x) => AssetMapping.fromJson(x)))
          : null,
      totalRecord: json['total_record'],
      totalPages: json['total_pages'],
      page: json['page'],
      limit: json['limit'],
    );
  }
}

class AssetMapping {
  final String? id;
  final String? assetId;
  final String? clientId;
  final String? userId;
  final String? assignedDate;
  final String? returnDate;
  final bool? isActive;
  final dynamic metadata;
  final String? serialNumber;
  final String? notes;
  final String? createdBy;
  final String? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Asset? asset;
  final User? user;

  AssetMapping({
    this.id,
    this.assetId,
    this.clientId,
    this.userId,
    this.assignedDate,
    this.returnDate,
    this.isActive,
    this.metadata,
    this.serialNumber,
    this.notes,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.asset,
    this.user,
  });

  factory AssetMapping.fromJson(Map<String, dynamic> json) {
    return AssetMapping(
      id: json['id'],
      assetId: json['asset_id'],
      clientId: json['client_id'],
      userId: json['user_id'],
      assignedDate: json['assigned_date'],
      returnDate: json['return_date'],
      isActive: json['is_active'],
      metadata: json['metadata'],
      serialNumber: json['serial_number'],
      notes: json['notes'],
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      asset: json['asset'] != null ? Asset.fromJson(json['asset']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}

class Asset {
  final String? assetName;
  final String? assetCode;
  final String? status;

  Asset({
    this.assetName,
    this.assetCode,
    this.status,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      assetName: json['asset_name'],
      assetCode: json['asset_code'],
      status: json['status'],
    );
  }
}

class User {
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? email;

  User({
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      firstName: json['first_name'],
      middleName: json['middle_name'],
      lastName: json['last_name'],
      email: json['email'],
    );
  }
}