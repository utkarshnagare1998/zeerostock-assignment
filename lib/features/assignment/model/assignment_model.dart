// assignment_response_model.dart
import 'package:office_book_app/features/assignment/model/assignment_submission_model.dart';

class AssignmentResponseModel {
  bool? success;
  String? message;
  AssignmentData? data;

  AssignmentResponseModel({this.success, this.message, this.data});

  AssignmentResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? AssignmentData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class AssignmentData {
  List<AssignmentModel>? assignments;
  PaginationModel? pagination;

  AssignmentData({this.assignments, this.pagination});

  AssignmentData.fromJson(Map<String, dynamic> json) {
    if (json['assignments'] != null) {
      assignments = <AssignmentModel>[];
      json['assignments'].forEach((v) {
        assignments!.add(AssignmentModel.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? PaginationModel.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (assignments != null) {
      data['assignments'] = assignments!.map((v) => v.toJson()).toList();
    }
    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }
    return data;
  }
}

class AssignmentModel {
  String? assignmentId;
  String? clientId;
  String? title;
  String? description;
  String? dueDate;
  String? assignmentType;
  String? status;
  List<AssignmentTarget>? assignmentTargets;
  List<AssignmentLink>? assignmentLinks;
  List<AssignmentSubmission>? assignmentSubmissions;
  AssignmentModel({
    this.assignmentId,
    this.clientId,
    this.title,
    this.description,
    this.dueDate,
    this.assignmentType,
    this.status,
    this.assignmentTargets,
    this.assignmentLinks,
    this.assignmentSubmissions,
  });

  AssignmentModel.fromJson(Map<String, dynamic> json) {
    assignmentId = json['assignment_id'];
    clientId = json['client_id'];
    title = json['title'];
    description = json['description'];
    dueDate = json['due_date'];
    assignmentType = json['assignment_type'];
    status = json['status'];
    if (json['assignment_targets'] != null) {
      assignmentTargets = <AssignmentTarget>[];
      json['assignment_targets'].forEach((v) {
        assignmentTargets!.add(AssignmentTarget.fromJson(v));
      });
    }
    if (json['assignment_links'] != null) {
      assignmentLinks = <AssignmentLink>[];
      json['assignment_links'].forEach((v) {
        assignmentLinks!.add(AssignmentLink.fromJson(v));
      });
    }
    if (json['assignment_submissions'] != null) {
      assignmentSubmissions = <AssignmentSubmission>[];
      json['assignment_submissions'].forEach((v) {
        assignmentSubmissions!.add(AssignmentSubmission.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['assignment_id'] = assignmentId;
    data['client_id'] = clientId;
    data['title'] = title;
    data['description'] = description;
    data['due_date'] = dueDate;
    data['assignment_type'] = assignmentType;
    data['status'] = status;
    if (assignmentTargets != null) {
      data['assignment_targets'] =
          assignmentTargets!.map((v) => v.toJson()).toList();
    }
    if (assignmentLinks != null) {
      data['assignment_links'] =
          assignmentLinks!.map((v) => v.toJson()).toList();
    }
   if (assignmentSubmissions != null) {
  data['assignment_submissions'] =
      assignmentSubmissions!.map((v) => v.toJson()).toList();
}

    return data;
  }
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

  AssignmentTarget.fromJson(Map<String, dynamic> json) {
    assignmentTargetId = json['assignment_target_id'];
    clientId = json['client_id'];
    assignmentId = json['assignment_id'];
    targetType = json['target_type'];
    targetId = json['target_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['assignment_target_id'] = assignmentTargetId;
    data['client_id'] = clientId;
    data['assignment_id'] = assignmentId;
    data['target_type'] = targetType;
    data['target_id'] = targetId;
    return data;
  }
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

  AssignmentLink.fromJson(Map<String, dynamic> json) {
    assignmentLinkId = json['assignment_link_id'];
    clientId = json['client_id'];
    assignmentId = json['assignment_id'];
    link = json['link'];
    type = json['type'];
    title = json['title'];
    description = json['description'];
    orderSequence = json['order_sequence'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['assignment_link_id'] = assignmentLinkId;
    data['client_id'] = clientId;
    data['assignment_id'] = assignmentId;
    data['link'] = link;
    data['type'] = type;
    data['title'] = title;
    data['description'] = description;
    data['order_sequence'] = orderSequence;
    return data;
  }
}

class PaginationModel {
  int? currentPage;
  int? totalPages;
  int? totalItems;
  int? itemsPerPage;

  PaginationModel({
    this.currentPage,
    this.totalPages,
    this.totalItems,
    this.itemsPerPage,
  });

  PaginationModel.fromJson(Map<String, dynamic> json) {
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    totalItems = json['totalItems'];
    itemsPerPage = json['itemsPerPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['currentPage'] = currentPage;
    data['totalPages'] = totalPages;
    data['totalItems'] = totalItems;
    data['itemsPerPage'] = itemsPerPage;
    return data;
  }
}
