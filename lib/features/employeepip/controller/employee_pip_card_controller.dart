import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';

import '../../../utils/constants/app_colors.dart';
import '../model/employee_pip_model.dart';

class PipCardController extends GetxController {
  final String assetWidgetKey = "assetWidgetKey";
  bool isplan = false;
  bool isreason = false;
  PipCardController({required this.pip});

  final Pip pip;

  static const String titleText = "";

  String get statusText => formatStatus(pip.status);
  String get reasonValue => pip.reason.isNotEmpty ? pip.reason : "-";
  String get planValue =>
      pip.improvementPlan.isNotEmpty ? pip.improvementPlan : "-";

  String formatStatus(String status) {
    return status.replaceAll('_', ' ').toUpperCase();
  }

  Color getStatusColor() {
    switch (pip.status.toLowerCase()) {
      case "pending":
        return AppColors.orangeColor;
      case "in_progress":
        return AppColors.yellowColor;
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

  String formatTopDate(DateTime? date) {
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
