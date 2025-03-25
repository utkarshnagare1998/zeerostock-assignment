
class GroupReponseModel {
    List<Client>? clients;
    Pagination? pagination;

    GroupReponseModel({
        this.clients,
        this.pagination,
    });

    factory GroupReponseModel.fromJson(Map<String, dynamic> json) => GroupReponseModel(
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
    dynamic customFields;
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
        orgnDetails: json["orgnDetails"] == null ? [] : List<OrgnDetail>.from(json["orgnDetails"]!.map((x) => OrgnDetail.fromJson(x))),
        primaryInfo: json["primaryInfo"] == null ? [] : List<PrimaryInfo>.from(json["primaryInfo"]!.map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: json["primaryContact"] == null ? [] : List<PrimaryContact>.from(json["primaryContact"]!.map((x) => PrimaryContact.fromJson(x))),
        legalInfo: json["legalInfo"] == null ? [] : List<LegalInfo>.from(json["legalInfo"]!.map((x) => LegalInfo.fromJson(x))),
        adminDetails: json["adminDetails"] == null ? [] : List<AdminDetail>.from(json["adminDetails"]!.map((x) => AdminDetail.fromJson(x))),
        customFields: json["customFields"],
        status: json["status"],
        createdBy: json["createdBy"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgnDetails": orgnDetails == null ? [] : List<dynamic>.from(orgnDetails!.map((x) => x.toJson())),
        "primaryInfo": primaryInfo == null ? [] : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primaryContact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "legalInfo": legalInfo == null ? [] : List<dynamic>.from(legalInfo!.map((x) => x.toJson())),
        "adminDetails": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x.toJson())),
        "customFields": customFields,
        "status": status,
        "createdBy": createdBy,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
    };
}

class AdminDetail {
    String? role;
    String? adminName;
    String? profileImg;
    String? adminEmail;
    String? adminPhone;

    AdminDetail({
        this.role,
        this.adminName,
        this.profileImg,
        this.adminEmail,
        this.adminPhone,
    });

    factory AdminDetail.fromJson(Map<String, dynamic> json) => AdminDetail(
        role: json["role"],
        adminName: json["adminName"],
        profileImg: json["profileImg"],
        adminEmail: json["adminEmail"],
        adminPhone: json["adminPhone"],
    );

    Map<String, dynamic> toJson() => {
        "role": role,
        "adminName": adminName,
        "profileImg": profileImg,
        "adminEmail": adminEmail,
        "adminPhone": adminPhone,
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
        employeeCount: json["employeeCount"],
        businessSector: json["businessSector"],
    );

    Map<String, dynamic> toJson() => {
        "employeeCount": employeeCount,
        "businessSector": businessSector,
    };
}

class CustomFieldsClass {
    String? customField1;
    String? customField2;

    CustomFieldsClass({
        this.customField1,
        this.customField2,
    });

    factory CustomFieldsClass.fromJson(Map<String, dynamic> json) => CustomFieldsClass(
        customField1: json["customField1"],
        customField2: json["customField2"],
    );

    Map<String, dynamic> toJson() => {
        "customField1": customField1,
        "customField2": customField2,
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
        legalOrgnName: json["legalOrgnName"],
    );

    Map<String, dynamic> toJson() => {
        "gstNo": gstNo,
        "panNo": panNo,
        "legalOrgnName": legalOrgnName,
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
        orgnName: json["orgnName"],
        orgnType: json["orgnType"],
    );

    Map<String, dynamic> toJson() => {
        "logo": logo,
        "address": address,
        "orgnName": orgnName,
        "orgnType": orgnType,
    };
}

class PrimaryContact {
    String? name;
    String? email;
    String? website;
    String? phoneNumber;
    String? city;
    String? officialEmail;
    String? officialPhone;

    PrimaryContact({
        this.name,
        this.email,
        this.website,
        this.phoneNumber,
        this.city,
        this.officialEmail,
        this.officialPhone,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        email: json["email"],
        website: json["website"],
        phoneNumber: json["phoneNumber"],
        city: json["city"],
        officialEmail: json["officialEmail"],
        officialPhone: json["officialPhone"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "email": email,
        "website": website,
        "phoneNumber": phoneNumber,
        "city": city,
        "officialEmail": officialEmail,
        "officialPhone": officialPhone,
    };
}

class PrimaryInfo {
    String? domain;
    List<Location>? locations;
    String? orgnEmail;
    String? orgnPhone;
    String? shortName;
    String? parentOrgn;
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
        orgnEmail: json["orgnEmail"],
        orgnPhone: json["orgnPhone"],
        shortName: json["shortName"],
        parentOrgn: json["parentOrgn"],
        orgnWebsite: json["orgnWebsite"],
    );

    Map<String, dynamic> toJson() => {
        "domain": domain,
        "locations": locations == null ? [] : List<dynamic>.from(locations!.map((x) => x.toJson())),
        "orgnEmail": orgnEmail,
        "orgnPhone": orgnPhone,
        "shortName": shortName,
        "parentOrgn": parentOrgn,
        "orgnWebsite": orgnWebsite,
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
