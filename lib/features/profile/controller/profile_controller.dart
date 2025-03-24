import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';

class ProfileController extends GetxController {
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
