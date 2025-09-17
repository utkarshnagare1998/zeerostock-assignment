import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/date_conversion.dart';
import '../../../../utils/themes/app_text_style.dart';

class GatepassCardWidget extends StatelessWidget {
  final String? reason;
  final String? startDate;
  final String? returnDate;
  final String? returnedDate;
  final String? status;
  final int? fineAmount;
  final String? firstName;
  final String? lastName;
  final String? createdAt;
  final String? paidStatus;
  final VoidCallback? onPay;
  final VoidCallback? onDownload;
  final String? paymentStatus;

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
    this.createdAt,
    this.paidStatus,
    this.onPay,
    this.onDownload,
    this.paymentStatus,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = status?.toUpperCase() ?? 'PENDING';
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

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.bottomBarBackColor,
                AppColors.bottomBarBackColor.withOpacity(0.9),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.blackColor.withOpacity(0.15),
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
                        _getStatusColor(statusText).withOpacity(0.1),
                        _getStatusColor(statusText).withOpacity(0.05),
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
                                      .withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getStatusIcon(statusText),
                                  size: 16,
                                  color: AppColors.whiteColor,
                                ),
                                6.width,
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
                        color: AppColors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.white.withOpacity(0.1),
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
                              if (firstName != null || lastName != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 12,
                                        backgroundColor:
                                            AppColors.parentBgColor,
                                        child: Text(
                                          (firstName?.isNotEmpty == true
                                                  ? firstName![0]
                                                  : 'U')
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
                                          '${firstName ?? ''} ${lastName ?? ''}'
                                              .trim(),
                                          style: AppTextStyle.smallNormalText
                                              .copyWith(
                                            color: AppColors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                8.height,
                              ],
                              // Created Date
                              if (createdAt != null) ...[
                                Row(
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 14,
                                      color: AppColors.white.withOpacity(0.6),
                                    ),
                                    6.width,
                                    Expanded(
                                      child: Text(
                                        'Created: ${_formatDate(createdAt)}',
                                        style: AppTextStyle.smallNormalText
                                            .copyWith(
                                            color: AppColors.white
                                                .withOpacity(0.7),
                                          fontSize: 11,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                10.height,
                                if ((paymentStatus ?? '').toLowerCase() ==
                                    'paid') ...[
                                  Text(
                                    'Status: ${paymentStatus!}',
                                    style: AppTextStyle.hintStyle.copyWith(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                        // Fine Amount (if any)
                        if (hasFine) ...[
                          16.width,
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  (paidStatus?.toLowerCase() == 'paid'
                                          ? Colors.green
                                          : AppColors.redColorDark)
                                      .withOpacity(0.2),
                                  (paidStatus?.toLowerCase() == 'paid'
                                          ? Colors.green
                                          : AppColors.redColorDark)
                                      .withOpacity(0.1),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: (paidStatus?.toLowerCase() == 'paid'
                                        ? Colors.green
                                        : AppColors.redColorDark)
                                    .withOpacity(0.5),
                              ),
                            ),
                            child: Column(
                              children: [
                          Icon(
                                  paidStatus?.toLowerCase() == 'paid'
                                      ? Icons.check_circle
                                      : Icons.warning_amber_rounded,
                                  color: paidStatus?.toLowerCase() == 'paid'
                                      ? Colors.green
                                      : AppColors.redColorDark,
                                  size: 24,
                                ),
                                4.height,
                                Text(
                            paidStatus?.toLowerCase() == 'paid'
                                      ? 'Paid'
                                      : 'Fine',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: paidStatus?.toLowerCase() == 'paid'
                                        ? Colors.green
                                        : AppColors.redColorDark,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '₹$fineAmount',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: paidStatus?.toLowerCase() == 'paid'
                                        ? Colors.green
                                        : AppColors.redColorDark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                              AppColors.redColorDark.withOpacity(0.15),
                              AppColors.redColorDark.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.redColorDark.withOpacity(0.4)),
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
                                          .withOpacity(0.8),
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
                    if (hasFine)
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
        );
      },
    );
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
                color: AppColors.white.withOpacity(0.8),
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
                    color: AppColors.black.withOpacity(0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  // Content - with enhanced scrolling for long content
                  if (!needsScrolling) ...[
                    // No scrolling needed - content fits
                    Expanded(
                      child: Text(
                        reasonText,
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: AppColors.white.withOpacity(0.8),
                          fontSize: 16,
                          height: 1.4, // Better line height for readability
                        ),
                      ),
                    ),
                  ] else ...[
                    // Scrolling needed - content exceeds max height
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Subtle scroll indicator
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.keyboard_arrow_up,
                                  size: 16,
                                  color: AppColors.white.withOpacity(0.6),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Scroll to read more',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white.withOpacity(0.6),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 16,
                                  color: AppColors.white.withOpacity(0.6),
                                ),
                              ],
                            ),
                          ),
                          8.height,
                          // Scrollable content
                          Expanded(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(), // Smooth scrolling
                              padding: const EdgeInsets.only(bottom: 10), // Add bottom padding for scroll
                              child: Text(
                                reasonText,
                                style: AppTextStyle.smallNormalText.copyWith(
                                  color: AppColors.white.withOpacity(0.8),
                                  fontSize: 16,
                                  height: 1.4, // Better line height for readability
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  20.height,
                  // Close Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Close',
                        style: TextStyle(color: AppColors.white),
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
            color: iconColor.withOpacity(0.15),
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
                  color: AppColors.white.withOpacity(0.7),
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
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Icons.check_circle_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  Color _getStatusBorderColor(String status) {
    return _getStatusColor(status).withOpacity(0.3);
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
}
