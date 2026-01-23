import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/profile/view/resignation_workflow_screen.dart';
import 'resignation_request_details_screen.dart';

class MyApprovalResignationRequestScreen extends StatelessWidget {
  const MyApprovalResignationRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ResignationController());
    controller.getMyApprovalResignationRequests();

    final RxMap<String, bool> expandedStates = <String, bool>{}.obs;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () =>
              LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
        ),
        title: Text(
          "My Approval Requests",
          style: AppTextStyle.largeHeader.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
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
                          child: Center(
                            child: Text(
                              "No approval requests found",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: Colors.grey,
                              ),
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

                  return GetBuilder<ResignationController>(
                      id: 'approval_list',
                      builder: (controller) {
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
                                    Spacer(),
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
                                      ),
                                    ),
                                    Spacer(),
                                    if (item.additionalComments != null &&
                                        item.additionalComments!
                                            .trim()
                                            .isNotEmpty &&
                                        item.additionalComments!
                                                .toLowerCase() !=
                                            'null') ...[
                                      Expanded(
                                        child: _buildExpandableInfoColumn(
                                          "Additional Comments:",
                                          item.additionalComments!,
                                          idKey,
                                          expandedStates,
                                        ),
                                      ),
                                    ]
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
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      });
                },
              );
            },
          ),
        ),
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
    RxMap<String, bool> expandedStates,
  ) {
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
          },
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            maxLines: isExpanded ? null : 1,
            overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback? onTap, {
    bool isEnabled = true,
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(6),
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.5,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.parentBgColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isEnabled
                  ? AppColors.parentBgColor
                  : AppColors.divideColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isEnabled
                    ? AppColors.parentBgColor
                    : Colors.grey.withOpacity(0.5),
                size: 18,
              ),
              8.width,
              Text(
                label,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: isEnabled
                      ? AppColors.parentBgColor
                      : Colors.grey.withOpacity(0.5),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.trim().toLowerCase()) {
      case 'pending':
        return Color(0xfffacc15);
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
        case 'revoked':
        return Color(0xfff1c40f);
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
