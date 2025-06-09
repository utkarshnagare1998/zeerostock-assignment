import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/networks/toast_services/toast_services.dart';

class ImageUploadController extends GetxController {
  final ImagePicker imagePicker = ImagePicker();
  File? imageFile;
  bool isLoading = false;
  String uploadedImageUrl = "";

  // Method to clear the uploaded image
  void clearImage() {
    imageFile = null;
    uploadedImageUrl = "";
    isLoading = false;
    update(['profileImage']);
    log('Image data cleared');
  }

  @override
  void onInit() {
    super.onInit();
    uploadedImageUrl = GetStorage().read(LocalStorageKeyStrings.profileImage);
  }

  // Method to show the dialog to choose the image source
  Future<ImageSource?> _showImageSourceDialog(BuildContext context) async {
    return await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundColor,
        title: Text('Select Image Source',
            style: AppTextStyle.largeHeader.copyWith(color: AppColors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: Text('Camera',
                style: AppTextStyle.mediumHeader
                    .copyWith(color: AppColors.parentBgColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: Text('Gallery',
                style: AppTextStyle.mediumHeader
                    .copyWith(color: AppColors.parentBgColor)),
          ),
        ],
      ),
    );
  }

  // Updated method to match the signature used in ProfileController
  Future<XFile?> pickImage(ImageSource source) async {
    try {
      isLoading = true;
      update(['profileImage']);

      final XFile? pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: 50,
      );

      if (pickedFile != null) {
        imageFile = File(pickedFile.path);
        update(['profileImage']); // Update UI

        // Process the image for upload and wait for completion
        await _processImage(pickedFile);

        return pickedFile;
      } else {
        _showToast('Info', 'No image selected');
        return null;
      }
    } catch (e) {
      _handleError(e.toString());
      return null;
    } finally {
      isLoading = false;
      update(['profileImage']);
    }
  }

  // Keep the old method for backward compatibility
  Future<void> pickImageWithContext(
    BuildContext context,
    int index,
  ) async {
    try {
      final imageSource = await _showImageSourceDialog(context);
      if (imageSource == null) return;

      final XFile? pickedFile = await imagePicker.pickImage(
        source: imageSource,
        imageQuality: 50,
      );

      if (pickedFile != null) {
        imageFile = File(pickedFile.path);
        update(['profileImage']); // Update UI
        _processImage(pickedFile, index: index); // Process the image for upload
      } else {
        _showToast('Info', 'No image selected');
      }
    } catch (e) {
      _handleError(e.toString());
    }
  }

  // Method to process the selected image
  Future<void> _processImage(XFile pickedFile, {int index = 0}) async {
    try {
      isLoading = true;
      update(['profileImage']);

      final filePath = pickedFile.path;
      final bytes = await pickedFile.readAsBytes();
      final mimeType = lookupMimeType(filePath) ?? 'image/jpeg';

      await getImageUrl(
        imageName: filePath.split('/').last,
        imageType: mimeType,
        bytes: bytes,
        index: index,
      );
    } catch (e) {
      _handleError(e.toString());
    }
  }

  // Method to request a signed URL for the image upload
  Future<void> getImageUrl({
    required String imageName,
    required String imageType,
    required Uint8List bytes,
    required int index,
  }) async {
    try {
      isLoading = true;
      update(['profileImage']);

      Dio dio = Dio();
      final String url =
          "doc-upload/signed-url?fileName=$imageName&fileType=$imageType&public=true&action=write";
      final response = await dio.get('https://api.baap.company/$url');

      log('API Response: ${response.data}');

      if (response.data != null) {
        final uploadUrl = response.data['url'];
        if (uploadUrl != null && uploadUrl.isNotEmpty) {
          await _uploadImage(
            uploadUrl,
            imageType,
            bytes,
            imageName,
            index,
          );
        } else {
          _handleError("No signed URL returned from API.");
        }
      } else {
        _handleError("Failed to get signed URL for image upload.");
      }
    } catch (e) {
      _handleError(e.toString());
    }
  }

  // Method to upload the image to the server
  Future<void> _uploadImage(
    String uploadUrl,
    String fileType,
    Uint8List fileDataBinary,
    String? imageName,
    int index,
  ) async {
    try {
      final Uri url = Uri.parse(uploadUrl);

      Dio dioClient = Dio();
      final response = await dioClient.put(
        url.toString(),
        data: fileDataBinary,
        options: Options(
          contentType: fileType,
          headers: {
            'Accept': "*/*",
            'Content-Length': fileDataBinary.length.toString(),
            'Connection': 'keep-alive',
          },
        ),
      );

      if (response.statusCode == 200) {
        log("File uploaded successfully");
        // Get the image URL without query parameters
        uploadedImageUrl = url.toString().split('?')[0];
        isLoading = false;
        update(['profileImage']);
        ToastServices.success("Success", "Image uploaded successfully");
      } else {
        _showToast(
            "Error", "Image upload failed, status: ${response.statusCode}");
      }
    } catch (e) {
      log("Error uploading image: $e");
      _showToast("Error", "Image upload failed");
    } finally {
      isLoading = false;
      update(['profileImage']);
    }
  }

  // Helper method to handle error
  void _handleError(String errorMessage) {
    isLoading = false;
    update(['profileImage']);
    _showToast("Error", errorMessage);
  }

  // Helper method to show toast messages
  void _showToast(String title, String message) {
    ToastServices.error(title, message);
  }

  // Check if we have an image (either file or URL)
  bool get hasImage => imageFile != null || uploadedImageUrl.isNotEmpty;

  // Get the current image URL or empty string
  String get currentImageUrl => uploadedImageUrl;
}
