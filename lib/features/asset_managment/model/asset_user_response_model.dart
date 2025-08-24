// To parse this JSON data, do
//
//     final assetUserResponseModel = assetUserResponseModelFromJson(jsonString);

import 'dart:convert';

AssetUserResponseModel assetUserResponseModelFromJson(String str) =>
    AssetUserResponseModel.fromJson(json.decode(str));

String assetUserResponseModelToJson(AssetUserResponseModel data) =>
    json.encode(data.toJson());

class AssetUserResponseModel {
  String? message;
  List<Datum>? data;
  int? totalCount;
  int? totalPages;
  int? currentPage;

  AssetUserResponseModel({
    this.message,
    this.data,
    this.totalCount,
    this.totalPages,
    this.currentPage,
  });

  factory AssetUserResponseModel.fromJson(Map<String, dynamic> json) =>
      AssetUserResponseModel(
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        totalCount: json["total_count"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total_count": totalCount,
        "total_pages": totalPages,
        "current_page": currentPage,
      };
}

class Datum {
  String? id;
  String? title;
  String? firstName;
  String? middleName;
  String? lastName;
  String? email;
  String? phone;
  String? status;
  String? gender;
  dynamic dateOfBirth;
  int? loginAttempts;
  dynamic lockedUntil;
  String? otp;
  DateTime? otpExpiresAt;
  bool? otpVerified;
  DateTime? lastLoginAt;
  String? profileImage;
  dynamic personalDetails;
  List<dynamic>? familyInformation;
  List<dynamic>? emergencyContact;
  bool? securitySettings;
  List<dynamic>? customFields;
  List<dynamic>? notificationSettings;
  bool? isDeleted;
  String? deviceId;
  String? createdBy;
  String? updatedBy;
  DateTime? datumCreatedAt;
  DateTime? datumUpdatedAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<dynamic>? userEmergencyContacts;
  List<UserPreference>? userPreferences;
  List<dynamic>? userFamilyInfo;
  UserMappings? userMappings;

  Datum({
    this.id,
    this.title,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.phone,
    this.status,
    this.gender,
    this.dateOfBirth,
    this.loginAttempts,
    this.lockedUntil,
    this.otp,
    this.otpExpiresAt,
    this.otpVerified,
    this.lastLoginAt,
    this.profileImage,
    this.personalDetails,
    this.familyInformation,
    this.emergencyContact,
    this.securitySettings,
    this.customFields,
    this.notificationSettings,
    this.isDeleted,
    this.deviceId,
    this.createdBy,
    this.updatedBy,
    this.datumCreatedAt,
    this.datumUpdatedAt,
    this.createdAt,
    this.updatedAt,
    this.userEmergencyContacts,
    this.userPreferences,
    this.userFamilyInfo,
    this.userMappings,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: json["status"],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"],
        loginAttempts: json["login_attempts"],
        lockedUntil: json["locked_until"],
        otp: json["otp"],
        otpExpiresAt: json["otp_expires_at"] == null
            ? null
            : DateTime.parse(json["otp_expires_at"]),
        otpVerified: json["otp_verified"],
        lastLoginAt: json["last_login_at"] == null
            ? null
            : DateTime.parse(json["last_login_at"]),
        profileImage: json["profile_image"],
        personalDetails: json["personal_details"],
        familyInformation: json["family_information"] == null
            ? []
            : List<dynamic>.from(json["family_information"]!.map((x) => x)),
        emergencyContact: json["emergency_contact"] == null
            ? []
            : List<dynamic>.from(json["emergency_contact"]!.map((x) => x)),
        securitySettings: json["security_settings"],
        customFields: json["custom_fields"] == null
            ? []
            : List<dynamic>.from(json["custom_fields"]!.map((x) => x)),
        notificationSettings: json["notification_settings"] == null
            ? []
            : List<dynamic>.from(json["notification_settings"]!.map((x) => x)),
        isDeleted: json["is_deleted"],
        deviceId: json["device_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        datumCreatedAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        datumUpdatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        userEmergencyContacts: json["user_emergency_contacts"] == null
            ? []
            : List<dynamic>.from(
                json["user_emergency_contacts"]!.map((x) => x)),
        userPreferences: json["user_preferences"] == null
            ? []
            : List<UserPreference>.from(json["user_preferences"]!
                .map((x) => UserPreference.fromJson(x))),
        userFamilyInfo: json["user_family_info"] == null
            ? []
            : List<dynamic>.from(json["user_family_info"]!.map((x) => x)),
        userMappings: json["user_mappings"] == null
            ? null
            : UserMappings.fromJson(json["user_mappings"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status,
        "gender": gender,
        "date_of_birth": dateOfBirth,
        "login_attempts": loginAttempts,
        "locked_until": lockedUntil,
        "otp": otp,
        "otp_expires_at": otpExpiresAt?.toIso8601String(),
        "otp_verified": otpVerified,
        "last_login_at": lastLoginAt?.toIso8601String(),
        "profile_image": profileImage,
        "personal_details": personalDetails,
        "family_information": familyInformation == null
            ? []
            : List<dynamic>.from(familyInformation!.map((x) => x)),
        "emergency_contact": emergencyContact == null
            ? []
            : List<dynamic>.from(emergencyContact!.map((x) => x)),
        "security_settings": securitySettings,
        "custom_fields": customFields == null
            ? []
            : List<dynamic>.from(customFields!.map((x) => x)),
        "notification_settings": notificationSettings == null
            ? []
            : List<dynamic>.from(notificationSettings!.map((x) => x)),
        "is_deleted": isDeleted,
        "device_id": deviceId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": datumCreatedAt?.toIso8601String(),
        "updated_at": datumUpdatedAt?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "user_emergency_contacts": userEmergencyContacts == null
            ? []
            : List<dynamic>.from(userEmergencyContacts!.map((x) => x)),
        "user_preferences": userPreferences == null
            ? []
            : List<dynamic>.from(userPreferences!.map((x) => x.toJson())),
        "user_family_info": userFamilyInfo == null
            ? []
            : List<dynamic>.from(userFamilyInfo!.map((x) => x)),
        "user_mappings": userMappings?.toJson(),
      };
}

class UserMappings {
  String? id;
  String? userId;
  String? clientId;
  String? roleId;
  String? departmentId;
  String? shiftId;
  String? status;
  String? employeeId;
  dynamic position;
  dynamic joiningDate;
  DateTime? lastActiveAt;
  dynamic locationId;
  String? officialEmail;
  String? manager;
  bool? isGeofencing;
  bool? isRemote;
  String? designation;
  String? deviceId;
  dynamic attendanceId;
  String? createdBy;
  String? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? isDeleted;
  Client? client;
  RoleClass? role;
  dynamic location;
  Shift? shift;
  Department? department;
  Managers? managers;

  UserMappings({
    this.id,
    this.userId,
    this.clientId,
    this.roleId,
    this.departmentId,
    this.shiftId,
    this.status,
    this.employeeId,
    this.position,
    this.joiningDate,
    this.lastActiveAt,
    this.locationId,
    this.officialEmail,
    this.manager,
    this.isGeofencing,
    this.isRemote,
    this.designation,
    this.deviceId,
    this.attendanceId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.isDeleted,
    this.client,
    this.role,
    this.location,
    this.shift,
    this.department,
    this.managers,
  });

  factory UserMappings.fromJson(Map<String, dynamic> json) => UserMappings(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        roleId: json["role_id"],
        departmentId: json["department_id"],
        shiftId: json["shift_id"],
        status: json["status"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: json["joining_date"],
        lastActiveAt: json["last_active_at"] == null
            ? null
            : DateTime.parse(json["last_active_at"]),
        locationId: json["location_id"],
        officialEmail: json["official_email"],
        manager: json["manager"],
        isGeofencing: json["is_geofencing"],
        isRemote: json["is_remote"],
        designation: json["designation"],
        deviceId: json["device_id"],
        attendanceId: json["attendance_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        isDeleted: json["is_deleted"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        role: json["role"] == null ? null : RoleClass.fromJson(json["role"]),
        location: json["location"],
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
        department: json["department"] == null
            ? null
            : Department.fromJson(json["department"]),
        managers: json["managers"] == null
            ? null
            : Managers.fromJson(json["managers"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "department_id": departmentId,
        "shift_id": shiftId,
        "status": status,
        "employee_id": employeeId,
        "position": position,
        "joining_date": joiningDate,
        "last_active_at": lastActiveAt?.toIso8601String(),
        "location_id": locationId,
        "official_email": officialEmail,
        "manager": manager,
        "is_geofencing": isGeofencing,
        "is_remote": isRemote,
        "designation": designation,
        "device_id": deviceId,
        "attendance_id": attendanceId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "is_deleted": isDeleted,
        "client": client?.toJson(),
        "role": role?.toJson(),
        "location": location,
        "shift": shift?.toJson(),
        "department": department?.toJson(),
        "managers": managers?.toJson(),
      };
}

class Client {
  String? id;
  List<OrgnDetail>? orgnDetails;
  List<PrimaryInfo>? primaryInfo;
  List<PrimaryContact>? primaryContact;
  List<LegalInfo>? legalInfo;
  List<AdminDetail>? adminDetails;
  dynamic customFields;
  String? status;

  Client({
    this.id,
    this.orgnDetails,
    this.primaryInfo,
    this.primaryContact,
    this.legalInfo,
    this.adminDetails,
    this.customFields,
    this.status,
  });

  factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"],
        orgnDetails: json["orgn_details"] == null
            ? []
            : List<OrgnDetail>.from(
                json["orgn_details"]!.map((x) => OrgnDetail.fromJson(x))),
        primaryInfo: json["primary_info"] == null
            ? []
            : List<PrimaryInfo>.from(
                json["primary_info"]!.map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: json["primary_contact"] == null
            ? []
            : List<PrimaryContact>.from(json["primary_contact"]!
                .map((x) => PrimaryContact.fromJson(x))),
        legalInfo: json["legal_info"] == null
            ? []
            : List<LegalInfo>.from(
                json["legal_info"]!.map((x) => LegalInfo.fromJson(x))),
        adminDetails: json["admin_details"] == null
            ? []
            : List<AdminDetail>.from(
                json["admin_details"]!.map((x) => AdminDetail.fromJson(x))),
        customFields: json["custom_fields"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": orgnDetails == null
            ? []
            : List<dynamic>.from(orgnDetails!.map((x) => x.toJson())),
        "primary_info": primaryInfo == null
            ? []
            : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primary_contact": primaryContact == null
            ? []
            : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "legal_info": legalInfo == null
            ? []
            : List<dynamic>.from(legalInfo!.map((x) => x.toJson())),
        "admin_details": adminDetails == null
            ? []
            : List<dynamic>.from(adminDetails!.map((x) => x.toJson())),
        "custom_fields": customFields,
        "status": status,
      };
}

class AdminDetail {
  InviteName? inviteName;
  RoleEnum? role;

  AdminDetail({
    this.inviteName,
    this.role,
  });

  factory AdminDetail.fromJson(Map<String, dynamic> json) => AdminDetail(
        inviteName: inviteNameValues.map[json["invite_name"]]!,
        role: roleEnumValues.map[json["role"]]!,
      );

  Map<String, dynamic> toJson() => {
        "invite_name": inviteNameValues.reverse[inviteName],
        "role": roleEnumValues.reverse[role],
      };
}

enum InviteName { NAGARE, NAVKESH, NAVKESHGMAILCOM }

final inviteNameValues = EnumValues({
  "nagare": InviteName.NAGARE,
  "navkesh": InviteName.NAVKESH,
  "navkeshgmailcom": InviteName.NAVKESHGMAILCOM
});

enum RoleEnum { ADMIN }

final roleEnumValues = EnumValues({"Admin": RoleEnum.ADMIN});

class LegalInfo {
  String? legalOrgnName;

  LegalInfo({
    this.legalOrgnName,
  });

  factory LegalInfo.fromJson(Map<String, dynamic> json) => LegalInfo(
        legalOrgnName: json["legal_orgn_name"],
      );

  Map<String, dynamic> toJson() => {
        "legal_orgn_name": legalOrgnName,
      };
}

class OrgnDetail {
  String? orgnName;
  String? orgnType;
  String? logo;
  String? address;

  OrgnDetail({
    this.orgnName,
    this.orgnType,
    this.logo,
    this.address,
  });

  factory OrgnDetail.fromJson(Map<String, dynamic> json) => OrgnDetail(
        orgnName: json["orgn_name"],
        orgnType: json["orgn_type"],
        logo: json["logo"],
        address: json["address"],
      );

  Map<String, dynamic> toJson() => {
        "orgn_name": orgnName,
        "orgn_type": orgnType,
        "logo": logo,
        "address": address,
      };
}

class PrimaryContact {
  String? name;
  String? phoneNumber;
  String? email;

  PrimaryContact({
    this.name,
    this.phoneNumber,
    this.email,
  });

  factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        phoneNumber: json["phone_number"],
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "email": email,
      };
}

class PrimaryInfo {
  String? orgnEmail;
  String? orgnPhone;
  String? shortName;
  String? parentOrgn;
  List<Location>? locations;

  PrimaryInfo({
    this.orgnEmail,
    this.orgnPhone,
    this.shortName,
    this.parentOrgn,
    this.locations,
  });

  factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"],
        parentOrgn: json["parent_orgn"],
        locations: json["locations"] == null
            ? []
            : List<Location>.from(
                json["locations"]!.map((x) => Location.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "orgn_email": orgnEmail,
        "orgn_phone": orgnPhone,
        "short_name": shortName,
        "parent_orgn": parentOrgn,
        "locations": locations == null
            ? []
            : List<dynamic>.from(locations!.map((x) => x.toJson())),
      };
}

class Location {
  String? latitude;
  String? longitude;

  Location({
    this.latitude,
    this.longitude,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        latitude: json["latitude"],
        longitude: json["longitude"],
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
      };
}

class Department {
  String? id;
  String? name;

  Department({
    this.id,
    this.name,
  });

  factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

class Managers {
  String? id;
  String? firstName;
  String? lastName;

  Managers({
    this.id,
    this.firstName,
    this.lastName,
  });

  factory Managers.fromJson(Map<String, dynamic> json) => Managers(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
      };
}

class RoleClass {
  String? id;
  String? name;
  String? shortCode;
  String? description;
  bool? isSystem;

  RoleClass({
    this.id,
    this.name,
    this.shortCode,
    this.description,
    this.isSystem,
  });

  factory RoleClass.fromJson(Map<String, dynamic> json) => RoleClass(
        id: json["id"],
        name: json["name"],
        shortCode: json["short_code"],
        description: json["description"],
        isSystem: json["is_system"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "short_code": shortCode,
        "description": description,
        "is_system": isSystem,
      };
}

class Shift {
  String? id;
  String? shiftType;

  Shift({
    this.id,
    this.shiftType,
  });

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"],
        shiftType: json["shift_type"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType,
      };
}

class UserPreference {
  String? id;
  String? userId;
  String? type;
  String? subType;
  int? value;

  UserPreference({
    this.id,
    this.userId,
    this.type,
    this.subType,
    this.value,
  });

  factory UserPreference.fromJson(Map<String, dynamic> json) => UserPreference(
        id: json["id"],
        userId: json["user_id"],
        type: json["type"],
        subType: json["sub_type"],
        value: json["value"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "type": type,
        "sub_type": subType,
        "value": value,
      };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
