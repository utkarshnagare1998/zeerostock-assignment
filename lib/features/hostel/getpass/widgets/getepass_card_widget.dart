import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/themes/app_text_style.dart';
import '../controller/getpass_controller.dart';
import '../model/get_gatepass_approvals.dart';

class GatepassCardWidget extends StatelessWidget {
  final String? reason;
  final String? startDate;
  final String? returnDate;
  final String? returnedDate;
  final String? status;
  final int? fineAmount;
  final String? firstName;
  final String? lastName;
  final List<Approval>? approvals;
  final String? paidStatus;
  final VoidCallback? onPay;
  final VoidCallback? onDownload;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final String? gatepassId;
  final String? fineCancelReason;

  const GatepassCardWidget({
    super.key,
    this.reason,
    this.startDate,
    this.returnDate,
    this.returnedDate,
    this.status,
    this.fineAmount,
    this.firstName,
    this.lastName,
    this.approvals,
    this.paidStatus,
    this.onPay,
    this.onDownload,
    this.onEdit,
    this.onDelete,
    this.onTap,
    this.gatepassId,
    this.fineCancelReason,
  });

  @override
  Widget build(BuildContext context) {
    final GatepassController controller = Get.find<GatepassController>();
    final isFineCancelled = fineCancelReason != null && fineCancelReason!.toString().isNotEmpty;
    final statusText = isFineCancelled ? "FINE CANCELLED" : getStatusText().toUpperCase();
    final hasReturned = returnedDate != null;
    final hasFine = fineAmount != null && fineAmount! > 0;
    final isOverdue = _isOverdue();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate if the reason text overflows considering the status badge width
        final reasonSpan = TextSpan(
          text: reason ?? 'Gatepass Request',
          style: AppTextStyle.smallNormalText.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.white,
            fontSize: 18,
          ),
        );

        // Available width inside the header container (padding 16 on both sides)
        const double headerHPadding = 16.0;
        const double gapBetweenTextAndBadge = 16.0;
        const double statusIconWidth = 16.0;
        const double statusIconToTextGap = 6.0;
        const double statusBadgeHPadding = 16.0; // left + right inside badge

        final double headerContentMaxWidth =
            constraints.maxWidth - (headerHPadding * 2);

        // Measure status badge text width to approximate the badge width
        final statusPainter = TextPainter(
          maxLines: 1,
          textAlign: TextAlign.left,
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: statusText,
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        )..layout();

        final double statusBadgeWidth = statusBadgeHPadding * 2 +
            statusIconWidth +
            statusIconToTextGap +
            statusPainter.width;

        final double availableWidthForReason =
            (headerContentMaxWidth - gapBetweenTextAndBadge - statusBadgeWidth)
                .clamp(0, double.infinity);

        final reasonPainter = TextPainter(
          maxLines: 2,
          textAlign: TextAlign.left,
          textDirection: TextDirection.ltr,
          text: reasonSpan,
        )..layout(maxWidth: availableWidthForReason as double);

        final bool isOverflowing = reasonPainter.didExceedMaxLines;

        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.bottomBarBackColor,
                  AppColors.bottomBarBackColor.withValues(alpha:0.9),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.blackColor.withValues(alpha:0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
              border: Border.all(
                color: _getStatusBorderColor(statusText),
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                children: [
                  // Header Section with Status
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getStatusColor(statusText).withValues(alpha:0.1),
                          _getStatusColor(statusText).withValues(alpha:0.05),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: isOverflowing
                                        ? () => _showReasonPopup(context)
                                        : null,
                                    child: Text(
                                      reason ?? 'Gatepass Request',
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.white,
                                        fontSize: 18,
                                        // decoration: isOverflowing
                                        //     ? TextDecoration.underline
                                        //     : TextDecoration.none,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            16.width,
                            // Status Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: _getStatusColor(statusText),
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: _getStatusColor(statusText)
                                        .withValues(alpha:0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                              
                                  Text(
                                    statusText,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                      color: AppColors.whiteColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Main Content
                  Padding(
                    padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Dates Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha:0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha:0.1),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Start Date
                            _buildDateRow(
                              icon: Icons.flight_takeoff_rounded,
                              label: 'Start Date',
                              date: startDate,
                              iconColor: AppColors.blueColor,
                            ),

                            12.height,

                            // Return Date
                            _buildDateRow(
                              icon: Icons.flight_land_rounded,
                              label: 'Return Date',
                              date: returnDate,
                              iconColor: AppColors.orangeColor,
                            ),

                            // Returned Date (if available)
                            if (hasReturned) ...[
                              12.height,
                              _buildDateRow(
                                icon: Icons.check_circle_rounded,
                                label: 'Returned Date',
                                date: returnedDate,
                                iconColor: isOverdue
                                    ? AppColors.redColorDark
                                    : AppColors.greenColor,
                                isSpecial: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                      16.height,
                      // Bottom Info Section
                      Row(
                        children: [
                          // User Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (statusText == 'PENDING' ||
                                    statusText == 'Pending') ...[
                                  _buildApproversButton(context, controller),
                              ] else if (firstName != null || lastName != null) ...[
                                  Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.white.withValues(alpha:0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          radius: 12,
          backgroundColor: AppColors.parentBgColor,
                                          child: Text(
            (firstName?.isNotEmpty == true ? firstName![0] : 'U')
                                                .toUpperCase(),
                                            style: const TextStyle(
                                              color: AppColors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        8.width,

                                        Flexible(
                                          child: Text(
            '${firstName ?? ''} ${lastName ?? ''}'.trim(),
            style: AppTextStyle.smallNormalText.copyWith(
                                              color: AppColors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),

            //                             8.width,
            //                             GestureDetector(
            //                               onTap: () async {
            //                                 final gatepassId = _getGatepassId();
            // final GatepassController controller =
            //                                     Get.find<GatepassController>();

            // if (gatepassId != null && gatepassId.isNotEmpty) {
            //                                   showDialog(
            //                                     context: context,
            //                                     barrierDismissible: false,
            //                                     builder: (_) => const Center(
            //       child: CircularProgressIndicator(
            //         color: AppColors.parentBgColor,
            //                                       ),
            //                                     ),
            //                                   );

            //                                   try {
            //     final approvalsList = await controller
            //         .getGatepassApprovals(gatepassId, forceRefresh: true);

            //     if (context.mounted) Navigator.of(context).pop();

            //                                     if (context.mounted) {
            //       if (approvalsList != null && approvalsList.isNotEmpty) {
            //         _showApproversBottomSheet(context, approvalsList);
            //                                       } else {
            //                                         ToastServices.error(
            //                                           'Error',
            //                                           'No approvers found for this gatepass.',
            //                                         );
            //                                       }
            //                                     }
            //                                   } catch (e) {
            //     if (context.mounted) Navigator.of(context).pop();

            //                                     if (context.mounted) {
            //                                       ToastServices.error(
            //                                         'Error',
            //                                         'Failed to load approvers.',
            //                                       );
            //                                     }
            //                                   }
            //                                 }
            //                               },
            //                               child: Container(
            //                                 padding: const EdgeInsets.all(5),
            //                                 decoration: BoxDecoration(
            //   borderRadius: BorderRadius.circular(8),
            //                                   border: Border.all(
            //                                     color: AppColors.parentBgColor,
            //                                     width: 1,
            //                                   ),
            //                                 ),
            //                                 child: const Icon(
            //                                   Icons.groups_2_rounded,
            //                                   color: AppColors.parentBgColor,
            //                                   size: 16,
            //                                 ),
            //                               ),
            //                             ),
                                      ],
                                    ),
                                  ),
                                ],

                              
                             
                              ],
                            ),
                          ),
                          // Fine Amount (if any)
                          if (hasFine) ...[
                            16.width,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    (paidStatus?.toLowerCase() == 'paid'
                                            ? Colors.green
                                            : AppColors.redColorDark)
                                        .withValues(alpha:0.2),
                                    (paidStatus?.toLowerCase() == 'paid'
                                            ? Colors.green
                                            : AppColors.redColorDark)
                                        .withValues(alpha:0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: (paidStatus?.toLowerCase() == 'paid'
                                          ? Colors.green
                                          : AppColors.redColorDark)
                                      .withValues(alpha:0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(
                                    paidStatus?.toLowerCase() == 'paid'
                                        ? Icons.check_circle
                                        : Icons.warning_amber_rounded,
                                    color: paidStatus?.toLowerCase() == 'paid'
                                        ? Colors.green
                                        : AppColors.redColorDark,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    paidStatus?.toLowerCase() == 'paid'
                                        ? 'Paid'
                                        : 'Fine',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                      color: paidStatus?.toLowerCase() == 'paid'
                                          ? Colors.green
                                          : AppColors.redColorDark,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '₹$fineAmount',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                      color: paidStatus?.toLowerCase() == 'paid'
                                          ? Colors.green
                                          : AppColors.redColorDark,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ]
                        ],
                      ),
                      // Overdue Warning
                      if (isOverdue && !hasReturned) ...[
                        16.height,
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.redColorDark.withValues(alpha:0.15),
                                AppColors.redColorDark.withValues(alpha:0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.redColorDark.withValues(alpha:0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_rounded,
                                color: AppColors.redColorDark,
                                size: 20,
                              ),
                              12.width,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Overdue Alert!',
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: AppColors.redColorDark,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'This gatepass has exceeded its return date',
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: AppColors.redColorDark
                                            .withValues(alpha:0.8),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      16.height,
                      if (hasFine && !isFineCancelled)
                        SizedBox(
                          width: double.infinity,
                          child: paidStatus!.toLowerCase() == 'paid'
                              ? SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: onDownload ?? () {},
                                    icon: const Icon(Icons.download,
                                        size: 18, color: Colors.white),
                                    label: Text(
                                      'Download Receipt',
                                    style:
                                        AppTextStyle.mediumNormalText.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.parentBgColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                )
                              : ElevatedButton(
                                  onPressed: onPay,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.redColorDark,
                                    foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: Text(
                                    'Pay Now',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 14,
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                        ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildApproversButton(
      BuildContext context, GatepassController controller) {
    final statusText = getStatusText().toUpperCase();

    return statusText == 'PENDING' || statusText == 'Pending'
        ? Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // GestureDetector(
              //   onTap: () async {
              //     final gatepassId = _getGatepassId();

              //     if (gatepassId != null && gatepassId.isNotEmpty) {
              //       showDialog(
              //         context: context,
              //         barrierDismissible: false,
              //         builder: (BuildContext dialogContext) {
              //           return const Center(
              //             child:  CircularProgressIndicator(
              //               color: AppColors.parentBgColor,
              //             ),
              //           );
              //         },
              //       );

              //       try {
              //         final approvalsList = await controller
              //             .getGatepassApprovals(gatepassId, forceRefresh: true);

              //         if (context.mounted) {
              //           Navigator.of(context).pop();
              //         }

              //         if (context.mounted) {
              //           if (approvalsList != null && approvalsList.isNotEmpty) {
              //             _showApproversBottomSheet(context, approvalsList);
              //           } else {
              //             ToastServices.error(
              //               'Error',
              //               'No approvers found for this gatepass.',
              //             );
              //           }
              //         }
              //       } catch (e) {
              //         if (context.mounted) {
              //           Navigator.of(context).pop();
              //         }

              //         if (context.mounted) {
              //           ToastServices.error(
              //             'Error',
              //             'Failed to load approvers. Please try again.',
              //           );
              //         }
              //       }
              //     } else {
              //       ToastServices.error(
              //         'Error',
              //         'Invalid gatepass ID.',
              //       );
              //     }
              //   },
              //   child: Container(
              //     padding: const EdgeInsets.all(5),
              //     decoration: BoxDecoration(
              //       borderRadius: BorderRadius.circular(8),
              //       border: Border.all(
              //         color: AppColors.parentBgColor,
              //         width: 1,
              //       ),
              //     ),
              //     child: const Icon(
              //       Icons.groups_2_rounded,
              //       color: AppColors.parentBgColor,
              //       size: 16,
              //     ),
              //   ),
              // ),
              // 12.width,
              if (onEdit != null || onDelete != null) ...[
                if (onEdit != null)
                  GestureDetector(
                    onTap: () {
                      onEdit!();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.textGreyColor,
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: AppColors.textGreyColor,
                        size: 16,
                      ),
                    ),
                  ),
                if (onEdit != null && onDelete != null) 12.width,
                if (onDelete != null)
                  GestureDetector(
                    onTap: () {
                      onDelete!();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.redColor,
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.delete,
                        color: AppColors.redColor,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ],
          )
        : const SizedBox.shrink();
  }

  String? _getGatepassId() {
    return gatepassId;
  }

  void _showApproversBottomSheet(
      BuildContext context, List<Approval> approverList) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final size = MediaQuery.of(context).size;
        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: bottomPadding > 0 ? bottomPadding + 16 : 16,
          ),
          decoration: BoxDecoration(
            color: AppColors.bottomBarBackColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.blackColor.withValues(alpha:0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.parentBgColor.withValues(alpha:0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                  12.width,
                  Text(
                    'Gatepass Approvers',
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
              12.height,
              Text(
                '${approverList.length} approver${approverList.length == 1 ? '' : 's'}',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.white.withValues(alpha:0.7),
                  fontSize: 12,
                ),
              ),
              16.height,
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: size.height * 0.5,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: approverList.length,
                  separatorBuilder: (_, __) => Divider(
                    color: AppColors.white.withValues(alpha:0.1),
                    height: 12,
                  ),
                  itemBuilder: (_, index) =>
                      _buildApprover(approverList[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildApprover(Approval approval) {
    final name = approval.approver.name;
    final trimmedName = name.trim();
    final action = approval.action;
    final actionDisplay = action.isNotEmpty ? action : 'Pending';
    final actionColor = _getActionColor(actionDisplay);
    final initials = trimmedName.isNotEmpty
        ? trimmedName
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join()
        : 'A';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.parentBgColor.withValues(alpha:0.2),
            child: Text(
              initials,
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          12.width,
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  trimmedName,
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                12.width,
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: actionColor,
                    ),
                  ),
                  child: Text(
                    actionDisplay.toUpperCase(),
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: actionColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getActionColor(String action) {
    switch (action.toLowerCase()) {
      case 'approved':
        return AppColors.parentBgColor;
      case 'rejected':
        return AppColors.redColorDark;
      case 'pending':
      default:
        return AppColors.orangeColor;
    }
  }

  void _showReasonPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.bottomBarBackColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculate available space
            final screenWidth = MediaQuery.of(context).size.width;
            final screenHeight = MediaQuery.of(context).size.height;

            // Responsive constraints
            final maxWidth = screenWidth * 0.9;
            final maxHeight = screenHeight * 0.8;

            // Calculate content height with better precision
           final titleHeight = 40.0; // Title height
            final buttonHeight = 50.0; // Button height
            final padding = 40.0; // Top and bottom padding
            final spacing = 20.0; // Spacing between elements

            // Get the reason text
            final reasonText = reason ?? 'No reason provided';

            // Calculate text height with proper line height and padding
            final estimatedTextHeight = _calculateTextHeight(
              reasonText,
              maxWidth - 40, // Account for horizontal padding
              AppTextStyle.smallNormalText.copyWith(
                color: AppColors.white.withValues(alpha:0.8),
                fontSize: 16,
                height: 1.4, // Add line height for better spacing
              ),
            );

            // Calculate total height needed with extra buffer
            final totalHeight = titleHeight + estimatedTextHeight + buttonHeight + padding + spacing + 20; // Added 20px buffer

            // For very long content, always use max height to ensure scrolling works
          final finalHeight = totalHeight < maxHeight ? totalHeight : maxHeight;

            // Determine if scrolling is needed
            final needsScrolling = totalHeight > maxHeight;

            return Container(
              width: maxWidth,
              height: finalHeight,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bottomBarBackColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha:0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Reason',
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  20.height,
                  // Scroll indicator (show when scrolling is needed)
                  if (needsScrolling) ...[
                    Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha:0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.keyboard_arrow_up,
                            size: 16,
                            color: AppColors.white.withValues(alpha:0.6),
                          ),
                          4.width,
                          Text(
                            'Scroll to read more',
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.white.withValues(alpha:0.6),
                              fontSize: 12,
                            ),
                          ),
                          4.width,
                          Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: AppColors.white.withValues(alpha:0.6),
                          ),
                        ],
                      ),
                    ),
                    8.height,
                  ],
                  // Scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(), // Smooth scrolling
                              padding: const EdgeInsets.only(bottom: 10), // Add bottom padding for scroll
                      child: Text(
                        reasonText,
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: AppColors.white.withValues(alpha:0.8),
                          fontSize: 16,
                          height: 1.4, // Better line height for readability
                        ),
                      ),
                    ),
                  ),
                  20.height,
                  // Close Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Close',
                      style: AppTextStyle.hintStyle.copyWith(color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Helper method to calculate text height with better precision
  double _calculateTextHeight(String text, double maxWidth, TextStyle style) {
    final textSpan = TextSpan(text: text, style: style);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
      maxLines: null, // Allow unlimited lines
      textHeightBehavior: const TextHeightBehavior(
        leadingDistribution: TextLeadingDistribution.even,
      ),
    );
    textPainter.layout(maxWidth: maxWidth);

    // Add extra padding to ensure text is fully visible
    return textPainter.height + 20; // Add 20px buffer for safety
  }

  Widget _buildDateRow({
    required IconData icon,
    required String label,
    required String? date,
    required Color iconColor,
    bool isSpecial = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha:0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: iconColor,
          ),
        ),
        12.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.white.withValues(alpha:0.7),
                  fontSize: 12,
                ),
              ),
              2.height,
              Text(
                date != null ? _formatDate(date) : 'Not set',
                style: AppTextStyle.smallNormalText.copyWith(
                  color:
                      isSpecial && _isOverdue() ? Colors.red : AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Not available';
    try {
      return DateTimeConversion.formatDateString(dateString);
    } catch (e) {
      return dateString.substring(0, 10);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'out':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      case 'late':
        return const Color(0xffea580c);
      case 'in':
        return  Colors.green;
      case 'fine cancelled':
        return AppColors.orange;
      default:
        return Colors.grey;
    }
  }

 

  Color _getStatusBorderColor(String status) {
    return _getStatusColor(status).withValues(alpha:0.3);
  }

  bool _isOverdue() {
    if (returnDate == null || returnedDate != null) return false;
    try {
      final returnDateTime = DateTime.parse(returnDate!);
      final now = DateTime.now();
      return now.isAfter(returnDateTime);
    } catch (e) {
      return false;
    }
  }
  String getStatusText() {
    final serverStatus = (status ?? "Pending").toLowerCase();
    if (serverStatus == 'pending') {
      return "Pending";
    }
    if (serverStatus == 'rejected') {
      return "Rejected";
    }
    DateTime? start;
    DateTime? expectedReturn;
    DateTime? actualReturn;

    try {
      if (startDate != null && startDate!.isNotEmpty) {
        start = DateTime.parse(startDate!);
      }
      if (returnDate != null && returnDate!.isNotEmpty) {
        expectedReturn = DateTime.parse(returnDate!);
      }
      if (returnedDate != null && returnedDate!.isNotEmpty) {
        actualReturn = DateTime.parse(returnedDate!);
      }
  } catch (e) {
  }

    DateTime toDateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

    if (start != null && expectedReturn != null) {
      final startDateOnly = toDateOnly(start);
      final returnDateOnly = toDateOnly(expectedReturn);
      if (returnDateOnly.isBefore(startDateOnly)) {
        return "-";
      }
    }

    if (actualReturn != null && expectedReturn != null) {
      final actual = toDateOnly(actualReturn);
      final expected = toDateOnly(expectedReturn);

      if (actual.isAfter(expected)) {
        return "Late";
      }
    }

    // if (actualReturn != null) {
    //   final actual = toDateOnly(actualReturn);

    //   if (start != null && expectedReturn != null) {
    //     final startDateOnly = toDateOnly(start);
    //     final returnDateOnly = toDateOnly(expectedReturn);

    //     if ((actual.isAtSameMomentAs(startDateOnly) || actual.isAfter(startDateOnly)) &&
    //         (actual.isBefore(returnDateOnly) || actual.isAtSameMomentAs(returnDateOnly))) {
    //       return "Returned";
    //     }

    //     if (actual.isBefore(startDateOnly)) {
    //       return "Returned";
    //     }
    //   }

    //   return "Returned";
    // }

    // if (expectedReturn != null) {
    //   final expected = toDateOnly(expectedReturn);
    //   final today = toDateOnly(DateTime.now());

    //   if (actualReturn == null && today.isAfter(expected)) {
    //     return "Late";
    //   }
    // }


    if (actualReturn != null && expectedReturn != null) {
      final actual = toDateOnly(actualReturn);
      final expected = toDateOnly(expectedReturn);

      if (actual.isAfter(expected)) {
        return "Late";
      }
    }

    return status ?? "Approved";
  }
}
