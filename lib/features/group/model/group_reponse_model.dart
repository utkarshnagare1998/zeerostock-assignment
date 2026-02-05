
class GroupResponseModel {
    List<Client>? clients;
      bool? isHierarchies;
    Pagination? pagination;

    GroupResponseModel({
        this.clients,
          this.isHierarchies,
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
       String? parentOrgnId;
    bool membership;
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
         required this.parentOrgnId,
        required this.membership,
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
          parentOrgnId: json["parent_orgn_id"],
        membership: json["membership"],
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
          "parent_orgn_id": parentOrgnId,
        "membership": membership,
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
    String? profileImg;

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
    String? legalOrgnName;
    String? gstNo;
    String? panNo;
    String? legalInfoGstNo;
    String? legalInfoPanNo;

    LegalInfo({
        this.legalOrgnName,
        this.gstNo,
        this.panNo,
        this.legalInfoGstNo,
        this.legalInfoPanNo,
    });

    factory LegalInfo.fromJson(Map<String, dynamic> json) => LegalInfo(
        legalOrgnName: json["legal_orgn_name"],
        gstNo: json["gstNo"],
        panNo: json["panNo"],
        legalInfoGstNo: json["gst_no"],
        legalInfoPanNo: json["pan_no"],
    );

    Map<String, dynamic> toJson() => {
        "legal_orgn_name": legalOrgnName,
        "gstNo": gstNo,
        "panNo": panNo,
        "gst_no": legalInfoGstNo,
        "pan_no": legalInfoPanNo,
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
    String? phoneNumber;
    String? website;
    String? city;
    String? officialEmail;
    String? officialPhone;

    PrimaryContact({
        this.name,
        this.email,
        this.phoneNumber,
        this.website,
        this.city,
        this.officialEmail,
        this.officialPhone,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        email: json["email"],
        phoneNumber: json["phone_number"],
        website: json["website"],
        city: json["city"],
        officialEmail: json["official_email"],
        officialPhone: json["official_phone"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "email": email,
        "phone_number": phoneNumber,
        "website": website,
        "city": city,
        "official_email": officialEmail,
        "official_phone": officialPhone,
    };
}

class PrimaryInfo {
    List<Location>? locations;
    String? orgnEmail;
    String? orgnPhone;
    String? shortName;
    String? parentOrgn;
    String? orgnWebsite;
    String? domain;

    PrimaryInfo({
        this.locations,
        this.orgnEmail,
        this.orgnPhone,
        this.shortName,
        this.parentOrgn,
        this.orgnWebsite,
        this.domain,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        locations: json["locations"] == null ? [] : List<Location>.from(json["locations"]!.map((x) => Location.fromJson(x))),
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"],
        parentOrgn: json["parent_orgn"],
        orgnWebsite: json["orgn_website"],
        domain: json["domain"],
    );

    Map<String, dynamic> toJson() => {
        "locations": locations == null ? [] : List<dynamic>.from(locations!.map((x) => x.toJson())),
        "orgn_email": orgnEmail,
        "orgn_phone": orgnPhone,
        "short_name": shortName,
        "parent_orgn": parentOrgn,
        "orgn_website": orgnWebsite,
        "domain": domain,
    };
}

class Location {
    dynamic latitude;
    dynamic longitude;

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
