import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class PayrollCardWidget extends StatelessWidget {
  const PayrollCardWidget({
    super.key,
    required this.details,
    required this.statusLabel,
    required this.statusColor,
    required this.onView,
    required this.onDownload,
    this.isViewing = false,
    this.isDownloading = false,
  });

  final List<PayrollDetailItem> details;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onView;
  final VoidCallback onDownload;
  final bool isViewing;
  final bool isDownloading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      details[0].value, 
                      style: AppTextStyle.largeHeader.copyWith(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    4.height,
                    Text(
                      details[1].value, 
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              //   decoration: BoxDecoration(
              //     color: statusColor.withValues(alpha:0.15),
              //     borderRadius: BorderRadius.circular(8),
              //     border: Border.all(
              //       color: statusColor.withValues(alpha:0.4),
              //     ),
              //   ),
              //   child: Text(
              //     statusLabel,
              //     style: AppTextStyle.smallNormalText.copyWith(
              //       color: statusColor,
              //       fontWeight: FontWeight.w600,
              //       fontSize: 12,
              //     ),
              //   ),
              // ),
            ],
          ),
          
          20.height,
          
          
          Container(
            height: 1,
            color: AppColors.divideColor.withValues(alpha:0.3),
          ),
          
          20.height,
          
          
          _DetailRow(
            label: details[2].title,
            value: details[2].value,
          ),
          
          16.height,
          
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 500;
              
              if (isWide) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _DetailRow(
                            label: details[3].title,
                            value: details[3].value,
                            valueColor: details[3].valueColor,
                          ),
                        ),
                        16.width,
                        Expanded(
                          child: _DetailRow(
                            label: details[4].title,
                            value: details[4].value,
                            valueColor: details[4].valueColor,
                          ),
                        ),
                      ],
                    ),
                    16.height,
                    _DetailRow(
                      label: details[5].title,
                      value: details[5].value,
                      valueColor: details[5].valueColor,
                      isHighlighted: true,
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _DetailRow(
                      label: details[3].title,
                      value: details[3].value,
                      valueColor: details[3].valueColor,
                    ),
                    16.height,
                    _DetailRow(
                      label: details[4].title,
                      value: details[4].value,
                      valueColor: details[4].valueColor,
                    ),
                    16.height,
                    _DetailRow(
                      label: details[5].title,
                      value: details[5].value,
                      valueColor: details[5].valueColor,
                      isHighlighted: true,
                    ),
                  ],
                );
              }
            },
          ),
          
          24.height,
          
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 400;
              
              if (isWide) {
                return Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.visibility_outlined,
                        label: isViewing ? 'Opening...' : 'View',
                        onPressed: isViewing ? null : onView,
                        isBusy: isViewing,
                        isPrimary: true,
                      ),
                    ),
                    12.width,
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.download_outlined,
                        label: isDownloading ? 'Downloading...' : 'Download',
                        onPressed: isDownloading ? null : onDownload,
                        isBusy: isDownloading,
                        isPrimary: false,
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _ActionButton(
                      icon: Icons.visibility_outlined,
                      label: isViewing ? 'Opening...' : 'View',
                      onPressed: isViewing ? null : onView,
                      isBusy: isViewing,
                      isPrimary: true,
                    ),
                    12.height,
                    _ActionButton(
                      icon: Icons.download_outlined,
                      label: isDownloading ? 'Downloading...' : 'Download',
                      onPressed: isDownloading ? null : onDownload,
                      isBusy: isDownloading,
                      isPrimary: false,
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class PayrollDetailItem {
  final String title;
  final String value;
  final Color? valueColor;

  const PayrollDetailItem({
    required this.title,
    required this.value,
    this.valueColor,
  });
}

class PayrollCardShimmer extends StatelessWidget {
  const PayrollCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundColor.withValues(alpha:0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divideColor.withValues(alpha:0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ShimmerBar(widthFactor: 0.4, height: 20),
          8.height,
          const _ShimmerBar(widthFactor: 0.3, height: 14),
          20.height,
          Container(
            height: 1,
            color: AppColors.divideColor.withValues(alpha:0.3),
          ),
          20.height,
          const _ShimmerBar(widthFactor: 0.8, height: 16),
          16.height,
          const _ShimmerBar(widthFactor: 0.6, height: 16),
          16.height,
          const _ShimmerBar(widthFactor: 0.7, height: 16),
          24.height,
          const Center(
            child: CircularProgressIndicator(
              color: AppColors.parentBgColor,
              strokeWidth: 2.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isHighlighted ? 16 : 12),
      decoration: BoxDecoration(
        color: isHighlighted 
            ? (valueColor ?? AppColors.greenColor).withValues(alpha:0.1)
            : AppColors.divideColor.withValues(alpha:0.05),
        borderRadius: BorderRadius.circular(12),
        border: isHighlighted
            ? Border.all(
                color: (valueColor ?? AppColors.greenColor).withValues(alpha:0.3),
              )
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 13,
            ),
          ),
          8.width,
          Flexible(
            child: Text(
              value,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: valueColor ?? AppColors.white,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                fontSize: isHighlighted ? 18 : 15,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.isBusy,
    required this.isPrimary,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary 
              ? AppColors.parentBgColor
              : Colors.transparent,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isPrimary 
                  ? Colors.transparent
                  : AppColors.divideColor.withValues(alpha:0.5),
              width: 1,
            ),
          ),
          elevation: 0,
        ),
        icon: isBusy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.white,
                ),
              )
            : Icon(icon, size: 18),
        label: Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _ShimmerBar extends StatelessWidget {
  const _ShimmerBar({required this.widthFactor, required this.height});

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.shimmerGreyDark.withValues(alpha:0.5),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}