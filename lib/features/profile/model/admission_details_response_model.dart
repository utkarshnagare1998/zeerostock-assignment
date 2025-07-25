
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
    String? title;
    String? firstName;
    dynamic middleName;
    String? lastName;
    String? email;
    String? phone;
    String? status;
    dynamic admissionId;
    String? hostelAddmissionId;

    Admission({
        this.id,
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
        this.status,
        this.admissionId,
        this.hostelAddmissionId,
    });

    factory Admission.fromJson(Map<String, dynamic> json) => Admission(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: json["status"],
        admissionId: json["admission_id"],
        hostelAddmissionId: json["hostel_addmission_id"],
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
        "admission_id": admissionId,
        "hostel_addmission_id": hostelAddmissionId,
    };
}
