import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../model/visitor_model.dart';


class VisitorCard extends StatelessWidget {
  final VisitorModel visitor;
  final VoidCallback onApproveToggle;

  const VisitorCard({
    super.key,
    required this.visitor,
    required this.onApproveToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                visitor.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 68,
                    height: 88,
                    color: AppColors.backgroundColor,
                    child: const Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
            16.width,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        visitor.name,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        visitor.isApproved ? 'Approved' : 'Pending',
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: visitor.isApproved
                              ? AppColors.parentBgColor
                              : AppColors.redColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  5.height,
                  Text(
                    visitor.role,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.grey[400],
                      fontSize: 14,
                    ),
                  ),
                  12.height,
                  Row(
                    children: [
                      _buildInfoItem('Visit Date', visitor.visitDate),
                      _buildInfoItem('Time', visitor.visitTime),
                      _buildInfoItem('Location', visitor.location),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
          5.height,
          Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
