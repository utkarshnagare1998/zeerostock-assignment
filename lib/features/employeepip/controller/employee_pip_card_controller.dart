import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';

import '../../../utils/constants/app_colors.dart';
import '../../leave/repo/leave_repo.dart';
import '../model/employee_pip_model.dart';

class PipCardController extends GetxController {
  final String assetWidgetKey = "assetWidgetKey";
  bool isplan = false;
  bool isreason = false;
  PipCardController({required this.pip});

  final Pip pip;

  String get statusText => formatStatus(pip.status);

  String formatStatus(String status) {
    final normalized = status.trim().toLowerCase();
    if (normalized == 'done') return 'COMPLETED';
    if (normalized == 'todo') return 'PENDING';
    return status.replaceAll('_', ' ').toUpperCase();
  }

  Color getStatusColor() {
    switch (pip.status.trim().toLowerCase()) {
      case "todo":
      case "pending":
        return AppColors.orangeColor;
      case "done":
        return AppColors.parentBgColor;
      case "in_progress":
        return AppColors.blueColor;
      case "active":
        return AppColors.outButtonColor;
      case "completed":
        return AppColors.parentBgColor;
      case "terminated":
        return AppColors.redColorDark;
      default:
        return AppColors.textGreyColor;
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return "-";
    return DateTimeConversion.formatBackendDateWithIST(date.toString());
  }

  String formatDuration(int? days) {
    if (days == null) return "-";
    return "$days Days";
  }

  void planFun() {
    isplan = !isplan;
    if (isplan) {
      isreason = false;
    }
    update([assetWidgetKey]);
  }

  void reasonFun() {
    isreason = !isreason;
    if (isreason) {
      isplan = false;
    }
    update([assetWidgetKey]);
  }

}