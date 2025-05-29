import 'package:flutter/material.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

// Card widget for Issue tab (books ready to be issued)
class IssueBookCard extends StatelessWidget {
  final String reservationId;
  final String bookId;
  final String userId;
  final bool isAllocated;
  final String bookName;
  final String isbn;
  final String userName;
  final DateTime createdAt;
  final bool canIssue;
  final VoidCallback onIssue;
  final VoidCallback onTap;

  const IssueBookCard({
    super.key,
    required this.reservationId,
    required this.bookId,
    required this.userId,
    required this.isAllocated,
    required this.bookName,
    required this.isbn,
    required this.userName,
    required this.createdAt,
    required this.canIssue,
    required this.onIssue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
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
              // Book Title and Status Row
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isAllocated ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isAllocated ? 'Allocated' : 'Pending',
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: isAllocated ? Colors.green : Colors.orange,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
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
              
              // User Name
              Text(
                'Reserved by: $userName',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: Colors.grey[700],
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              
              4.height,
              
              // Reserved Date
              Text(
                'Reserved on: ${createdAt.toString().split(' ')[0]}',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              
              12.height,
              
              // Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canIssue ? onIssue : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canIssue ? AppColors.parentBgColor : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    canIssue ? 'Issue Book' : 'Already Allocated',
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