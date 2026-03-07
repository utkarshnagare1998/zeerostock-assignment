// upload_confirmation_dialog.dart
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class UploadConfirmationDialog extends StatelessWidget {
  final String fileName;
  final String documentType;

  const UploadConfirmationDialog({
    super.key,
    required this.fileName,
    required this.documentType,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 300),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(
        scale: scale.clamp(0.0, 1.0),
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 16,
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: AppColors.bottomBarBackColor,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha:0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with gradient background
                _buildHeader(context),
                // Content
                _buildContent(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.parentBgColor,
            AppColors.parentBgColor.withValues(alpha:0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha:0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.white.withValues(alpha:0.3),
                width: 2,
              ),
            ),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 800),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.bounceOut,
              builder: (context, value, child) => Transform.scale(
                scale: value.clamp(0.0, 1.0),
                child: const Icon(
                  Icons.cloud_upload_rounded,
                  size: 40,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          16.height,
          Text(
            'Upload Confirmation',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.white,
            ),
          ),
          8.height,
          Text(
            'Review your file before uploading',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
              color: AppColors.white.withValues(alpha:0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24,horizontal: 20),
      child: Column(
        children: [
          // File info cards
          _FileInfoCard(
            icon: Icons.insert_drive_file_rounded,
            title: 'File Name',
            value: fileName,
            delay: 100,
          ),
          16.height,

          _FileInfoCard(
            icon: Icons.category_rounded,
            title: 'Document Type',
            value: documentType,
            isHighlighted: true,
            delay: 200,
          ),
          20.height,

          // Info banner
          _buildInfoBanner(context),
          24.height,

          // Action buttons
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildInfoBanner(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeInOut,
      builder: (context, value, child) => Opacity(
        opacity: value.clamp(0.0, 1.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.parentBgColor.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.parentBgColor.withValues(alpha:0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_rounded,
                color: AppColors.parentBgColor,
                size: 20,
              ),
              12.width,
              Expanded(
                child: Text(
                  'Once uploaded, this document will be processed for verification.',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 13,
                    color: AppColors.white.withValues(alpha:0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'Cancel',
            onPressed: () => Navigator.of(context).pop(false),
            isSecondary: true,
          ),
        ),
        16.width,
        Expanded(
          child: _ActionButton(
            label: 'Upload',
            onPressed: () => Navigator.of(context).pop(true),
            isSecondary: false,
          ),
        ),
      ],
    );
  }

  /// Static method to show the dialog
  static Future<bool> show({
    required BuildContext context,
    required String fileName,
    required String documentType,
  }) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          barrierColor: AppColors.black.withValues(alpha:0.6),
          builder: (context) => UploadConfirmationDialog(
            fileName: fileName,
            documentType: documentType,
          ),
        ) ??
        false;
  }
}

/// File Info Card Widget
class _FileInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool isHighlighted;
  final int delay;

  const _FileInfoCard({
    required this.icon,
    required this.title,
    required this.value,
    this.isHighlighted = false,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 500 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, animation, child) => Transform.translate(
        offset: Offset(0, 20 * (1 - animation).clamp(0.0, 1.0)),
        child: Opacity(
          opacity: animation.clamp(0.0, 1.0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? AppColors.parentBgColor.withValues(alpha:0.1)
                  : AppColors.black.withValues(alpha:0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isHighlighted
                    ? AppColors.parentBgColor.withValues(alpha:0.4)
                    : AppColors.white.withValues(alpha:0.1),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? AppColors.parentBgColor.withValues(alpha:0.2)
                        : AppColors.white.withValues(alpha:0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isHighlighted
                          ? AppColors.parentBgColor.withValues(alpha:0.3)
                          : AppColors.white.withValues(alpha:0.1),
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: isHighlighted
                        ? AppColors.parentBgColor
                        : AppColors.white.withValues(alpha:0.8),
                  ),
                ),
                12.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.white.withValues(alpha:0.6),
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                      4.height,
                      Text(
                        value,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isHighlighted
                              ? AppColors.parentBgColor
                              : AppColors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Action Button Widget
class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isSecondary;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    required this.isSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(
        scale: scale.clamp(0.0, 1.0),
        child: SizedBox(
          height: 48,
          child: isSecondary
              ? OutlinedButton(
                  onPressed: onPressed,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(
                      color: AppColors.white.withValues(alpha:0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    label,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.white.withValues(alpha:0.8),
                    ),
                  ),
                )
              : ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                    foregroundColor: AppColors.white,
                    elevation: 4,
                    shadowColor: AppColors.parentBgColor.withValues(alpha:0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.cloud_upload_rounded,
                        size: 18,
                        color: AppColors.white,
                      ),
                      6.width,
                      Text(
                        label,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}