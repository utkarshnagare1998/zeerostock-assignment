import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../model/profile_user_model.dart';
import '../repo/profile_repo.dart';

class ProfileController extends GetxController {
  static const String profileUserDataWidgetKey = 'profileUserDataWidgetKey';
static const String checkApplyScreen = 'checkApplyScreen';

final ProfileRepo _profileRepo = ProfileRepo();
ProfileUserModel? _profileUserResponseData;
bool isLoading = false;

ProfileUserModel? get profileUserDataResponse => _profileUserResponseData;

@override
void onInit() {
  super.onInit();
  getAllProfileUserData(onSuccess: () {});
}

Future<void> getAllProfileUserData({required Function() onSuccess}) async {
  try {
    isLoading = true;
    update([profileUserDataWidgetKey]);

    String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
    if (userId != null) {
      final data = {"userId": userId};
      _profileUserResponseData = await _profileRepo.getProfileUserData(data: data);
      onSuccess();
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

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      profileImage.value = File(pickedFile.path);
      update();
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
