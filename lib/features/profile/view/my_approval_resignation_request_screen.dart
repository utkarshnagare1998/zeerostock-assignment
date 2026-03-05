import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/profile/view/resignation_workflow_screen.dart';
import 'package:office_book_app/utils/widgets/backgourn_image_widget.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import 'resignation_request_details_screen.dart';

class MyApprovalResignationRequestScreen extends StatelessWidget {
  const MyApprovalResignationRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ResignationController());
    controller.getMyApprovalResignationRequests();

    final Map<String, bool> expandedStates = {};

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                170.height,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: RefreshIndicator.adaptive(
                      color: AppColors.parentBgColor,
                      backgroundColor: AppColors.cardBackgroundColor,
                      onRefresh: () async {
                        await controller.getMyApprovalResignationRequests();
                      },
                      child: GetBuilder<ResignationController>(
                        id: 'approval_list',
                        builder: (ctrl) {
                          if (ctrl.isLoadingApprovals) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.parentBgColor,
                              ),
                            );
                          }
                          if (ctrl.approvalRequests.isEmpty) {
                            return LayoutBuilder(
                              builder: (context, constraints) {
                                return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                                  child: Container(
                                    constraints: BoxConstraints(
                                      minHeight: constraints.maxHeight,
                                    ),
                                    child: const Center(
                                      child: DataNotFoundButtonWidget(
                                        title: "No approval requests found",
                                        des: '',
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }
                          return ListView.builder(
                            itemCount: ctrl.approvalRequests.length,
                            itemBuilder: (context, index) {
                              final item = ctrl.approvalRequests[index];
                              final status = item.status.trim().toLowerCase();
                              final showActions = status == 'approved';

                              final idKey = 'id_$index';
                              final reasonKey = 'reason_$index';

                              return InkWell(
                         
                    onTap: () async {
                                        if (item.id != null) {
                        await controller.fetchProfileUserData();
                                          if (context.mounted) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ResignationWorkflowScreen(
                                resignationRequestId: item.id!,
                                                  user: item.user,
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      },
                          
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBackgroundColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "${item.user.firstName} ${item.user.lastName}",
                                style: AppTextStyle.largeHeader.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                  color: _getStatusColor(item.status)
                                                      .withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                              border: Border.all(
                                    color: _getStatusColor(item.status),
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              _getStatusText(item.status),
                                        style: AppTextStyle.mediumNormalText
                                                  .copyWith(
                                    color: _getStatusColor(item.status),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      16.height,
                                      Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: _buildInfoColumn(
                                              "Resignation Date:",
                                              _formatDate(item.resignationDate),
                                            ),
                                          ),
                                          12.width,
                                          Expanded(
                                            child: _buildInfoColumn(
                                              "Last Working Date:",
                                              _formatDate(item.lastWorkingDate),
                                            ),
                                          ),
                                        ],
                                      ),

                                      12.height,

                                      Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: _buildExpandableInfoColumn(
                                              "Resignation:",
                                              item.resignationReason,
                                              reasonKey,
                                              expandedStates,
                                              controller,
                                            ),
                                          ),
                                          12.width,
                                          Expanded(
                                child: item.additionalComments != null &&
                                                    item.additionalComments!
                                                        .trim()
                                                        .isNotEmpty &&
                                        item.additionalComments!.toLowerCase() !=
                                                        'null'
                                                ? _buildExpandableInfoColumn(
                                                    "Additional Comments:",
                                                    item.additionalComments!,
                                                    idKey,
                                                    expandedStates,
                                                    controller,
                                                  )
                                                : const SizedBox.shrink(),
                                          ),
                                        ],
                                      ),

                                      if (showActions) ...[
                                        16.height,
                                        const Divider(
                                          color: AppColors.divideColor,
                                          height: 1,
                                        ),
                                        12.height,
                                        Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            _buildActionButton(
                                              Icons.remove_red_eye_outlined,
                                              "View",
                                              () async {
                                                await controller
                                                    .viewResignationLetter(
                                                  context,
                                                  item.id,
                                                );
                                              },
                                              isEnabled: true,
                                              buttonColor:
                                                  AppColors.parentBgColor,
                                              showIcon: false,
                                            ),
                                            12.width,
                                            _buildActionButton(
                                              Icons.download_rounded,
                                              "Download",
                                              () async {
                                                await controller
                                                    .downloadResignationLetter(
                                                  item.id,
                                                );
                                              },
                                              isEnabled: true,
                                              buttonColor: AppColors.greenColor,
                                              showIcon: false,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  InkWell(
                    onTap: () =>
                        LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
                    child: const Icon(Icons.arrow_back, color: Colors.black),
                  ),
                  16.width,
                  Text(
                    "My Approval Requests",
                    style: AppTextStyle.largeHeader.copyWith(
                      color: AppColors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        4.height,
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildExpandableInfoColumn(
    String label,
    String value,
    String key,
    Map<String, bool> expandedStates,
    ResignationController controller,
  ) {
    return GetBuilder<ResignationController>(
      id: key,
      builder: (ctrl) {
        final isExpanded = expandedStates[key] ?? false;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
            4.height,
            GestureDetector(
              onTap: () {
                expandedStates[key] = !isExpanded;
                controller.update([key]);
              },
              child: Text(
                value,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: isExpanded ? null : 2,
                overflow:
                    isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    bool isEnabled = true,
    Color buttonColor = AppColors.greenColor,
    bool showIcon = true,
  }) {
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: GestureDetector(
          onTap: isEnabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showIcon) ...[
                  Icon(
                    icon,
                    color: isEnabled
                        ? AppColors.parentBgColor
                        : Colors.grey.withOpacity(0.5),
                    size: 18,
                  ),
                  6.width,
                ],
                Text(
                  label,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: isEnabled
                        ? AppColors.whiteColor
                        : Colors.grey.withOpacity(0.5),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return const Color(0xfffacc15);
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'revoked':
        return const Color(0xfff1c40f);
      default:
        return Colors.white;
    }
  }

  String _getStatusText(String status) {
    final cleanStatus = status.trim();
    if (cleanStatus.isEmpty) return 'Pending';
    return cleanStatus.substring(0, 1).toUpperCase() +
        cleanStatus.substring(1).toLowerCase();
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
