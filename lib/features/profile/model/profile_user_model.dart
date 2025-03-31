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
    List<OfficialInformation>? officialInformation;
    List<EmergencyContact>? emergencyContact;
    List<SecuritySetting>? securitySettings;
    List<CustomField>? customFields;
    DateTime? createdAt;
    DateTime? updatedAt;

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
        this.officialInformation,
        this.emergencyContact,
        this.securitySettings,
        this.customFields,
        this.createdAt,
        this.updatedAt,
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
        officialInformation: json["official_information"] == null ? [] : List<OfficialInformation>.from(json["official_information"]!.map((x) => OfficialInformation.fromJson(x))),
        emergencyContact: json["emergency_contact"] == null ? [] : List<EmergencyContact>.from(json["emergency_contact"]!.map((x) => EmergencyContact.fromJson(x))),
        securitySettings: json["security_settings"] == null ? [] : List<SecuritySetting>.from(json["security_settings"]!.map((x) => SecuritySetting.fromJson(x))),
        customFields: json["custom_fields"] == null ? [] : List<CustomField>.from(json["custom_fields"]!.map((x) => CustomField.fromJson(x))),
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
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
        "official_information": officialInformation == null ? [] : List<dynamic>.from(officialInformation!.map((x) => x.toJson())),
        "emergency_contact": emergencyContact == null ? [] : List<dynamic>.from(emergencyContact!.map((x) => x.toJson())),
        "security_settings": securitySettings == null ? [] : List<dynamic>.from(securitySettings!.map((x) => x.toJson())),
        "custom_fields": customFields == null ? [] : List<dynamic>.from(customFields!.map((x) => x.toJson())),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
    };
}

class CustomField {
    List<String>? skills;
    DateTime? joiningDate;

    CustomField({
        this.skills,
        this.joiningDate,
    });

    factory CustomField.fromJson(Map<String, dynamic> json) => CustomField(
        skills: json["skills"] == null ? [] : List<String>.from(json["skills"]!.map((x) => x)),
        joiningDate: json["joining_date"] == null ? null : DateTime.parse(json["joining_date"]),
    );

    Map<String, dynamic> toJson() => {
        "skills": skills == null ? [] : List<dynamic>.from(skills!.map((x) => x)),
        "joining_date": joiningDate?.toIso8601String(),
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
