import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:office_book_app/utils/navigation/route_manager.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../model/profile_user_model.dart';
import '../repo/profile_repo.dart';
import 'package:go_router/go_router.dart';

class ProfileController extends GetxController {
  static const String profileUserDataWidgetKey = 'profileUserDataWidgetKey';
  static const String editProfileWidgetKey = 'editProfileWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';

  final ProfileRepo _profileRepo = ProfileRepo();
  ProfileUserModel? _profileUserResponseData;
  bool isLoading = false;
  bool isEditing = false;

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

  Future<void> getAllProfileUserData() async {
    try {
      isLoading = true;
      update([profileUserDataWidgetKey]);
      String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
      if (userId != null) {
        final data = {"userId": userId};
        _profileUserResponseData = await _profileRepo.getProfileUserData();
      }
      isLoading = false;
      update([profileUserDataWidgetKey]);
    } catch (e) {
      isLoading = false;
      update([profileUserDataWidgetKey]);
      ToastServices.error("Error", "Something went wrong. Please try again later.");
    }
  }

  var profileImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  void navigateToEditProfile() {
    _initializeEditControllers();
    LocalStorageKeyStrings.appNavKey.currentContext?.push(AppRouter.editProfileScreen);
  }

  void _initializeEditControllers() {
    if (_profileUserResponseData != null) {
      firstNameController.text = _profileUserResponseData!.firstName ?? '';
      lastNameController.text = _profileUserResponseData!.lastName ?? '';
      phoneController.text = _profileUserResponseData!.phone ?? '';
      emailController.text = _profileUserResponseData!.email ?? '';
      
      if (_profileUserResponseData!.officialInformation != null && 
          _profileUserResponseData!.officialInformation!.isNotEmpty) {
        empIdController.text = _profileUserResponseData!.officialInformation![0].employeeId ?? '';
        departmentController.text = _profileUserResponseData!.officialInformation![0].department ?? '';
        roleController.text = _profileUserResponseData!.officialInformation![0].role ?? '';
        managerController.text = _profileUserResponseData!.officialInformation![0].department ?? ''; // Assuming manager is stored in department
      }
          }
    update([editProfileWidgetKey]);
  }

  Future<void> updateProfileData() async {
    try {
      isEditing = true;
      update([editProfileWidgetKey]);
      final Map<String, dynamic> updateData = {
        "firstName": firstNameController.text,
        "lastName": lastNameController.text,
        "phone": phoneController.text,
        "email": emailController.text,
        "address": addressController.text,
        "officialInformation": [
          {
            "employeeId": empIdController.text,
            "department": departmentController.text,
            "role": roleController.text,
            "manager": managerController.text
          }
        ]
      };

      debugPrint("===== PROFILE UPDATE DATA =====");
      updateData.forEach((key, value) {
        if (key != "officialInformation") {
          debugPrint("$key: $value");
        } else {
          debugPrint("$key: ${updateData['officialInformation']}");
        }
      });
      if (profileImage.value != null) {
        debugPrint("Profile Image: ${profileImage.value!.path}");
      }
      debugPrint("===============================");
      
      await _profileRepo.updateProfileUserData(updateData);
      
      await getAllProfileUserData();
      
      isEditing = false;
      update([editProfileWidgetKey]);
      ToastServices.success("Success", "Profile updated successfully!");
      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    } catch (e) {
      isEditing = false;
      update([editProfileWidgetKey]);
      ToastServices.error("Error", "Failed to update profile. Please try again.");
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      profileImage.value = File(pickedFile.path);
      update([editProfileWidgetKey]);
    }
  }

  void showImagePickerDialog(BuildContext context) {
    CommonBottomSheet.show(
      body: Wrap(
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
              pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.photo_library,
              color: AppColors.white,
            ),
            title: Text("Gallery",
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.white, fontSize: 14)),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.gallery);
            },
          ),
        ],
      ),
      constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width,
          maxHeight: MediaQuery.of(context).size.height),
    );
  }
}