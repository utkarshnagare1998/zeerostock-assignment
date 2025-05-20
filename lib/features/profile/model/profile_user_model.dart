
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
    dynamic profileImage;
    List<OfficialInformation>? officialInformation;
    dynamic personalDetails;
    dynamic familyInformation;
    String? emergencyContact;
    List<dynamic>? securitySettings;
    String? customFields;
    dynamic locationId;
    bool? hasGeofencing;
    bool? isRemote;
    dynamic geofenceRange;
    dynamic notificationSettings;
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
        this.locationId,
        this.hasGeofencing,
        this.isRemote,
        this.geofenceRange,
        this.notificationSettings,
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
        emergencyContact: json["emergency_contact"],
        securitySettings: json["security_settings"] == null ? [] : List<dynamic>.from(json["security_settings"]!.map((x) => x)),
        customFields: json["custom_fields"],
        locationId: json["location_id"],
        hasGeofencing: json["has_geofencing"],
        isRemote: json["is_remote"],
        geofenceRange: json["geofence_range"],
        notificationSettings: json["notification_settings"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        userMappings: json["user_mappings"] == null ? [] : List<UserMapping>.from(json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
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
        "emergency_contact": emergencyContact,
        "security_settings": securitySettings == null ? [] : List<dynamic>.from(securitySettings!.map((x) => x)),
        "custom_fields": customFields,
        "location_id": locationId,
        "has_geofencing": hasGeofencing,
        "is_remote": isRemote,
        "geofence_range": geofenceRange,
        "notification_settings": notificationSettings,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "user_mappings": userMappings == null ? [] : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
    };
}

class OfficialInformation {
    String? role;
    dynamic shift;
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

class UserMapping {
    String? id;
    String? userId;
    String? clientId;
    String? roleId;
    dynamic departmentId;
    dynamic shiftId;
    String? status;
    dynamic employeeId;
    dynamic position;
    dynamic joiningDate;
    dynamic lastActiveAt;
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
        this.shiftId,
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
        shiftId: json["shift_id"],
        status: json["status"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: json["joining_date"],
        lastActiveAt: json["last_active_at"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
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
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "client": client?.toJson(),
        "role": role?.toJson(),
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
        gstNo: json["gstNo"],
        panNo: json["panNo"],
        legalOrgnName: json["legal_orgn_name"],
    );

    Map<String, dynamic> toJson() => {
        "gstNo": gstNo,
        "panNo": panNo,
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
    List<Location>? locations;
    String? orgnEmail;
    String? orgnPhone;
    String? shortName;
    String? parentOrgn;
    String? orgnWebsite;

    PrimaryInfo({
        this.locations,
        this.orgnEmail,
        this.orgnPhone,
        this.shortName,
        this.parentOrgn,
        this.orgnWebsite,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        locations: json["locations"] == null ? [] : List<Location>.from(json["locations"]!.map((x) => Location.fromJson(x))),
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"],
        parentOrgn: json["parent_orgn"],
        orgnWebsite: json["orgn_website"],
    );

    Map<String, dynamic> toJson() => {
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
