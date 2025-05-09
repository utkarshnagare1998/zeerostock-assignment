// Create a new file: lib/features/fees/model/academic_session_data.dart

import 'dart:convert';

class AcademicSessionData {
  final String? message;
  final List<SessionData>? academicSessions;
  final int? totalAcademicSessions;
  final int? totalPages;
  final int? currentPage;

  AcademicSessionData({
    this.message,
    this.academicSessions,
    this.totalAcademicSessions,
    this.totalPages,
    this.currentPage,
  });

  factory AcademicSessionData.fromJson(Map<String, dynamic> json) => AcademicSessionData(
    message: json["message"],
    academicSessions: json["academicSessions"] == null 
        ? [] 
        : List<SessionData>.from(json["academicSessions"]!.map((x) => SessionData.fromJson(x))),
    totalAcademicSessions: json["totalAcademicSessions"],
    totalPages: json["totalPages"],
    currentPage: json["currentPage"],
  );
}

class SessionData {
  final String? id;
  final String? session;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? enabled;
  final bool? isCurrent;
  final String? note;
  final String? clientId;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SessionData({
    this.id,
    this.session,
    this.startDate,
    this.endDate,
    this.enabled,
    this.isCurrent,
    this.note,
    this.clientId,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory SessionData.fromJson(Map<String, dynamic> json) => SessionData(
    id: json["id"],
    session: json["session"],
    startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
    endDate: json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
    enabled: json["enabled"],
    isCurrent: json["is_current"],
    note: json["note"],
    clientId: json["client_id"],
    createdBy: json["created_by"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );
}