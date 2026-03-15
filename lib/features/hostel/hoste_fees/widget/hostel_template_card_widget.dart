  import 'package:flutter/material.dart';
import 'package:office_book_app/features/hostel/hoste_fees/model/hostel_fee_response.dart';


import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';


class HostelTemplateCard extends StatelessWidget {
  final Data template;
  final VoidCallback onTap;

  const HostelTemplateCard({
    super.key,
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate total amount from components
    int totalAmount = 0;
    int componentsCount = 0;
    
    if (template.components != null) {
      componentsCount = template.components!.length;
      for (var component in template.components!) {
        if (component.totalAmount != null) {
          totalAmount += component.totalAmount!;
        }
      }
    }

    bool hasComponents = componentsCount > 0;

    return Card(
      elevation: 2,
      color: AppColors.cardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: hasComponents 
              ? AppColors.parentBgColor.withValues(alpha:0.2) 
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.bottomBarBackColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      template.name ?? "Unknown Template",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  8.width,
                  if (template.templateType?.templateType != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.parentBgColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        template.templateType!.templateType!,
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Features
                  Row(
                    children: [
                      _buildFeatureItem(
                        Icons.payments, 
                        "Installments", 
                        template.allowInstallments == 1,
                      ),
                      const SizedBox(width: 24),
                      _buildFeatureItem(
                        Icons.discount, 
                        "Discounts", 
                        template.allowDiscount == 1,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Component count and total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        componentsCount > 0 
                            ? "$componentsCount Component${componentsCount > 1 ? 's' : ''}" 
                            : "No Components",
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: AppColors.white.withValues(alpha:0.8),
                        ),
                      ),
                      if (hasComponents)
                        Text(
                          "Total: ₹$totalAmount",
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.parentBgColor,
                          ),
                        ),
                    ],
                  ),
                  
                  if (hasComponents) const SizedBox(height: 16),
                  
                  // Components list or view details button
                  if (hasComponents)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.parentBgColor.withValues(alpha:0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "View Components",
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: AppColors.parentBgColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward,
                            color: AppColors.parentBgColor,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String label, bool isEnabled) {
    return Row(
      children: [
        Icon(
          isEnabled ? Icons.check_circle : Icons.cancel,
          size: 16,
          color: isEnabled ? Colors.green : Colors.red.withValues(alpha:0.7),
        ),
       4.width,
        Text(
          label,
          style: AppTextStyle.smallNormalText.copyWith(
            color: AppColors.white,
          ),
        ),
      ],
    );
  }
}
