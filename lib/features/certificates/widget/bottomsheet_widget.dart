import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../controller/certificate_controller.dart';
import '../model/payment_provider_model.dart';

class BottomsheetWidget extends StatelessWidget {
  const BottomsheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CertificatesController controller = Get.find<CertificatesController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.getRequestCertificateResponse == null) {
        controller.getAllRequestCertificates();
        controller.getPaymentProviders();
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
                  'Select Certificate',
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
              
              return ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.getRequestCertificateResponse!.certificates!.length,
                itemBuilder: (context, index) {
                  final certificate = controller.getRequestCertificateResponse!.certificates![index];
                  final certId = certificate.id ?? '';
                  final isSelected = controller.isCertificateSelected(certId);
                  final bool isPaid = certificate.isPaid ?? false;
                  final int amount = certificate.fees ?? 0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Theme(
                        data: Theme.of(context).copyWith(
                          radioTheme: RadioThemeData(
                            fillColor: MaterialStateProperty.resolveWith<Color>(
                              (Set<MaterialState> states) {
                                if (states.contains(MaterialState.selected)) {
                                  return AppColors.parentBgColor;
                                }
                                return Colors.white;
                              },
                            ),
                          ),
                          unselectedWidgetColor: Colors.white,
                        ),
                        child: RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  certificate.certificateName ?? 'Unknown',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (isPaid)
                                Text(
                                  '₹${amount.toStringAsFixed(2)}',
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: AppColors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                          value: certId,
                          groupValue: controller.selectedCertificate?.id,
                          activeColor: AppColors.parentBgColor,
                          onChanged: (String? value) {
                            if (value != null) {
                              final certToRequest = CertificateToRequest(
                                id: certId,
                                name: certificate.certificateName ?? 'Unknown',
                                isPaid: isPaid,
                                amount: amount,
                              );
                              controller.selectCertificate(certToRequest);
                            }
                          },
                        ),
                      ),
                      // Show additional info if the certificate is paid and selected
                      if (isPaid && isSelected)
                        Padding(
                          padding: const EdgeInsets.only(left: 32.0, bottom: 8.0),
                          child: Text(
                            'Payment required: ₹${amount.toStringAsFixed(2)}',
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: Colors.amber,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      const Divider(color: Colors.white24, height: 1),
                    ],
                  );
                },
              );
            },
          ),
          20.height,
          // Payment provider section - only show if selected certificate requires payment
          GetBuilder<CertificatesController>(
            id: controller.requestButtonKey,
            builder: (_) {
              bool showPaymentOptions = controller.selectedCertificate?.isPaid == true;

              if (showPaymentOptions) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Payment Provider',
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    10.height,
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.parentBgColor),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Datum>(
                          isExpanded: true,
                          hint: Text(
                            'Select payment provider',
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          value: controller.selectedPaymentProvider,
                          dropdownColor: AppColors.backgroundColor,
                          icon: const Icon(Icons.arrow_drop_down, color: AppColors.white),
                          items: controller.paymentProviders
                              .map<DropdownMenuItem<Datum>>((Datum provider) {
                            return DropdownMenuItem<Datum>(
                              value: provider,
                              child: Text(
                                provider.providerName ?? 'Unknown Provider',
                                style: AppTextStyle.smallNormalText.copyWith(
                                  color: AppColors.white,
                                  fontSize: 14,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (Datum? newValue) {
                            controller.setSelectedPaymentProvider(newValue);
                          },
                        ),
                      ),
                    ),
                    // Total amount to pay
                    if (controller.selectedCertificate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: Text(
                          'Total Amount: ₹${controller.getTotalAmount().toStringAsFixed(2)}',
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    20.height,
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),

          Row(
            children: [
              Expanded(
                child: GetBuilder<CertificatesController>(
                  id: controller.requestButtonKey,
                  builder: (_) {
                    bool isPaymentRequired = controller.selectedCertificate?.isPaid == true;
                    bool isPaymentProviderSelected = controller.selectedPaymentProvider != null;
                    bool enableButton = controller.selectedCertificate != null &&
                        (!isPaymentRequired || (isPaymentRequired && isPaymentProviderSelected));

                    return PrimaryElevatedButton(
                      buttonColor: AppColors.parentBgColor,
                      label: controller.isLoading ? 'Processing...' : 'Submit Request',
                      onPressed: enableButton
                          ? () async {
                              await controller.submitCertificateRequest();
                            }
                          : null,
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