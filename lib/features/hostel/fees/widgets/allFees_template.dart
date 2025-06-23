import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_strings.dart';
import '../model/fee_model.dart';

class FeeCardListWidget extends StatelessWidget {
  final List<FeeModel> feeList;

  const FeeCardListWidget({super.key, required this.feeList});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: feeList.map((fee) {
        return FeeCardWidget(
          title: fee.title,
          totalAmount: fee.total,
          paidAmount: fee.paid,
          remainingAmount: fee.remaining,
          expandedChild: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Breakdown for ${fee.title}",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class FeeCardWidget extends StatefulWidget {
  final String title;
  final String totalAmount;
  final String paidAmount;
  final String remainingAmount;
  final Widget? expandedChild;

  const FeeCardWidget({
    super.key,
    required this.title,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    this.expandedChild,
  });

  @override
  State<FeeCardWidget> createState() => _FeeCardWidgetState();
}

class _FeeCardWidgetState extends State<FeeCardWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: AppTextStyle.largeHeader.copyWith(
                  fontSize: 16,
                  color: AppColors.white,
                ),
              ),
              IconButton(
                icon: Icon(
                  _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: AppColors.white,
                ),
                onPressed: () {
                  setState(() => _isExpanded = !_isExpanded);
                },
              ),
            ],
          ),
          10.height,
          Row(
            children: [
              Expanded(child: _amountColumn("Total Amount", widget.totalAmount, AppColors.white)),
              Expanded(child: _amountColumn("Paid Amount", widget.paidAmount, AppColors.parentBgColor)),
              Expanded(child: _amountColumn("Remaining", widget.remainingAmount, AppColors.orangeColor)),
            ],
          ),
          16.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.remove_red_eye, color: AppColors.white, size: 18),
              6.width,
              Text(
                AppStrings.viewFeeComponentsText,
                style: AppTextStyle.mediumNormalText.copyWith(color: AppColors.parentBgColor),
              ),
            ],
          ),
          if (_isExpanded && widget.expandedChild != null) ...[
            16.height,
            Divider(color: Colors.grey.shade400),
            widget.expandedChild!,
          ]
        ],
      ),
    );
  }

  Widget _amountColumn(String label, String amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle.largeNormalText.copyWith(color: AppColors.white, fontSize: 14)),
        4.height,
        Text(amount, style: AppTextStyle.largeHeader.copyWith(color: color, fontSize: 16)),
      ],
    );
  }
}
