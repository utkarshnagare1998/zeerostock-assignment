
class GetManagerResponseModel {
    List<Datum>? data;
    int? totalUsers;
    dynamic searchTerm;
    String? message;

    GetManagerResponseModel({
        this.data,
        this.totalUsers,
        this.searchTerm,
        this.message,
    });

    factory GetManagerResponseModel.fromJson(Map<String, dynamic> json) => GetManagerResponseModel(
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        totalUsers: json["totalUsers"],
        searchTerm: json["searchTerm"],
        message: json["message"],
    );

    Map<String, dynamic> toJson() => {
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "totalUsers": totalUsers,
        "searchTerm": searchTerm,
        "message": message,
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
    List<EmergencyContact>? emergencyContact;
    List<dynamic>? securitySettings;
    CustomFields? customFields;
    dynamic notificationSettings;
    bool? isDeleted;
    DateTime? createdAt;
    DateTime? updatedAt;
    List<UserMapping>? userMappings;
    List<UserEmergencyContact>? userEmergencyContacts;
    List<dynamic>? userPreferences;
    List<dynamic>? userFamilyInfo;
    List<UserOfficialInformation>? userOfficialInformation;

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
        this.userOfficialInformation,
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
        otpExpiresAt: json["otp_expires_at"],
        otpVerified: json["otp_verified"],
        lastLoginAt: json["last_login_at"] == null ? null : DateTime.parse(json["last_login_at"]),
        profileImage: json["profile_image"],
        officialInformation: json["official_information"] == null ? [] : List<OfficialInformation>.from(json["official_information"]!.map((x) => OfficialInformation.fromJson(x))),
        personalDetails: json["personal_details"],
        familyInformation: json["family_information"],
        emergencyContact: json["emergency_contact"] == null ? [] : List<EmergencyContact>.from(json["emergency_contact"]!.map((x) => EmergencyContact.fromJson(x))),
        securitySettings: json["security_settings"] == null ? [] : List<dynamic>.from(json["security_settings"]!.map((x) => x)),
        customFields: json["custom_fields"] == null ? null : CustomFields.fromJson(json["custom_fields"]),
        notificationSettings: json["notification_settings"],
        isDeleted: json["is_deleted"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        userMappings: json["user_mappings"] == null ? [] : List<UserMapping>.from(json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
        userEmergencyContacts: json["user_emergency_contacts"] == null ? [] : List<UserEmergencyContact>.from(json["user_emergency_contacts"]!.map((x) => UserEmergencyContact.fromJson(x))),
        userPreferences: json["user_preferences"] == null ? [] : List<dynamic>.from(json["user_preferences"]!.map((x) => x)),
        userFamilyInfo: json["user_family_info"] == null ? [] : List<dynamic>.from(json["user_family_info"]!.map((x) => x)),
        userOfficialInformation: json["user_official_information"] == null ? [] : List<UserOfficialInformation>.from(json["user_official_information"]!.map((x) => UserOfficialInformation.fromJson(x))),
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
        "emergency_contact": emergencyContact == null ? [] : List<dynamic>.from(emergencyContact!.map((x) => x.toJson())),
        "security_settings": securitySettings == null ? [] : List<dynamic>.from(securitySettings!.map((x) => x)),
        "custom_fields": customFields?.toJson(),
        "notification_settings": notificationSettings,
        "is_deleted": isDeleted,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "user_mappings": userMappings == null ? [] : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
        "user_emergency_contacts": userEmergencyContacts == null ? [] : List<dynamic>.from(userEmergencyContacts!.map((x) => x.toJson())),
        "user_preferences": userPreferences == null ? [] : List<dynamic>.from(userPreferences!.map((x) => x)),
        "user_family_info": userFamilyInfo == null ? [] : List<dynamic>.from(userFamilyInfo!.map((x) => x)),
        "user_official_information": userOfficialInformation == null ? [] : List<dynamic>.from(userOfficialInformation!.map((x) => x.toJson())),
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
    String? relationship;
    String? phoneNumber;

    EmergencyContact({
        this.name,
        this.relationship,
        this.phoneNumber,
    });

    factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        name: json["name"],
        relationship: json["relationship"],
        phoneNumber: json["phone_number"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "relationship": relationship,
        "phone_number": phoneNumber,
    };
}

class OfficialInformation {
    String? officialEmail;
    Department? department;
    Department? role;
    Department? manager;

    OfficialInformation({
        this.officialEmail,
        this.department,
        this.role,
        this.manager,
    });

    factory OfficialInformation.fromJson(Map<String, dynamic> json) => OfficialInformation(
        officialEmail: json["official_email"],
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
        role: json["role"] == null ? null : Department.fromJson(json["role"]),
        manager: json["manager"] == null ? null : Department.fromJson(json["manager"]),
    );

    Map<String, dynamic> toJson() => {
        "official_email": officialEmail,
        "department": department?.toJson(),
        "role": role?.toJson(),
        "manager": manager?.toJson(),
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

class UserEmergencyContact {
    String? id;
    String? userId;
    String? name;
    String? relationship;
    String? phoneNumber;

    UserEmergencyContact({
        this.id,
        this.userId,
        this.name,
        this.relationship,
        this.phoneNumber,
    });

    factory UserEmergencyContact.fromJson(Map<String, dynamic> json) => UserEmergencyContact(
        id: json["id"],
        userId: json["user_id"],
        name: json["name"],
        relationship: json["relationship"],
        phoneNumber: json["phone_number"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "name": name,
        "relationship": relationship,
        "phone_number": phoneNumber,
    };
}

class UserMapping {
    String? id;
    String? userId;
    String? clientId;
    String? roleId;
    String? departmentId;
    String? shiftId;
    String? status;
    dynamic employeeId;
    dynamic position;
    dynamic joiningDate;
    DateTime? lastActiveAt;
    String? locationId;
    bool? isGeofencing;
    bool? isRemote;
    DateTime? createdAt;
    DateTime? updatedAt;
    bool? isDeleted;
    Client? client;
    Role? role;
    UserMappingLocation? location;
    Shift? shift;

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
        this.shift,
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
        lastActiveAt: json["last_active_at"] == null ? null : DateTime.parse(json["last_active_at"]),
        locationId: json["location_id"],
        isGeofencing: json["is_geofencing"],
        isRemote: json["is_remote"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        isDeleted: json["is_deleted"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        location: json["location"] == null ? null : UserMappingLocation.fromJson(json["location"]),
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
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
        "is_geofencing": isGeofencing,
        "is_remote": isRemote,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "is_deleted": isDeleted,
        "client": client?.toJson(),
        "role": role?.toJson(),
        "location": location?.toJson(),
        "shift": shift?.toJson(),
    };
}

class Client {
    String? id;
    List<OrgnDetail>? orgnDetails;
    List<PrimaryInfo>? primaryInfo;
    List<PrimaryContact>? primaryContact;
    List<LegalInfo>? legalInfo;
    List<dynamic>? adminDetails;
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
        adminDetails: json["admin_details"] == null ? [] : List<dynamic>.from(json["admin_details"]!.map((x) => x)),
        customFields: json["custom_fields"],
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": orgnDetails == null ? [] : List<dynamic>.from(orgnDetails!.map((x) => x.toJson())),
        "primary_info": primaryInfo == null ? [] : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "legal_info": legalInfo == null ? [] : List<dynamic>.from(legalInfo!.map((x) => x.toJson())),
        "admin_details": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x)),
        "custom_fields": customFields,
        "status": status,
    };
}

class LegalInfo {
    String? legalOrgnName;
    String? gstNo;
    String? panNo;

    LegalInfo({
        this.legalOrgnName,
        this.gstNo,
        this.panNo,
    });

    factory LegalInfo.fromJson(Map<String, dynamic> json) => LegalInfo(
        legalOrgnName: json["legal_orgn_name"],
        gstNo: json["gstNo"],
        panNo: json["panNo"],
    );

    Map<String, dynamic> toJson() => {
        "legal_orgn_name": legalOrgnName,
        "gstNo": gstNo,
        "panNo": panNo,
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
    String? website;

    PrimaryContact({
        this.name,
        this.phoneNumber,
        this.email,
        this.website,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        phoneNumber: json["phone_number"],
        email: json["email"],
        website: json["website"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "email": email,
        "website": website,
    };
}

class PrimaryInfo {
    String? orgnEmail;
    String? orgnPhone;
    String? shortName;
    String? orgnWebsite;
    String? domain;
    String? parentOrgn;
    String? latitude;
    String? longitude;
    List<LocationElement>? locations;

    PrimaryInfo({
        this.orgnEmail,
        this.orgnPhone,
        this.shortName,
        this.orgnWebsite,
        this.domain,
        this.parentOrgn,
        this.latitude,
        this.longitude,
        this.locations,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"],
        orgnWebsite: json["orgn_website"],
        domain: json["domain"],
        parentOrgn: json["parent_orgn"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        locations: json["locations"] == null ? [] : List<LocationElement>.from(json["locations"]!.map((x) => LocationElement.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "orgn_email": orgnEmail,
        "orgn_phone": orgnPhone,
        "short_name": shortName,
        "orgn_website": orgnWebsite,
        "domain": domain,
        "parent_orgn": parentOrgn,
        "latitude": latitude,
        "longitude": longitude,
        "locations": locations == null ? [] : List<dynamic>.from(locations!.map((x) => x.toJson())),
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

class UserOfficialInformation {
    String? id;
    String? userId;
    String? officialEmail;
    String? role;
    String? manager;
    String? department;
    Department? departments;
    Department? roles;
    Managers? managers;

    UserOfficialInformation({
        this.id,
        this.userId,
        this.officialEmail,
        this.role,
        this.manager,
        this.department,
        this.departments,
        this.roles,
        this.managers,
    });

    factory UserOfficialInformation.fromJson(Map<String, dynamic> json) => UserOfficialInformation(
        id: json["id"],
        userId: json["user_id"],
        officialEmail: json["official_email"],
        role: json["role"],
        manager: json["manager"],
        department: json["department"],
        departments: json["departments"] == null ? null : Department.fromJson(json["departments"]),
        roles: json["roles"] == null ? null : Department.fromJson(json["roles"]),
        managers: json["managers"] == null ? null : Managers.fromJson(json["managers"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "official_email": officialEmail,
        "role": role,
        "manager": manager,
        "department": department,
        "departments": departments?.toJson(),
        "roles": roles?.toJson(),
        "managers": managers?.toJson(),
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
