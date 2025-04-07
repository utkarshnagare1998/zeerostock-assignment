
class GroupResponseModel {
    List<Client>? clients;
    Pagination? pagination;

    GroupResponseModel({
        this.clients,
        this.pagination,
    });

    factory GroupResponseModel.fromJson(Map<String, dynamic> json) => GroupResponseModel(
        clients: json["clients"] == null ? [] : List<Client>.from(json["clients"]!.map((x) => Client.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "clients": clients == null ? [] : List<dynamic>.from(clients!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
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
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Client({
        this.id,
        this.orgnDetails,
        this.primaryInfo,
        this.primaryContact,
        this.legalInfo,
        this.adminDetails,
        this.customFields,
        this.status,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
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
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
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
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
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
    dynamic logo;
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
    dynamic parentOrgn;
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
    double? latitude;
    double? longitude;

    Location({
        this.latitude,
        this.longitude,
    });

    factory Location.fromJson(Map<String, dynamic> json) => Location(
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
    };
}

class Pagination {
    int? page;
    int? limit;
    int? totalCount;
    int? totalPages;

    Pagination({
        this.page,
        this.limit,
        this.totalCount,
        this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"],
        limit: json["limit"],
        totalCount: json["totalCount"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "totalCount": totalCount,
        "totalPages": totalPages,
    };
}
