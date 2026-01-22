import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/asset_managment/controller/asset_checkout_controller.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/mic/calenadar_helper.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../../../utils/widgets/title_dropdown_widget/title_dropdown.dart';
import '../../bottom_nav_bar/bottom_navigation_handler.dart';
import '../model/asset_request_response.dart';
import '../model/get_all_checkout_requests.dart' as checkout_model;

class AddCheckoutScreen extends StatefulWidget with BackNavigationHandler {
  final String? checkoutId;
  final bool isEditing;
  final checkout_model.Datum? checkoutData;

  const AddCheckoutScreen(
      {super.key, this.checkoutId, this.isEditing = false, this.checkoutData});

  @override
  State<AddCheckoutScreen> createState() => _AddCheckoutScreenState();
}

class _AddCheckoutScreenState extends State<AddCheckoutScreen>
    with TickerProviderStateMixin {
  final AssetCheckoutController checkoutController =
      Get.find<AssetCheckoutController>();
  late TabController _tabController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(_handleTabSelection);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await checkoutController.getCheckoutNames(1, 10, isRefresh: true);

      if (widget.isEditing && widget.checkoutData != null) {
        await _populateFormData();
      }
    });
  }

  _populateFormData() async {
    if (widget.checkoutData != null) {
      await checkoutController.getCheckoutNames(1, 100, isRefresh: true);

      checkoutController.selectAssetCheckout(widget.checkoutData!.assetId);
      checkoutController.selectUniqueIdentifier(
        widget.checkoutData!.asset.uniqueIdentifier,
        widget.checkoutData!.assetId,
      );
      checkoutController.reasonController.text =
          widget.checkoutData!.description ?? '';

      if (widget.checkoutData!.validFrom != null) {
        checkoutController.setStartDate(widget.checkoutData!.validFrom!);
      }
      if (widget.checkoutData!.validTill != null) {
        checkoutController.setReturnDate(widget.checkoutData!.validTill!);
      }
    }
  }

  void _handleTabSelection() {
    if (_tabController.index == 1 && _tabController.indexIsChanging) {
      checkoutController.getAllAssetCheckoutRequest();
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
   
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        bool shouldExit = await widget.handleBackPress(context);
        if (shouldExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            Column(
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(20.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                             
                             
                              GetBuilder<AssetCheckoutController>(
                                id: checkoutController.assetCheckoutKey,
                                builder: (controller) {
                            final dropdownItems = controller.getAssetCheckoutList;

                                  var finalDropdownItems = [...dropdownItems];
                                  if (widget.isEditing &&
                                      widget.checkoutData != null &&
                                      controller.selectedCheckoutId != null) {
                                    bool assetExists = dropdownItems.any((e) =>
                                        e["id"] ==
                                        controller.selectedCheckoutId);
                                    if (!assetExists) {
                                      final newAssetItem = {
                                        "id": widget.checkoutData!.assetId,
                                          "name":
      widget.checkoutData!.asset.assetCategory.subType != null &&
              widget.checkoutData!.asset.assetCategory.subType!.isNotEmpty
                                            ? '${widget.checkoutData!.asset.assetCategory.name} - '
                                                '${widget.checkoutData!.asset.assetCategory.subType}'
          : widget.checkoutData!.asset.assetCategory.name,
                                      };
                                      finalDropdownItems.insert(0,
                                          newAssetItem); 
                                    }
                                  }

                                  final selectedValue = finalDropdownItems.any(
                                          (e) =>
                                              e["id"] ==
                                              controller.selectedCheckoutId)
                                      ? controller.selectedCheckoutId
                                      : null;

                                  return TitleDropdown(
                                    isDence: true,
                                    title: "Asset Type",
                                    textStyle: AppTextStyle.largeNormalText
                                        .copyWith(color: AppColors.white),
                                    items: finalDropdownItems,
                                    selectedValue: selectedValue,
                                    onChanged: (value) {
                                      if (value == "NA") return;
                                controller.selectAssetCheckout(value.toString());
                                    },
                                    isTitleRequired: true,
                                    hintTextColor: AppColors.white,
                                    isSearchable: true,
                                    hintText: "Select asset",
                                    validator: (value) {
                                      if (value == null) {
                                        return "Asset Selection is required";
                                      }
                                      return null;
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  );
                                },
                              ),
                              20.height,
                              GetBuilder<AssetCheckoutController>(
                                id: checkoutController.uniqueIdentifierKey,
                                builder: (controller) {
                                  final identifierItems = controller
                                      .getUniqueIdentifiersForSelectedAsset;
                                  var finalIdentifierItems = [
                                    ...identifierItems
                                  ];
                                  if (widget.isEditing &&
                                      widget.checkoutData != null &&
                                      controller.selectedUniqueIdentifier !=
                                          null) {
                                    bool identifierExists = identifierItems.any(
                                        (e) =>
                                            e["id"] ==
                                            controller
                                                .selectedUniqueIdentifier);
                                    if (!identifierExists) {
                                      final currentIdentifierItem = {
                                        "id": widget.checkoutData!.asset
                                            .uniqueIdentifier,
                                        "name": widget.checkoutData!.asset
                                            .uniqueIdentifier,
                                        "assetId": widget.checkoutData!.assetId,
                                      };
                                      finalIdentifierItems.insert(
                                          0, currentIdentifierItem);
                                    }
                                  }

                                  final selectedValue =
                                      finalIdentifierItems.any((e) =>
                                              e["id"] ==
                                              controller
                                                  .selectedUniqueIdentifier)
                                          ? controller.selectedUniqueIdentifier
                                          : null;

                                  return TitleDropdown(
                                    isDence: true,
                                    title: "Unique Identifier",
                                    textStyle: AppTextStyle.largeNormalText
                                        .copyWith(color: AppColors.white),
                                    items: finalIdentifierItems,
                                    selectedValue: selectedValue,
                                    onChanged: (value) {
                                      if (value == "NA") return;
                                      final selectedItem =
                                          finalIdentifierItems.firstWhere(
                                        (item) => item["id"] == value,
                                        orElse: () => {
                                          "id": null,
                                          "name": null,
                                          "assetId": null
                                        },
                                      );

                                      controller.selectUniqueIdentifier(
                                        value.toString(),
                                        selectedItem["assetId"]?.toString(),
                                      );
                                    },
                                    isTitleRequired: true,
                                    hintTextColor: AppColors.white,
                                    isSearchable: true,
                                    hintText:
                                        controller.selectedCheckoutName == null
                                            ? "Select asset type first"
                                            : "Select unique identifier",
                                    validator: (value) {
                                      if (value == null || value == "NA") {
                                        return "Unique Identifier is required";
                                      }
                                      return null;
                                    },
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                  );
                                },
                              ),
                              20.height,
                              

                              /// Start Date Field
                              Row(
                                children: [
                                  Text(
                                    'Start Date ',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.white,
                                    ),
                                      ), Text(
                                    '*',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.redColorDark,
                                    ),
                                  ),
                                ],
                              ),
                              8.height,
                              GestureDetector(
                                onTap: () async {
                                  final DateTime? pickedDate =
                                      await CalendarHelper.showCustomCalendar(
                                    context: context,
                                    initialDate: DateTime.now(),
                                        firstDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
                                        lastDate:
                                            DateTime.now().add(const Duration(days: 365)),
                                    title: 'Select Start Date',
                                  );
                                  if (pickedDate != null) {
                                    checkoutController.setStartDate(pickedDate);
                                        checkoutController.startDateController.text = DateTimeConversion.formatDateTime(pickedDate);
                                  }
                                },
                                child: AbsorbPointer(
                                  child: CustomTextField(
                                    border: true,
                                        controller: checkoutController.startDateController,
                                    hintText: 'Select start date',
                                    readOnly: true,
                                    suffixIcon: const Icon(
                                      Icons.calendar_today,
                                      color: AppColors.greyTextColor,
                                    ),
                                    validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                        return 'Please select start date';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ),
                              20.height,
                              
                            

                              // Return Date Field
                              Row(
                                children: [
                                  Text(
                                    'End Date ',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.white,
                                    ),
                                  ),
                                    
                                ],
                              ),
                              8.height,
                              GestureDetector(
                                onTap: () async {
                                    
                                  final DateTime? pickedDate =
                                      await CalendarHelper.showCustomCalendar(
                                    context: context,
                                        initialDate: checkoutController.selectedStartDate!,
                                        firstDate: checkoutController.selectedStartDate!,
                                        lastDate:
                                            DateTime.now().add(const Duration(days: 365)),
                                    title: 'Select End Date',
                                  );
                                  if (pickedDate != null) {
                                        checkoutController.setReturnDate(pickedDate);
                                        checkoutController.returnDateController.text = DateTimeConversion.formatDateTime(pickedDate);
                                  }
                                },
                                child: AbsorbPointer(
                                  child: CustomTextField(
                                    border: true,
                                        controller: checkoutController.returnDateController,
                                    hintText: 'Select return date',
                                    readOnly: true,
                                    suffixIcon: const Icon(
                                      Icons.calendar_today,
                                      color: AppColors.greyTextColor,
                                    ),
                                      
                                  ),
                                ),
                              ),
                              20.height,
                            
                  

                              /// Reason Field
                              Row(
                                children: [
                                  Text(
                                    'Reason ',
                                        style: AppTextStyle.smallNormalText.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.white,
                                    ),
                                  ),
                                     
                                ],
                              ),
                              8.height,
                              CustomTextField(
                                border: true,
                                controller: checkoutController.reasonController,
                                hintText: 'Enter reason',
                                readOnly: false,
                                maxLines: 4,
                                    
                              ),

                              25.height,
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: GetBuilder<AssetCheckoutController>(
                                        id: checkoutController.applyButtonKey,
                                        builder: (controller) =>
                                            PrimaryElevatedButton(
                                          label: controller.isCreating
                                              ? (widget.isEditing ? 'Updating...' : 'Applying...')
                                              : (widget.isEditing ? 'Update' : 'Apply'),
                                          onPressed: controller.isCreating
                                              ? null
                                              : () {
                                                  FocusScope.of(context).unfocus();

                                                  controller.formSubmitted = true;
                                                  controller.update(
                                                      [controller.assetCheckoutKey]);
                                                  if (_formKey.currentState
                                                          ?.validate() ??
                                                      false) {
                                                    if (controller
                                                            .selectedCheckoutName ==
                                                        null) {
                                                      ToastServices.error(
                                                          'Error',
                                                          'Please select an asset');
                                                      return;
                                                    }

                                                    if (widget.isEditing && widget.checkoutId != null) {
                                                      _updateCheckoutRequest(controller, widget.checkoutId!);
                                                    } else {
                                                      controller
                                                          .createCheckoutRequest();
                                                    }
                                                  }
                                                },
                                          buttonColor: AppColors.parentBgColor,
                                          borderRadius: 10,
                                          height: 50,
                                        ),
                                      ),
                                    ),
                                    16.height,
                                    SizedBox(
                                      width: double.infinity,
                                      child: PrimaryOutlinedButton(
                                        onPressed: () {
                                          LocalStorageKeyStrings
                                              .appNavKey.currentContext
                                              ?.pop();
                                        },
                                        borderColor: AppColors.parentBgColor,
                                        textColor: AppColors.parentBgColor,
                                        label: 'Cancel',
                                      ),
                                    ),
                                    20.height,
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                    ],
                  ),
                ),
              ],
            ),

            // AppBar Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HcNormalAppbarWidget(title: widget.isEditing ? 'Update Checkout Request' : 'Create Checkout Request'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateCheckoutRequest(AssetCheckoutController controller, String checkoutId) async {
    try {
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientId == null) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      final updateData = {
        'asset_id': controller.selectedCheckoutId,
        'client_id': clientId,
        'description': controller.reasonController.text.trim(),
        'valid_from': controller.selectedStartDate != null
            ? DateFormat('yyyy-MM-dd').format(controller.selectedStartDate!)
            : null,
        'valid_till': controller.selectedReturnDate != null
            ? DateFormat('yyyy-MM-dd').format(controller.selectedReturnDate!)
            : null,
      };

      bool success = await controller.updateCheckoutRequest(checkoutId, updateData);

      if (success) {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to update checkout request: ${e.toString()}");
    }
  }
}