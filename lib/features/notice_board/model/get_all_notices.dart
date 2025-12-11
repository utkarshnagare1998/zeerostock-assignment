
class GetAllNotices {
    bool success;
    String message;
    List<Notice> notices;
    int page;
    int limit;
    int totalCount;
    int totalPages;

    GetAllNotices({
        required this.success,
        required this.message,
        required this.notices,
        required this.page,
        required this.limit,
        required this.totalCount,
        required this.totalPages,
    });

    factory GetAllNotices.fromJson(Map<String, dynamic> json) => GetAllNotices(
        success: json["success"],
        message: json["message"],
        notices: List<Notice>.from(json["notices"].map((x) => Notice.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalCount: json["totalCount"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "notices": List<dynamic>.from(notices.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalCount": totalCount,
        "totalPages": totalPages,
    };
}

class Notice {
    String noticeId;
    String clientId;
    String title;
    String message;
    DateTime validTill;
    String status;
    String createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;
    bool isDeleted;
    dynamic departmentId;
    List<NoticeTarget> noticeTargets;
    List<NoticeAttachment> noticeAttachments;

    Notice({
        required this.noticeId,
        required this.clientId,
        required this.title,
        required this.message,
        required this.validTill,
        required this.status,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
        required this.isDeleted,
        required this.departmentId,
        required this.noticeTargets,
        required this.noticeAttachments,
    });

    factory Notice.fromJson(Map<String, dynamic> json) => Notice(
        noticeId: json["notice_id"],
        clientId: json["client_id"],
        title: json["title"],
        message: json["message"],
        validTill: DateTime.parse(json["valid_till"]),
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        isDeleted: json["is_deleted"],
        departmentId: json["department_id"],
        noticeTargets: List<NoticeTarget>.from(json["notice_targets"].map((x) => NoticeTarget.fromJson(x))),
        noticeAttachments: List<NoticeAttachment>.from(json["notice_attachments"].map((x) => NoticeAttachment.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "notice_id": noticeId,
        "client_id": clientId,
        "title": title,
        "message": message,
        "valid_till": "${validTill.year.toString().padLeft(4, '0')}-${validTill.month.toString().padLeft(2, '0')}-${validTill.day.toString().padLeft(2, '0')}",
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "is_deleted": isDeleted,
        "department_id": departmentId,
        "notice_targets": List<dynamic>.from(noticeTargets.map((x) => x.toJson())),
        "notice_attachments": List<dynamic>.from(noticeAttachments.map((x) => x.toJson())),
    };
}

class NoticeAttachment {
    String id;
    String clientId;
    String noticeId;
    String attachmentType;
    String attachmentLink;
    dynamic createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;

    NoticeAttachment({
        required this.id,
        required this.clientId,
        required this.noticeId,
        required this.attachmentType,
        required this.attachmentLink,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
    });

    factory NoticeAttachment.fromJson(Map<String, dynamic> json) => NoticeAttachment(
        id: json["id"],
        clientId: json["client_id"],
        noticeId: json["notice_id"],
        attachmentType: json["attachment_type"],
        attachmentLink: json["attachment_link"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "client_id": clientId,
        "notice_id": noticeId,
        "attachment_type": attachmentType,
        "attachment_link": attachmentLink,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
    };
}

class NoticeTarget {
    String noticeTargetId;
    String clientId;
    String noticeId;
    TargetType targetType;
    String targetId;
    String? createdBy;
    String updatedBy;
    DateTime createdAt;
    DateTime updatedAt;

    NoticeTarget({
        required this.noticeTargetId,
        required this.clientId,
        required this.noticeId,
        required this.targetType,
        required this.targetId,
        required this.createdBy,
        required this.updatedBy,
        required this.createdAt,
        required this.updatedAt,
    });

    factory NoticeTarget.fromJson(Map<String, dynamic> json) => NoticeTarget(
        noticeTargetId: json["notice_target_id"],
        clientId: json["client_id"],
        noticeId: json["notice_id"],
        targetType: targetTypeValues.map[json["target_type"]]!,
        targetId: json["target_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "notice_target_id": noticeTargetId,
        "client_id": clientId,
        "notice_id": noticeId,
        "target_type": targetTypeValues.reverse[targetType],
        "target_id": targetId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
    };
}

enum TargetType {
    DEPARTMENT,
    LOCATION,
    ROLE
}

final targetTypeValues = EnumValues({
    "department": TargetType.DEPARTMENT,
    "location": TargetType.LOCATION,
    "role": TargetType.ROLE
});

class EnumValues<T> {
    Map<String, T> map;
    late Map<T, String> reverseMap;

    EnumValues(this.map);

    Map<T, String> get reverse {
            reverseMap = map.map((k, v) => MapEntry(v, k));
            return reverseMap;
    }
}
