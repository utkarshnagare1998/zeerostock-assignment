import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../controller/unique_identifier_controller.dart';

class UniqueIdentifierWidget extends StatefulWidget {
  final String? selectedValue;
  final Function(String?) onChanged;
  final String? requestId;
  final String? assetCategoryId;

  const UniqueIdentifierWidget({
    super.key,
    required this.selectedValue,
    required this.onChanged,
    this.requestId,
    this.assetCategoryId,
  });

  @override
  State<UniqueIdentifierWidget> createState() => _UniqueIdentifierWidgetState();
}

class _UniqueIdentifierWidgetState extends State<UniqueIdentifierWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final controller = Get.find<UniqueIdentifierController>();
        // Initialize data if requestId is provided
        if (widget.requestId != null &&
            (controller.requestId != widget.requestId ||
                controller.assetDropdownItems.isEmpty)) {
          controller.initializeData(widget.requestId!, widget.assetCategoryId);
        }
      } catch (e) {
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    try {
      final controller = Get.find<UniqueIdentifierController>();

      return GetBuilder<UniqueIdentifierController>(
        id: controller.uniqueIdentifierKey,
      builder: (ctrl) {
        final dropdownItems = ctrl.assetDropdownItems.isNotEmpty
            ? ctrl.assetDropdownItems
            : [
                {
                  "id": "NA",
                  "name": ctrl.isLoadingAssets
                      ? "Loading..."
                      : "No unique identifier found",
                  "enable": false
                }
              ];

        return TitleDropdown(
          title: null,
          isDence: true,
          textStyle: AppTextStyle.largeNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
          ),
          items: dropdownItems,
          selectedValue: widget.selectedValue,
          onChanged: ctrl.assetDropdownItems.isNotEmpty
              ? (value) {
                  if (value != null && value != "NA") {
                    widget.onChanged(value);
                  }
                }
              : null,
          hintTextColor: AppColors.white,
          hintText: "Select Unique Identifier",
          validator: (value) {
            if (value == null || value == "NA") {
              return "Asset Selection is required";
            }
            return null;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
        );
      },
    );
    } catch (e) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Loading assets...',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
          ),
        ),
      );
    }
  }
}
