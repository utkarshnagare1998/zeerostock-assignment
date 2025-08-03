class NoticeResponse {
  final bool success;
  final String message;
  final NoticeData data;

  NoticeResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory NoticeResponse.fromJson(Map<String, dynamic> json) {
    return NoticeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: NoticeData.fromJson(json['data'] ?? {}),
    );
  }
}

class NoticeData {
  final List<Notice> notices;
  final Pagination pagination;

  NoticeData({
    required this.notices,
    required this.pagination,
  });

  factory NoticeData.fromJson(Map<String, dynamic> json) {
    return NoticeData(
      notices: (json['notices'] as List?)
          ?.map((e) => Notice.fromJson(e))
          .toList() ?? [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class Notice {
  final String noticeId;
  final String clientId;
  final String title;
  final String message;
  final String validTill;
  final String status;
  final String createdAt;
  final List<NoticeTarget> noticeTargets;
  final List<Attachment> attachments;

  Notice({
    required this.noticeId,
    required this.clientId,
    required this.title,
    required this.message,
    required this.validTill,
    required this.status,
    required this.createdAt,
    required this.noticeTargets,
    required this.attachments,
  });

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      noticeId: json['notice_id'] ?? '',
      clientId: json['client_id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      validTill: json['valid_till'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['created_at'] ?? '',
      noticeTargets: (json['notice_targets'] as List?)
          ?.map((e) => NoticeTarget.fromJson(e))
          .toList() ?? [],
      attachments: (json['attachment'] as List?)
          ?.map((e) => Attachment.fromJson(e))
          .toList() ?? [],
    );
  }
}

class NoticeTarget {
  final String noticeTargetId;
  final String targetType;
  final String targetId;

  NoticeTarget({
    required this.noticeTargetId,
    required this.targetType,
    required this.targetId,
  });

  factory NoticeTarget.fromJson(Map<String, dynamic> json) {
    return NoticeTarget(
      noticeTargetId: json['notice_target_id'] ?? '',
      targetType: json['target_type'] ?? '',
      targetId: json['target_id'] ?? '',
    );
  }
}

class Attachment {
  final String id;
  final String attachmentType;
  final String? attachmentLink;

  Attachment({
    required this.id,
    required this.attachmentType,
    this.attachmentLink,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] ?? '',
      attachmentType: json['attachment_type'] ?? '',
      attachmentLink: json['attachment_link'],
    );
  }
}

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;

  Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalItems: json['totalItems'] ?? 0,
      itemsPerPage: json['itemsPerPage'] ?? 10,
    );
  }
}