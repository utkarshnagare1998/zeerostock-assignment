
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
    dynamic prnNo;
    int? regId;
    String? userId;
    String? title;
    String? firstName;
    String? middleName;
    dynamic bloodGroup;
    bool? isActive;
    String? lastName;
    String? gender;
    DateTime? dateOfBirth;
    String? email;
    String? phone;
    String? admissionClass;
    dynamic division;
    String? course;
    dynamic caste;
    dynamic religion;
    DateTime? addmissionDate;
    dynamic rollNo;
    String? addmissionType;
    String? academicSession;
    dynamic department;
    String? status;
    dynamic contactInfo;
    dynamic permanentAddress;
    dynamic tempAddress;
    dynamic familyInfo;
    String? admissionExecutive;
    String? clientId;
    dynamic idCardImage;
    dynamic category;
    String? createdBy;
    dynamic updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    String? hostelAddmissionId;

    Admission({
        this.id,
        this.prnNo,
        this.regId,
        this.userId,
        this.title,
        this.firstName,
        this.middleName,
        this.bloodGroup,
        this.isActive,
        this.lastName,
        this.gender,
        this.dateOfBirth,
        this.email,
        this.phone,
        this.admissionClass,
        this.division,
        this.course,
        this.caste,
        this.religion,
        this.addmissionDate,
        this.rollNo,
        this.addmissionType,
        this.academicSession,
        this.department,
        this.status,
        this.contactInfo,
        this.permanentAddress,
        this.tempAddress,
        this.familyInfo,
        this.admissionExecutive,
        this.clientId,
        this.idCardImage,
        this.category,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.hostelAddmissionId,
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
        isActive: json["is_active"],
        lastName: json["last_name"],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"] == null ? null : DateTime.parse(json["date_of_birth"]),
        email: json["email"],
        phone: json["phone"],
        admissionClass: json["class"],
        division: json["division"],
        course: json["course"],
        caste: json["caste"],
        religion: json["religion"],
        addmissionDate: json["addmission_date"] == null ? null : DateTime.parse(json["addmission_date"]),
        rollNo: json["roll_no"],
        addmissionType: json["addmission_type"],
        academicSession: json["academic_session"],
        department: json["department"],
        status: json["status"],
        contactInfo: json["contact_info"],
        permanentAddress: json["permanent_address"],
        tempAddress: json["temp_address"],
        familyInfo: json["family_info"],
        admissionExecutive: json["admission_executive"],
        clientId: json["client_id"],
        idCardImage: json["id_card_image"],
        category: json["category"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        hostelAddmissionId: json["hostel_addmission_id"],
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
        "is_active": isActive,
        "last_name": lastName,
        "gender": gender,
        "date_of_birth": "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "email": email,
        "phone": phone,
        "class": admissionClass,
        "division": division,
        "course": course,
        "caste": caste,
        "religion": religion,
        "addmission_date": addmissionDate?.toIso8601String(),
        "roll_no": rollNo,
        "addmission_type": addmissionType,
        "academic_session": academicSession,
        "department": department,
        "status": status,
        "contact_info": contactInfo,
        "permanent_address": permanentAddress,
        "temp_address": tempAddress,
        "family_info": familyInfo,
        "admission_executive": admissionExecutive,
        "client_id": clientId,
        "id_card_image": idCardImage,
        "category": category,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "hostel_addmission_id": hostelAddmissionId,
    };
}
