// assignment_detail_screen.dart (Simplified)
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/assignment_controller.dart';
import '../model/assignment_model.dart';

class AssignmentDetailScreen extends StatefulWidget {
  final Assignment assignment;

  const AssignmentDetailScreen({super.key, required this.assignment});

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  Assignment get assignment => widget.assignment;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<AssignmentController>().initializeForAssignment(assignment);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AssignmentController>();

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding:  EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom,
        ),
        child: Stack(
          children: [
            const Column(
              children: [
                BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
              child: Column(
                children: [
                  HcNormalAppbarWidget(title: 'Assignment Details'),
                  20.height,
                  Expanded(
                    child: GetBuilder<AssignmentController>(
                      id: controller.assignmentDetailUiChangeKey,
                      builder: (controller) => SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildAssignmentInfo(),
                            15.height,
                            if (assignment.assignmentLinks?.isNotEmpty == true)
                              _buildAttachments(controller),
                            if (!controller.isAlreadySubmitted) ...[
                              15.height,
                              _buildSubmissionForm(controller),
                            ],
                            20.height,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignmentInfo() {
    return _buildCard(
      title: "Assignment Information",
      children: [
        _buildInfoRow("Title", assignment.title ?? "-"),
        _buildInfoRow("Description", assignment.description ?? "-"),
        _buildInfoRow("Type", assignment.assignmentType ?? "-"),
        _buildInfoRow(
          "Due Date",
          assignment.dueDate != null
              ? DateTimeConversion.formatDateTime(assignment.dueDate!)
              : "-",
         ),
        _buildInfoRow(
          "Status",
          Get.find<AssignmentController>().getStatusText(
            (assignment.assignmentSubmissions != null &&
                    assignment.assignmentSubmissions!.isNotEmpty)
                ? assignment.assignmentSubmissions!.first.status
                : null,
          ),
        ),
        if ((assignment.assignmentSubmissions?.isNotEmpty ?? false) &&
            (assignment.assignmentSubmissions?.first.score != null &&
                assignment.assignmentSubmissions!.first.score!
                    .trim()
                    .isNotEmpty))
          _buildInfoRow(
            "Score",
            (() {
              final score =
                  assignment.assignmentSubmissions!.first.score!.trim();
              final isGrade = RegExp(r'^[A-Da-d][+-]?$')
                  .hasMatch(score);
              return isGrade
                  ? score 
                  : "$score / ${assignment.totalMarks ?? '-'}"; // Numeric with totalMarks
            })(),
          ),
        if ((assignment.assignmentSubmissions?.isNotEmpty ?? false) &&
            assignment.assignmentSubmissions?.first.feedback != null &&
            assignment.assignmentSubmissions?.first.feedback != '')
          _buildInfoRow(
            "Feedback",
            "${assignment.assignmentSubmissions?.first.feedback}",
          ),
      ],
    );
  }

  Widget _buildAttachments(AssignmentController controller) {
    return _buildCard(
      title: "Assignment Attachments",
      children: assignment.assignmentLinks!
          .map((link) => _buildAttachmentItem(link, controller))
          .toList(),
    );
  }

  Widget _buildSubmissionForm(AssignmentController controller) {
    return _buildCard(
      title: "Submit Assignment",
      children: [
        // Notes Field
       RichText(
  text: TextSpan(
    text: "Notes ",
    style: _labelStyle(), 
    children: [
      TextSpan(
        text: "*",
        style: _labelStyle().copyWith(color: Colors.red),
      ),
    ],
  ),
),

        8.height,
        CustomTextField(
          controller: controller.notesController,
          hintText: "Enter your notes here...",
          maxLines: 4,
          enabled:
              !controller.isAlreadySubmitted, // ← Now this will work properly
          onChanged: (_) =>
              controller.update([controller.assignmentDetailUiChangeKey]),
        ),

        15.height,

        // File Upload Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Upload Documents (Optional)", style: _labelStyle()),
            _buildAddFileButton(controller),
          ],
        ),
        10.height,

        // Uploaded Files
        ...controller.uploadedFiles
            .map((file) => _buildUploadedFile(file, controller)),

        // Upload Progress
        if (controller.isUploading) _buildUploadProgress(controller),
        20.height,

        // Submit Button
        _buildSubmitButton(controller),
      ],
    );
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.backgroundColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _titleStyle()),
          12.height,
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text("$label:", style: _greyTextStyle()),
          ),
          Expanded(child: Text(value, style: _whiteTextStyle())),
        ],
      ),
    );
  }

  Widget _buildAttachmentItem(
      AssignmentLink link, AssignmentController controller) {
    final iconData = _getAttachmentIcon(link.type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => controller.openLink(link.link),
        child: Row(
          children: [
            Icon(iconData.icon, color: iconData.color, size: 20),
            10.width,
            Expanded(
              child: Text(
                link.title?.isNotEmpty == true
                    ? link.title!
                    : "Attachment ${link.orderSequence ?? ''}",
                style: _whiteTextStyle().copyWith(
                  color: AppColors.parentBgColor,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddFileButton(AssignmentController controller) {
  final submissions = controller.currentAssignment?.assignmentSubmissions;
  final isSubmitted = submissions != null && submissions.isNotEmpty &&
  submissions.first.status == 'S';

    return InkWell(
      onTap: isSubmitted ? null : controller.pickAndUploadFile,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSubmitted ? AppColors.textGreyColor : AppColors.parentBgColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: AppColors.white.withValues(alpha:isSubmitted ? 0.5 : 1), size: 16),
            4.width,
            Text(
              "Add File",
              style: _whiteTextStyle().copyWith(
                fontSize: 12,
                color: AppColors.white.withValues(alpha:isSubmitted ? 0.5 : 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedFile(
      UploadedFile file, AssignmentController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.parentBgColor),
      ),
      child: Row(
        children: [
          Icon(_getFileIcon(file.type),
              color: AppColors.parentBgColor, size: 20),
          10.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(file.name, style: _whiteTextStyle()),
                Text("${(file.size / 1024).toStringAsFixed(1)} KB",
                    style: _greyTextStyle().copyWith(fontSize: 12)),
              ],
            ),
          ),
          InkWell(
            onTap: () => controller.removeUploadedFile(file),
            child: const Icon(Icons.delete, color: Colors.red, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadProgress(AssignmentController controller) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: controller.uploadProgress,
          backgroundColor: AppColors.textGreyColor,
          valueColor:
              const AlwaysStoppedAnimation<Color>(AppColors.parentBgColor),
        ),
        5.height,
        Text(
          "Uploading... ${(controller.uploadProgress * 100).toInt()}%",
          style: _whiteTextStyle().copyWith(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(AssignmentController controller) {
    // Check if any submission has status == 'S'
   final submissions = controller.currentAssignment?.assignmentSubmissions;
    final isSubmitted = submissions != null &&
        submissions.isNotEmpty &&
        submissions.first.status == 'S';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isSubmitted)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              "Assignment already submitted.",
              style: _whiteTextStyle().copyWith(
                color: Colors.greenAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: !isSubmitted && controller.canSubmit
                ? controller.submitAssignment
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: !isSubmitted && controller.canSubmit
                  ? AppColors.parentBgColor
                  : AppColors.textGreyColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: controller.isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    "Submit Assignment",
                    style: _whiteTextStyle().copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  // Helper Methods
  TextStyle _titleStyle() => AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      );

  TextStyle _labelStyle() => AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.white,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      );

  TextStyle _whiteTextStyle() => AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.white,
        fontSize: 14,
      );

  TextStyle _greyTextStyle() => AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.textGreyColor,
        fontSize: 14,
      );

  ({IconData icon, Color color}) _getAttachmentIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'video':
        return (icon: Icons.video_file, color: Colors.red);
      case 'image':
        return (icon: Icons.image, color: Colors.green);
      case 'document':
        return (icon: Icons.description, color: Colors.blue);
      default:
        return (icon: Icons.link, color: AppColors.parentBgColor);
    }
  }

  IconData _getFileIcon(String type) {
    if (type.startsWith('image/')) return Icons.image;
    if (type.startsWith('video/')) return Icons.video_file;
    if (type.contains('pdf')) return Icons.picture_as_pdf;
    if (type.contains('doc')) return Icons.description;
    return Icons.attach_file;
  }
}
