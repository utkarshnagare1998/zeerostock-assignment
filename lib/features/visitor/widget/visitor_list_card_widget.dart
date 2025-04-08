import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../model/visitor_model.dart';

class VisitorCard extends StatelessWidget {
  final VisitorModel visitor;

  const VisitorCard({
    super.key,
    required this.visitor,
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildVisitorImage(visitor.imageUrl),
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
                        _getStatusText(visitor.status),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: _getStatusColor(visitor.status),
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

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return "Approved";
      case "rejected":
        return "Rejected";
      case "pending":
      default:
        return "Pending";
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return AppColors.parentBgColor;
      case "rejected":
        return AppColors.redColor;
      case "pending":
      default:
        return Colors.amber;
    }
  }

  Widget _buildVisitorImage(String? imageUrl) {
    final bool isNetworkImage = imageUrl != null &&
        (imageUrl.startsWith('http://') || imageUrl.startsWith('https://'));

    if (isNetworkImage) {
      return Image.network(
        imageUrl,
        width: 68,
        height: 88,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackImage();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          return Container(
            width: 68,
            height: 88,
            color: AppColors.backgroundColor,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.parentBgColor,
              ),
            ),
          );
        },
      );
    } else {
      return Image.asset(
        visitor.imageUrl,
        width: 68,
        height: 88,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackImage();
        },
      );
    }
  }

  Widget _buildFallbackImage() {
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
