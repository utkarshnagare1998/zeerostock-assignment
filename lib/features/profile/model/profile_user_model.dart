// To parse this JSON data, do
//
//     final profileUserModel = profileUserModelFromJson(jsonString);

import 'dart:convert';

ProfileUserModel profileUserModelFromJson(String str) => ProfileUserModel.fromJson(json.decode(str));

String profileUserModelToJson(ProfileUserModel data) => json.encode(data.toJson());

class ProfileUserModel {
    String? id;
    String? title;
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;
    String? phone;
    String? password;
    String? status;
    int? loginAttempts;
    dynamic lockedUntil;
    dynamic otp;
    dynamic otpExpiresAt;
    bool? otpVerified;
    DateTime? lastLoginAt;
    String? profileImage;
    List<OfficialInformation>? officialInformation;
    List<EmergencyContact>? emergencyContact;
    List<SecuritySetting>? securitySettings;
    CustomFields? customFields;
    DateTime? createdAt;
    DateTime? updatedAt;
    List<UserMapping>? userMappings;

    ProfileUserModel({
        this.id,
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
        this.password,
        this.status,
        this.loginAttempts,
        this.lockedUntil,
        this.otp,
        this.otpExpiresAt,
        this.otpVerified,
        this.lastLoginAt,
        this.profileImage,
        this.officialInformation,
        this.emergencyContact,
        this.securitySettings,
        this.customFields,
        this.createdAt,
        this.updatedAt,
        this.userMappings,
    });

    factory ProfileUserModel.fromJson(Map<String, dynamic> json) => ProfileUserModel(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        password: json["password"],
        status: json["status"],
        loginAttempts: json["login_attempts"],
        lockedUntil: json["locked_until"],
        otp: json["otp"],
        otpExpiresAt: json["otp_expires_at"],
        otpVerified: json["otp_verified"],
        lastLoginAt: json["last_login_at"] == null ? null : DateTime.parse(json["last_login_at"]),
        profileImage: json["profile_image"],
        officialInformation: json["official_information"] == null ? [] : List<OfficialInformation>.from(json["official_information"]!.map((x) => OfficialInformation.fromJson(x))),
        emergencyContact: json["emergency_contact"] == null ? [] : List<EmergencyContact>.from(json["emergency_contact"]!.map((x) => EmergencyContact.fromJson(x))),
        securitySettings: json["security_settings"] == null ? [] : List<SecuritySetting>.from(json["security_settings"]!.map((x) => SecuritySetting.fromJson(x))),
        customFields: json["custom_fields"] == null ? null : CustomFields.fromJson(json["custom_fields"]),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        userMappings: json["UserMappings"] == null ? [] : List<UserMapping>.from(json["UserMappings"]!.map((x) => UserMapping.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "password": password,
        "status": status,
        "login_attempts": loginAttempts,
        "locked_until": lockedUntil,
        "otp": otp,
        "otp_expires_at": otpExpiresAt,
        "otp_verified": otpVerified,
        "last_login_at": lastLoginAt?.toIso8601String(),
        "profile_image": profileImage,
        "official_information": officialInformation == null ? [] : List<dynamic>.from(officialInformation!.map((x) => x.toJson())),
        "emergency_contact": emergencyContact == null ? [] : List<dynamic>.from(emergencyContact!.map((x) => x.toJson())),
        "security_settings": securitySettings == null ? [] : List<dynamic>.from(securitySettings!.map((x) => x.toJson())),
        "custom_fields": customFields?.toJson(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "UserMappings": userMappings == null ? [] : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
    };
}

class CustomFields {
    CustomFields();

    factory CustomFields.fromJson(Map<String, dynamic> json) => CustomFields(
    );

    Map<String, dynamic> toJson() => {
    };
}

class EmergencyContact {
    String? name;
    String? phoneNumber;
    String? relationship;

    EmergencyContact({
        this.name,
        this.phoneNumber,
        this.relationship,
    });

    factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        name: json["name"],
        phoneNumber: json["phone_number"],
        relationship: json["relationship"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "relationship": relationship,
    };
}

class OfficialInformation {
    String? role;
    String? department;
    String? employeeId;
    String? officialEmail;
    String? searchManager;

    OfficialInformation({
        this.role,
        this.department,
        this.employeeId,
        this.officialEmail,
        this.searchManager,
    });

    factory OfficialInformation.fromJson(Map<String, dynamic> json) => OfficialInformation(
        role: json["role"],
        department: json["department"],
        employeeId: json["employee_id"],
        officialEmail: json["official_email"],
        searchManager: json["search_manager"],
    );

    Map<String, dynamic> toJson() => {
        "role": role,
        "department": department,
        "employee_id": employeeId,
        "official_email": officialEmail,
        "search_manager": searchManager,
    };
}

class SecuritySetting {
    dynamic rfidDetails;

    SecuritySetting({
        this.rfidDetails,
    });

    factory SecuritySetting.fromJson(Map<String, dynamic> json) => SecuritySetting(
        rfidDetails: json["rfid_details"],
    );

    Map<String, dynamic> toJson() => {
        "rfid_details": rfidDetails,
    };
}

class UserMapping {
    String? id;
    String? userId;
    String? clientId;
    String? roleId;
    String? departmentId;
    String? status;
    String? employeeId;
    String? position;
    DateTime? joiningDate;
    DateTime? lastActiveAt;
    DateTime? createdAt;
    DateTime? updatedAt;
    Client? client;
    Role? role;

    UserMapping({
        this.id,
        this.userId,
        this.clientId,
        this.roleId,
        this.departmentId,
        this.status,
        this.employeeId,
        this.position,
        this.joiningDate,
        this.lastActiveAt,
        this.createdAt,
        this.updatedAt,
        this.client,
        this.role,
    });

    factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        roleId: json["role_id"],
        departmentId: json["department_id"],
        status: json["status"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: json["joining_date"] == null ? null : DateTime.parse(json["joining_date"]),
        lastActiveAt: json["last_active_at"] == null ? null : DateTime.parse(json["last_active_at"]),
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        client: json["Client"] == null ? null : Client.fromJson(json["Client"]),
        role: json["Role"] == null ? null : Role.fromJson(json["Role"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "department_id": departmentId,
        "status": status,
        "employee_id": employeeId,
        "position": position,
        "joining_date": joiningDate?.toIso8601String(),
        "last_active_at": lastActiveAt?.toIso8601String(),
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "Client": client?.toJson(),
        "Role": role?.toJson(),
    };
}

class Client {
    String? id;
    List<OrgnDetail>? orgnDetails;
    List<PrimaryInfo>? primaryInfo;
    List<PrimaryContact>? primaryContact;
    List<LegalInfo>? legalInfo;
    List<AdminDetail>? adminDetails;
    List<CustomField>? customFields;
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
        orgnDetails: json["orgn_details"] == null ? [] : List<OrgnDetail>.from(json["orgn_details"]!.map((x) => OrgnDetail.fromJson(x))),
        primaryInfo: json["primary_info"] == null ? [] : List<PrimaryInfo>.from(json["primary_info"]!.map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
        legalInfo: json["legal_info"] == null ? [] : List<LegalInfo>.from(json["legal_info"]!.map((x) => LegalInfo.fromJson(x))),
        adminDetails: json["admin_details"] == null ? [] : List<AdminDetail>.from(json["admin_details"]!.map((x) => AdminDetail.fromJson(x))),
        customFields: json["custom_fields"] == null ? [] : List<CustomField>.from(json["custom_fields"]!.map((x) => CustomField.fromJson(x))),
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": orgnDetails == null ? [] : List<dynamic>.from(orgnDetails!.map((x) => x.toJson())),
        "primary_info": primaryInfo == null ? [] : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "legal_info": legalInfo == null ? [] : List<dynamic>.from(legalInfo!.map((x) => x.toJson())),
        "admin_details": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x.toJson())),
        "custom_fields": customFields == null ? [] : List<dynamic>.from(customFields!.map((x) => x.toJson())),
        "status": status,
    };
}

class AdminDetail {
    String? role;
    String? adminName;
    String? adminEmail;
    String? adminPhone;
    dynamic profileImg;

    AdminDetail({
        this.role,
        this.adminName,
        this.adminEmail,
        this.adminPhone,
        this.profileImg,
    });

    factory AdminDetail.fromJson(Map<String, dynamic> json) => AdminDetail(
        role: json["role"],
        adminName: json["admin_name"],
        adminEmail: json["admin_email"],
        adminPhone: json["admin_phone"],
        profileImg: json["profile_img"],
    );

    Map<String, dynamic> toJson() => {
        "role": role,
        "admin_name": adminName,
        "admin_email": adminEmail,
        "admin_phone": adminPhone,
        "profile_img": profileImg,
    };
}

class CustomField {
    int? employeeCount;
    String? businessSector;

    CustomField({
        this.employeeCount,
        this.businessSector,
    });

    factory CustomField.fromJson(Map<String, dynamic> json) => CustomField(
        employeeCount: json["employee_count"],
        businessSector: json["business_sector"],
    );

    Map<String, dynamic> toJson() => {
        "employee_count": employeeCount,
        "business_sector": businessSector,
    };
}

class LegalInfo {
    String? gstNo;
    String? panNo;
    String? legalOrgnName;

    LegalInfo({
        this.gstNo,
        this.panNo,
        this.legalOrgnName,
    });

    factory LegalInfo.fromJson(Map<String, dynamic> json) => LegalInfo(
        gstNo: json["gst_no"],
        panNo: json["pan_no"],
        legalOrgnName: json["legal_orgn_name"],
    );

    Map<String, dynamic> toJson() => {
        "gst_no": gstNo,
        "pan_no": panNo,
        "legal_orgn_name": legalOrgnName,
    };
}

class OrgnDetail {
    String? logo;
    String? address;
    String? orgnName;
    String? orgnType;

    OrgnDetail({
        this.logo,
        this.address,
        this.orgnName,
        this.orgnType,
    });

    factory OrgnDetail.fromJson(Map<String, dynamic> json) => OrgnDetail(
        logo: json["logo"],
        address: json["address"],
        orgnName: json["orgn_name"],
        orgnType: json["orgn_type"],
    );

    Map<String, dynamic> toJson() => {
        "logo": logo,
        "address": address,
        "orgn_name": orgnName,
        "orgn_type": orgnType,
    };
}

class PrimaryContact {
    String? city;
    String? name;
    String? email;
    String? website;
    String? phoneNumber;
    String? officialEmail;
    String? officialPhone;

    PrimaryContact({
        this.city,
        this.name,
        this.email,
        this.website,
        this.phoneNumber,
        this.officialEmail,
        this.officialPhone,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        city: json["city"],
        name: json["name"],
        email: json["email"],
        website: json["website"],
        phoneNumber: json["phone_number"],
        officialEmail: json["official_email"],
        officialPhone: json["official_phone"],
    );

    Map<String, dynamic> toJson() => {
        "city": city,
        "name": name,
        "email": email,
        "website": website,
        "phone_number": phoneNumber,
        "official_email": officialEmail,
        "official_phone": officialPhone,
    };
}

class PrimaryInfo {
    String? domain;
    List<Location>? locations;
    String? orgnEmail;
    String? orgnPhone;
    String? shortName;
    String? parentOrgn;
    String? orgnWebsite;

    PrimaryInfo({
        this.domain,
        this.locations,
        this.orgnEmail,
        this.orgnPhone,
        this.shortName,
        this.parentOrgn,
        this.orgnWebsite,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        domain: json["domain"],
        locations: json["locations"] == null ? [] : List<Location>.from(json["locations"]!.map((x) => Location.fromJson(x))),
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"],
        parentOrgn: json["parent_orgn"],
        orgnWebsite: json["orgn_website"],
    );

    Map<String, dynamic> toJson() => {
        "domain": domain,
        "locations": locations == null ? [] : List<dynamic>.from(locations!.map((x) => x.toJson())),
        "orgn_email": orgnEmail,
        "orgn_phone": orgnPhone,
        "short_name": shortName,
        "parent_orgn": parentOrgn,
        "orgn_website": orgnWebsite,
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

class Role {
    String? id;
    String? name;
    String? shortCode;
    String? description;
    bool? isSystem;

    Role({
        this.id,
        this.name,
        this.shortCode,
        this.description,
        this.isSystem,
    });

    factory Role.fromJson(Map<String, dynamic> json) => Role(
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
