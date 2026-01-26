
class GetAssetUserResponse {
    String? message;
    List<Datum>? data;
    int? totalCount;
    int? totalPages;
    int? currentPage;

    GetAssetUserResponse({
        this.message,
        this.data,
        this.totalCount,
        this.totalPages,
        this.currentPage,
    });

    factory GetAssetUserResponse.fromJson(Map<String, dynamic> json) => GetAssetUserResponse(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        totalCount: json["total_count"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total_count": totalCount,
        "total_pages": totalPages,
        "current_page": currentPage,
    };
}

class Datum {
    String? id;
    Title? title;
    String? firstName;
    dynamic middleName;
    String? lastName;
    String? email;
    String? phone;
    Status? status;
    Gender? gender;
    DateTime? dateOfBirth;
    int? loginAttempts;
    dynamic lockedUntil;
    DateTime? lastLoginAt;
    dynamic profileImage;
    dynamic personalDetails;
    dynamic familyInformation;
    dynamic emergencyContact;
    bool? securitySettings;
    List<DatumCustomField>? customFields;
    List<dynamic>? notificationSettings;
    bool? isDeleted;
    dynamic deviceId;
    String? countryCode;
    String? createdBy;
    String? updatedBy;
    DateTime? datumCreatedAt;
    DateTime? datumUpdatedAt;
    DateTime? createdAt;
    DateTime? updatedAt;
    List<UserLocationDepartment>? userLocationDepartment;
    List<UserMapping>? userMappings;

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
        this.countryCode,
        this.createdBy,
        this.updatedBy,
        this.datumCreatedAt,
        this.datumUpdatedAt,
        this.createdAt,
        this.updatedAt,
        this.userLocationDepartment,
        this.userMappings,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        title: json["title"] == null ? null : titleValues.map[json["title"]],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: json["status"] == null ? null : statusValues.map[json["status"]],
        gender: json["gender"] == null ? null : genderValues.map[json["gender"]],
        dateOfBirth: json["date_of_birth"] == null ? null : DateTime.parse(json["date_of_birth"]),
        loginAttempts: json["login_attempts"],
        lockedUntil: json["locked_until"],
        lastLoginAt: json["last_login_at"] == null ? null : DateTime.parse(json["last_login_at"]),
        profileImage: json["profile_image"],
        personalDetails: json["personal_details"],
        familyInformation: json["family_information"],
        emergencyContact: json["emergency_contact"],
        securitySettings: json["security_settings"],
        customFields: json["custom_fields"] == null ? [] : List<DatumCustomField>.from(json["custom_fields"]!.map((x) => DatumCustomField.fromJson(x))),
        notificationSettings: json["notification_settings"] == null ? [] : List<dynamic>.from(json["notification_settings"]!.map((x) => x)),
        isDeleted: json["is_deleted"],
        deviceId: json["device_id"],
        countryCode: json["country_code"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        datumCreatedAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        datumUpdatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        userLocationDepartment: json["user_location_department"] == null ? [] : List<UserLocationDepartment>.from(json["user_location_department"]!.map((x) => UserLocationDepartment.fromJson(x))),
        userMappings: json["user_mappings"] == null ? [] : List<UserMapping>.from(json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title == null ? null : titleValues.reverse[title],
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status == null ? null : statusValues.reverse[status],
        "gender": gender == null ? null : genderValues.reverse[gender],
        "date_of_birth": dateOfBirth == null ? null : "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "login_attempts": loginAttempts,
        "locked_until": lockedUntil,
        "last_login_at": lastLoginAt?.toIso8601String(),
        "profile_image": profileImage,
        "personal_details": personalDetails,
        "family_information": familyInformation,
        "emergency_contact": emergencyContact,
        "security_settings": securitySettings,
        "custom_fields": customFields == null ? [] : List<dynamic>.from(customFields!.map((x) => x.toJson())),
        "notification_settings": notificationSettings == null ? [] : List<dynamic>.from(notificationSettings!.map((x) => x)),
        "is_deleted": isDeleted,
        "device_id": deviceId,
        "country_code": countryCode,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": datumCreatedAt?.toIso8601String(),
        "updated_at": datumUpdatedAt?.toIso8601String(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "user_location_department": userLocationDepartment == null ? [] : List<dynamic>.from(userLocationDepartment!.map((x) => x.toJson())),
        "user_mappings": userMappings == null ? [] : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
    };
}

class DatumCustomField {
    String? the1234567890Ooo;
    String? djshfjh;
    String? sd;
    String? sa;
    String? bv;
    String? ew;
    String? bb;
    String? the89;
    String? er;
    dynamic customFieldNew;
    dynamic day;
    String? bloodGroup;
    String? dEmo;
    String? new2333;
    String? demo;
    String? demo1;

    DatumCustomField({
        this.the1234567890Ooo,
        this.djshfjh,
        this.sd,
        this.sa,
        this.bv,
        this.ew,
        this.bb,
        this.the89,
        this.er,
        this.customFieldNew,
        this.day,
        this.bloodGroup,
        this.dEmo,
        this.new2333,
        this.demo,
        this.demo1,
    });

    factory DatumCustomField.fromJson(Map<String, dynamic> json) => DatumCustomField(
        the1234567890Ooo: json["1234567890ooo"],
        djshfjh: json["djshfjh"],
        sd: json["sd"],
        sa: json["SA"],
        bv: json["bv"],
        ew: json["ew"],
        bb: json["bb"],
        the89: json["89"],
        er: json["er"],
        customFieldNew: json["new"],
        day: json["day"],
        bloodGroup: json["blood_group"],
        dEmo: json["DEmo"],
        new2333: json["new2333"],
        demo: json["demo"],
        demo1: json["Demo 1"],
    );

    Map<String, dynamic> toJson() => {
        "1234567890ooo": the1234567890Ooo,
        "djshfjh": djshfjh,
        "sd": sd,
        "SA": sa,
        "bv": bv,
        "ew": ew,
        "bb": bb,
        "89": the89,
        "er": er,
        "new": customFieldNew,
        "day": day,
        "blood_group": bloodGroup,
        "DEmo": dEmo,
        "new2333": new2333,
        "demo": demo,
        "Demo 1": demo1,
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

enum Status {
    ACTIVE
}

final statusValues = EnumValues({
    "active": Status.ACTIVE
});

enum Title {
    MR,
    MRS
}

final titleValues = EnumValues({
    "Mr": Title.MR,
    "Mrs": Title.MRS
});

class UserLocationDepartment {
    String? id;
    String? locationId;
    dynamic departmentId;
    UserLocationDepartmentLocation? location;
    dynamic department;

    UserLocationDepartment({
        this.id,
        this.locationId,
        this.departmentId,
        this.location,
        this.department,
    });

    factory UserLocationDepartment.fromJson(Map<String, dynamic> json) => UserLocationDepartment(
        id: json["id"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        location: json["location"] == null ? null : UserLocationDepartmentLocation.fromJson(json["location"]),
        department: json["department"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "location_id": locationId,
        "department_id": departmentId,
        "location": location?.toJson(),
        "department": department,
    };
}

class UserLocationDepartmentLocation {
    String? id;
    String? name;
    dynamic address;
    double? latitude;
    double? longitude;

    UserLocationDepartmentLocation({
        this.id,
        this.name,
        this.address,
        this.latitude,
        this.longitude,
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
    String? id;
    String? userId;
    String? clientId;
    String? roleId;
    Status? status;
    WorkType? workType;
    dynamic profileImage;
    String? employeeId;
    String? position;
    DateTime? joiningDate;
    DateTime? lastActiveAt;
    String? officialEmail;
    String? manager;
    bool? isGeofencing;
    bool? isRemote;
    bool? isMachinePunch;
    bool? isIpAddressBased;
    String? designation;
    dynamic deviceId;
    dynamic attendanceId;
    dynamic bufferWorkingHours;
    EmployeeType? employeeType;
    dynamic contractualType;
    dynamic relievingDate;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    bool? isDeleted;
    int? userAvailability;
    Client? client;
    Role? role;
    Managers? managers;
    List<UserShift>? userShift;

    UserMapping({
        this.id,
        this.userId,
        this.clientId,
        this.roleId,
        this.status,
        this.workType,
        this.profileImage,
        this.employeeId,
        this.position,
        this.joiningDate,
        this.lastActiveAt,
        this.officialEmail,
        this.manager,
        this.isGeofencing,
        this.isRemote,
        this.isMachinePunch,
        this.isIpAddressBased,
        this.designation,
        this.deviceId,
        this.attendanceId,
        this.bufferWorkingHours,
        this.employeeType,
        this.contractualType,
        this.relievingDate,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.isDeleted,
        this.userAvailability,
        this.client,
        this.role,
        this.managers,
        this.userShift,
    });

    factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        roleId: json["role_id"],
        status: json["status"] == null ? null : statusValues.map[json["status"]],
        workType: json["work_type"] == null ? null : workTypeValues.map[json["work_type"]],
        profileImage: json["profile_image"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: json["joining_date"] == null ? null : DateTime.parse(json["joining_date"]),
        lastActiveAt: json["last_active_at"] == null ? null : DateTime.parse(json["last_active_at"]),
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
        employeeType: json["employee_type"] == null ? null : employeeTypeValues.map[json["employee_type"]],
        contractualType: json["contractual_type"],
        relievingDate: json["relieving_date"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        isDeleted: json["is_deleted"],
        userAvailability: json["user_availability"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        managers: json["managers"] == null ? null : Managers.fromJson(json["managers"]),
        userShift: json["user_shift"] == null ? [] : List<UserShift>.from(json["user_shift"]!.map((x) => UserShift.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "status": status == null ? null : statusValues.reverse[status],
        "work_type": workType == null ? null : workTypeValues.reverse[workType],
        "profile_image": profileImage,
        "employee_id": employeeId,
        "position": position,
        "joining_date": joiningDate == null ? null : "${joiningDate!.year.toString().padLeft(4, '0')}-${joiningDate!.month.toString().padLeft(2, '0')}-${joiningDate!.day.toString().padLeft(2, '0')}",
        "last_active_at": lastActiveAt?.toIso8601String(),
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
        "employee_type": employeeType == null ? null : employeeTypeValues.reverse[employeeType],
        "contractual_type": contractualType,
        "relieving_date": relievingDate,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "is_deleted": isDeleted,
        "user_availability": userAvailability,
        "client": client?.toJson(),
        "role": role?.toJson(),
        "managers": managers?.toJson(),
        "user_shift": userShift == null ? [] : List<dynamic>.from(userShift!.map((x) => x.toJson())),
    };
}

class Client {
    String? id;
    List<OrgnDetail>? orgnDetails;
    List<PrimaryInfo>? primaryInfo;
    List<PrimaryContact>? primaryContact;
    List<LegalInfo>? legalInfo;
    List<ClientCustomField>? customFields;
    Status? status;

    Client({
        this.id,
        this.orgnDetails,
        this.primaryInfo,
        this.primaryContact,
        this.legalInfo,
        this.customFields,
        this.status,
    });

    factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"],
        orgnDetails: json["orgn_details"] == null ? [] : List<OrgnDetail>.from(json["orgn_details"]!.map((x) => OrgnDetail.fromJson(x))),
        primaryInfo: json["primary_info"] == null ? [] : List<PrimaryInfo>.from(json["primary_info"]!.map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
        legalInfo: json["legal_info"] == null ? [] : List<LegalInfo>.from(json["legal_info"]!.map((x) => LegalInfo.fromJson(x))),
        customFields: json["custom_fields"] == null ? [] : List<ClientCustomField>.from(json["custom_fields"]!.map((x) => ClientCustomField.fromJson(x))),
        status: json["status"] == null ? null : statusValues.map[json["status"]],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": orgnDetails == null ? [] : List<dynamic>.from(orgnDetails!.map((x) => x.toJson())),
        "primary_info": primaryInfo == null ? [] : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "legal_info": legalInfo == null ? [] : List<dynamic>.from(legalInfo!.map((x) => x.toJson())),
        "custom_fields": customFields == null ? [] : List<dynamic>.from(customFields!.map((x) => x.toJson())),
        "status": status == null ? null : statusValues.reverse[status],
    };
}

class ClientCustomField {
    BusinessSector? businessSector;
    int? employeeCount;

    ClientCustomField({
        this.businessSector,
        this.employeeCount,
    });

    factory ClientCustomField.fromJson(Map<String, dynamic> json) => ClientCustomField(
        businessSector: json["business_sector"] == null ? null : businessSectorValues.map[json["business_sector"]],
        employeeCount: json["employee_count"],
    );

    Map<String, dynamic> toJson() => {
        "business_sector": businessSector == null ? null : businessSectorValues.reverse[businessSector],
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
        legalOrgnName: json["legal_orgn_name"] == null ? null : legalOrgnNameValues.map[json["legal_orgn_name"]],
    );

    Map<String, dynamic> toJson() => {
        "legal_orgn_name": legalOrgnName == null ? null : legalOrgnNameValues.reverse[legalOrgnName],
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
    String? logo;
    Address? address;

    OrgnDetail({
        this.orgnName,
        this.orgnType,
        this.logo,
        this.address,
    });

    factory OrgnDetail.fromJson(Map<String, dynamic> json) => OrgnDetail(
        orgnName: json["orgn_name"] == null ? null : orgnNameValues.map[json["orgn_name"]],
        orgnType: json["orgn_type"] == null ? null : orgnTypeValues.map[json["orgn_type"]],
        logo: json["logo"],
        address: json["address"] == null ? null : addressValues.map[json["address"]],
    );

    Map<String, dynamic> toJson() => {
        "orgn_name": orgnName == null ? null : orgnNameValues.reverse[orgnName],
        "orgn_type": orgnType == null ? null : orgnTypeValues.reverse[orgnType],
        "logo": logo,
        "address": address == null ? null : addressValues.reverse[address],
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
    String? phoneNumber;
    Email? email;

    PrimaryContact({
        this.name,
        this.phoneNumber,
        this.email,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"] == null ? null : primaryContactNameValues.map[json["name"]],
        phoneNumber: json["phone_number"],
        email: json["email"] == null ? null : emailValues.map[json["email"]],
    );

    Map<String, dynamic> toJson() => {
        "name": name == null ? null : primaryContactNameValues.reverse[name],
        "phone_number": phoneNumber,
        "email": email == null ? null : emailValues.reverse[email],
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
    String? orgnPhone;
    ShortName? shortName;
    String? parentOrgn;
    List<LocationElement>? locations;

    PrimaryInfo({
        this.orgnEmail,
        this.orgnPhone,
        this.shortName,
        this.parentOrgn,
        this.locations,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        orgnEmail: json["orgn_email"] == null ? null : orgnEmailValues.map[json["orgn_email"]],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"] == null ? null : shortNameValues.map[json["short_name"]],
        parentOrgn: json["parent_orgn"],
        locations: json["locations"] == null ? [] : List<LocationElement>.from(json["locations"]!.map((x) => LocationElement.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "orgn_email": orgnEmail == null ? null : orgnEmailValues.reverse[orgnEmail],
        "orgn_phone": orgnPhone,
        "short_name": shortName == null ? null : shortNameValues.reverse[shortName],
        "parent_orgn": parentOrgn,
        "locations": locations == null ? [] : List<dynamic>.from(locations!.map((x) => x.toJson())),
    };
}

class LocationElement {
    double? latitude;
    double? longitude;

    LocationElement({
        this.latitude,
        this.longitude,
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

enum EmployeeType {
    P
}

final employeeTypeValues = EnumValues({
    "P": EmployeeType.P
});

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

class Role {
    String? id;
    RoleName? name;
    ShortCode? shortCode;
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
        name: json["name"] == null ? null : roleNameValues.map[json["name"]],
        shortCode: json["short_code"] == null ? null : shortCodeValues.map[json["short_code"]],
        description: json["description"],
        isSystem: json["is_system"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name == null ? null : roleNameValues.reverse[name],
        "short_code": shortCode == null ? null : shortCodeValues.reverse[shortCode],
        "description": description,
        "is_system": isSystem,
    };
}

enum RoleName {
    ADMIN,
    CANDIDATE
}

final roleNameValues = EnumValues({
    "Admin": RoleName.ADMIN,
    "Candidate": RoleName.CANDIDATE
});

enum ShortCode {
    AM,
    CAND
}

final shortCodeValues = EnumValues({
    "AM": ShortCode.AM,
    "CAND": ShortCode.CAND
});

class UserShift {
    String? shiftId;
    Shift? shift;

    UserShift({
        this.shiftId,
        this.shift,
    });

    factory UserShift.fromJson(Map<String, dynamic> json) => UserShift(
        shiftId: json["shift_id"],
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
    );

    Map<String, dynamic> toJson() => {
        "shift_id": shiftId,
        "shift": shift?.toJson(),
    };
}

class Shift {
    String? id;
    ShiftType? shiftType;

    Shift({
        this.id,
        this.shiftType,
    });

    factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"],
        shiftType: json["shift_type"] == null ? null : shiftTypeValues.map[json["shift_type"]],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType == null ? null : shiftTypeValues.reverse[shiftType],
    };
}

enum ShiftType {
    GENERAL_SHIFT,
    NIGHT_SHIFT
}

final shiftTypeValues = EnumValues({
    "General Shift": ShiftType.GENERAL_SHIFT,
    "Night Shift": ShiftType.NIGHT_SHIFT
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