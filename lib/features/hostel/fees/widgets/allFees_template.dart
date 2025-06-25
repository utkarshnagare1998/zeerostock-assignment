import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/features/hostel/fees/model/fee_model.dart';
import 'package:office_book_app/features/hostel/fees/model/fees_model_int.dart';

import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/navigation/app_routes.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../../utils/constants/app_strings.dart';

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
          expandedChild: InstallmentList(installments: fee.installments),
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
  final String? templateId;

  const FeeCardWidget({
    super.key,
    required this.title,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    this.expandedChild,
    this.templateId,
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
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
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
              Expanded(
                  child: _amountColumn(
                      "Total Amount", widget.totalAmount, AppColors.white)),
              Expanded(
                  child: _amountColumn("Paid Amount", widget.paidAmount,
                      AppColors.parentBgColor)),
              Expanded(
                  child: _amountColumn("Remaining", widget.remainingAmount,
                      AppColors.orangeColor)),
            ],
          ),
          16.height,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.remove_red_eye,
                  color: AppColors.white, size: 18),
              6.width,

              // Text(
              //   AppStrings.viewFeeComponentsText,
              //   style: AppTextStyle.mediumNormalText
              //       .copyWith(color: AppColors.parentBgColor),
              // ),

              InkWell(
                onTap: () {
                  if (widget.templateId != null) {
                    LocalStorageKeyStrings.appNavKey.currentContext?.push(
                      AppRoutes.feesDetailsComponentsScreen,
                      extra: {
                        'templateId': widget.templateId,
                        'templateName': widget.title,
                      },
                    );
                  } else {
                    ToastServices.error("Error", "Template ID is not found!");
                  }
                },
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.bottomBarBackColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.list_alt,
                        color: AppColors.parentBgColor,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.viewFeeComponentsText,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.parentBgColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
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
        Text(label,
            style: AppTextStyle.largeNormalText
                .copyWith(color: AppColors.white, fontSize: 14)),
        4.height,
        Text(amount,
            style:
                AppTextStyle.largeHeader.copyWith(color: color, fontSize: 16)),
      ],
    );
  }
}

class InstallmentList extends StatelessWidget {
  final List<Installment> installments;

  const InstallmentList({super.key, required this.installments});

  @override
  Widget build(BuildContext context) {
    if (installments.isEmpty) {
      return const Text(
        "No Installments Available",
        style: TextStyle(color: Colors.white),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Installments",
          style: AppTextStyle.mediumHeader.copyWith(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        12.height,
        ...installments.map((installment) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Top Row: Installment number + status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Installment ${installment.installmentNumber ?? ''}",
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    installment.status ?? '',
                    style: AppTextStyle.largeNormalText.copyWith(
                      color: _getStatusColor(installment.status),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              12.height,

              /// Middle Row: Total, Remaining, Due Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoColumn(
                      "Total Amount", "₹${installment.totalAmount ?? '0'}"),
                  _infoColumn(
                    "Remaining",
                    "₹${installment.amount ?? '0'}",
                    color: AppColors.orangeColor,
                  ),
                  _infoColumn(
                    "Due Date",
                    installment.dueDate != null
                        ? "${installment.dueDate!.day} ${_monthName(installment.dueDate!.month)} ${installment.dueDate!.year}"
                        : "N/A",
                    color: (installment.status?.toLowerCase() == "overdue")
                        ? AppColors.redColor
                        : AppColors.white,
                  ),
                ],
              ),
              12.height,

              /// Pay Now button (only for pending)
              if ((installment.status?.toLowerCase() ?? '') == "pending")
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.parentBgColor,
                        AppColors.parentBgColor
                      ],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Text(
                    "Pay Now",
                    style: AppTextStyle.largeNormalText.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),

              // if (installment.status == "Paid" && installment.paymentDate.isNotEmpty)
              //                   Padding(
              //                     padding: const EdgeInsets.only(top: 12),
              //                     child: Row(
              //                       children: [
              //                         Text(
              //                           "Payment Date: ",
              //                           style: AppTextStyle.largeNormalText.copyWith(
              //                             fontSize: 14,
              //                             color: AppColors.white.withOpacity(0.7),
              //                           ),
              //                         ),
              //                         Text(
              //                           installment.paymentDate,
              //                           style: AppTextStyle.largeNormalText.copyWith(
              //                             fontSize: 14,
              //                             fontWeight: FontWeight.w500,
              //                             color: AppColors.white,
              //                           ),
              //                         ),
              //                       ],
              //                     ),
              //                   ),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _infoColumn(String label, String value, {Color color = Colors.white}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: AppTextStyle.mediumNormalText
                .copyWith(color: Colors.white, fontSize: 14)),
        4.height,
        Text(value,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            )),
      ],
    );
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return AppColors.orangeColor;
      case 'paid':
        return AppColors.greenColor;
      case 'overdue':
        return Colors.redAccent;
      default:
        return Colors.white70;
    }
  }
}
