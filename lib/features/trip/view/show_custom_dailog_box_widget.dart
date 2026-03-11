import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomConfirmationDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? description; // Optional additional description
  final String confirmButtonText;
  final String cancelButtonText;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;
  final Color? confirmButtonColor;
  final Color? cancelButtonColor;
  final IconData? icon;
  final Color? iconColor;
  final bool showIcon;

  const CustomConfirmationDialog({
    super.key,
    required this.title,
    required this.subtitle,
    this.description,
    required this.confirmButtonText,
    this.cancelButtonText = "Cancel",
    required this.onConfirm,
    this.onCancel,
    this.confirmButtonColor,
    this.cancelButtonColor,
    this.icon,
    this.iconColor,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.parentBgColor.withValues(alpha:0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon (if showIcon is true)
            if (showIcon) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (iconColor ?? AppColors.parentBgColor).withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(
                  icon ?? Icons.help_outline,
                  color: iconColor ?? AppColors.parentBgColor,
                  size: 32,
                ),
              ),
              16.height,
            ],
            
            // Title
            Text(
              title,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            12.height,
            
            // Subtitle
            Text(
              subtitle,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white.withValues(alpha:0.9),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            
            // Description (if provided)
            if (description != null && description!.isNotEmpty) ...[
              8.height,
              Text(
                description!,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white.withValues(alpha:0.7),
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            
            24.height,
            
            // Buttons
            Row(
              children: [
                // Cancel Button
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: cancelButtonColor ?? Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: AppColors.textGreyColor.withValues(alpha:0.5),
                        ),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onCancel != null) {
                        onCancel!();
                      }
                    },
                    child: Text(
                      cancelButtonText,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                
                12.width,
                
                // Confirm Button
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmButtonColor ?? AppColors.parentBgColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onConfirm();
                    },
                    child: Text(
                      confirmButtonText,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Static method to show the dialog easily
  static void show({
    required String title,
    required String subtitle,
    String? description,
    required String confirmButtonText,
    String cancelButtonText = "Cancel",
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
    Color? confirmButtonColor,
    Color? cancelButtonColor,
    IconData? icon,
    Color? iconColor,
    bool showIcon = true,
  }) {
    final context = LocalStorageKeyStrings.appNavKey.currentContext;
    if (context != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => CustomConfirmationDialog(
          title: title,
          subtitle: subtitle,
          description: description,
          confirmButtonText: confirmButtonText,
          cancelButtonText: cancelButtonText,
          onConfirm: onConfirm,
          onCancel: onCancel,
          confirmButtonColor: confirmButtonColor,
          cancelButtonColor: cancelButtonColor,
          icon: icon,
          iconColor: iconColor,
          showIcon: showIcon,
        ),
      );
    }
  }
}

// Extension for different dialog types with predefined configurations
extension CustomDialogTypes on CustomConfirmationDialog {
  // Trip Start Dialog
  static void showTripStartDialog({
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
    String? tripDetails,
  }) {
    CustomConfirmationDialog.show(
      title: "Start Trip",
      subtitle: "Are you sure you want to start this trip?",
      description: tripDetails,
      confirmButtonText: "Start Trip",
      cancelButtonText: "Cancel",
      onConfirm: onConfirm,
      onCancel: onCancel,
      icon: Icons.play_arrow,
      iconColor: AppColors.parentBgColor,
      confirmButtonColor: AppColors.parentBgColor,
    );
  }

  // Trip End Dialog
  static void showTripEndDialog({
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
    String? tripDetails,
  }) {
    CustomConfirmationDialog.show(
      title: "End Trip",
      subtitle: "Are you sure you want to end this trip?",
      description: tripDetails ?? "This action cannot be undone.",
      confirmButtonText: "End Trip",
      cancelButtonText: "Cancel",
      onConfirm: onConfirm,
      onCancel: onCancel,
      icon: Icons.stop,
      iconColor: Colors.red,
      confirmButtonColor: Colors.red,
    );  
  }

  // Onboard Passenger Dialog
  static void showOnboardPassengerDialog({
    required String passengerName,
    // required String boardingPoint,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) {
    CustomConfirmationDialog.show(
      title: "Onboard Passenger",
      subtitle: "Confirm passenger onboarding",
      // description: "Passenger: $passengerName\nBoarding at: $boardingPoint",
      confirmButtonText: "Onboard",
      cancelButtonText: "Cancel",
      onConfirm: onConfirm,
      onCancel: onCancel,
      icon: Icons.person_add,
      iconColor: AppColors.parentBgColor,
      confirmButtonColor: AppColors.parentBgColor,
    );
  }

  // Offboard Passenger Dialog
  static void showOffboardPassengerDialog({
    required String passengerName,
    // required String droppingPoint,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) {
    CustomConfirmationDialog.show(
      title: "Offboard Passenger",
      subtitle: "Confirm passenger offboarding",
      // description: "Passenger: $passengerName\nDropping at: $droppingPoint",
      confirmButtonText: "Offboard",
      cancelButtonText: "Cancel",
      onConfirm: onConfirm,
      onCancel: onCancel,
      icon: Icons.person_remove,
      iconColor: Colors.orange,
      confirmButtonColor: Colors.orange,
    );
  }

  // Generic Warning Dialog
  static void showWarningDialog({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
    String confirmText = "Proceed",
  }) {
    CustomConfirmationDialog.show(
      title: title,
      subtitle: message,
      confirmButtonText: confirmText,
      cancelButtonText: "Cancel",
      onConfirm: onConfirm,
      onCancel: onCancel,
      icon: Icons.warning,
      iconColor: Colors.orange,
      confirmButtonColor: Colors.orange,
    );
  }

  // Delete/Remove Dialog
  static void showDeleteDialog({
    required String itemName,
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) {
    CustomConfirmationDialog.show(
      title: "Delete $itemName",
      subtitle: "Are you sure you want to delete this $itemName?",
      description: "This action cannot be undone.",
      confirmButtonText: "Delete",
      cancelButtonText: "Cancel",
      onConfirm: onConfirm,
      onCancel: onCancel,
      icon: Icons.delete,
      iconColor: Colors.red,
      confirmButtonColor: Colors.red,
    );
  }
}