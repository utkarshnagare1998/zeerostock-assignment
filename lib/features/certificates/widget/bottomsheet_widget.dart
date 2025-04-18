import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/certificate_controller.dart';

class BottomsheetWidget extends StatelessWidget {
  const BottomsheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CertificatesController controller =Get.find<CertificatesController>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Select Certificates',
                  style: AppTextStyle.smallNormalText.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                    fontSize: 20,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.white),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          20.height,
          GetBuilder<CertificatesController>(
            id: controller.requestButtonKey,
            builder: (_) {
              bool areAllSelected = controller.availableCertificates.length ==
                  controller.selectedCertificates.length;
              return SizedBox(
                width: double.infinity,
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Select All',
                    style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                  value: areAllSelected,
                  activeColor: Colors.green,
                  checkColor: Colors.white,
                  onChanged: (_) {
                    if (areAllSelected) {
                      controller.selectedCertificates.clear();
                    } else {
                      controller.selectedCertificates.clear();
                      controller.selectedCertificates
                          .addAll(controller.availableCertificates);
                    }
                    controller.update([controller.requestButtonKey]);
                  },
                ),
              );
            },
          ),
          const Divider(color: Colors.white24, height: 1),
          10.height,
          Flexible(
            child: GetBuilder<CertificatesController>(
              id: controller.requestButtonKey,
              builder: (_) {
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.availableCertificates.length,
                  itemBuilder: (context, index) {
                    final certificate = controller.availableCertificates[index];
                    final isSelected =
                        controller.isCertificateSelected(certificate.id);

                    return Theme(
                      data: Theme.of(context).copyWith(
                        unselectedWidgetColor: Colors
                            .green, // This colors the unchecked checkbox border
                      ),
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          certificate.name,
                          style: AppTextStyle.smallNormalText
                              .copyWith(color: AppColors.white, fontSize: 14),
                        ),
                        value: isSelected,
                        activeColor: Colors.green,
                        checkColor: Colors.white,
                        onChanged: (_) {
                          controller.toggleCertificateSelection(certificate);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
          20.height,
          Row(
            children: [
              Expanded(
                child: GetBuilder<CertificatesController>(
                  id: controller.requestButtonKey,
                  builder: (_) {
                    return PrimaryElevatedButton(
                      buttonColor: AppColors.parentBgColor,
                      label: 'Submit Request',
                      onPressed: controller.selectedCertificates.isEmpty
                          ? null
                          : () async {
                              await controller.requestCertificate(context);
                            },
                    );
                  },
                ),
              ),
            ],
          ),
          20.height,
        ],
      ),);
  }
}
