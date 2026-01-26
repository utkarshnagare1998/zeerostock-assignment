import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/device_helper.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../dashboard/controller/dashboard_controller.dart';
import '../../visitor/controller/image_upload_controller.dart';
import '../model/profile_user_model.dart';
import '../repo/profile_repo.dart';
import 'package:go_router/go_router.dart';
import '../model/resignation_configuration_model.dart';
import 'resignation_controller.dart';

class ProfileController extends GetxController {
  static const String profileUserDataWidgetKey = 'profileUserDataWidgetKey';
  static const String editProfileWidgetKey = 'editProfileWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';
  static const String imageUploadWidgetKey = 'profileImage';
  static const String userEmergencyKey = "userEmergencyKey";
  static const String userGroupKey = "userGroupKey";

  final IProfileRepo _profileRepo = ProfileRepo();
  ProfileUserModel? _profileUserResponseData;
  bool isLoading = false;
  bool isEditing = false;
  bool isEmergencyContact = false;
  bool isGroupContact = false;

  final resignationController = Get.put(ResignationController);

  // Separate loading states for different operations
  bool isSaveButtonLoading = false; // Only for Save Changes button
  bool isImageUploading = false; // Only for image upload operations

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController empIdController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController roleController = TextEditingController();
  final TextEditingController managerController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  ProfileUserModel? get profileUserDataResponse => _profileUserResponseData;
  final formKey = GlobalKey<FormState>();
  var autoValidateMode = AutovalidateMode.disabled;

  bool isUserAvailabilityEnabled = false;
  bool isLoadingConfiguration = false;

  bool isSaveButtonEnable = false;

  @override
  void onInit() {
    super.onInit();
    firstNameController.addListener(validProfile);
    lastNameController.addListener(validProfile);
    // phoneController.addListener(validProfile);
    // emailController.addListener(validProfile);
    // addressController.addListener(validProfile);
    validProfile();
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    empIdController.dispose();
    departmentController.dispose();
    roleController.dispose();
    managerController.dispose();
    addressController.dispose();
    super.onClose();
  }

  void emergencyContact() {
    isEmergencyContact = !isEmergencyContact;
    update([userEmergencyKey]);
  }

  void groupContact() {
    isGroupContact = !isGroupContact;
    update([userGroupKey]);
  }

  void validProfile() {
    bool isValid = firstNameController.text.trim().isNotEmpty &&
        lastNameController.text.trim().isNotEmpty;
    // phoneController.text.trim().isNotEmpty &&
    // emailController.text.trim().isNotEmpty &&
    // addressController.text.trim().isNotEmpty;
    isSaveButtonEnable = isValid;
    update([editProfileWidgetKey]);
  }

  Future<void> getAllProfileUserData() async {
    try {
      isEmergencyContact = false;
      update([userEmergencyKey]);
      isLoading = true;
      update([profileUserDataWidgetKey]);
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
      if (userId != null) {
        await Future.wait([
          _fetchProfileData(),
          checkUserAvailabilityConfiguration(),
        ]);

        Get.find<DashboardController>()
            .update([DashboardController.punchInKey]);
      }
      isLoading = false;
      update([profileUserDataWidgetKey]);
    } catch (e) {
      isLoading = false;
      update([profileUserDataWidgetKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later.");
    }
  }

  Future<void> _fetchProfileData() async {
    _profileUserResponseData = await _profileRepo.getProfileUserData();

    if (_profileUserResponseData?.user!.userMappings!.first.userAvailability !=
        null) {
      GetStorage().write('user_availability',
          _profileUserResponseData!.user!.userMappings!.first.userAvailability);
    }
  }

  var profileImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  void navigateToEditProfile(String uuid) {
    _initializeEditControllers();
    LocalStorageKeyStrings.appNavKey.currentContext
        ?.push("${AppRoutes.editProfileScreen}/$uuid");
  }

  void _initializeEditControllers() {
    if (_profileUserResponseData != null) {
      firstNameController.text = _profileUserResponseData?.user!.firstName ?? '';
      lastNameController.text = _profileUserResponseData?.user!.lastName ?? '';
      phoneController.text = _profileUserResponseData?.user!.phone ?? '';
      emailController.text = _profileUserResponseData?.user!.email ?? '';
      addressController.clear();
      // if (_profileUserResponseData!.officialInformation != null &&
      //     _profileUserResponseData!.officialInformation!.isNotEmpty) {
      //   empIdController.text = _profileUserResponseData!.officialInformation![0].department?.id ?? '';
      //   departmentController.text = _profileUserResponseData!.officialInformation![0].department?.name ?? '';
      //   roleController.text = _profileUserResponseData!.officialInformation![0].role?.name ?? '';
      //   managerController.text = _profileUserResponseData!.officialInformation![0].department?.name ?? ''; // Assuming manager is stored in department
      // }
      final ImageUploadController imageUploadController =
          Get.find<ImageUploadController>();
      imageUploadController.uploadedImageUrl =
          _profileUserResponseData?.user?.profileImage ?? "";
    }
    update([editProfileWidgetKey]);
  }

  Future<void> updateProfileData(
      String uuid, String? profileImage, bool isFromSaveButton) async {
    try {
      // Set appropriate loading state based on operation type
      showLoadingDialog();
      if (isFromSaveButton) {
        isSaveButtonLoading = true;
        update([editProfileWidgetKey]);
      } else {
        isImageUploading = true;
        update([imageUploadWidgetKey]);
      }

      if (profileImage != null && !isFromSaveButton) {
        // Image-only update
        String clientId=GetStorage().read(LocalStorageKeyStrings.clientId).toString();
        final Map<String, dynamic> updateImageData = {
          "profile_image": profileImage,
          "id": uuid,
          "client_id": GetStorage().read(LocalStorageKeyStrings.clientId).toString()
        };
        await _profileRepo.updateProfileUserData(updateImageData, uuid, clientId);
      } else {
        // Full profile update (from Save Changes button)
        final ImageUploadController imageUploadController =
            Get.find<ImageUploadController>();
                    String clientId=GetStorage().read(LocalStorageKeyStrings.clientId).toString();

        final Map<String, dynamic> updateData = {
          // "profile_image": imageUploadController.uploadedImageUrl,
          "id": uuid,
          "client_id": GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
          "first_name": firstNameController.text,
          "last_name": lastNameController.text,
          // "phone": phoneController.text,
          // "email": emailController.text,
          // "address": addressController.text,
        };
        await _profileRepo.updateProfileUserData(updateData, uuid,clientId);
        addressController.clear();
      }

      await getAllProfileUserData();

      if (isFromSaveButton) {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      }

      isEditing = false;
      update([editProfileWidgetKey, profileUserDataWidgetKey]);
      if (isFromSaveButton) {
        ToastServices.success("Success", "Profile updated successfully!");
      } else {
        ToastServices.success("Success", "Image uploaded successfully!");
      }
     
    } catch (e) {
      ToastServices.error("Error", "Failed to update profile. Please try again.");
    } finally {
      hideLoadingDialog();
      // Reset appropriate loading state
      if (isFromSaveButton) {
        isSaveButtonLoading = false;
        update([editProfileWidgetKey]);
      } else {
        isImageUploading = false;
        update([imageUploadWidgetKey]);
      }
    }
  }

  Future<void> checkUserAvailabilityConfiguration() async {
    try {
      isLoadingConfiguration = true;
      update([profileUserDataWidgetKey]);
      isUserAvailabilityEnabled = await _profileRepo.getConfigurationValue('user_availability_enabled');
            
    } catch (e, stackTrace) {
      LoggerService.log("Stack trace: $stackTrace");
      isUserAvailabilityEnabled = false;
    } finally {
      isLoadingConfiguration = false;
      update([profileUserDataWidgetKey]);
    }
  }

  void showImagePickerDialog(BuildContext context) {
    final String? uuid = _profileUserResponseData?.user?.id?.toString();

    if (uuid == null) {
      ToastServices.error("Error", "User ID not found");
      return;
    }

    final ImageUploadController imageUploadController =
        Get.find<ImageUploadController>();

    CommonBottomSheet.show(
      body: SafeArea(
        bottom: true,
        top: false,
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: AppColors.white,
              ),
              title: Text(
                "Camera",
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.white, fontSize: 14),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpdateImage(
                    ImageSource.camera, uuid, imageUploadController);
              },
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: AppColors.white,
                ),
                title: Text("Gallery",
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: AppColors.white, fontSize: 14)),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndUpdateImage(
                      ImageSource.gallery, uuid, imageUploadController);
                },
              ),
            ),
          ],
        ),
      ),
      constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width,
          maxHeight: MediaQuery.of(context).size.height),
    );
  }

  Future<void> _pickAndUpdateImage(ImageSource source, String uuid,
      ImageUploadController imageUploadController) async {
    try {
   
      isImageUploading = true;
      update([imageUploadWidgetKey]);

      final XFile? pickedFile = await imageUploadController.pickImage(source);

      if (pickedFile != null) {
        String? uploadedUrl = imageUploadController.uploadedImageUrl;

        if (uploadedUrl.isNotEmpty) {
          await updateProfileData(uuid, uploadedUrl, false);

          _profileUserResponseData?.user?.profileImage = uploadedUrl;
          update([profileUserDataWidgetKey]);
        } else {
          ToastServices.error(
              "Error", "Failed to upload image. Please try again.");
        }
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to update profile image. Please try again.");
    } finally {
      isImageUploading = false;
      update([imageUploadWidgetKey]);
    }
  }

  String? activeTooltipValue;
  String topTooltip = 'topTooltip';
  OverlayEntry? _tooltipOverlay;

  void _showOverlayTooltip(BuildContext context, String value, double maxWidth,
      LayerLink layerLink) {
    hidetooltip();

    _tooltipOverlay = OverlayEntry(
      builder: (_) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: hidetooltip,
              behavior: HitTestBehavior.translucent,
              child: Container(),
            ),
          ),
          CompositedTransformFollower(
            link: layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, 24),
            child: Material(
              color: AppColors.transparent,
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  value,
                  style: AppTextStyle.mediumHeader
                      .copyWith(color: AppColors.white, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_tooltipOverlay!);
  }

  void toggleTooltip({
    required BuildContext context,
    required String value,
    required double maxWidth,
    required LayerLink layerLink,
  }) {
    if (activeTooltipValue == value) {
      hidetooltip();
    } else {
      activeTooltipValue = value;
      _showOverlayTooltip(context, value, maxWidth, layerLink);
    }
  }

  void hidetooltip() {
    _tooltipOverlay?.remove();
    _tooltipOverlay = null;
    activeTooltipValue = null;
  }
  String getAttendanceType(UserMapping? userMapping) {
    if (userMapping == null) return '-';

    List<String> activeTypes = [];

    if (userMapping.isGeofencing == true) {
      activeTypes.add('Geofencing');
    }
    if (userMapping.isRemote == true) {
      activeTypes.add('Remote');
    }
    if (userMapping.isMachinePunch == true) {
      activeTypes.add('Machine Punch');
    }
    if (userMapping.isIpAddressBased == true) {
      activeTypes.add('IP Based');
    }
    if (userMapping.isRemoteTracker == true) {
      activeTypes.add('Remote Tracker');
    }

    return activeTypes.isEmpty ? '-' : activeTypes.join(', ');
  }

  Future<void> updateUserAvailability(int availability) async {
    try {
      final int previousAvailability = 
          _profileUserResponseData?.user?.userMappings?.first.userAvailability ?? 1;
      
      _profileUserResponseData?.user?.userMappings?.first.userAvailability = availability;
      update([profileUserDataWidgetKey]);
      
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

    final Map<String, dynamic> payload = await DeviceHelper().generateAvailabilityPayload(
        userId,
        availability,
      );
    

      final bool success = await _profileRepo.userAvailability(
        clientId,
        userId,
        payload,
      );

      if (success) {
        GetStorage().write('user_availability', availability);

        try {
          final ImageUploadController imageController =
              Get.find<ImageUploadController>();
          imageController.update(['profileImage']);
        } catch (e) {}

        ToastServices.success("Success", "Availability status updated!");
      } else {
        _profileUserResponseData?.user?.userMappings?.first.userAvailability = 
            previousAvailability;
        update([profileUserDataWidgetKey]);
        ToastServices.error("Error", "Failed to update availability status");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "An error occurred while updating availability");
      update([profileUserDataWidgetKey]);
    }
  }
  Future<void> handleLogoutWithAvailability() async {
    try {
    final String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientId != null && clientId.isNotEmpty) {
      final Map<String, dynamic> offlinePayload = await DeviceHelper().generateAvailabilityPayload(
          userId,
          4,
        );

        await _profileRepo.userAvailability(clientId, userId, offlinePayload);
      }
  } catch (e) {
  }
  }
}
