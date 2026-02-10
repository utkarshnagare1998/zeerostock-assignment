// To parse this JSON data, do
//
//     final assetUserResponseModel = assetUserResponseModelFromJson(jsonString);

import 'dart:convert';

AssetUserResponseModel assetUserResponseModelFromJson(String str) => AssetUserResponseModel.fromJson(json.decode(str));

String assetUserResponseModelToJson(AssetUserResponseModel data) => json.encode(data.toJson());

class AssetUserResponseModel {
    String message;
    List<Datum> data;
    int totalCount;
    int totalPages;
    int currentPage;

    AssetUserResponseModel({
        required this.message,
        required this.data,
        required this.totalCount,
        required this.totalPages,
        required this.currentPage,
    });

    factory AssetUserResponseModel.fromJson(Map<String, dynamic> json) => AssetUserResponseModel(
        message: json["message"] ?? "",
        data: json["data"] == null ? [] : List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
        totalCount: json["total_count"] is int ? json["total_count"] : int.tryParse(json["total_count"]?.toString() ?? "0") ?? 0,
        totalPages: json["total_pages"] is int ? json["total_pages"] : int.tryParse(json["total_pages"]?.toString() ?? "0") ?? 0,
        currentPage: json["current_page"] is int ? json["current_page"] : int.tryParse(json["current_page"]?.toString() ?? "1") ?? 1,
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "total_count": totalCount,
        "total_pages": totalPages,
        "current_page": currentPage,
    };
}

class Datum {
    String id;
    Title? title;
    String firstName;
    dynamic middleName;
    String lastName;
    String email;
    String phone;
    Status? status;
    String? gender;
    DateTime? dateOfBirth;
    int loginAttempts;
    dynamic lockedUntil;
    DateTime? lastLoginAt;
    dynamic profileImage;
    List<PersonalDetail>? personalDetails;
    dynamic familyInformation;
    dynamic emergencyContact;
    bool? securitySettings;
    List<dynamic>? notificationSettings;
    dynamic customFields;
    bool isDeleted;
    dynamic deviceId;
    String countryCode;
    String? createdBy;
    String? updatedBy;
    DateTime datumCreatedAt;
    DateTime datumUpdatedAt;
    DateTime createdAt;
    DateTime updatedAt;
    List<dynamic> userLocationDepartment;
    List<dynamic> userMappings;

    Datum({
        required this.id,
        required this.title,
        required this.firstName,
        required this.middleName,
        required this.lastName,
        required this.email,
        required this.phone,
        required this.status,
        required this.gender,
        required this.dateOfBirth,
        required this.loginAttempts,
        required this.lockedUntil,
        required this.lastLoginAt,
        required this.profileImage,
        required this.personalDetails,
        required this.familyInformation,
        required this.emergencyContact,
        required this.securitySettings,
        required this.customFields,
        required this.notificationSettings,
        required this.isDeleted,
        required this.deviceId,
        required this.countryCode,
        required this.createdBy,
        required this.updatedBy,
        required this.datumCreatedAt,
        required this.datumUpdatedAt,
        required this.createdAt,
        required this.updatedAt,
        required this.userLocationDepartment,
        required this.userMappings,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"]?.toString() ?? "",
        title: json["title"] == null ? null : titleValues.map[json["title"]],
        firstName: json["first_name"]?.toString() ?? "",
        middleName: json["middle_name"],
        lastName: json["last_name"]?.toString() ?? "",
        email: json["email"]?.toString() ?? "",
        phone: json["phone"]?.toString() ?? "",
        status: json["status"] == null ? null : statusValues.map[json["status"]],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"] == null ? null : DateTime.tryParse(json["date_of_birth"].toString()),
        loginAttempts: json["login_attempts"] is int ? json["login_attempts"] : int.tryParse(json["login_attempts"]?.toString() ?? "0") ?? 0,
        lockedUntil: json["locked_until"],
        lastLoginAt: json["last_login_at"] == null ? null : DateTime.tryParse(json["last_login_at"].toString()),
        profileImage: json["profile_image"],
        personalDetails: json["personal_details"] == null ? [] : List<PersonalDetail>.from(json["personal_details"]!.map((x) => PersonalDetail.fromJson(x))),
        familyInformation: json["family_information"],
        emergencyContact: json["emergency_contact"],
        securitySettings: json["security_settings"],
        customFields: json["custom_fields"],
        notificationSettings: json["notification_settings"] == null ? [] : List<dynamic>.from(json["notification_settings"]!.map((x) => x)),
        isDeleted: json["is_deleted"] ?? false,
        deviceId: json["device_id"],
        countryCode: json["country_code"] ?? '',
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        datumCreatedAt: json["created_at"] == null ? DateTime.now() : DateTime.tryParse(json["created_at"].toString()) ?? DateTime.now(),
        datumUpdatedAt: json["updated_at"] == null ? DateTime.now() : DateTime.tryParse(json["updated_at"].toString()) ?? DateTime.now(),
        createdAt: json["createdAt"] == null ? DateTime.now() : DateTime.tryParse(json["createdAt"].toString()) ?? DateTime.now(),
        updatedAt: json["updatedAt"] == null ? DateTime.now() : DateTime.tryParse(json["updatedAt"].toString()) ?? DateTime.now(),
        userLocationDepartment: json["user_location_department"] == null ? [] : List<dynamic>.from(json["user_location_department"]!.map((x) => x)),
        userMappings: json["user_mappings"] == null ? [] : List<dynamic>.from(json["user_mappings"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": titleValues.reverse[title],
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": statusValues.reverse[status],
        "gender": gender,
        "date_of_birth": dateOfBirth == null ? null : "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "login_attempts": loginAttempts,
        "locked_until": lockedUntil,
        "last_login_at": lastLoginAt?.toIso8601String(),
        "profile_image": profileImage,
        "personal_details": personalDetails == null ? [] : List<dynamic>.from(personalDetails!.map((x) => x.toJson())),
        "family_information": familyInformation,
        "emergency_contact": emergencyContact,
        "security_settings": securitySettings,
        "notification_settings": notificationSettings,
        "is_deleted": isDeleted,
        "device_id": deviceId,
        "country_code": countryCode,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": datumCreatedAt.toIso8601String(),
        "updated_at": datumUpdatedAt.toIso8601String(),
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "user_location_department": userLocationDepartment,
        "user_mappings": userMappings,
    };
}

class PersonalDetail {
    String house;
    String village;
    String street;
    String locality;
    String city;
    String state;
    String country;
    String zipcode;

    PersonalDetail({
        required this.house,
        required this.village,
        required this.street,
        required this.locality,
        required this.city,
        required this.state,
        required this.country,
        required this.zipcode,
    });

    factory PersonalDetail.fromJson(Map<String, dynamic> json) => PersonalDetail(
        house: json["house"],
        village: json["village"],
        street: json["street"],
        locality: json["locality"],
        city: json["city"],
        state: json["state"],
        country: json["country"],
        zipcode: json["zipcode"],
    );

    Map<String, dynamic> toJson() => {
        "house": house,
        "village": village,
        "street": street,
        "locality": locality,
        "city": city,
        "state": state,
        "country": country,
        "zipcode": zipcode,
    };
}

class CustomFieldsClass {
    CustomFieldsClass();

    factory CustomFieldsClass.fromJson(Map<String, dynamic> json) => CustomFieldsClass(
    );

    Map<String, dynamic> toJson() => {
    };
}

class EmergencyContact {
    String name;
    String relationship;
    String phoneNumber;
    String countryCode;

    EmergencyContact({
        required this.name,
        required this.relationship,
        required this.phoneNumber,
        required this.countryCode,
    });

    factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        name: json["name"],
        relationship: json["relationship"],
        phoneNumber: json["phone_number"],
        countryCode: json["country_code"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "relationship": relationship,
        "phone_number": phoneNumber,
        "country_code": countryCode,
    };
}

class NotificationSetting {
    bool sms;
    bool whatsapp;
    bool email;

    NotificationSetting({
        required this.sms,
        required this.whatsapp,
        required this.email,
    });

    factory NotificationSetting.fromJson(Map<String, dynamic> json) => NotificationSetting(
        sms: json["sms"],
        whatsapp: json["whatsapp"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "sms": sms,
        "whatsapp": whatsapp,
        "email": email,
    };
}

enum Status {
    ACTIVE
}

final statusValues = EnumValues({
    "active": Status.ACTIVE
});

enum Title {
    MISS,
    MR
}

final titleValues = EnumValues({
    "Miss": Title.MISS,
    "Mr": Title.MR
});

class UserLocationDepartment {
    String id;
    String locationId;
      dynamic departmentId; 
    UserLocationDepartmentLocation location;
      dynamic department;  

    UserLocationDepartment({
        required this.id,
        required this.locationId,
        required this.departmentId,
        required this.location,
        required this.department,
    });

    factory UserLocationDepartment.fromJson(Map<String, dynamic> json) => UserLocationDepartment(
        id: json["id"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        location: UserLocationDepartmentLocation.fromJson(json["location"]),
  department: json["department"],      );

    Map<String, dynamic> toJson() => {
        "id": id,
        "location_id": locationId,
        "department_id": departmentId,
        "location": location.toJson(),
 "department": department,         };
}

class Department {
    String id;
    String name;

    Department({
        required this.id,
        required this.name,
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

class UserLocationDepartmentLocation {
    String id;
    String name;
    dynamic address;
    double latitude;
    double longitude;

    UserLocationDepartmentLocation({
        required this.id,
        required this.name,
        required this.address,
        required this.latitude,
        required this.longitude,
    });

    factory UserLocationDepartmentLocation.fromJson(Map<String, dynamic> json) => UserLocationDepartmentLocation(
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

class UserMapping {
    String id;
    String userId;
    String clientId;
    String roleId;
    Status? status;
    WorkType? workType;
    dynamic profileImage;
    String employeeId;
    dynamic position;
    DateTime joiningDate;
    dynamic lastActiveAt;
    String? officialEmail;
    String? manager;
    bool isGeofencing;
    bool isRemote;
    bool isMachinePunch;
    bool isIpAddressBased;
    String? designation;
    dynamic deviceId;
    dynamic attendanceId;
    dynamic bufferWorkingHours;
    Type? employeeType;
    Type? contractualType;
    DateTime? contractualEndDate;
    String? createdBy;
    String? updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    bool isDeleted;
    Client client;
    Role role;
    Managers? managers;
    List<UserShift> userShift;

    UserMapping({
        required this.id,
        required this.userId,
        required this.clientId,
        required this.roleId,
        this.status,
        this.workType,
        required this.profileImage,
        required this.employeeId,
        required this.position,
        required this.joiningDate,
        required this.lastActiveAt,
        required this.officialEmail,
        required this.manager,
        required this.isGeofencing,
        required this.isRemote,
        required this.isMachinePunch,
        required this.isIpAddressBased,
        required this.designation,
        required this.deviceId,
        required this.attendanceId,
        required this.bufferWorkingHours,
        this.employeeType,
        this.contractualType,
        required this.contractualEndDate,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.isDeleted,
        required this.client,
        required this.role,
        required this.managers,
        required this.userShift,
    });

    factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        roleId: json["role_id"],
        status: statusValues.map[json["status"]],
        workType: workTypeValues.map[json["work_type"]],
        profileImage: json["profile_image"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: DateTime.parse(json["joining_date"]),
        lastActiveAt: json["last_active_at"],
        officialEmail: json["official_email"],
        manager: json["manager"],
        isGeofencing: json["is_geofencing"],
        isRemote: json["is_remote"],
        isMachinePunch: json["is_machine_punch"],
        isIpAddressBased: json["is_ip_address_based"],
        designation: json["designation"],
        deviceId: json["device_id"],
        attendanceId: json["attendance_id"],
        bufferWorkingHours: json["buffer_working_hours"],
        employeeType: typeValues.map[json["employee_type"]],
        contractualType: typeValues.map[json["contractual_type"]],
        contractualEndDate: json["contractual_end_date"] == null ? null : DateTime.parse(json["contractual_end_date"]),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        isDeleted: json["is_deleted"],
        client: Client.fromJson(json["client"]),
        role: Role.fromJson(json["role"]),
        managers: json["managers"] == null ? null : Managers.fromJson(json["managers"]),
        userShift: List<UserShift>.from(json["user_shift"].map((x) => UserShift.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "status": statusValues.reverse[status],
        "work_type": workTypeValues.reverse[workType],
        "profile_image": profileImage,
        "employee_id": employeeId,
        "position": position,
        "joining_date": "${joiningDate.year.toString().padLeft(4, '0')}-${joiningDate.month.toString().padLeft(2, '0')}-${joiningDate.day.toString().padLeft(2, '0')}",
        "last_active_at": lastActiveAt,
        "official_email": officialEmail,
        "manager": manager,
        "is_geofencing": isGeofencing,
        "is_remote": isRemote,
        "is_machine_punch": isMachinePunch,
        "is_ip_address_based": isIpAddressBased,
        "designation": designation,
        "device_id": deviceId,
        "attendance_id": attendanceId,
        "buffer_working_hours": bufferWorkingHours,
        "employee_type": typeValues.reverse[employeeType],
        "contractual_type": typeValues.reverse[contractualType],
        "contractual_end_date": "${contractualEndDate!.year.toString().padLeft(4, '0')}-${contractualEndDate!.month.toString().padLeft(2, '0')}-${contractualEndDate!.day.toString().padLeft(2, '0')}",
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "is_deleted": isDeleted,
        "client": client.toJson(),
        "role": role.toJson(),
        "managers": managers?.toJson(),
        "user_shift": List<dynamic>.from(userShift.map((x) => x.toJson())),
    };
}

class Client {
    String id;
    List<OrgnDetail> orgnDetails;
    List<PrimaryInfo> primaryInfo;
    List<PrimaryContact> primaryContact;
    List<LegalInfo> legalInfo;
    List<CustomField> customFields;
    Status? status;

    Client({
        required this.id,
        required this.orgnDetails,
        required this.primaryInfo,
        required this.primaryContact,
        required this.legalInfo,
        required this.customFields,
        this.status,
    });

    factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"],
        orgnDetails: List<OrgnDetail>.from(json["orgn_details"].map((x) => OrgnDetail.fromJson(x))),
        primaryInfo: List<PrimaryInfo>.from(json["primary_info"].map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: List<PrimaryContact>.from(json["primary_contact"].map((x) => PrimaryContact.fromJson(x))),
        legalInfo: List<LegalInfo>.from(json["legal_info"].map((x) => LegalInfo.fromJson(x))),
        customFields: List<CustomField>.from(json["custom_fields"].map((x) => CustomField.fromJson(x))),
        status: statusValues.map[json["status"]],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": List<dynamic>.from(orgnDetails.map((x) => x.toJson())),
        "primary_info": List<dynamic>.from(primaryInfo.map((x) => x.toJson())),
        "primary_contact": List<dynamic>.from(primaryContact.map((x) => x.toJson())),
        "legal_info": List<dynamic>.from(legalInfo.map((x) => x.toJson())),
        "custom_fields": List<dynamic>.from(customFields.map((x) => x.toJson())),
        "status": statusValues.reverse[status],
    };
}

class CustomField {
    BusinessSector? businessSector;
    int employeeCount;

    CustomField({
        this.businessSector,
        required this.employeeCount,
    });

    factory CustomField.fromJson(Map<String, dynamic> json) => CustomField(
        businessSector: businessSectorValues.map[json["business_sector"]],
        employeeCount: json["employee_count"],
    );

    Map<String, dynamic> toJson() => {
        "business_sector": businessSectorValues.reverse[businessSector],
        "employee_count": employeeCount,
    };
}

enum BusinessSector {
    TECHNOLOGY
}

final businessSectorValues = EnumValues({
    "Technology": BusinessSector.TECHNOLOGY
});

class LegalInfo {
    LegalOrgnName? legalOrgnName;

    LegalInfo({
        this.legalOrgnName,
    });

    factory LegalInfo.fromJson(Map<String, dynamic> json) => LegalInfo(
        legalOrgnName: legalOrgnNameValues.map[json["legal_orgn_name"]],
    );

    Map<String, dynamic> toJson() => {
        "legal_orgn_name": legalOrgnNameValues.reverse[legalOrgnName],
    };
}

enum LegalOrgnName {
    THE_BAAP_COMPANY_PVT_LTD
}

final legalOrgnNameValues = EnumValues({
    "The Baap Company Pvt Ltd": LegalOrgnName.THE_BAAP_COMPANY_PVT_LTD
});

class OrgnDetail {
    OrgnName? orgnName;
    OrgnType? orgnType;
    String logo;
    Address? address;

    OrgnDetail({
        this.orgnName,
        this.orgnType,
        required this.logo,
        this.address,
    });

    factory OrgnDetail.fromJson(Map<String, dynamic> json) => OrgnDetail(
        orgnName: orgnNameValues.map[json["orgn_name"]],
        orgnType: orgnTypeValues.map[json["orgn_type"]],
        logo: json["logo"],
        address: addressValues.map[json["address"]],
    );

    Map<String, dynamic> toJson() => {
        "orgn_name": orgnNameValues.reverse[orgnName],
        "orgn_type": orgnTypeValues.reverse[orgnType],
        "logo": logo,
        "address": addressValues.reverse[address],
    };
}

enum Address {
    PAREGAON_KHURD_SANGAMNER_MAHARASHTRA
}

final addressValues = EnumValues({
    "Paregaon Khurd, Sangamner, Maharashtra": Address.PAREGAON_KHURD_SANGAMNER_MAHARASHTRA
});

enum OrgnName {
    THE_BAAP_COMPANY
}

final orgnNameValues = EnumValues({
    "The Baap Company": OrgnName.THE_BAAP_COMPANY
});

enum OrgnType {
    MARKETING
}

final orgnTypeValues = EnumValues({
    "Marketing": OrgnType.MARKETING
});

class PrimaryContact {
    PrimaryContactName? name;
    String phoneNumber;
    Email? email;

    PrimaryContact({
        this.name,
        required this.phoneNumber,
        this.email,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: primaryContactNameValues.map[json["name"]],
        phoneNumber: json["phone_number"],
        email: emailValues.map[json["email"]],
    );

    Map<String, dynamic> toJson() => {
        "name": primaryContactNameValues.reverse[name],
        "phone_number": phoneNumber,
        "email": emailValues.reverse[email],
    };
}

enum Email {
    CONTACT_DEFAULTCLIENT_COM
}

final emailValues = EnumValues({
    "contact@defaultclient.com": Email.CONTACT_DEFAULTCLIENT_COM
});

enum PrimaryContactName {
    ADMIN_CONTACT
}

final primaryContactNameValues = EnumValues({
    "Admin Contact": PrimaryContactName.ADMIN_CONTACT
});

class PrimaryInfo {
    OrgnEmail? orgnEmail;
    String orgnPhone;
    ShortName? shortName;
    String parentOrgn;
    List<LocationElement> locations;

    PrimaryInfo({
        this.orgnEmail,
        required this.orgnPhone,
        this.shortName,
        required this.parentOrgn,
        required this.locations,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        orgnEmail: orgnEmailValues.map[json["orgn_email"]],
        orgnPhone: json["orgn_phone"],
        shortName: shortNameValues.map[json["short_name"]],
        parentOrgn: json["parent_orgn"],
        locations: List<LocationElement>.from(json["locations"].map((x) => LocationElement.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "orgn_email": orgnEmailValues.reverse[orgnEmail],
        "orgn_phone": orgnPhone,
        "short_name": shortNameValues.reverse[shortName],
        "parent_orgn": parentOrgn,
        "locations": List<dynamic>.from(locations.map((x) => x.toJson())),
    };
}

class LocationElement {
    double latitude;
    double longitude;

    LocationElement({
        required this.latitude,
        required this.longitude,
    });

    factory LocationElement.fromJson(Map<String, dynamic> json) => LocationElement(
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
    };
}

enum OrgnEmail {
    SUPERADMIN_BAAPCOMPANY_COM
}

final orgnEmailValues = EnumValues({
    "superadmin@baapcompany.com": OrgnEmail.SUPERADMIN_BAAPCOMPANY_COM
});

enum ShortName {
    TBC
}

final shortNameValues = EnumValues({
    "TBC": ShortName.TBC
});

enum Type {
    C,
    P
}

final typeValues = EnumValues({
    "C": Type.C,
    "P": Type.P
});

class Managers {
    String id;
    String firstName;
    String lastName;

    Managers({
        required this.id,
        required this.firstName,
        required this.lastName,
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

class Role {
    String id;
    RoleName? name;
    ShortCode? shortCode;
    String? description;
    bool isSystem;

    Role({
        required this.id,
        this.name,
        this.shortCode,
        required this.description,
        required this.isSystem,
    });

    factory Role.fromJson(Map<String, dynamic> json) => Role(
        id: json["id"],
        name: roleNameValues.map[json["name"]],
        shortCode: shortCodeValues.map[json["short_code"]],
        description: json["description"],
        isSystem: json["is_system"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": roleNameValues.reverse[name],
        "short_code": shortCodeValues.reverse[shortCode],
        "description": description,
        "is_system": isSystem,
    };
}

enum RoleName {
    ACCOUNT,
    ADMIN,
    CRM_AGENT
}

final roleNameValues = EnumValues({
    "Account": RoleName.ACCOUNT,
    "Admin": RoleName.ADMIN,
    "CRM Agent": RoleName.CRM_AGENT
});

enum ShortCode {
    AC,
    AM,
    CA
}

final shortCodeValues = EnumValues({
    "AC": ShortCode.AC,
    "AM": ShortCode.AM,
    "CA": ShortCode.CA
});

class UserShift {
    String shiftId;
    Shift shift;

    UserShift({
        required this.shiftId,
        required this.shift,
    });

    factory UserShift.fromJson(Map<String, dynamic> json) => UserShift(
        shiftId: json["shift_id"],
        shift: Shift.fromJson(json["shift"]),
    );

    Map<String, dynamic> toJson() => {
        "shift_id": shiftId,
        "shift": shift.toJson(),
    };
}

class Shift {
    String id;
    ShiftType? shiftType;

    Shift({
        required this.id,
        this.shiftType,
    });

    factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"],
        shiftType: shiftTypeValues.map[json["shift_type"]],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftTypeValues.reverse[shiftType],
    };
}

enum ShiftType {
    GENERAL_SHIFT,
    SHIFT_CHECK
}

final shiftTypeValues = EnumValues({
    "General Shift": ShiftType.GENERAL_SHIFT,
    "shift check": ShiftType.SHIFT_CHECK
});

enum WorkType {
    OFFICE
}

final workTypeValues = EnumValues({
    "office": WorkType.OFFICE
});

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
