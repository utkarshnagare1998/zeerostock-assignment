import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/profile/controller/resignation_controller.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class ResignationRequestsList extends StatelessWidget {
  const ResignationRequestsList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ResignationController>();
    controller.getResignationRequests();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Resignation Requests",
                    style: AppTextStyle.largeHeader.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  4.height,
                  GetBuilder<ResignationController>(
                    id: 'resignation_list',
                    builder: (ctrl) => Text(
                      "${ctrl.resignationRequests.length} Total Requests",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
                        Expanded(
                child: GetBuilder<ResignationController>(
                  id: 'resignation_list',
                  builder: (ctrl) {
                    if (ctrl.isLoadingRequests) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (ctrl.resignationRequests.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined,
                                size: 64, color: Colors.grey.shade700),
                            16.height,
                            Text(
                              "No resignation requests found",
                              style: AppTextStyle.mediumNormalText
                                  .copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: ctrl.resignationRequests.length,
                      itemBuilder: (context, index) {
                        final item = ctrl.resignationRequests[index];
                        final status = item.status.trim().toLowerCase();
          
                        final isPending = status == 'pending';
                        final isApproved = status == 'approved';
                        final isRejected = status == 'rejected';
                        final isRevoked = status == 'revoked';
          
                        final showRevoke =
                            (isPending || isApproved) && item.allowedRevoke;
                        final showViewDownload = isApproved;
                        final anyActionVisible =
                            showViewDownload || showRevoke;
          
                        Color statusColor;
                        if (isApproved) {
                          statusColor = Colors.green;
                        } else if (isRejected) {
                          statusColor = Colors.red;
                        } else if (isPending) {
                          statusColor = AppColors.yellowColor;
                        } else if (isRevoked) {
                          statusColor = const Color(0xfff07f43);
                        } else {
                          statusColor = Colors.grey;
                        }
          
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: statusColor.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.end,
                                  children: [
                                   
                                    Container(
                                       padding: const EdgeInsets.all(6),
                                       decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12)
                                ),
                                      child: Text(
                                        item.status.toUpperCase(),
                                        style: AppTextStyle.mediumNormalText
                                            .copyWith(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                                        Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.event_note,
                                            "Resignation Date",
                                            DateFormat('yyyy/MM/dd')
                                                .format(item.resignationDate),
                                          ),
                                        ),
                                        12.width,
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.calendar_today_outlined,
                                            "Last Working Date",
                                            DateFormat('yyyy/MM/dd')
                                                .format(item.lastWorkingDate),
                                          ),
                                        ),
                                      ],
                                    ),
                                    16.height,
                                              Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.description_outlined,
                                            "Reason",
                                            item.resignationReason,
                                            maxLines: 2,
                                          ),
                                        ),
                                        12.width,
                                        Expanded(
                                          child: _buildInfoRow(
                                            Icons.timer_outlined,
                                            "Notice Period",
                                            "${item.noticePeriodDays} Days",
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                                                            if (anyActionVisible)
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: AppColors.divideColor
                                            .withOpacity(0.3),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (showViewDownload) ...[
                                        _buildActionButton(
                                          Icons.remove_red_eye_outlined,
                                          "View",
                                          () => controller.viewResignationLetter(
                                              context, item.id),
                                        ),
                                        12.width,
                                        _buildActionButton(
                                          Icons.download_rounded,
                                          "Download",
                                          () => controller
                                              .downloadResignationLetter(
                                                  item.id),
                                        ),
                                      ],
                                      if (showRevoke) ...[
                                        if (showViewDownload) 12.width,
                                        
                                         _buildActionButton(
                                          Icons.update,
                                          "Revoke",
                                          () => controller
                                                .showRevokeConfirmationDialog(
                                                    context, item),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.redColorDark, size: 18),
        8.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
              2.height,
              Text(
                value,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildActionSection(
    BuildContext context,
    ResignationController controller,
    item,
    bool showViewDownload,
    bool showRevoke,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor.withOpacity(0.3),
        borderRadius:
            const BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (showViewDownload) ...[
            _buildActionButton(
              Icons.remove_red_eye_outlined,
              "View",
              () => controller.viewResignationLetter(context, item.id),
            ),
            12.width,
            _buildActionButton(
              Icons.download_rounded,
              "Download",
              () => controller.downloadResignationLetter(item.id),
            ),
          ],
          if (showRevoke) ...[
            12.width,
            ElevatedButton(
              onPressed: () => controller
                  .showRevokeConfirmationDialog(context, item),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    AppColors.redColorDark.withOpacity(0.1),
                side: const BorderSide(
                    color: AppColors.redColorDark),
                elevation: 0,
              ),
              child: Text(
                'Revoke',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.redColorDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.divideColor),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.parentBgColor),
            6.width,
            Text(
              label,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.parentBgColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  
}
