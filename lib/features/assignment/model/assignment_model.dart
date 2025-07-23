

class AssignmentResponseModel {
    bool? success;
    String? message;
    Data? data;

    AssignmentResponseModel({
        this.success,
        this.message,
        this.data,
    });

    factory AssignmentResponseModel.fromJson(Map<String, dynamic> json) => AssignmentResponseModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    List<Assignment>? assignments;
    Pagination? pagination;

    Data({
        this.assignments,
        this.pagination,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        assignments: json["assignments"] == null ? [] : List<Assignment>.from(json["assignments"]!.map((x) => Assignment.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "assignments": assignments == null ? [] : List<dynamic>.from(assignments!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Assignment {
    String? assignmentId;
    String? clientId;
    String? title;
    String? description;
    DateTime? dueDate;
    String? assignmentType;
    String? status;
    String? score;
    int? totalMarks;
    dynamic subject;
    DateTime? createdAt;
    List<AssignmentTarget>? assignmentTargets;
    List<AssignmentLink>? assignmentLinks;
    List<AssignmentSubmission>? assignmentSubmissions;

    Assignment({
        this.assignmentId,
        this.clientId,
        this.title,
        this.description,
        this.dueDate,
        this.assignmentType,
        this.status,
        this.score,
        this.totalMarks,
        this.subject,
        this.createdAt,
        this.assignmentTargets,
        this.assignmentLinks,
        this.assignmentSubmissions,
    });

    factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
        assignmentId: json["assignment_id"],
        clientId: json["client_id"],
        title: json["title"],
        description: json["description"],
        dueDate: json["due_date"] == null ? null : DateTime.parse(json["due_date"]),
        assignmentType: json["assignment_type"],
        status: json["status"],
        score: json["score"],
        totalMarks: json["total_marks"],
        subject: json["subject"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        assignmentTargets: json["assignment_targets"] == null ? [] : List<AssignmentTarget>.from(json["assignment_targets"]!.map((x) => AssignmentTarget.fromJson(x))),
        assignmentLinks: json["assignment_links"] == null ? [] : List<AssignmentLink>.from(json["assignment_links"]!.map((x) => AssignmentLink.fromJson(x))),
        assignmentSubmissions: json["assignment_submissions"] == null ? [] : List<AssignmentSubmission>.from(json["assignment_submissions"]!.map((x) => AssignmentSubmission.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "assignment_id": assignmentId,
        "client_id": clientId,
        "title": title,
        "description": description,
        "due_date": "${dueDate!.year.toString().padLeft(4, '0')}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}",
        "assignment_type": assignmentType,
        "status": status,
        "score": score,
        "total_marks": totalMarks,
        "subject": subject,
        "created_at": createdAt?.toIso8601String(),
        "assignment_targets": assignmentTargets == null ? [] : List<dynamic>.from(assignmentTargets!.map((x) => x.toJson())),
        "assignment_links": assignmentLinks == null ? [] : List<dynamic>.from(assignmentLinks!.map((x) => x.toJson())),
        "assignment_submissions": assignmentSubmissions == null ? [] : List<dynamic>.from(assignmentSubmissions!.map((x) => x.toJson())),
    };
}

class AssignmentLink {
    String? assignmentLinkId;
    String? clientId;
    String? assignmentId;
    String? link;
    String? type;
    String? title;
    String? description;
    int? orderSequence;

    AssignmentLink({
        this.assignmentLinkId,
        this.clientId,
        this.assignmentId,
        this.link,
        this.type,
        this.title,
        this.description,
        this.orderSequence,
    });

    factory AssignmentLink.fromJson(Map<String, dynamic> json) => AssignmentLink(
        assignmentLinkId: json["assignment_link_id"],
        clientId: json["client_id"],
        assignmentId: json["assignment_id"],
        link: json["link"],
        type: json["type"],
        title: json["title"],
        description: json["description"],
        orderSequence: json["order_sequence"],
    );

    Map<String, dynamic> toJson() => {
        "assignment_link_id": assignmentLinkId,
        "client_id": clientId,
        "assignment_id": assignmentId,
        "link": link,
        "type": type,
        "title": title,
        "description": description,
        "order_sequence": orderSequence,
    };
}

class AssignmentSubmission {
    String? assignmentSubmissionId;
    String? status;
    DateTime? submittedAt;
    String? score;
    String? feedback;

    AssignmentSubmission({
        this.assignmentSubmissionId,
        this.status,
        this.submittedAt,
        this.score,
        this.feedback,
    });

    factory AssignmentSubmission.fromJson(Map<String, dynamic> json) => AssignmentSubmission(
        assignmentSubmissionId: json["assignment_submission_id"],
        status: json["status"],
        submittedAt: json["submitted_at"] == null ? null : DateTime.parse(json["submitted_at"]),
        score: json["score"],
        feedback: json["feedback"],
    );

    Map<String, dynamic> toJson() => {
        "assignment_submission_id": assignmentSubmissionId,
        "status": status,
        "submitted_at": submittedAt?.toIso8601String(),
        "score": score,
        "feedback": feedback,
    };
}

class AssignmentTarget {
    String? assignmentTargetId;
    String? clientId;
    String? assignmentId;
    String? targetType;
    String? targetId;

    AssignmentTarget({
        this.assignmentTargetId,
        this.clientId,
        this.assignmentId,
        this.targetType,
        this.targetId,
    });

    factory AssignmentTarget.fromJson(Map<String, dynamic> json) => AssignmentTarget(
        assignmentTargetId: json["assignment_target_id"],
        clientId: json["client_id"],
        assignmentId: json["assignment_id"],
        targetType: json["target_type"],
        targetId: json["target_id"],
    );

    Map<String, dynamic> toJson() => {
        "assignment_target_id": assignmentTargetId,
        "client_id": clientId,
        "assignment_id": assignmentId,
        "target_type": targetType,
        "target_id": targetId,
    };
}

class Pagination {
    int? currentPage;
    int? totalPages;
    int? totalItems;
    int? itemsPerPage;

    Pagination({
        this.currentPage,
        this.totalPages,
        this.totalItems,
        this.itemsPerPage,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        currentPage: json["currentPage"],
        totalPages: json["totalPages"],
        totalItems: json["totalItems"],
        itemsPerPage: json["itemsPerPage"],
    );

    Map<String, dynamic> toJson() => {
        "currentPage": currentPage,
        "totalPages": totalPages,
        "totalItems": totalItems,
        "itemsPerPage": itemsPerPage,
    };
}
