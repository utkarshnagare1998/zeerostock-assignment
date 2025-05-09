
class AdmissionDetailsResponseModel {
    bool? success;
    String? message;
    Admission? admission;

    AdmissionDetailsResponseModel({
        this.success,
        this.message,
        this.admission,
    });

    factory AdmissionDetailsResponseModel.fromJson(Map<String, dynamic> json) => AdmissionDetailsResponseModel(
        success: json["success"],
        message: json["message"],
        admission: json["admission"] == null ? null : Admission.fromJson(json["admission"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "admission": admission?.toJson(),
    };
}

class Admission {
    String? id;
    String? prnNo;
    int? regId;
    String? userId;
    String? title;
    String? firstName;
    String? middleName;
    dynamic bloodGroup;
    String? lastName;
    String? gender;
    DateTime? dateOfBirth;
    String? email;
    String? phone;
    String? admissionClass;
    String? division;
    String? course;
    dynamic addmissionDate;
    dynamic rollNo;
    String? addmissionType;
    String? accdemicSession;
    dynamic department;
    String? status;
    dynamic contactInfo;
    dynamic permanentAddress;
    dynamic tempAddress;
    dynamic familyInfo;
    List<AdmissionExecutive>? admissionExecutive;
    String? clientId;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Admission({
        this.id,
        this.prnNo,
        this.regId,
        this.userId,
        this.title,
        this.firstName,
        this.middleName,
        this.bloodGroup,
        this.lastName,
        this.gender,
        this.dateOfBirth,
        this.email,
        this.phone,
        this.admissionClass,
        this.division,
        this.course,
        this.addmissionDate,
        this.rollNo,
        this.addmissionType,
        this.accdemicSession,
        this.department,
        this.status,
        this.contactInfo,
        this.permanentAddress,
        this.tempAddress,
        this.familyInfo,
        this.admissionExecutive,
        this.clientId,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Admission.fromJson(Map<String, dynamic> json) => Admission(
        id: json["id"],
        prnNo: json["prn_no"],
        regId: json["reg_id"],
        userId: json["user_id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        bloodGroup: json["blood_group"],
        lastName: json["last_name"],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"] == null ? null : DateTime.parse(json["date_of_birth"]),
        email: json["email"],
        phone: json["phone"],
        admissionClass: json["class"],
        division: json["division"],
        course: json["course"],
        addmissionDate: json["addmission_date"],
        rollNo: json["roll_no"],
        addmissionType: json["addmission_type"],
        accdemicSession: json["accdemic_session"],
        department: json["department"],
        status: json["status"],
        contactInfo: json["contact_info"],
        permanentAddress: json["permanent_address"],
        tempAddress: json["temp_address"],
        familyInfo: json["family_info"],
        admissionExecutive: json["admission_executive"] == null ? [] : List<AdmissionExecutive>.from(json["admission_executive"]!.map((x) => AdmissionExecutive.fromJson(x))),
        clientId: json["client_id"],
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "prn_no": prnNo,
        "reg_id": regId,
        "user_id": userId,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "blood_group": bloodGroup,
        "last_name": lastName,
        "gender": gender,
        "date_of_birth": "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "email": email,
        "phone": phone,
        "class": admissionClass,
        "division": division,
        "course": course,
        "addmission_date": addmissionDate,
        "roll_no": rollNo,
        "addmission_type": addmissionType,
        "accdemic_session": accdemicSession,
        "department": department,
        "status": status,
        "contact_info": contactInfo,
        "permanent_address": permanentAddress,
        "temp_address": tempAddress,
        "family_info": familyInfo,
        "admission_executive": admissionExecutive == null ? [] : List<dynamic>.from(admissionExecutive!.map((x) => x.toJson())),
        "client_id": clientId,
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}

class AdmissionExecutive {
    String? name;
    String? phoneNo;

    AdmissionExecutive({
        this.name,
        this.phoneNo,
    });

    factory AdmissionExecutive.fromJson(Map<String, dynamic> json) => AdmissionExecutive(
        name: json["name"],
        phoneNo: json["phone_no"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_no": phoneNo,
    };
}
