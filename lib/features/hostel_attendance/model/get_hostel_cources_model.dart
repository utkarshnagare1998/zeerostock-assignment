
class GetHostelCourcesModel {
    String message;
    List<Course> courses;
    int totalCourses;
    Pagination pagination;

    GetHostelCourcesModel({
        required this.message,
        required this.courses,
        required this.totalCourses,
        required this.pagination,
    });

    factory GetHostelCourcesModel.fromJson(Map<String, dynamic> json) => GetHostelCourcesModel(
        message: json["message"],
        courses: List<Course>.from(json["courses"].map((x) => Course.fromJson(x))),
        totalCourses: json["totalCourses"],
        pagination: Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "courses": List<dynamic>.from(courses.map((x) => x.toJson())),
        "totalCourses": totalCourses,
        "pagination": pagination.toJson(),
    };
}

class Course {
    String id;
    String courseName;
    String? description;
    String duration;
    dynamic department;
    dynamic courseImage;
    String clientId;
    bool enabled;
    String createdBy;
    String? updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    dynamic departments;

    Course({
        required this.id,
        required this.courseName,
        required this.description,
        required this.duration,
        required this.department,
        required this.courseImage,
        required this.clientId,
        required this.enabled,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.departments,
    });

    factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json["id"],
        courseName: json["course_name"],
        description: json["description"],
        duration: json["duration"],
        department: json["department"],
        courseImage: json["course_image"],
        clientId: json["client_id"],
        enabled: json["enabled"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        departments: json["departments"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "course_name": courseName,
        "description": description,
        "duration": duration,
        "department": department,
        "course_image": courseImage,
        "client_id": clientId,
        "enabled": enabled,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "departments": departments,
    };
}

class Pagination {
    int currentPage;
    int itemsPerPage;
    int totalItems;
    int totalPages;

    Pagination({
        required this.currentPage,
        required this.itemsPerPage,
        required this.totalItems,
        required this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        currentPage: json["currentPage"],
        itemsPerPage: json["itemsPerPage"],
        totalItems: json["totalItems"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "currentPage": currentPage,
        "itemsPerPage": itemsPerPage,
        "totalItems": totalItems,
        "totalPages": totalPages,
    };
}
