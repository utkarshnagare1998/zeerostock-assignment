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
  });

  @override
  Widget build(BuildContext context) {
    bool shouldShowPayFineButton = fineAmount > 0 && !paidStatus;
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

                  // Container(
                  //   padding:
                  //       const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  //   decoration: BoxDecoration(
                  //     color: isReturned
                  //         ? Colors.green.withOpacity(0.1)
                  //         : isOverdue
                  //             ? Colors.red.withOpacity(0.1)
                  //             : Colors.blue.withOpacity(0.1),
                  //     borderRadius: BorderRadius.circular(12),
                  //   ),
                  //   child: Text(
                  //     isReturned
                  //         ? 'fjhkd'
                  //         : isOverdue
                  //             ? 'Overdue'
                  //             : 'Issued',
                  //     style: AppTextStyle.smallNormalText.copyWith(
                  //       color: isReturned
                  //           ? Colors.green
                  //           : isOverdue
                  //               ? Colors.red
                  //               : Colors.blue,
                  //       fontSize: 10,
                  //       fontWeight: FontWeight.w500,
                  //     ),
                  //   ),
                  // ),

                ],
              ),
              8.height,
              Text(
                'ISBN: $isbn',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              4.height,
              Text(
                'Issued to: ${userName.trim()}',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: Colors.grey[700],
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              4.height,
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
              if (fineAmount > 0) ...[
                8.height,
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: paidStatus
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: paidStatus
                            ? Colors.green.withOpacity(0.3)
                            : Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        paidStatus
                            ? Icons.check_circle_rounded
                            : Icons.warning_amber_rounded,
                        size: 16,
                        color: paidStatus ? Colors.green : Colors.red,
                      ),
                      4.width,
                      Text(
                        'Fine: ₹$fineAmount',
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: paidStatus ? Colors.green : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      8.width,
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: paidStatus
                              ? Colors.green.withOpacity(0.2)
                              : Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          paidStatus ? 'Paid' : 'Unpaid',
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: paidStatus ? Colors.green : Colors.orange,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              12.height,
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: shouldShowPayFineButton
                      ? onPayFine
                      : (canReturn ? onReturn : null),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: shouldShowPayFineButton
                        ? Colors.orange
                        : (canReturn
                            ? (isOverdue ? Colors.red : AppColors.parentBgColor)
                            : Colors.grey),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    shouldShowPayFineButton
                        ? 'Pay Fine (₹$fineAmount)'
                        : (canReturn
                            ? (isOverdue ? 'Return (Overdue)' : 'Return Book')
                            : 'Already Returned'),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
