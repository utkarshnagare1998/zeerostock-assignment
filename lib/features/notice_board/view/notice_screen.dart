// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/features/notice_board/widget/search_widget.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_images.dart';
import '../../../../utils/widgets/backgourn_image_widget.dart';
import '../../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../../utils/widgets/custom_drawer_widget.dart';
import '../../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../../utils/widgets/footer_widget.dart';
import '../../../../utils/widgets/user_header_widget.dart';
import '../../../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../controller/notice_controller.dart';
import '../model/notice_model.dart';
import '../widget/notice_card_widget.dart';

class NoticeScreen extends StatelessWidget with BackNavigationHandler {
  const NoticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final controller = Get.find<NoticeController>();
    final bottomController = Get.find<BottomNavBarController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.noticeList.isEmpty) {
        controller.getAllNotices();
      }
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop && await handleBackPress(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        drawer: const CustomDrawer(),
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20, top: 5),
                    child: Column(
                      children: [
                        SearchTextField(
                          controller: controller.searchController,
                          hintText: 'Search notices...',
                          onChanged: controller.onSearchChanged,
                          // onClear: controller.clearSearch,
                        ),
                        12.height,
                        _buildFilterSection(controller),
                        Expanded(child: _buildNoticeList(controller)),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20, bottom: 20),
                  child: FooterWidget(getStart: false, isLast: true),
                ),
              ],
            ),
            _buildHeader(scaffoldKey, controller, bottomController),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(GlobalKey<ScaffoldState> scaffoldKey,
      NoticeController controller, BottomNavBarController bottomController) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserHeaderWidget(scaffoldKey: scaffoldKey),
          20.height,
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Notices',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              // GetBuilder<NoticeController>(
              //   id: NoticeController.createButtonId,
              //   builder: (_) {
              //     final canCreate = bottomController.hasPermissionAction('NT', 'create');
              //     return PrimaryElevatedButton(
              //       label: "Create Notice",
              //       onPressed: canCreate ? () => _navigateToCreate() : null,
              //       buttonColor: canCreate
              //           ? AppColors.backgroundColor
              //           : AppColors.textGreyColor.withOpacity(0.5),
              //       fontSize: 16,
              //       borderRadius: 20,
              //     );
              //   },
              // ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(NoticeController controller) {
    return GetBuilder<NoticeController>(
      id: NoticeController.filterId,
      builder: (_) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            _buildFilterChip('All', 'all', controller),
            8.width,
            _buildFilterChip('Active', 'active', controller),
            8.width,
            // _buildFilterChip('Expired', 'expired', controller),
            const Spacer(),
            // IconButton(
            //   onPressed: () => _showSortOptions(controller),
            //   icon: const Icon(Icons.sort,
            //       color: AppColors.parentBgColor, size: 20),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
      String label, String value, NoticeController controller) {
    final isSelected = controller.selectedFilter == value;
    return GestureDetector(
      onTap: () => controller.setFilter(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.parentBgColor
              : AppColors.parentBgColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.parentBgColor.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.white : AppColors.parentBgColor,
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeList(NoticeController controller) {
    return GetBuilder<NoticeController>(
      id: NoticeController.noticeListId,
      builder: (_) {
        if (controller.isLoading && controller.noticeList.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.parentBgColor),
          );
        }

        if (controller.hasError) {
          return _buildErrorWidget(controller);
        }

        final notices = controller.noticeList;
        if (notices.isEmpty) {
          return const SingleChildScrollView(
            child: DataNotFoundButtonWidget(
              title: "No notices found",
              buttonActive: false,
            ),
          );
        }

        return RefreshIndicator.adaptive(
          color: AppColors.parentBgColor,
          backgroundColor: AppColors.cardBackgroundColor,
          onRefresh: controller.refreshData,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: notices.length + (controller.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == notices.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(
                        color: AppColors.parentBgColor),
                  ),
                );
              }

              final notice = notices[index];
              return Container(
                key: ValueKey('notice_${notice.noticeId}_$index'),
                // margin: const EdgeInsets.only(bottom: 6),
                child: NoticeCardWidget(
                  title: notice.title,
                  message: notice.message,
                  validTill: notice.validTill,
                  status: notice.status,
                  createdAt: notice.createdAt,
                  attachmentTypes:
                      notice.attachments.map((a) => a.attachmentType).toList(),
                  onTap: () => _showNoticeDetails(context, notice, controller),
                  onAttachmentTap: () =>
                      _showAttachments(context, notice, controller),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildErrorWidget(NoticeController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline,
              size: 48, color: Colors.red.withOpacity(0.6)),
          16.height,
          Text(
            controller.errorMessage,
            style: AppTextStyle.mediumNormalText
                .copyWith(fontSize: 16, color: AppColors.textGreyColor),
            textAlign: TextAlign.center,
          ),
          20.height,
          PrimaryElevatedButton(
            label: "Retry",
            onPressed: controller.getAllNotices,
            buttonColor: AppColors.parentBgColor,
            fontSize: 14,
            borderRadius: 8,
          ),
        ],
      ),
    );
  }

  void _showNoticeDetails(
      BuildContext context, Notice notice, NoticeController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.textGreyColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: _buildNoticeDetailsContent(notice, controller),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeDetailsContent(
      Notice notice, NoticeController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                notice.title,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
            ),
            // 8.width,
            // Container(
            //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            //   decoration: BoxDecoration(
            //     color:
            //         controller.getStatusColor(notice.status).withOpacity(0.1),
            //     borderRadius: BorderRadius.circular(12),
            //   ),
            //   child: Text(
            //     notice.status,
            //     style: AppTextStyle.mediumNormalText.copyWith(
            //       fontSize: 12,
            //       fontWeight: FontWeight.w600,
            //       color: controller.getStatusColor(notice.status),
            //     ),
            //   ),
            // ),
          ],
        ),
        20.height,

        // Message
        Text(
          'Message',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        8.height,
        Text(
          notice.message,
          style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 14,
            color: AppColors.textGreyColor,
            height: 1.5,
          ),
        ),
        20.height,

        // Dates
        _buildDetailRow(
            'Created', DateTimeConversion.formatDateString(notice.createdAt)),
        8.height,
        _buildDetailRow('Valid Till',
            DateTimeConversion.formatDateString(notice.validTill)),

        // Attachments
        // if (notice.attachments.isNotEmpty) ...[
        //   20.height,
        //   Text(
        //     'Attachments',
        //     style: AppTextStyle.mediumNormalText.copyWith(
        //       fontSize: 16,
        //       fontWeight: FontWeight.w600,
        //       color: AppColors.white,
        //     ),
        //   ),
        //   8.height,
        //   ...notice.attachments.map((a) => _buildAttachmentTile(a, controller)),
        // ],

        // // Targets
        // if (notice.noticeTargets.isNotEmpty) ...[
        //   20.height,
        //   Text(
        //     'Targeted To',
        //     style: AppTextStyle.mediumNormalText.copyWith(
        //       fontSize: 16,
        //       fontWeight: FontWeight.w600,
        //       color: AppColors.white,
        //     ),
        //   ),
        //   8.height,
        //   ...notice.noticeTargets.map(
        //       (t) => _buildDetailRow(t.targetType ?? 'Target', t.targetId)),
        // ],
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText
                  .copyWith(fontSize: 14, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentTile(
      Attachment attachment, NoticeController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.parentBgColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.parentBgColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(
            controller.getAttachmentIcon(attachment.attachmentType),
            color: AppColors.parentBgColor,
            size: 20,
          ),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.attachmentType,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                ),
                if (attachment.attachmentLink != null) ...[
                  4.height,
                  Text(
                    attachment.attachmentLink!,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 12,
                      color: AppColors.textGreyColor.withOpacity(0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () => _handleAttachmentAction(attachment, controller),
            icon: const Icon(Icons.download,
                color: AppColors.parentBgColor, size: 20),
          ),
        ],
      ),
    );
  }

  void _showAttachments(
      BuildContext context, Notice notice, NoticeController controller) {
    if (notice.attachments.isEmpty) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attachments',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
            16.height,
            ...notice.attachments.map(
              (attachment) => ListTile(
                leading: Icon(
                  controller.getAttachmentIcon(attachment.attachmentType),
                  color: AppColors.parentBgColor,
                ),
                title: Text(
                  attachment.attachmentType,
                  style: AppTextStyle.mediumNormalText
                      .copyWith(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                trailing:
                    const Icon(Icons.download, color: AppColors.parentBgColor),
                onTap: () {
                  _handleAttachmentAction(attachment, controller);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortOptions(NoticeController controller) {
    // Implement sort options
  }

  void _handleAttachmentAction(
      Attachment attachment, NoticeController noticeController) {
    if (attachment.attachmentLink != null) {
      noticeController.viewNoticeDocument(attachment.attachmentLink!);
    } else {
      ToastServices.error("Error", "No document link available");
    }
  }
}
