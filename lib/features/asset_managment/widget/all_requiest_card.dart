import 'package:flutter/material.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_alloketed.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';

class GetAllAssetCard extends StatelessWidget {
  final GetAllocatedAsset asset;

  const GetAllAssetCard({
    Key? key,
    required this.asset,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      shadowColor: Colors.black26,
      color: AppColors.bottomBarBackColor,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Asset Name
            Row(
              children: [
                const Icon(Icons.laptop, color: Colors.blueAccent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    asset.assetType,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Member Name
            _buildInfoRow(Icons.person, asset.memberName),

            const SizedBox(height: 4),

            // Status Badge
            _buildStatusRow(asset.status),

            const SizedBox(height: 4),

            // Priority
            _buildPriorityRow(asset.priority),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[400]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow(String status) {
    Color bgColor;

    switch (status.toLowerCase()) {
      case 'approved':
        bgColor = Colors.green.shade600;
        break;
      case 'pending':
        bgColor = Colors.orange.shade600;
        break;
      case 'rejected':
        bgColor = Colors.red.shade600;
        break;
      default:
        bgColor = Colors.grey.shade600;
    }

    return Row(
      children: [
        const Icon(Icons.info, size: 18, color: Colors.grey),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status.toUpperCase(),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityRow(String priority) {
    Color priorityColor;

    switch (priority.toLowerCase()) {
      case 'high':
        priorityColor = Colors.red.shade600;
        break;
      case 'medium':
        priorityColor = Colors.blue.shade600;
        break;
      case 'low':
        priorityColor = Colors.green.shade600;
        break;
      default:
        priorityColor = Colors.grey.shade400;
    }

    return Row(
      children: [
        const Icon(Icons.priority_high, size: 18, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          priority.toUpperCase(),
          style: TextStyle(
            color: priorityColor,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
