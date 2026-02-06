
import 'package:flutter/material.dart';

class HistoryLogModel {
  final String buttonText;
  final String location;
  final String time;
  final Color buttonColor;
  final VoidCallback onTap;
  final String status;
  final String? attendanceId;
  final DateTime? rawTime;

  HistoryLogModel({
    required this.buttonText,
    required this.location,
    required this.time,
    required this.buttonColor,
    required this.onTap,
    required this.status,
    this.attendanceId,
    this.rawTime,
  });
}
