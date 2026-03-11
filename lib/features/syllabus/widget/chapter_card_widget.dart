import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/syllabus/controller/syllabus_controller.dart';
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
  final String? division;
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
    this.onStatusChange, this.division,
  });

  @override
  Widget build(BuildContext context) {
    // final String label = _getButtonLabel(status);
    final bool showButton = _showButton(status);

    return Card(
      color: AppColors.bottomBarBackColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(
                child: Column(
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
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  showButton
                    ?  InkWell(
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
                      )
                       : 28.height,
                    15.height,
                    _buildInfoRow('Course ', course ?? '--'),
                    5.height,
                    _buildInfoRow('Class / Division ', "${className ?? '--'} / ${division ?? '--'}"),
                    5.height,
                    _buildInfoRow('Subject ', subject ?? '--'),
                  ],
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value,
      {double? maxWidth, Color? textColor}) {
    final controller = Get.find<SyllabusController>();
    final key = GlobalKey();
    final LayerLink localLink = LayerLink();

    return GetBuilder<SyllabusController>(
      id: controller.syllabusTooltipKey,
      builder: (_) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            if (controller.activeTooltipValue != null) {
              controller.hidetooltip();
            }
          },
          child: Container(
            width: maxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyle.smallNormalText
                      .copyWith(color: AppColors.white.withValues(alpha:0.7)),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                LayoutBuilder(builder: (context, constraints) {
                  final textPainter = TextPainter(
                    text: TextSpan(
                      text: value,
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: textColor ?? AppColors.white,
                      ),
                    ),
                    maxLines: 1,
                    textDirection: TextDirection.ltr,
                  );

                  textPainter.layout(maxWidth: constraints.maxWidth);

                  final isOverflowing = textPainter.didExceedMaxLines;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CompositedTransformTarget(
                        link: localLink,
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            if (isOverflowing) {
                              final RenderBox box = key.currentContext!
                                  .findRenderObject() as RenderBox;
                              final Offset position =
                                  box.localToGlobal(Offset.zero);

                              controller.toggleTooltip(
                                context: context,
                                value: value,
                                maxWidth: constraints.maxWidth,
                                layerLink: localLink,
                              );
                            }
                          },
                          child: Container(
                            key: key,
                            width: maxWidth,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              value,
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: textColor ?? AppColors.white,
                              ),
                              overflow: isOverflowing
                                  ? TextOverflow.ellipsis
                                  : TextOverflow.visible,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                      if (isOverflowing &&
                          controller.activeTooltipValue == value)
                        Positioned(
                          top: 21,
                          left: 0,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: maxWidth ??
                                  MediaQuery.of(Get.context!).size.width * 0.8,
                            ),
                            child: Material(
                              color: AppColors.textGreyColor.withValues(alpha:0.7),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 7),
                                decoration: const BoxDecoration(
                                  color: AppColors.backgroundColor,
                                ),
                                child: Text(
                                  value,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 13,
                                  ),
                                  softWrap: true,
                                  maxLines: 10,
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        );
      },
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
