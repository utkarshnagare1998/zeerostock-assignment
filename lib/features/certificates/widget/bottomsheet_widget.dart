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
    final CertificatesController controller = Get.find<CertificatesController>();
    
    // Call the API to get requested certificates when the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.getRequestCertificateResponse == null) {
        controller.getAllRequestCertificates();
      }
    });
    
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
          
          // Build UI based on API response
          GetBuilder<CertificatesController>(
            id: controller.requestCertificatesListKey,
            builder: (_) {
              if (controller.requestCertificateLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.white),
                );
              }
              
              if (controller.getRequestCertificateResponse == null ||
                  controller.getRequestCertificateResponse!.certificates == null ||
                  controller.getRequestCertificateResponse!.certificates!.isEmpty) {
                return Center(
                  child: Text(
                    'No certificates available',
                    style: AppTextStyle.smallNormalText.copyWith(color: AppColors.white),
                  ),
                );
              }
              
              // Select All Checkbox
              bool areAllSelected = controller.getRequestCertificateResponse!.certificates!.length ==
                  controller.selectedCertificates.length;
                  
              return Column(
                children: [
                  SizedBox(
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
                          
                          // Convert API data to CertificateToRequest objects and add to selection
                          for (var cert in controller.getRequestCertificateResponse!.certificates!) {
                            controller.selectedCertificates.add(
                              CertificateToRequest(
                                id: cert.id ?? '',
                                name: cert.certificateName ?? 'Unknown',
                              ),
                            );
                          }
                        }
                        controller.update([controller.requestButtonKey]);
                      },
                    ),
                  ),
                  const Divider(color: Colors.white24, height: 1),
                  10.height,
                  ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.getRequestCertificateResponse!.certificates!.length,
                    itemBuilder: (context, index) {
                      final certificate = controller.getRequestCertificateResponse!.certificates![index];
                      final certId = certificate.id ?? '';
                      final isSelected = controller.isCertificateSelected(certId);

                      return Theme(
                        data: Theme.of(context).copyWith(
                          unselectedWidgetColor: Colors.green,
                        ),
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            certificate.certificateName ?? 'Unknown',
                            style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.white, fontSize: 14),
                          ),
                          value: isSelected,
                          activeColor: Colors.green,
                          checkColor: Colors.white,
                          onChanged: (_) {
                            final certToRequest = CertificateToRequest(
                              id: certId,
                              name: certificate.certificateName ?? 'Unknown',
                            );
                            controller.toggleCertificateSelection(certToRequest);
                            
                            // Print the id and name when selected
                            if (!isSelected) {
                              print('Selected Certificate - ID: ${certToRequest.id}, Name: ${certToRequest.name}');
                            } else {
                              print('Unselected Certificate - ID: ${certToRequest.id}, Name: ${certToRequest.name}');
                            }
                          },
                        ),
                      );
                    },
                  ),
                ],
              );
            },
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
      ),
    );
  }
}