import 'package:flutter/material.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_alloketed.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';


class AllocatedAssetCard extends StatelessWidget {
  final AllocatedAsset asset;
  final VoidCallback? onAllocate;

  const AllocatedAssetCard({
    Key? key,
    required this.asset,
    this.onAllocate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 3,
      shadowColor: Colors.black12,
      color:AppColors.bottomBarBackColor,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with Asset Name + Allocate button
            Row(
              children: [
                const Icon(Icons.laptop, color: Colors.blueAccent, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    asset.assetType,
                    
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: onAllocate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Allocate", style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Member Name
            _buildInfoRow(Icons.person, "Member", asset.memberName),

            // Status with badge color
            _buildStatusRow(asset.status, ),

            // Priority with colored text
            _buildPriorityRow(asset.priority),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Text(
            "$title: ",
            style: const TextStyle(
               color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13,  color: AppColors.drawerBgColor,),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String status) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'approved':
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        break;
      case 'pending':
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        break;
      case 'rejected':
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        break;
      default:
        bgColor = Colors.grey.shade200;
        textColor = Colors.black87;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.info, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          const Text(
            "Status: ",
            style: TextStyle(
               color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                
                fontSize: 12,
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityRow(String priority) {
    Color textColor;
    switch (priority.toLowerCase()) {
      case 'high':
        textColor = Colors.red;
        break;
      case 'medium':
        textColor = Colors.blue;
        break;
      case 'low':
        textColor = Colors.yellow;
        break;
      default:
        textColor = Colors.black87;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.priority_high, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          const Text(
            "Priority: ",
            style: TextStyle(
               color: AppColors.white,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
          Text(
            priority,
            style: TextStyle(fontSize: 13, color: textColor),
          ),
        ],
      ),
    );
  }
}
