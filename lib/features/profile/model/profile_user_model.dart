
class ProfileUserModel {
    String? id;
    String? title;
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;
    String? phone;
    String? status;
    dynamic gender;
    dynamic dateOfBirth;
    int? loginAttempts;
    dynamic lockedUntil;
    dynamic otp;
    dynamic otpExpiresAt;
    bool? otpVerified;
    DateTime? lastLoginAt;
    String? profileImage;
    List<OfficialInformation>? officialInformation;
    dynamic personalDetails;
    dynamic familyInformation;
    List<dynamic>? emergencyContact;
    List<SecuritySetting>? securitySettings;
    CustomFields? customFields;
    dynamic notificationSettings;
    bool? isDeleted;
    DateTime? createdAt;
    DateTime? updatedAt;
    List<UserMapping>? userMappings;
    List<dynamic>? userEmergencyContacts;
    List<dynamic>? userPreferences;
    List<dynamic>? userFamilyInfo;

    ProfileUserModel({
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
        this.officialInformation,
        this.personalDetails,
        this.familyInformation,
        this.emergencyContact,
        this.securitySettings,
        this.customFields,
        this.notificationSettings,
        this.isDeleted,
        this.createdAt,
        this.updatedAt,
        this.userMappings,
        this.userEmergencyContacts,
        this.userPreferences,
        this.userFamilyInfo,
    });

    factory ProfileUserModel.fromJson(Map<String, dynamic> json) => ProfileUserModel(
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
        otpExpiresAt: json["otp_expires_at"],
        otpVerified: json["otp_verified"],
        lastLoginAt: json["last_login_at"] == null ? null : DateTime.parse(json["last_login_at"]),
        profileImage: json["profile_image"],
        officialInformation: json["official_information"] == null ? [] : List<OfficialInformation>.from(json["official_information"]!.map((x) => OfficialInformation.fromJson(x))),
        personalDetails: json["personal_details"],
        familyInformation: json["family_information"],
        emergencyContact: json["emergency_contact"] == null ? [] : List<dynamic>.from(json["emergency_contact"]!.map((x) => x)),
        securitySettings: json["security_settings"] == null ? [] : List<SecuritySetting>.from(json["security_settings"]!.map((x) => SecuritySetting.fromJson(x))),
        customFields: json["custom_fields"] == null ? null : CustomFields.fromJson(json["custom_fields"]),
        notificationSettings: json["notification_settings"],
        isDeleted: json["is_deleted"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        userMappings: json["user_mappings"] == null ? [] : List<UserMapping>.from(json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
        userEmergencyContacts: json["user_emergency_contacts"] == null ? [] : List<dynamic>.from(json["user_emergency_contacts"]!.map((x) => x)),
        userPreferences: json["user_preferences"] == null ? [] : List<dynamic>.from(json["user_preferences"]!.map((x) => x)),
        userFamilyInfo: json["user_family_info"] == null ? [] : List<dynamic>.from(json["user_family_info"]!.map((x) => x)),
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
        "otp_expires_at": otpExpiresAt,
        "otp_verified": otpVerified,
        "last_login_at": lastLoginAt?.toIso8601String(),
        "profile_image": profileImage,
        "official_information": officialInformation == null ? [] : List<dynamic>.from(officialInformation!.map((x) => x.toJson())),
        "personal_details": personalDetails,
        "family_information": familyInformation,
        "emergency_contact": emergencyContact == null ? [] : List<dynamic>.from(emergencyContact!.map((x) => x)),
        "security_settings": securitySettings == null ? [] : List<dynamic>.from(securitySettings!.map((x) => x.toJson())),
        "custom_fields": customFields?.toJson(),
        "notification_settings": notificationSettings,
        "is_deleted": isDeleted,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "user_mappings": userMappings == null ? [] : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
        "user_emergency_contacts": userEmergencyContacts == null ? [] : List<dynamic>.from(userEmergencyContacts!.map((x) => x)),
        "user_preferences": userPreferences == null ? [] : List<dynamic>.from(userPreferences!.map((x) => x)),
        "user_family_info": userFamilyInfo == null ? [] : List<dynamic>.from(userFamilyInfo!.map((x) => x)),
    };
}

class CustomFields {
    CustomFields();

    factory CustomFields.fromJson(Map<String, dynamic> json) => CustomFields(
    );

    Map<String, dynamic> toJson() => {
    };
}

class OfficialInformation {
    String? role;
    String? shift;
    String? department;
    String? managerId;
    String? employeeId;
    String? officialEmail;
    String? searchManager;

    OfficialInformation({
        this.role,
        this.shift,
        this.department,
        this.managerId,
        this.employeeId,
        this.officialEmail,
        this.searchManager,
    });

    factory OfficialInformation.fromJson(Map<String, dynamic> json) => OfficialInformation(
        role: json["role"],
        shift: json["shift"],
        department: json["department"],
        managerId: json["manager_id"],
        employeeId: json["employee_id"],
        officialEmail: json["official_email"],
        searchManager: json["search_manager"],
    );

    Map<String, dynamic> toJson() => {
        "role": role,
        "shift": shift,
        "department": department,
        "manager_id": managerId,
        "employee_id": employeeId,
        "official_email": officialEmail,
        "search_manager": searchManager,
    };
}

class SecuritySetting {
    String? rfidDetails;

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
    dynamic departmentId;
    String? shiftId;
    String? status;
    dynamic employeeId;
    dynamic position;
    dynamic joiningDate;
    dynamic lastActiveAt;
    String? locationId;
    bool? isGeofencing;
    bool? isRemote;
    DateTime? createdAt;
    DateTime? updatedAt;
    bool? isDeleted;
    Client? client;
    Role? role;
    UserMappingLocation? location;

    UserMapping({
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
        this.isGeofencing,
        this.isRemote,
        this.createdAt,
        this.updatedAt,
        this.isDeleted,
        this.client,
        this.role,
        this.location,
    });

    factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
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
        lastActiveAt: json["last_active_at"],
        locationId: json["location_id"],
        isGeofencing: json["is_geofencing"],
        isRemote: json["is_remote"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        isDeleted: json["is_deleted"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        location: json["location"] == null ? null : UserMappingLocation.fromJson(json["location"]),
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
        "last_active_at": lastActiveAt,
        "location_id": locationId,
        "is_geofencing": isGeofencing,
        "is_remote": isRemote,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "is_deleted": isDeleted,
        "client": client?.toJson(),
        "role": role?.toJson(),
        "location": location?.toJson(),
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
        orgnDetails: json["orgn_details"] == null ? [] : List<OrgnDetail>.from(json["orgn_details"]!.map((x) => OrgnDetail.fromJson(x))),
        primaryInfo: json["primary_info"] == null ? [] : List<PrimaryInfo>.from(json["primary_info"]!.map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
        legalInfo: json["legal_info"] == null ? [] : List<LegalInfo>.from(json["legal_info"]!.map((x) => LegalInfo.fromJson(x))),
        adminDetails: json["admin_details"] == null ? [] : List<AdminDetail>.from(json["admin_details"]!.map((x) => AdminDetail.fromJson(x))),
        customFields: json["custom_fields"],
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": orgnDetails == null ? [] : List<dynamic>.from(orgnDetails!.map((x) => x.toJson())),
        "primary_info": primaryInfo == null ? [] : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "legal_info": legalInfo == null ? [] : List<dynamic>.from(legalInfo!.map((x) => x.toJson())),
        "admin_details": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x.toJson())),
        "custom_fields": customFields,
        "status": status,
    };
}

class AdminDetail {
    String? role;
    String? inviteName;

    AdminDetail({
        this.role,
        this.inviteName,
    });

    factory AdminDetail.fromJson(Map<String, dynamic> json) => AdminDetail(
        role: json["role"],
        inviteName: json["invite_name"],
    );

    Map<String, dynamic> toJson() => {
        "role": role,
        "invite_name": inviteName,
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
    String? name;
    String? email;
    String? website;
    String? phoneNumber;

    PrimaryContact({
        this.name,
        this.email,
        this.website,
        this.phoneNumber,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        email: json["email"],
        website: json["website"],
        phoneNumber: json["phone_number"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "email": email,
        "website": website,
        "phone_number": phoneNumber,
    };
}

class PrimaryInfo {
    String? domain;
    String? latitude;
    List<LocationElement>? locations;
    String? longitude;
    String? orgnEmail;
    String? orgnPhone;
    String? shortName;
    String? parentOrgn;
    String? orgnWebsite;

    PrimaryInfo({
        this.domain,
        this.latitude,
        this.locations,
        this.longitude,
        this.orgnEmail,
        this.orgnPhone,
        this.shortName,
        this.parentOrgn,
        this.orgnWebsite,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        domain: json["domain"],
        latitude: json["latitude"],
        locations: json["locations"] == null ? [] : List<LocationElement>.from(json["locations"]!.map((x) => LocationElement.fromJson(x))),
        longitude: json["longitude"],
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"],
        parentOrgn: json["parent_orgn"],
        orgnWebsite: json["orgn_website"],
    );

    Map<String, dynamic> toJson() => {
        "domain": domain,
        "latitude": latitude,
        "locations": locations == null ? [] : List<dynamic>.from(locations!.map((x) => x.toJson())),
        "longitude": longitude,
        "orgn_email": orgnEmail,
        "orgn_phone": orgnPhone,
        "short_name": shortName,
        "parent_orgn": parentOrgn,
        "orgn_website": orgnWebsite,
    };
}

class LocationElement {
    String? latitude;
    String? longitude;

    LocationElement({
        this.latitude,
        this.longitude,
    });

    factory LocationElement.fromJson(Map<String, dynamic> json) => LocationElement(
        latitude: json["latitude"],
        longitude: json["longitude"],
    );

    Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
    };
}

class UserMappingLocation {
    String? id;
    String? name;
    String? address;
    double? latitude;
    double? longitude;

    UserMappingLocation({
        this.id,
        this.name,
        this.address,
        this.latitude,
        this.longitude,
    });

    factory UserMappingLocation.fromJson(Map<String, dynamic> json) => UserMappingLocation(
        id: json["id"],
        name: json["name"],
        address: json["address"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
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
