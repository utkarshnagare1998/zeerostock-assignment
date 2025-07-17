import 'package:flutter/material.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

class IssuedBookCard extends StatelessWidget {
  final String allotmentId;
  final String bookId;
  final String userId;
  final String bookName;
  final String isbn;
  final String userName;
  final DateTime? issuedDate;
  final DateTime? returnDate;
  final DateTime? returnedDate;
  final bool isReturned;
  final int fineAmount;
  final bool isOverdue;
  final bool paidStatus;
  final bool canReturn;
  final VoidCallback onReturn;
  final VoidCallback onTap;
  final VoidCallback? onPayFine;
  final VoidCallback? onDownload;
  final bool isPayButtonDisabled;
  final String? payButtonText;
  final Color? payButtonColor;

  const IssuedBookCard({
    super.key,
    required this.allotmentId,
    required this.bookId,
    required this.userId,
    required this.bookName,
    required this.isbn,
    required this.userName,
    this.issuedDate,
    this.returnDate,
    this.returnedDate,
    required this.isReturned,
    required this.fineAmount,
    required this.isOverdue,
    required this.paidStatus,
    required this.canReturn,
    required this.onReturn,
    required this.onTap,
    this.onPayFine,
    this.onDownload,
    this.isPayButtonDisabled = false,
    this.payButtonText,
    this.payButtonColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFineDue = fineAmount > 0 &&
        returnedDate != null &&
        returnDate != null &&
        returnedDate!.isAfter(returnDate!) &&
        !paidStatus;

    final bool showReturnButton = canReturn && !isOverdue;
    final bool showFineButton = isFineDue;

    final String fineStatusText = paidStatus ? "Paid" : "Unpaid";
    final Color fineStatusColor = paidStatus ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
        border: isOverdue && !isReturned
            ? Border.all(color: Colors.red.withOpacity(0.3), width: 1)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      bookName,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              8.height,

              // ISBN
              Text(
                'ISBN: $isbn',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              4.height,

              // Issued to
              Text(
                'Issued to: ${userName.trim()}',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: Colors.grey[700],
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              4.height,

              // Dates
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Issued: ${issuedDate?.toString().split(' ')[0] ?? 'N/A'}',
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Due: ${returnDate?.toString().split(' ')[0] ?? 'N/A'}',
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: isOverdue ? Colors.red : Colors.grey[600],
                            fontSize: 12,
                            fontWeight:
                                isOverdue ? FontWeight.w500 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (returnedDate != null)
                    Expanded(
                      child: Text(
                        'Returned: ${returnedDate?.toString().split(' ')[0]}',
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                ],
              ),
              8.height,

              // Fine info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: fineStatusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: fineStatusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          paidStatus
                              ? Icons.check_circle_rounded
                              : Icons.warning_amber_rounded,
                          size: 16,
                          color: fineStatusColor,
                        ),
                        4.width,
                        Text(
                          'Fine: ₹$fineAmount',
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: fineStatusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Status: $fineStatusText',
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: fineStatusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              8.height,

              // Download Receipt (if fine is paid)
              if (paidStatus)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onDownload ?? () {}, // No popup if null
                    icon: const Icon(Icons.download,
                        size: 18, color: Colors.white),
                    label: Text(
                      'Download Receipt',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue, // Custom background color
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              if (paidStatus) 8.height,

              // Conditional button (Return or Pay Fine)
              if (showFineButton || showReturnButton)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isPayButtonDisabled
                        ? null
                        : (showFineButton
                            ? onPayFine
                            : (showReturnButton ? onReturn : null)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: payButtonColor ??
                          (showFineButton
                              ? Colors.orange
                              : AppColors.parentBgColor),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      payButtonText ??
                          (showFineButton
                              ? 'Pay Fine (₹$fineAmount)'
                              : 'Return Book'),
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],),
        ),
      ),
    );
  }
}
