
import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';

class ProductiveHoursCardWidget extends StatelessWidget {
  final double progress;
  final String filledDisplay;
  final int requiredHours;
  final String percentDisplay;
  final String remainingDisplay;

  const ProductiveHoursCardWidget({
    required this.progress,
    required this.filledDisplay,
    required this.requiredHours,
    required this.percentDisplay,
    required this.remainingDisplay,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = progress >= 1.0;
    final Color accentColor = isCompleted ? const Color(0xFF4CAF50) : const Color(0xFF6C9FE8);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bottomBarBackColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Productive Hours',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$filledDisplay ',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    TextSpan(
                      text: '/ ${requiredHours.toString().padLeft(2, '0')}:00 hrs',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.textGreyColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          6.height,
          Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    LayoutBuilder(
                      builder: (ctx, constraints) => AnimatedContainer(
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        height: 5,
                        width: constraints.maxWidth * progress,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [accentColor, accentColor.withOpacity(0.8)],
                          ),
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withOpacity(0.35),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              12.width,
              Text(
                isCompleted ? percentDisplay : percentDisplay,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          if (!isCompleted) ...[
            2.height,
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Remaining: $remainingDisplay hrs',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontSize: 12,
                  
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}