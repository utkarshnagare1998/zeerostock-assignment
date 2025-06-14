// payment_provider_selector.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../features/certificates/model/payment_provider_model.dart';
import '../../features/fees/repo/fees_repo.dart';
import '../constants/app_colors.dart';
import '../logger_service.dart';
import '../networks/toast_services/toast_services.dart';
import '../themes/app_text_style.dart';

// Model for Payment Provider Selection Result
class PaymentProviderResult {
  final String providerId;
  final String providerName;
  final Datum providerData;

  PaymentProviderResult({
    required this.providerId,
    required this.providerName,
    required this.providerData,
  });
}

// Reusable Payment Provider Selector Controller
class PaymentProviderSelectorController extends GetxController {
  final String updateKey = "paymentProviderSelector";

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Datum> _providers = [];
  List<Datum> get providers => _providers;

  Datum? _selectedProvider;
  Datum? get selectedProvider => _selectedProvider;

  final FeesRepo _feesRepo;

  PaymentProviderSelectorController({required FeesRepo feesRepo})
      : _feesRepo = feesRepo;

  // Load payment providers
  Future<void> loadPaymentProviders() async {
    try {
      _isLoading = true;
      _selectedProvider = null;
      update([updateKey]);

      final response = await _feesRepo.getPaymentProviderGateway();
      _providers = response?.data ?? [];

      _isLoading = false;
      update([updateKey]);
    } catch (e) {
      LoggerService.log('Error loading payment providers: $e');
      _isLoading = false;
      _providers = [];
      update([updateKey]);

      ToastServices.error(
          "Error", "Failed to load payment providers. Please try again.");
    }
  }

  // Set selected provider
  void selectProvider(Datum? provider) {
    _selectedProvider = provider;
    update([updateKey]);
  }

  // Get result object
  PaymentProviderResult? getResult() {
    if (_selectedProvider == null) return null;

    return PaymentProviderResult(
      providerId: _selectedProvider?.id?.toString() ?? "",
      providerName: _selectedProvider?.providerName ?? "",
      providerData: _selectedProvider as Datum,
    );
  }

  // Reset selection
  void reset() {
    _selectedProvider = null;
    update([updateKey]);
  }
}

// Reusable Payment Provider Selector Widget
class PaymentProviderSelector extends StatelessWidget {
  final PaymentProviderSelectorController controller;
  final String? hintText;
  final String? tag; // <-- accept the tag
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final Color? dropdownColor;
  final Color? borderColor;
  final Color? iconColor;
  final EdgeInsets? padding;
  final double? borderRadius;

  const PaymentProviderSelector({
    super.key,
    required this.controller,
    this.tag,
    this.hintText,
    this.textStyle,
    this.hintStyle,
    this.dropdownColor,
    this.borderColor,
    this.iconColor,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PaymentProviderSelectorController>(
      id: controller.updateKey,
      builder: (_) {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Container(
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: borderColor ?? AppColors.parentBgColor,
            ),
            borderRadius: BorderRadius.circular(borderRadius ?? 5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Datum>(
              isExpanded: true,
              hint: Text(
                hintText ?? 'Select payment provider',
                style: hintStyle ??
                    AppTextStyle.smallNormalText.copyWith(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
              ),
              value: controller.selectedProvider,
              dropdownColor: dropdownColor ?? AppColors.backgroundColor,
              icon: Icon(
                Icons.arrow_drop_down,
                color: iconColor ?? AppColors.white,
              ),
              items:
                  controller.providers.map<DropdownMenuItem<Datum>>((provider) {
                return DropdownMenuItem<Datum>(
                  value: provider,
                  child: Text(
                    provider.providerName ?? 'Unknown Provider',
                    style: textStyle ??
                        AppTextStyle.smallNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 14,
                        ),
                  ),
                );
              }).toList(),
              onChanged: (Datum? newValue) {
                controller.selectProvider(newValue);
              },
            ),
          ),
        );
      },
    );
  }
}

// Reusable Bottom Sheet for Payment Provider Selection
class PaymentProviderBottomSheetSelector {
  static Future<PaymentProviderResult?> show({
    required BuildContext context,
    FeesRepo? feesRepo, // Add optional parameter
    String? title,
    String? tag, // <-- add this
    String? buttonText,
    String? hintText,
  }) async {
    final repo = feesRepo ??
        (Get.isRegistered<FeesRepo>() ? Get.find<FeesRepo>() : FeesRepo());

    final controller = Get.put(
      PaymentProviderSelectorController(feesRepo: repo),
      tag: tag,
    );

    // Load providers
    await controller.loadPaymentProviders();

    final result = await showModalBottomSheet<PaymentProviderResult?>(
      // ignore: use_build_context_synchronously
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              10.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    title ?? 'Select Payment Provider',
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              20.height,
              PaymentProviderSelector(
                controller: controller,
                tag: tag, // pass the tag here
                hintText: hintText,
              ),
              20.height,
              ElevatedButton(
                onPressed: () {
                  final result = controller.getResult();
                  if (result != null) {
                    Navigator.pop(context, result);
                  } else {
                    ToastServices.error(
                      "Error",
                      "Please select a payment provider",
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.parentBgColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  buttonText ?? "Proceed to Pay",
                  style: AppTextStyle.largeNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              20.height,
            ],
          ),
        ),
      ),
    );

    // Clean up controller
    Get.delete<PaymentProviderSelectorController>(
      tag: controller.hashCode.toString(),
    );

    return result;
  }
}

// Utility class for easy access
class PaymentProviderUtils {
  // Show bottom sheet and get result
  static Future<PaymentProviderResult?> selectProvider({
    required BuildContext context,
    String? title,
    String? buttonText,
    String? hintText,
  }) async {
    return await PaymentProviderBottomSheetSelector.show(
      context: context,
      title: title,
      buttonText: buttonText,
      hintText: hintText,
    );
  }

  // Create inline selector widget
  static Widget createSelector({
    String? tag,
    String? hintText,
    Function(PaymentProviderResult?)? onChanged,
  }) {
    final controller = Get.put(
      PaymentProviderSelectorController(feesRepo: Get.find<FeesRepo>()),
      tag: tag ?? "default_payment_selector",
    );

    // Auto-load providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadPaymentProviders();
    });

    return GetBuilder<PaymentProviderSelectorController>(
      id: controller.updateKey,
      tag: tag ?? "default_payment_selector",
      builder: (_) {
        return Column(
          children: [
            PaymentProviderSelector(
              controller: controller,
              hintText: hintText,
            ),
            // Listen for changes
            GetBuilder<PaymentProviderSelectorController>(
              id: controller.updateKey,
              tag: tag ?? "default_payment_selector",
              builder: (_) {
                if (onChanged != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    onChanged(controller.getResult());
                  });
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        );
      },
    );
  }
}
