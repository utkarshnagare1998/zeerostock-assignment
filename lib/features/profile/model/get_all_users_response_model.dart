
class GetAllUsersResponseModel {
    String message;
    List<Datum> data;
    int totalCount;
    int totalPages;
    int currentPage;

    GetAllUsersResponseModel({
        required this.message,
        required this.data,
        required this.totalCount,
        required this.totalPages,
        required this.currentPage,
    });

    factory GetAllUsersResponseModel.fromJson(Map<String, dynamic> json) => GetAllUsersResponseModel(
        message: json["message"] ?? "",
        data: json["data"] != null ? List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))) : [],
        totalCount: json["total_count"] ?? 0,
        totalPages: json["total_pages"] ?? 0,
        currentPage: json["current_page"] ?? 0,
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
    String? middleName;
    String lastName;
    String email;
    String phone;
    Status? status;
    Gender? gender;
    dynamic dateOfBirth;
    int loginAttempts;
    dynamic lockedUntil;
    DateTime? lastLoginAt;
    String? profileImage;
    PersonalDetails? personalDetails;
    List<FamilyInformation>? familyInformation;
    dynamic emergencyContact;
    bool securitySettings;
    dynamic customFields;
    List<dynamic> notificationSettings;
    bool isDeleted;
    String? deviceId;
    String countryCode;
    String createdBy;
    String updatedBy;
    DateTime datumCreatedAt;
    DateTime datumUpdatedAt;
    DateTime createdAt;
    DateTime updatedAt;
    List<UserLocationDepartment> userLocationDepartment;
    List<dynamic> userCustomFields;
    List<UserMapping> userMappings;

    Datum({
        required this.id,
        this.title,
        required this.firstName,
        this.middleName,
        required this.lastName,
        required this.email,
        required this.phone,
        this.status,
        this.gender,
        this.dateOfBirth,
        required this.loginAttempts,
        this.lockedUntil,
        this.lastLoginAt,
        this.profileImage,
        this.personalDetails,
        this.familyInformation,
        this.emergencyContact,
        required this.securitySettings,
        this.customFields,
        required this.notificationSettings,
        required this.isDeleted,
        this.deviceId,
        required this.countryCode,
        required this.createdBy,
        required this.updatedBy,
        required this.datumCreatedAt,
        required this.datumUpdatedAt,
        required this.createdAt,
        required this.updatedAt,
        required this.userLocationDepartment,
        required this.userCustomFields,
        required this.userMappings,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"] ?? "",
        title: json["title"] != null ? titleValues.map[json["title"]] : null,
        firstName: json["first_name"] ?? "",
        middleName: json["middle_name"],
        lastName: json["last_name"] ?? "",
        email: json["email"] ?? "",
        phone: json["phone"] ?? "",
        status: json["status"] != null ? statusValues.map[json["status"]] : null,
        gender: json["gender"] != null ? genderValues.map[json["gender"]] : null,
        dateOfBirth: json["date_of_birth"],
        loginAttempts: json["login_attempts"] ?? 0,
        lockedUntil: json["locked_until"],
        lastLoginAt: json["last_login_at"] == null ? null : DateTime.parse(json["last_login_at"]),
        profileImage: json["profile_image"],
        personalDetails: json["personal_details"] == null ? null : PersonalDetails.fromJson(json["personal_details"]),
        familyInformation: json["family_information"] == null ? [] : List<FamilyInformation>.from(json["family_information"]!.map((x) => FamilyInformation.fromJson(x))),
        emergencyContact: json["emergency_contact"],
        securitySettings: json["security_settings"] ?? false,
        customFields: json["custom_fields"],
        notificationSettings: json["notification_settings"] != null ? List<dynamic>.from(json["notification_settings"].map((x) => x)) : [],
        isDeleted: json["is_deleted"] ?? false,
        deviceId: json["device_id"],
        countryCode: json["country_code"] ?? "",
        createdBy: json["created_by"] ?? "",
        updatedBy: json["updated_by"] ?? "",
        datumCreatedAt: json["created_at"] != null ? DateTime.parse(json["created_at"]) : DateTime.now(),
        datumUpdatedAt: json["updated_at"] != null ? DateTime.parse(json["updated_at"]) : DateTime.now(),
        createdAt: json["createdAt"] != null ? DateTime.parse(json["createdAt"]) : DateTime.now(),
        updatedAt: json["updatedAt"] != null ? DateTime.parse(json["updatedAt"]) : DateTime.now(),
        userLocationDepartment: json["user_location_department"] != null ? List<UserLocationDepartment>.from(json["user_location_department"].map((x) => UserLocationDepartment.fromJson(x))) : [],
        userCustomFields: json["user_custom_fields"] != null ? List<dynamic>.from(json["user_custom_fields"].map((x) => x)) : [],
        userMappings: json["user_mappings"] != null ? List<UserMapping>.from(json["user_mappings"].map((x) => UserMapping.fromJson(x))) : [],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title != null ? titleValues.reverse[title] : null,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status != null ? statusValues.reverse[status] : null,
        "gender": gender != null ? genderValues.reverse[gender] : null,
        "date_of_birth": dateOfBirth,
        "login_attempts": loginAttempts,
        "locked_until": lockedUntil,
        "last_login_at": lastLoginAt?.toIso8601String(),
        "profile_image": profileImage,
        "personal_details": personalDetails?.toJson(),
        "family_information": familyInformation == null ? [] : List<dynamic>.from(familyInformation!.map((x) => x.toJson())),
        "emergency_contact": emergencyContact,
        "security_settings": securitySettings,
        "custom_fields": customFields,
        "notification_settings": List<dynamic>.from(notificationSettings.map((x) => x)),
        "is_deleted": isDeleted,
        "device_id": deviceId,
        "country_code": countryCode,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": datumCreatedAt.toIso8601String(),
        "updated_at": datumUpdatedAt.toIso8601String(),
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "user_location_department": List<dynamic>.from(userLocationDepartment.map((x) => x.toJson())),
        "user_custom_fields": List<dynamic>.from(userCustomFields.map((x) => x)),
        "user_mappings": List<dynamic>.from(userMappings.map((x) => x.toJson())),
    };
}

class CustomFieldsClass {
    CustomFieldsClass();

    factory CustomFieldsClass.fromJson(Map<String, dynamic> json) => CustomFieldsClass();

    Map<String, dynamic> toJson() => {};
}

class FamilyInformation {
    String relation;
    String name;
    String email;
    String phoneNo;
    bool smsNotification;
    bool whatsappNotification;
    bool emailNotification;

    FamilyInformation({
        required this.relation,
        required this.name,
        required this.email,
        required this.phoneNo,
        required this.smsNotification,
        required this.whatsappNotification,
        required this.emailNotification,
    });

    factory FamilyInformation.fromJson(Map<String, dynamic> json) => FamilyInformation(
        relation: json["relation"] ?? "",
        name: json["name"] ?? "",
        email: json["email"] ?? "",
        phoneNo: json["phone_no"] ?? "",
        smsNotification: json["sms_notification"] ?? false,
        whatsappNotification: json["whatsapp_notification"] ?? false,
        emailNotification: json["email_notification"] ?? false,
    );

    Map<String, dynamic> toJson() => {
        "relation": relation,
        "name": name,
        "email": email,
        "phone_no": phoneNo,
        "sms_notification": smsNotification,
        "whatsapp_notification": whatsappNotification,
        "email_notification": emailNotification,
    };
}

enum Gender {
    FEMALE,
    MALE
}

final genderValues = EnumValues({
    "Female": Gender.FEMALE,
    "Male": Gender.MALE
});

class PersonalDetails {
    String house;
    String village;
    String street;
    String locality;
    String city;
    String state;
    String country;
    String zipcode;
    String bloodGroup;

    PersonalDetails({
        required this.house,
        required this.village,
        required this.street,
        required this.locality,
        required this.city,
        required this.state,
        required this.country,
        required this.zipcode,
        required this.bloodGroup,
    });

    factory PersonalDetails.fromJson(Map<String, dynamic> json) => PersonalDetails(
        house: json["house"] ?? "",
        village: json["village"] ?? "",
        street: json["street"] ?? "",
        locality: json["locality"] ?? "",
        city: json["city"] ?? "",
        state: json["state"] ?? "",
        country: json["country"] ?? "",
        zipcode: json["zipcode"] ?? "",
        bloodGroup: json["blood_group"] ?? "",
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
        "blood_group": bloodGroup,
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
    String? locationId;
    String? departmentId;
    UserLocationDepartmentLocation? location;
    Department? department;

    UserLocationDepartment({
        required this.id,
        this.locationId,
        this.departmentId,
        this.location,
        this.department,
    });

    factory UserLocationDepartment.fromJson(Map<String, dynamic> json) => UserLocationDepartment(
        id: json["id"] ?? "",
        locationId: json["location_id"],
        departmentId: json["department_id"],
        location: json["location"] == null ? null : UserLocationDepartmentLocation.fromJson(json["location"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "location_id": locationId,
        "department_id": departmentId,
        "location": location?.toJson(),
        "department": department?.toJson(),
    };
}

class Department {
    String id;
    String name;

    Department({
        required this.id,
        required this.name,
    });

    factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"] ?? "",
        name: json["name"] ?? "",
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
        this.address,
        required this.latitude,
        required this.longitude,
    });

    factory UserLocationDepartmentLocation.fromJson(Map<String, dynamic> json) => UserLocationDepartmentLocation(
        id: json["id"] ?? "",
        name: json["name"] ?? "",
        address: json["address"],
        latitude: json["latitude"]?.toDouble() ?? 0.0,
        longitude: json["longitude"]?.toDouble() ?? 0.0,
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
    String? profileImage;
    String employeeId;
    dynamic position;
    DateTime joiningDate;
    DateTime? lastActiveAt;
    dynamic officialEmail;
    String? manager;
    bool isGeofencing;
    bool isRemote;
    bool isMachinePunch;
    bool isIpAddressBased;
    bool isRemoteTracker;
    String designation;
    String? deviceId;
    dynamic attendanceId;
    dynamic bufferWorkingHours;
    EmployeeType? employeeType;
    dynamic contractualType;
    dynamic relievingDate;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    bool isDeleted;
    int? userAvailability;
    Client? client;
    Role? role;
    Managers? managers;
    List<UserShift> userShift;

    UserMapping({
        required this.id,
        required this.userId,
        required this.clientId,
        required this.roleId,
        this.status,
        this.workType,
        this.profileImage,
        required this.employeeId,
        this.position,
        required this.joiningDate,
        this.lastActiveAt,
        this.officialEmail,
        this.manager,
        required this.isGeofencing,
        required this.isRemote,
        required this.isMachinePunch,
        required this.isIpAddressBased,
        required this.isRemoteTracker,
        required this.designation,
        this.deviceId,
        this.attendanceId,
        this.bufferWorkingHours,
        this.employeeType,
        this.contractualType,
        this.relievingDate,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.isDeleted,
        this.userAvailability,
        this.client,
        this.role,
        this.managers,
        required this.userShift,
    });

    factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"] ?? "",
        userId: json["user_id"] ?? "",
        clientId: json["client_id"] ?? "",
        roleId: json["role_id"] ?? "",
        status: json["status"] != null ? statusValues.map[json["status"]] : null,
        workType: json["work_type"] != null ? workTypeValues.map[json["work_type"]] : null,
        profileImage: json["profile_image"],
        employeeId: json["employee_id"] ?? "",
        position: json["position"],
        joiningDate: json["joining_date"] != null ? DateTime.parse(json["joining_date"]) : DateTime.now(),
        lastActiveAt: json["last_active_at"] == null ? null : DateTime.parse(json["last_active_at"]),
        officialEmail: json["official_email"],
        manager: json["manager"],
        isGeofencing: json["is_geofencing"] ?? false,
        isRemote: json["is_remote"] ?? false,
        isMachinePunch: json["is_machine_punch"] ?? false,
        isIpAddressBased: json["is_ip_address_based"] ?? false,
        isRemoteTracker: json["is_remote_tracker"] ?? false,
        designation: json["designation"] ?? "",
        deviceId: json["device_id"],
        attendanceId: json["attendance_id"],
        bufferWorkingHours: json["buffer_working_hours"],
        employeeType: json["employee_type"] != null ? employeeTypeValues.map[json["employee_type"]] : null,
        contractualType: json["contractual_type"],
        relievingDate: json["relieving_date"],
        createdBy: json["created_by"] ?? "",
        updatedBy: json["updated_by"] ?? "",
        createdAt: json["created_at"] != null ? DateTime.parse(json["created_at"]) : DateTime.now(),
        updatedAt: json["updated_at"] != null ? DateTime.parse(json["updated_at"]) : DateTime.now(),
        isDeleted: json["is_deleted"] ?? false,
        userAvailability: json["user_availability"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        managers: json["managers"] == null ? null : Managers.fromJson(json["managers"]),
        userShift: json["user_shift"] != null ? List<UserShift>.from(json["user_shift"].map((x) => UserShift.fromJson(x))) : [],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "status": status != null ? statusValues.reverse[status] : null,
        "work_type": workType != null ? workTypeValues.reverse[workType] : null,
        "profile_image": profileImage,
        "employee_id": employeeId,
        "position": position,
        "joining_date": "${joiningDate.year.toString().padLeft(4, '0')}-${joiningDate.month.toString().padLeft(2, '0')}-${joiningDate.day.toString().padLeft(2, '0')}",
        "last_active_at": lastActiveAt?.toIso8601String(),
        "official_email": officialEmail,
        "manager": manager,
        "is_geofencing": isGeofencing,
        "is_remote": isRemote,
        "is_machine_punch": isMachinePunch,
        "is_ip_address_based": isIpAddressBased,
        "is_remote_tracker": isRemoteTracker,
        "designation": designation,
        "device_id": deviceId,
        "attendance_id": attendanceId,
        "buffer_working_hours": bufferWorkingHours,
        "employee_type": employeeType != null ? employeeTypeValues.reverse[employeeType] : null,
        "contractual_type": contractualType,
        "relieving_date": relievingDate,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "is_deleted": isDeleted,
        "user_availability": userAvailability,
        "client": client?.toJson(),
        "role": role?.toJson(),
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
    dynamic customFields;
    Status? status;

    Client({
        required this.id,
        required this.orgnDetails,
        required this.primaryInfo,
        required this.primaryContact,
        required this.legalInfo,
        this.customFields,
        this.status,
    });

    factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"] ?? "",
        orgnDetails: json["orgn_details"] != null ? List<OrgnDetail>.from(json["orgn_details"].map((x) => OrgnDetail.fromJson(x))) : [],
        primaryInfo: json["primary_info"] != null ? List<PrimaryInfo>.from(json["primary_info"].map((x) => PrimaryInfo.fromJson(x))) : [],
        primaryContact: json["primary_contact"] != null ? List<PrimaryContact>.from(json["primary_contact"].map((x) => PrimaryContact.fromJson(x))) : [],
        legalInfo: json["legal_info"] != null ? List<LegalInfo>.from(json["legal_info"].map((x) => LegalInfo.fromJson(x))) : [],
        customFields: json["custom_fields"],
        status: json["status"] != null ? statusValues.map[json["status"]] : null,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": List<dynamic>.from(orgnDetails.map((x) => x.toJson())),
        "primary_info": List<dynamic>.from(primaryInfo.map((x) => x.toJson())),
        "primary_contact": List<dynamic>.from(primaryContact.map((x) => x.toJson())),
        "legal_info": List<dynamic>.from(legalInfo.map((x) => x.toJson())),
        "custom_fields": customFields,
        "status": status != null ? statusValues.reverse[status] : null,
    };
}

class LegalInfo {
    OrgnName? legalOrgnName;

    LegalInfo({
        this.legalOrgnName,
    });

    factory LegalInfo.fromJson(Map<String, dynamic> json) => LegalInfo(
        legalOrgnName: json["legal_orgn_name"] != null ? orgnNameValues.map[json["legal_orgn_name"]] : null,
    );

    Map<String, dynamic> toJson() => {
        "legal_orgn_name": legalOrgnName != null ? orgnNameValues.reverse[legalOrgnName] : null,
    };
}

enum OrgnName {
    DEVELOPERS_COMMUNITY
}

final orgnNameValues = EnumValues({
    "Developers Community": OrgnName.DEVELOPERS_COMMUNITY
});

class OrgnDetail {
    OrgnType? orgnType;
    OrgnName? orgnName;
    Address? address;
    String logo;

    OrgnDetail({
        this.orgnType,
        this.orgnName,
        this.address,
        required this.logo,
    });

    factory OrgnDetail.fromJson(Map<String, dynamic> json) => OrgnDetail(
        orgnType: json["orgn_type"] != null ? orgnTypeValues.map[json["orgn_type"]] : null,
        orgnName: json["orgn_name"] != null ? orgnNameValues.map[json["orgn_name"]] : null,
        address: json["address"] != null ? addressValues.map[json["address"]] : null,
        logo: json["logo"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "orgn_type": orgnType != null ? orgnTypeValues.reverse[orgnType] : null,
        "orgn_name": orgnName != null ? orgnNameValues.reverse[orgnName] : null,
        "address": address != null ? addressValues.reverse[address] : null,
        "logo": logo,
    };
}

enum Address {
    SANGAMNER
}

final addressValues = EnumValues({
    "Sangamner": Address.SANGAMNER
});

enum OrgnType {
    CORPORATE
}

final orgnTypeValues = EnumValues({
    "Corporate": OrgnType.CORPORATE
});

class PrimaryContact {
    String name;
    String phoneNumber;
    String email;

    PrimaryContact({
        required this.name,
        required this.phoneNumber,
        required this.email,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"] ?? "",
        phoneNumber: json["phone_number"] ?? "",
        email: json["email"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "email": email,
    };
}

class PrimaryInfo {
    OrgnEmail? orgnEmail;
    String orgnPhone;
    ShortName? shortName;
    String orgnWebsite;
    String domain;
    String parentOrgn;
    String latitude;
    String longitude;
    List<LocationElement> locations;

    PrimaryInfo({
        this.orgnEmail,
        required this.orgnPhone,
        this.shortName,
        required this.orgnWebsite,
        required this.domain,
        required this.parentOrgn,
        required this.latitude,
        required this.longitude,
        required this.locations,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        orgnEmail: json["orgn_email"] != null ? orgnEmailValues.map[json["orgn_email"]] : null,
        orgnPhone: json["orgn_phone"] ?? "",
        shortName: json["short_name"] != null ? shortNameValues.map[json["short_name"]] : null,
        orgnWebsite: json["orgn_website"] ?? "",
        domain: json["domain"] ?? "",
        parentOrgn: json["parent_orgn"] ?? "",
        latitude: json["latitude"] ?? "",
        longitude: json["longitude"] ?? "",
        locations: json["locations"] != null ? List<LocationElement>.from(json["locations"].map((x) => LocationElement.fromJson(x))) : [],
    );

    Map<String, dynamic> toJson() => {
        "orgn_email": orgnEmail != null ? orgnEmailValues.reverse[orgnEmail] : null,
        "orgn_phone": orgnPhone,
        "short_name": shortName != null ? shortNameValues.reverse[shortName] : null,
        "orgn_website": orgnWebsite,
        "domain": domain,
        "parent_orgn": parentOrgn,
        "latitude": latitude,
        "longitude": longitude,
        "locations": List<dynamic>.from(locations.map((x) => x.toJson())),
    };
}

class LocationElement {
    String latitude;
    String longitude;

    LocationElement({
        required this.latitude,
        required this.longitude,
    });

    factory LocationElement.fromJson(Map<String, dynamic> json) => LocationElement(
        latitude: json["latitude"] ?? "",
        longitude: json["longitude"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
    };
}

enum OrgnEmail {
    RAO_GHUGE_GMAIL_COM
}

final orgnEmailValues = EnumValues({
    "rao.ghuge@gmail.com": OrgnEmail.RAO_GHUGE_GMAIL_COM
});

enum ShortName {
    DC
}

final shortNameValues = EnumValues({
    "DC": ShortName.DC
});

enum EmployeeType {
    P
}

final employeeTypeValues = EnumValues({
    "P": EmployeeType.P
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
        id: json["id"] ?? "",
        firstName: json["first_name"] ?? "",
        lastName: json["last_name"] ?? "",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
    };
}

class Role {
    String id;
    Name? name;
    ShortCode? shortCode;
    String? description;
    bool isSystem;

    Role({
        required this.id,
        this.name,
        this.shortCode,
        this.description,
        required this.isSystem,
    });

    factory Role.fromJson(Map<String, dynamic> json) => Role(
        id: json["id"] ?? "",
        name: json["name"] != null ? nameValues.map[json["name"]] : null,
        shortCode: json["short_code"] != null ? shortCodeValues.map[json["short_code"]] : null,
        description: json["description"],
        isSystem: json["is_system"] ?? false,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name != null ? nameValues.reverse[name] : null,
        "short_code": shortCode != null ? shortCodeValues.reverse[shortCode] : null,
        "description": description,
        "is_system": isSystem,
    };
}

enum Name {
    ADMIN,
    CRM_ADMIN,
    CRM_AGENT,
    HUMAN_RESOURCE
}

final nameValues = EnumValues({
    "Admin": Name.ADMIN,
    "CRM Admin": Name.CRM_ADMIN,
    "CRM Agent": Name.CRM_AGENT,
    "Human Resource": Name.HUMAN_RESOURCE
});

enum ShortCode {
    ADMIN,
    CRMADM,
    CRMAGT,
    HR
}

final shortCodeValues = EnumValues({
    "admin": ShortCode.ADMIN,
    "CRMADM": ShortCode.CRMADM,
    "CRMAGT": ShortCode.CRMAGT,
    "HR": ShortCode.HR
});

class UserShift {
    String shiftId;
    Shift? shift;

    UserShift({
        required this.shiftId,
        this.shift,
    });

    factory UserShift.fromJson(Map<String, dynamic> json) => UserShift(
        shiftId: json["shift_id"] ?? "",
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
    );

    Map<String, dynamic> toJson() => {
        "shift_id": shiftId,
        "shift": shift?.toJson(),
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
        id: json["id"] ?? "",
        shiftType: json["shift_type"] != null ? shiftTypeValues.map[json["shift_type"]] : null,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType != null ? shiftTypeValues.reverse[shiftType] : null,
    };
}

enum ShiftType {
    FIRST_SHIFT,
    GENERAL_SHIFT
}

final shiftTypeValues = EnumValues({
    "First Shift": ShiftType.FIRST_SHIFT,
    "General Shift": ShiftType.GENERAL_SHIFT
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