import 'package:flutter/material.dart';
import 'package:office_book_app/features/asset_managment/widget/assets_pending.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class AssetRequestCard extends StatelessWidget {
  final AssetRequest request;
  final VoidCallback onApprove;
  final ValueChanged<String> onReject; 

  const AssetRequestCard({
    Key? key,
    required this.request,
    required this.onApprove,
    required this.onReject,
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
      color: AppColors.bottomBarBackColor,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header: Member + Status
            Row(
              children: [
                const Icon(Icons.person, color: AppColors.blueColor, size: 18),
                6.width,
                Expanded(
                  child: Text(
                    request.memberName,
                   style: AppTextStyle.largeHeader.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    request.status.toUpperCase(),
                    style:  AppTextStyle.largeHeader.copyWith(
                      fontSize: 11,
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          8.height,

            // Asset Info
            _buildInfoRow(Icons.laptop, "Asset", request.assetType),
            const SizedBox(height: 4),
            _buildInfoRow(Icons.priority_high, "Priority", request.priority),

            const SizedBox(height: 10),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: (){
                    _showRejectDialog(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child:  Text("Reject", style:  AppTextStyle.largeHeader.copyWith(fontSize: 12,color: AppColors.redColor)),
                ),
                8.width,
                ElevatedButton(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child:Text("Approve", style:  AppTextStyle.largeHeader.copyWith(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
void _showRejectDialog(BuildContext context) {
  final TextEditingController _remarksController = TextEditingController();
  final ValueNotifier<String?> errorText = ValueNotifier(null);

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cardBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title:  Text(
        "Reject Request",
        style:  AppTextStyle.largeHeader.copyWith(color: AppColors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children:  [
              Text(
                "Reason for Rejection",
                style:  AppTextStyle.largeHeader.copyWith(color: AppColors.white),
              ),
            ],
          ),
          10.height,

          ValueListenableBuilder<String?>(
            valueListenable: errorText,
            builder: (context, error, _) {
              return TextField(
                controller: _remarksController,
                style:  AppTextStyle.largeHeader.copyWith(
                  color: AppColors.white,
                ),
                decoration: InputDecoration(
                  hintStyle:   AppTextStyle.largeHeader.copyWith(color: AppColors.hintTextColor),
                  hintText: "Enter reason...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Colors.grey,
                    ),
                  ),
                  errorText: error,
                ),
                maxLines: 3,
              );
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(ctx).pop();
          },
          child: Text(
            "Cancel",
            style:  AppTextStyle.largeHeader.copyWith(color: AppColors.white),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.redColor),
          onPressed: () {
            if (_remarksController.text.trim().isEmpty) {
              errorText.value = "Reason are required!";
              return;
            }

            errorText.value = null;
            Navigator.of(ctx).pop();
            onReject(_remarksController.text.trim());
          },
          child:  Text(
            "Reject",
            style:  AppTextStyle.largeHeader.copyWith(color: AppColors.white),
          ),
        ),
      ],
    ),
  );
}



  Widget _buildInfoRow(IconData icon, String title, String value) {
    Color textColor = Colors.white;
    if (title.toLowerCase() == "priority") {
      if (value.toLowerCase() == "high") {
        textColor = Colors.red.shade400;
      } else if (value.toLowerCase() == "medium") {
        textColor = Colors.orange.shade400;
      } else if (value.toLowerCase() == "low") {
        textColor = Colors.green.shade400;
      } else if (value.toLowerCase() == "urgent") {
        textColor = Colors.orange.shade400;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[400]),
          6.width,
          Text(
            "$title: ",
            style: AppTextStyle.largeHeader.copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: AppColors.white,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style:  AppTextStyle.largeHeader.copyWith(fontSize: 13, color: textColor),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return Colors.green.shade400;
      case "pending":
        return Colors.orange.shade400;
      case "rejected":
        return Colors.red.shade400;
      default:
        return Colors.grey.shade400;
    }
  }
}
