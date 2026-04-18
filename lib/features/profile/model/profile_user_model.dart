class ProfileUserModel {
  String? message;
  User? user;

  ProfileUserModel({
    this.message,
    this.user,
  });

  factory ProfileUserModel.fromJson(Map<String, dynamic> json) => ProfileUserModel(
        message: json["message"]?.toString(),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "user": user?.toJson(),
      };
}

class User {
  String? id;
  String? title;
  String? firstName;
  String? middleName;
  String? lastName;
  String? email;
  String? phone;
  String? status;
  String? gender;
  DateTime? dateOfBirth;
  String? profileImage;
  List<UserMapping>? userMappings;
  List<UserEmergencyContact>? userEmergencyContacts;
  List<UserLocationDepartment>? userLocationDepartment;
  bool? isManager;
  UserHrmsConfiguration? userHrmsConfiguration;

  User({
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
    this.profileImage,
    this.userMappings,
    this.userEmergencyContacts,
    this.userLocationDepartment,
    this.isManager,
    this.userHrmsConfiguration,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"]?.toString(),
        title: json["title"]?.toString(),
        firstName: json["first_name"]?.toString(),
        middleName: json["middle_name"]?.toString(),
        lastName: json["last_name"]?.toString(),
        email: json["email"]?.toString(),
        phone: json["phone"]?.toString(),
        status: json["status"]?.toString(),
        gender: json["gender"]?.toString(),
        dateOfBirth: json["date_of_birth"] == null
            ? null
            : DateTime.tryParse(json["date_of_birth"].toString()),
        profileImage: json["profile_image"]?.toString(),
        userMappings: json["user_mappings"] == null
            ? []
            : (json["user_mappings"] as List)
                .map((x) => UserMapping.fromJson(x))
                .toList(),
        userEmergencyContacts: json["user_emergency_contacts"] == null
            ? []
            : (json["user_emergency_contacts"] as List)
                .map((x) => UserEmergencyContact.fromJson(x))
                .toList(),
        userLocationDepartment: json["user_location_department"] == null
            ? []
            : (json["user_location_department"] as List)
                .map((x) => UserLocationDepartment.fromJson(x))
                .toList(),
        isManager: json["is_manager"] == true,
        userHrmsConfiguration: json["user_hrms_configuration"] == null
            ? null
            : UserHrmsConfiguration.fromJson(json["user_hrms_configuration"]),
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
        "date_of_birth": dateOfBirth?.toIso8601String(),
        "profile_image": profileImage,
        "user_mappings": userMappings?.map((x) => x.toJson()).toList(),
        "user_emergency_contacts":
            userEmergencyContacts?.map((x) => x.toJson()).toList(),
        "user_location_department":
            userLocationDepartment?.map((x) => x.toJson()).toList(),
        "is_manager": isManager,
         "user_hrms_configuration": userHrmsConfiguration?.toJson(),
      };
}
class UserHrmsConfiguration {
  String? id;
  String? userId;
  String? clientId;
  bool? isMachinePunch;
  bool? isGeofencing;
  bool? isIpAddressBased;
  bool? isOfficeIpAddressBased;
  bool? isRemote;
  bool? isRemoteTracker;

  UserHrmsConfiguration({
    this.id,
    this.userId,
    this.clientId,
    this.isMachinePunch,
    this.isGeofencing,
    this.isIpAddressBased,
    this.isOfficeIpAddressBased,
    this.isRemote,
    this.isRemoteTracker,
    });

    factory UserHrmsConfiguration.fromJson(Map<String, dynamic> json) => UserHrmsConfiguration(
        id: json["id"]?.toString(),
        userId: json["user_id"]?.toString(),
        clientId: json["client_id"]?.toString(),
        isMachinePunch: json["is_machine_punch"] == true || json["is_machine_punch"] == "true" || json["is_machine_punch"].toString() == "1",
        isGeofencing: json["is_geofencing"] == true || json["is_geofencing"] == "true" || json["is_geofencing"].toString() == "1",
        isIpAddressBased: json["is_ip_address_based"] == true || json["is_ip_address_based"] == "true" || json["is_ip_address_based"].toString() == "1",
        isOfficeIpAddressBased: json["is_office_ip_address_based"] == true || json["is_office_ip_address_based"] == "true" || json["is_office_ip_address_based"].toString() == "1",
        isRemote: json["is_remote"] == true || json["is_remote"] == "true" || json["is_remote"].toString() == "1",
        isRemoteTracker: json["is_remote_tracker"] == true || json["is_remote_tracker"] == "true" || json["is_remote_tracker"].toString() == "1",
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "is_machine_punch": isMachinePunch,
        "is_geofencing": isGeofencing,
        "is_ip_address_based": isIpAddressBased,
        "is_office_ip_address_based": isOfficeIpAddressBased,
        "is_remote": isRemote,
        "is_remote_tracker": isRemoteTracker,
      };
}

class UserMapping {
  String? id;
  String? userId;
  String? clientId;
  String? roleId;
  String? status;
  String? workType;
  String? employeeId;
  String? designation;
  DateTime? joiningDate;
  String? manager;
  Role? role;
  Managers? managers;
  bool? isMachinePunch;
  bool? isGeofencing;
  bool? isIpAddressBased;
  bool? isOfficeIpAddressBased;
  bool? isRemote;
  int? userAvailability;
  List<UserShift>? userShift;
  Shift? shift;
  UserMappingLocation? location;
  Department? department;

  UserMapping({
    this.id,
    this.userId,
    this.clientId,
    this.roleId,
    this.status,
    this.workType,
    this.employeeId,
    this.designation,
    this.joiningDate,
    this.manager,
    this.role,
    this.managers,
    this.isMachinePunch,
    this.isGeofencing,
    this.isIpAddressBased,
    this.isOfficeIpAddressBased,
    this.isRemote,
    this.userAvailability,
    this.userShift,
    this.shift,
    this.location,
    this.department,
  });

  factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"]?.toString(),
        userId: json["user_id"]?.toString(),
        clientId: json["client_id"]?.toString(),
        roleId: json["role_id"]?.toString(),
        status: json["status"]?.toString(),
        workType: json["work_type"]?.toString(),
        employeeId: json["employee_id"]?.toString(),
        designation: json["designation"]?.toString(),
        joiningDate: json["joining_date"] == null
            ? null
            : DateTime.tryParse(json["joining_date"].toString()),
        manager: json["manager"]?.toString(),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        managers:
            json["managers"] == null ? null : Managers.fromJson(json["managers"]),
        isMachinePunch: json["is_machine_punch"] == true || json["is_machine_punch"] == "true" || json["is_machine_punch"].toString() == "1",
        isGeofencing: json["is_geofencing"] == true || json["is_geofencing"] == "true" || json["is_geofencing"].toString() == "1",
        isIpAddressBased: json["is_ip_address_based"] == true || json["is_ip_address_based"] == "true" || json["is_ip_address_based"].toString() == "1",
        isOfficeIpAddressBased: json["is_office_ip_address_based"] == true || json["is_office_ip_address_based"] == "true" || json["is_office_ip_address_based"].toString() == "1",
        isRemote: json["is_remote"] == true || json["is_remote"] == "true" || json["is_remote"].toString() == "1",
        userAvailability:
            int.tryParse(json["user_availability"]?.toString() ?? ""),
        userShift: json["user_shift"] == null
            ? []
            : (json["user_shift"] as List)
                .map((x) => UserShift.fromJson(x))
                .toList(),
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
        location: json["location"] == null
            ? null
            : UserMappingLocation.fromJson(json["location"]),
        department: json["department"] == null
            ? null
            : Department.fromJson(json["department"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "status": status,
        "work_type": workType,
        "employee_id": employeeId,
        "designation": designation,
        "joining_date": joiningDate?.toIso8601String(),
        "manager": manager,
        "role": role?.toJson(),
        "managers": managers?.toJson(),
        "is_machine_punch": isMachinePunch,
        "is_geofencing": isGeofencing,
        "is_ip_address_based": isIpAddressBased,
        "is_office_ip_address_based": isOfficeIpAddressBased,
        "is_remote": isRemote,
        "user_availability": userAvailability,
        "user_shift": userShift?.map((x) => x.toJson()).toList(),
        "shift": shift?.toJson(),
        "location": location?.toJson(),
        "department": department?.toJson(),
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

  factory UserMappingLocation.fromJson(Map<String, dynamic> json) =>
      UserMappingLocation(
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
        address: json["address"]?.toString(),
        latitude: double.tryParse(json["latitude"]?.toString() ?? ""),
        longitude: double.tryParse(json["longitude"]?.toString() ?? ""),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
      };
}

class UserShift {
  String? shiftId;
  Shift? shift;

  UserShift({this.shiftId, this.shift});

  factory UserShift.fromJson(Map<String, dynamic> json) => UserShift(
        shiftId: json["shift_id"]?.toString(),
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
      );

  Map<String, dynamic> toJson() => {
        "shift_id": shiftId,
        "shift": shift?.toJson(),
      };
}

class Shift {
  String? id;
  String? shiftType;
  bool? isOvernight;

  Shift({this.id, this.shiftType, this.isOvernight});

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"]?.toString(),
        shiftType: json["shift_type"]?.toString(),
        isOvernight: json["is_overnight"] == true,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType,
        "is_overnight": isOvernight,
      };
}

class UserEmergencyContact {
  String? name;
  String? relationship;
  String? phoneNumber;
  String? countryCode;

  UserEmergencyContact(
      {this.name, this.relationship, this.phoneNumber, this.countryCode});

  factory UserEmergencyContact.fromJson(Map<String, dynamic> json) =>
      UserEmergencyContact(
        name: json["name"]?.toString(),
        relationship: json["relationship"]?.toString(),
        phoneNumber: json["phone_number"]?.toString(),
        countryCode: json["country_code"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "relationship": relationship,
        "phone_number": phoneNumber,
        "country_code": countryCode,
      };
}

class UserLocationDepartment {
  UserLocationDepartmentLocation? location;
  Department? department;

  UserLocationDepartment({this.location, this.department});

  factory UserLocationDepartment.fromJson(Map<String, dynamic> json) =>
      UserLocationDepartment(
        location: json["location"] == null
            ? null
            : UserLocationDepartmentLocation.fromJson(json["location"]),
        department: json["department"] == null
            ? null
            : Department.fromJson(json["department"]),
      );

  Map<String, dynamic> toJson() => {
        "location": location?.toJson(),
        "department": department?.toJson(),
      };
}

class UserLocationDepartmentLocation {
  String? id;
  String? name;
  String? address;
  double? latitude;
  double? longitude;

  UserLocationDepartmentLocation({
    this.id,
    this.name,
    this.address,
    this.latitude,
    this.longitude,
  });

  factory UserLocationDepartmentLocation.fromJson(Map<String, dynamic> json) =>
      UserLocationDepartmentLocation(
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
        address: json["address"]?.toString(),
        latitude: double.tryParse(json["latitude"]?.toString() ?? ""),
        longitude: double.tryParse(json["longitude"]?.toString() ?? ""),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
      };
}

class Department {
  String? id;
  String? name;

  Department({this.id, this.name});

  factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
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
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
        shortCode: json["short_code"]?.toString(),
        description: json["description"]?.toString(),
        isSystem: json["is_system"] == true,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "short_code": shortCode,
        "description": description,
        "is_system": isSystem,
      };
}

class Managers {
  String? id;
  String? firstName;
  String? lastName;

  Managers({this.id, this.firstName, this.lastName});

  factory Managers.fromJson(Map<String, dynamic> json) => Managers(
        id: json["id"]?.toString(),
        firstName: json["first_name"]?.toString(),
        lastName: json["last_name"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
      };
}