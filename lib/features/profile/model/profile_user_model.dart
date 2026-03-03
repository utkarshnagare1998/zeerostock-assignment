class ProfileUserModel {
  String? message;
  User? user;

  ProfileUserModel({
    this.message,
    this.user,
  });

  factory ProfileUserModel.fromJson(Map<String, dynamic> json) => ProfileUserModel(
        message: json["message"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "user": user?.toJson(),
      };
}

class User {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? phone;
  String? status;
  String? gender;
  DateTime? dateOfBirth;
  dynamic profileImage;
  List<UserMapping>? userMappings;
  List<UserEmergencyContact>? userEmergencyContacts;
  List<UserLocationDepartment>? userLocationDepartment;
  bool? isManager;
   UserHrmsConfiguration userHrmsConfiguration;

  User({
    this.id,
    this.firstName,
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
     required this.userHrmsConfiguration,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: json["status"],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"] == null
            ? null
            : DateTime.parse(json["date_of_birth"]),
        profileImage: json["profile_image"],
        userMappings: json["user_mappings"] == null
            ? []
            : List<UserMapping>.from(
                json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
        userEmergencyContacts: json["user_emergency_contacts"] == null
            ? []
            : List<UserEmergencyContact>.from(json["user_emergency_contacts"]!
                .map((x) => UserEmergencyContact.fromJson(x))),
        userLocationDepartment: json["user_location_department"] == null
            ? []
            : List<UserLocationDepartment>.from(json["user_location_department"]!
                .map((x) => UserLocationDepartment.fromJson(x))),
        isManager: json["is_manager"] ?? false,
        userHrmsConfiguration: UserHrmsConfiguration.fromJson(json["user_hrms_configuration"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status,
        "gender": gender,
        "date_of_birth": dateOfBirth?.toIso8601String(),
        "profile_image": profileImage,
        "user_mappings": userMappings == null
            ? []
            : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
        "user_emergency_contacts": userEmergencyContacts == null
            ? []
            : List<dynamic>.from(
                userEmergencyContacts!.map((x) => x.toJson())),
        "user_location_department": userLocationDepartment == null
            ? []
            : List<dynamic>.from(
                userLocationDepartment!.map((x) => x.toJson())),
        "is_manager": isManager,
         "user_hrms_configuration": userHrmsConfiguration.toJson(),
      };
}
class UserHrmsConfiguration {
    String id;
    String userId;
    String clientId;
    bool isMachinePunch;
    bool isGeofencing;
    bool isIpAddressBased;
    bool isOfficeIpAddressBased;
    bool isRemote;
    bool isRemoteTracker;

    UserHrmsConfiguration({
        required this.id,
        required this.userId,
        required this.clientId,
        required this.isMachinePunch,
        required this.isGeofencing,
        required this.isIpAddressBased,
        required this.isOfficeIpAddressBased,
        required this.isRemote,
        required this.isRemoteTracker,
    });

    factory UserHrmsConfiguration.fromJson(Map<String, dynamic> json) => UserHrmsConfiguration(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        isMachinePunch: json["is_machine_punch"],
        isGeofencing: json["is_geofencing"],
        isIpAddressBased: json["is_ip_address_based"],
        isOfficeIpAddressBased: json["is_office_ip_address_based"],
        isRemote: json["is_remote"],
        isRemoteTracker: json["is_remote_tracker"],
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

class UserEmergencyContact {
  String? name;
  String? relationship;
  String? phoneNumber;

  UserEmergencyContact({
    this.name,
    this.relationship,
    this.phoneNumber,
  });

  factory UserEmergencyContact.fromJson(Map<String, dynamic> json) =>
      UserEmergencyContact(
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

class UserLocationDepartment {
  UserLocationDepartmentLocation? location;
  Department? department;

  UserLocationDepartment({
    this.location,
    this.department,
  });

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

class UserMapping {
  String? id;
  String? clientId;
  String? employeeId;
  DateTime? joiningDate;
  Role? role;
  Department? department;
  UserMappingLocation? location;
  Managers? managers;
  bool? isMachinePunch;
  bool? isGeofencing;
  bool? isIpAddressBased;
  Shift? shift;
  bool? isRemote;
  int? userAvailability;
  bool? isRemoteTracker;

  UserMapping({
    this.id,
    this.clientId,
    this.employeeId,
    this.joiningDate,
    this.role,
    this.department,
    this.location,
    this.managers,
    this.isMachinePunch,
    this.isGeofencing,
    this.isIpAddressBased,
    this.shift,
    this.isRemote,
    this.userAvailability,
    this.isRemoteTracker,
  });

  factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"],
        clientId: json["client_id"],
        employeeId: json["employee_id"],
        joiningDate: json["joining_date"] == null
            ? null
            : DateTime.parse(json["joining_date"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        department: json["department"] == null
            ? null
            : Department.fromJson(json["department"]),
        location: json["location"] == null
            ? null
            : UserMappingLocation.fromJson(json["location"]),
        managers:
            json["managers"] == null ? null : Managers.fromJson(json["managers"]),
        isMachinePunch: json["is_machine_punch"],
        isGeofencing: json["is_geofencing"],
        isIpAddressBased: json["is_ip_address_based"],
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
        isRemote: json["is_remote"],
        userAvailability: json["user_availability"],
        isRemoteTracker: json["is_remote_tracker"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "employee_id": employeeId,
        "joining_date": joiningDate?.toIso8601String(),
        "role": role?.toJson(),
        "department": department?.toJson(),
        "location": location?.toJson(),
        "managers": managers?.toJson(),
        "is_machine_punch": isMachinePunch,
        "shift": shift?.toJson(),
        "is_geofencing": isGeofencing,
        "is_ip_address_based": isIpAddressBased,
        "is_remote": isRemote,
        "user_availability": userAvailability,
        "is_remote_tracker": isRemoteTracker,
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
  bool? isOvernight;

  Shift({
    this.id,
    this.shiftType,
    this.isOvernight,
  });

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"],
        shiftType: json["shift_type"],
        isOvernight: json["is_overnight"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType,
        "is_overnight": isOvernight,
      };
}