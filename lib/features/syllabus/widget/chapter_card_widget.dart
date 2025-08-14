import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';

class ChapterCardWidget extends StatelessWidget {
  final String? chapterName;
  final DateTime? completed;
  final String? course;
  final String? className;
  final String? subject;
  final DateTime? startDate;
  final String? status;
  final VoidCallback? onStatusChange;
  final String? buttonLabel;
  const ChapterCardWidget({
    super.key,
    this.chapterName,
    this.completed,
    this.course,
    this.className,
    this.subject,
    this.startDate,
    this.status,
    this.buttonLabel,
    this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    // final String label = _getButtonLabel(status);
    final bool showButton = _showButton(status);

    return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
      return SizedBox(
        width: constraints.maxWidth * 0.3,
        child: Card(
          color: AppColors.bottomBarBackColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapterName ?? '',
                          style: AppTextStyle.smallNormalText.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                            fontSize: 16,
                          ),
                        ),
                        15.height,
                        _buildInfoRow(
                            'Start Date  ',
                            startDate != null
                                ? DateTimeConversion.formatDateTime(startDate!)
                                : '--'),
                        5.height,
                        _buildInfoRow(
                            'Completed ',
                            completed != null
                                ? DateTimeConversion.formatDateTime(completed!)
                                : '--'),
                        5.height,
                        _buildInfoRow(
                          'Status ',
                          _chapterStatus(status),
                          textColor:
                              _chapterStatusColor(_chapterStatus(status)),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showButton)
                          InkWell(
                            onTap: onStatusChange,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 35, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.parentBgColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _getButtonLabel(status),
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: AppColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        15.height,
                        _buildInfoRow('Course ', course ?? '--'),
                        5.height,
                        _buildInfoRow('Class ', className ?? '--'),
                        5.height,
                        _buildInfoRow('Subject ', subject ?? '--'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildInfoRow(String label, String value, {Color? textColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.white.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: AppTextStyle.smallNormalText.copyWith(
            color: textColor ?? AppColors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _chapterStatus(String? status) {
    switch (status?.toUpperCase()) {
      case 'C':
        return 'Completed';
      case 'P':
        return 'Pending';
      case 'I':
        return 'In Progress';
      default:
        return 'Unknown';
    }
  }

  Color _chapterStatusColor(String? color) {
    switch (color) {
      case 'Completed':
        return AppColors.greenColor;
      case 'Pending':
        return AppColors.yellowColor;
      case 'In Progress':
        return AppColors.orangeColor;
      default:
        return AppColors.white;
    }
  }

  String _getButtonLabel(String? status) {
    switch (status?.toUpperCase()) {
      case "P":
        return "Start";
      case "I":
        return "Complete";
      default:
        return "";
    }
  }

  void _getSuccessMessage(String? label) {
    switch (label) {
      case "Start":
        return ToastServices.success(
            "sucess", "Chapter has been successfully moved in In Progress");
      case "Complete":
        return ToastServices.success(
            "success", "Chapter has been successfully marked as completed");
      default:
        return;
    }
  }

  bool _showButton(String? status) {
    return status?.toUpperCase() != "C";
  }
}
