
import 'package:flutter/material.dart';

class HistoryLogModel {
  final String buttonText;
  final String location;
  final String time;
  final Color buttonColor;
  final VoidCallback onTap;

  HistoryLogModel({
    required this.buttonText,
    required this.location,
    required this.time,
    required this.buttonColor,
    required this.onTap,
  });
}
