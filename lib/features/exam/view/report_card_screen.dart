import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/exam/controller/exam_controller.dart';
import 'package:office_book_app/features/exam/model/get_all_results_model.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'package:office_book_app/utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/constants/app_colors.dart';
import '../model/get_subject_with_class_model.dart';

class ReportCardScreen extends StatelessWidget {
  const ReportCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ExamController>(
      init: ExamController(),
      id: ExamController.reportCardKey,
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Stack(
            children: [
              const BackgroundImageWidget(
                imagePath: AppImages.dashboardScreenBgImage,
                mobileHeightFactor: 0.3,
                webHeight: 0.3,
              ),
              Column(
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 10, left: 10),
                    child: HcNormalAppbarWidget(
                      title: 'Report Card',
                      textColor: Colors.white,
                    ),
                  ),
                  
                  20.height,
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 130),
                      child: controller.isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.parentBgColor),
                            )
                          : controller.allResults == null ||
                                  controller.allResults!.isEmpty
                              ? const Center(
                                  child: DataNotFoundButtonWidget(
                                    title: 'No exam result found',
                                    buttonActive: false,
                                    des: '',
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: controller.refreshData,
                                  child: SingleChildScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ...controller.allResults!.map((result) {
                                          final key =
                                            "${result.classId}_${result.examType}".toLowerCase();
                                          final isExpanded =
                                              controller.expandedCards[key] ??
                                                  false;
                                          return _buildExamGroup(
                                            controller,
                                            result,
                                            isExpanded,
                                          );
                                        }).toList(),
                                      ],
                                    ),
                                  ),
                                ),
                    ),
                  )
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExamGroup(
    ExamController controller,
    GetAllResultsModel result,
    bool isExpanded,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Class : ${result.className}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () =>
                    controller.toggleCard(result.classId, result.examType),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          controller.formatExamType(result.examType),
                          style:  AppTextStyle.largeHeader.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                       
                         
                          InkWell(
                            onTap: () => controller.downloadExamResult(result.examType),
                            child: const Padding(
                              padding: EdgeInsets.all(4.0),
                              child: Icon(
                                Icons.download_outlined,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ),
                          ),
                          12.width,
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.white70,
                            size: 24,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (isExpanded) ...[
                const Divider(color: Colors.white10, height: 1),
                _buildExpandedContent(controller, result),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedContent(
    ExamController controller,
    GetAllResultsModel result,
  ) {
    final key = "${result.classId}_${result.examType}".toLowerCase();
    final subjectResults =
        controller.subjectResults[key]?.subjectResults ?? [];
    final isLoadingSubjects =
        controller.loadingSubjects[key] ?? false;

    if (isLoadingSubjects) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.parentBgColor),
        ),
      );
    }

    if (subjectResults.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No subject details found',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textGreyColor,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...subjectResults.asMap().entries.map((entry) {
            final index = entry.key;
            final subject = entry.value;
            return _buildSubjectCard(index + 1, subject);
          }).toList(),
          16.height,
          _buildSummaryRow(
            'Total Subjects',
            result.totalSubjects.toString(),
          ),
          _buildSummaryRow(
            'Total Marks',
            '${result.obtainedMarks} / ${result.totalMarks}',
          ),
          _buildSummaryRow(
            'Overall Percentage',
            '${result.percentage.toStringAsFixed(2)}%',
          ),
          if (result.grade != null)
            _buildSummaryRow(
              'Overall Grade',
              result.grade!,
            ),
        ],
      ),
    );
  }

  Widget _buildSubjectCard(int serialNo,   SubjectResult subject) {
    final examDetails = subject.examDetails;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white10,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$serialNo. ${examDetails.subject.name.trim().replaceAll(RegExp(r'\s+'), ' ')}',
                style: AppTextStyle.largeHeader.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  border: Border.all(color:  _getResultColor(subject.status),)
                ),
                child: Text(
                  subject.status.toString().split('.').last.toUpperCase(),
                  style:  AppTextStyle.largeHeader.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:  _getResultColor(subject.status),
                  ),
                ),
              ),
            ],
          ),
          12.height,
        
          _buildDetailRow(
            'Obtained Marks',
            '${subject.obtainedMarks}',
          ),
          _buildDetailRow(
            'Total Marks',
            '${subject.totalMarks}',
          ),
          _buildDetailRow(
            'Percentage',
            '${subject.percentage}%',
          ),
          if (subject.grade != null)
            _buildDetailRow(
              'Grade',
              subject.grade!,
            ),
          
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            '$label:',
            style: AppTextStyle.hintStyle.copyWith(
              fontSize: 13,
              color: AppColors.textGreyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTextStyle.hintStyle.copyWith(
              fontSize: 13,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyle.hintStyle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Text(
            value,
            style:AppTextStyle.hintStyle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.parentBgColor,
            ),
          ),
        ],
      ),
    );
  }

  Color _getResultColor(dynamic status) {
    final statusStr = status.toString().toLowerCase();
    if (statusStr.contains('pass')) {
      return AppColors.successToastBgColor1;
    } else if (statusStr.contains('fail')) {
      return AppColors.errorToastBgColor1;
    } else {
      return AppColors.warningToastBgColor;
    }
  }
}
