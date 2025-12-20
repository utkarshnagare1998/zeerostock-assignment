// document_model.dart
// ignore_for_file: constant_identifier_names

class DocumentResponse {
  bool? success;
  String? message;
  DocumentResponseData? data;

  DocumentResponse({
    this.success,
    this.message,
    this.data,
  });

  factory DocumentResponse.fromJson(Map<String, dynamic> json) =>
      DocumentResponse(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : DocumentResponseData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class DocumentResponseData {
  bool? success;
  String? message;
  DataData? data;

  DocumentResponseData({
    this.success,
    this.message,
    this.data,
  });

  factory DocumentResponseData.fromJson(Map<String, dynamic> json) =>
      DocumentResponseData(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : DataData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class DataData {
  UserInfo? userInfo;
  List<DocumentRequirement>? documentRequirements;
  Pagination? pagination;

  DataData({
    this.userInfo,
    this.documentRequirements,
    this.pagination,
  });

  factory DataData.fromJson(Map<String, dynamic> json) => DataData(
        userInfo: json["userInfo"] == null
            ? null
            : UserInfo.fromJson(json["userInfo"]),
        documentRequirements: json["documentRequirements"] == null
            ? []
            : List<DocumentRequirement>.from(json["documentRequirements"]!
                .map((x) => DocumentRequirement.fromJson(x))),
        pagination: json["pagination"] == null
            ? null
            : Pagination.fromJson(json["pagination"]),
      );

  Map<String, dynamic> toJson() => {
        "userInfo": userInfo?.toJson(),
        "documentRequirements": documentRequirements == null
            ? []
            : List<dynamic>.from(documentRequirements!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
      };
}

class DocumentRequirement {
  String? roleDocumentRequirementId;
  String? documentTypeId;
  bool? isMandatory;
  dynamic dueDaysAfterAssignment;
  bool? approvalRequired;
  DocumentTypes? documentTypes;
  UploadedDocument? uploadedDocument;

  DocumentRequirement({
    this.roleDocumentRequirementId,
    this.documentTypeId,
    this.isMandatory,
    this.dueDaysAfterAssignment,
    this.approvalRequired,
    this.documentTypes,
    this.uploadedDocument,
  });

  factory DocumentRequirement.fromJson(Map<String, dynamic> json) =>
      DocumentRequirement(
        roleDocumentRequirementId: json["role_document_requirement_id"],
        documentTypeId: json["document_type_id"],
        isMandatory: json["is_mandatory"],
        dueDaysAfterAssignment: json["due_days_after_assignment"],
        approvalRequired: json["approval_required"],
        documentTypes: json["document_types"] == null
            ? null
            : DocumentTypes.fromJson(json["document_types"]),
        uploadedDocument: json["uploadedDocument"] == null
            ? null
            : UploadedDocument.fromJson(json["uploadedDocument"]),
      );

  Map<String, dynamic> toJson() => {
        "role_document_requirement_id": roleDocumentRequirementId,
        "document_type_id": documentTypeId,
        "is_mandatory": isMandatory,
        "due_days_after_assignment": dueDaysAfterAssignment,
        "approval_required": approvalRequired,
        "document_types": documentTypes?.toJson(),
        "uploadedDocument": uploadedDocument?.toJson(),
      };
}

class DocumentTypes {
  String? documentTypeId;
  String? name;
  String? description;
  int? maxFileSizeMb;
  List<String>? allowedFormats; 
  bool? expiryRequired;
  bool? isDocumentNumberRequired;
  DocumentCategory? documentCategory;

  DocumentTypes({
    this.documentTypeId,
    this.name,
    this.description,
    this.maxFileSizeMb,
    this.allowedFormats,
    this.expiryRequired,
    this.isDocumentNumberRequired,
    this.documentCategory,
  });

  factory DocumentTypes.fromJson(Map<String, dynamic> json) => DocumentTypes(
        documentTypeId: json["document_type_id"],
        name: json["name"],
        description: json["description"],
        maxFileSizeMb: json["max_file_size_mb"],
        // ENHANCED: Support for multiple format types from API
        allowedFormats: json["allowed_formats"] == null
            ? []
            : List<String>.from(json["allowed_formats"]!.map((x) => x.toString())),
        expiryRequired: json["expiry_required"],
        isDocumentNumberRequired: json["is_document_number_required"],
        documentCategory: json["document_category"] == null
            ? null
            : DocumentCategory.fromJson(json["document_category"]),
      );

  Map<String, dynamic> toJson() => {
        "document_type_id": documentTypeId,
        "name": name,
        "description": description,
        "max_file_size_mb": maxFileSizeMb,
        "allowed_formats": allowedFormats == null
            ? []
            : List<dynamic>.from(allowedFormats!.map((x) => x)),
        "expiry_required": expiryRequired,
        "is_document_number_required": isDocumentNumberRequired,
        "document_category": documentCategory?.toJson(),
      };
}

// ENHANCED: More comprehensive format support
enum AllowedFormat { 
  JPG, 
  JPEG, 
  PNG, 
  PDF, 
  DOC, 
  DOCX, 
  TXT, 
  XLS, 
  XLSX, 
  PPT, 
  PPTX 
}

final allowedFormatValues = EnumValues({
  "jpg": AllowedFormat.JPG,
  "jpeg": AllowedFormat.JPEG,
  "png": AllowedFormat.PNG,
  "pdf": AllowedFormat.PDF,
  "doc": AllowedFormat.DOC,
  "docx": AllowedFormat.DOCX,
  "txt": AllowedFormat.TXT,
  "xls": AllowedFormat.XLS,
  "xlsx": AllowedFormat.XLSX,
  "ppt": AllowedFormat.PPT,
  "pptx": AllowedFormat.PPTX,
});

class DocumentCategory {
  String? documentCategoryId;
  String? name;

  DocumentCategory({
    this.documentCategoryId,
    this.name,
  });

  factory DocumentCategory.fromJson(Map<String, dynamic> json) =>
      DocumentCategory(
        documentCategoryId: json["document_category_id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "document_category_id": documentCategoryId,
        "name": name,
      };
}

class UploadedDocument {
  String? roleDocumentRequirementId;
  String? documentId;
  String? documentTypeId;
  String? originalFilename;
  String? approvalStatus;
  String? filePath;
  String? mimeType;
  dynamic issueDate;
  dynamic expiryDate;
  String? documentNumber;
  String? notes;
  DateTime? createdAt;
  DocumentTypes? documentTypes;
  RoleDocumentRequirements? roleDocumentRequirements;

  UploadedDocument({
    this.roleDocumentRequirementId,
    this.documentId,
    this.documentTypeId,
    this.originalFilename,
    this.approvalStatus,
    this.filePath,
    this.mimeType,
    this.issueDate,
    this.expiryDate,
    this.documentNumber,
    this.notes,
    this.createdAt,
    this.documentTypes,
    this.roleDocumentRequirements,
  });

  factory UploadedDocument.fromJson(Map<String, dynamic> json) =>
      UploadedDocument(
        roleDocumentRequirementId: json["role_document_requirement_id"],
        documentId: json["document_id"],
        documentTypeId: json["document_type_id"],
        originalFilename: json["original_filename"],
        approvalStatus: json["approval_status"],
        filePath: json["file_path"],
        mimeType: json["mime_type"],
        issueDate: json["issue_date"],
        expiryDate: json["expiry_date"],
        documentNumber: json["document_number"],
        notes: json["notes"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        documentTypes: json["document_types"] == null
            ? null
            : DocumentTypes.fromJson(json["document_types"]),
        roleDocumentRequirements: json["role_document_requirements"] == null
            ? null
            : RoleDocumentRequirements.fromJson(
                json["role_document_requirements"]),
      );

  Map<String, dynamic> toJson() => {
        "role_document_requirement_id": roleDocumentRequirementId,
        "document_id": documentId,
        "document_type_id": documentTypeId,
        "original_filename": originalFilename,
        "approval_status": approvalStatus,
        "file_path": filePath,
        "mime_type": mimeType,
        "issue_date": issueDate,
        "expiry_date": expiryDate,
        "document_number": documentNumber,
        "notes": notes,
        "created_at": createdAt?.toIso8601String(),
        "document_types": documentTypes?.toJson(),
        "role_document_requirements": roleDocumentRequirements?.toJson(),
      };
}

enum ApprovalStatus { APPROVED, PENDING, REJECTED }

final approvalStatusValues = EnumValues({
  "approved": ApprovalStatus.APPROVED, 
  "pending": ApprovalStatus.PENDING,
  "rejected": ApprovalStatus.REJECTED,
});

// ENHANCED: Support for more MIME types
enum MimeType { 
  APPLICATION_PDF, 
  IMAGE_JPEG, 
  IMAGE_PNG, 
  APPLICATION_MSWORD,
  APPLICATION_VND_OPENXMLFORMATS_OFFICEDOCUMENT_WORDPROCESSINGML_DOCUMENT,
  TEXT_PLAIN,
  APPLICATION_VND_MS_EXCEL,
  APPLICATION_VND_OPENXMLFORMATS_OFFICEDOCUMENT_SPREADSHEETML_SHEET,
  APPLICATION_VND_MS_POWERPOINT,
  APPLICATION_VND_OPENXMLFORMATS_OFFICEDOCUMENT_PRESENTATIONML_PRESENTATION,
}

final mimeTypeValues = EnumValues({
  "application/pdf": MimeType.APPLICATION_PDF,
  "image/jpeg": MimeType.IMAGE_JPEG,
  "image/png": MimeType.IMAGE_PNG,
  "application/msword": MimeType.APPLICATION_MSWORD,
  "application/vnd.openxmlformats-officedocument.wordprocessingml.document": MimeType.APPLICATION_VND_OPENXMLFORMATS_OFFICEDOCUMENT_WORDPROCESSINGML_DOCUMENT,
  "text/plain": MimeType.TEXT_PLAIN,
  "application/vnd.ms-excel": MimeType.APPLICATION_VND_MS_EXCEL,
  "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet": MimeType.APPLICATION_VND_OPENXMLFORMATS_OFFICEDOCUMENT_SPREADSHEETML_SHEET,
  "application/vnd.ms-powerpoint": MimeType.APPLICATION_VND_MS_POWERPOINT,
  "application/vnd.openxmlformats-officedocument.presentationml.presentation": MimeType.APPLICATION_VND_OPENXMLFORMATS_OFFICEDOCUMENT_PRESENTATIONML_PRESENTATION,
});

class RoleDocumentRequirements {
  String? roleDocumentRequirementId;
  bool? isMandatory;
  bool? approvalRequired;

  RoleDocumentRequirements({
    this.roleDocumentRequirementId,
    this.isMandatory,
    this.approvalRequired,
  });

  factory RoleDocumentRequirements.fromJson(Map<String, dynamic> json) =>
      RoleDocumentRequirements(
        roleDocumentRequirementId: json["role_document_requirement_id"],
        isMandatory: json["is_mandatory"],
        approvalRequired: json["approval_required"],
      );

  Map<String, dynamic> toJson() => {
        "role_document_requirement_id": roleDocumentRequirementId,
        "is_mandatory": isMandatory,
        "approval_required": approvalRequired,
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

class UserInfo {
  String? userId;
  String? clientId;
  String? roleId;
  Role? role;

  UserInfo({
    this.userId,
    this.clientId,
    this.roleId,
    this.role,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        userId: json["user_id"],
        clientId: json["client_id"],
        roleId: json["role_id"],
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "role": role?.toJson(),
      };
}

class Role {
  String? id;
  String? name;

  Role({
    this.id,
    this.name,
  });

  factory Role.fromJson(Map<String, dynamic> json) => Role(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

// signed_url_response_model.dart - NO CHANGES NEEDED
class SignedUrlResponse {
  final String? signedUrl;

  SignedUrlResponse({this.signedUrl});

  factory SignedUrlResponse.fromJson(Map<String, dynamic> json) {
    return SignedUrlResponse(
      // Check if the field name matches what the API returns
      signedUrl: json['signedUrl'] ?? json['signed_url'] ?? json['url'],
    );
  }
}