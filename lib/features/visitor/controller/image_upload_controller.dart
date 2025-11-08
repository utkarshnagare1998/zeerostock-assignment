import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/dependency_locator.dart';
import 'package:office_book_app/utils/logger_service.dart';
import 'package:office_book_app/utils/networks/network_service.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';

class ImageUploadController extends GetxController {
  final ImagePicker imagePicker = ImagePicker();
  File? imageFile;
  bool isLoading = false;
  String uploadedImageUrl = "";
  
  // Configuration constants
  static const int maxFileSizeInBytes = 5 * 1024 * 1024; // 5MB
  static const int imageQuality = 20; // Reduced quality for smaller file size
  static const int maxWidth = 800;
  static const int maxHeight = 800;
  
  // Add your service instance here - replace with your actual service
  final NetworkService _service = getIt<NetworkService>();

  void clearImage() {
    imageFile = null;
    uploadedImageUrl = "";
    isLoading = false;
    update(['profileImage']);
    LoggerService.log('Image data cleared');
  }

  @override
  void onInit() {
    super.onInit();
    uploadedImageUrl = GetStorage().read(LocalStorageKeyStrings.profileImage) ?? "";
  }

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

  Future<XFile?> pickImage(ImageSource source) async {
    try {
      isLoading = true;
      update(['profileImage']);

      final XFile? pickedFile = await imagePicker.pickImage(
        source: source,
        imageQuality: imageQuality,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
      );

      if (pickedFile != null) {
        final fileSize = await File(pickedFile.path).length();
        LoggerService.log('Original file size: ${(fileSize / (1024 * 1024)).toStringAsFixed(2)} MB');
        
        if (fileSize > maxFileSizeInBytes) {
          _handleError('Image file is too large (${(fileSize / (1024 * 1024)).toStringAsFixed(2)} MB). Please try a smaller image or take a new photo.');
          return null;
        }

        imageFile = File(pickedFile.path);
        await _uploadImageFile(pickedFile.path);
        update(['profileImage']); 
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
        imageQuality: imageQuality,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
      );

      if (pickedFile != null) {
        // Check file size before processing
        final fileSize = await File(pickedFile.path).length();
        LoggerService.log('Original file size: ${(fileSize / (1024 * 1024)).toStringAsFixed(2)} MB');
        
        if (fileSize > maxFileSizeInBytes) {
          _handleError('Image file is too large (${(fileSize / (1024 * 1024)).toStringAsFixed(2)} MB). Please try a smaller image or take a new photo.');
          return;
        }

        imageFile = File(pickedFile.path);
        await _uploadImageFile(pickedFile.path);
        update(['profileImage']);
      } else {
        _showToast('Info', 'No image selected');
      }
    } catch (e) {
      _handleError(e.toString());
    }
  }

  // Method to upload image using the new API
  Future<void> _uploadImageFile(String filePath) async {
    try {
      isLoading = true;
      update(['profileImage']);

      String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId) ?? '';
      if (userId.isEmpty) {
        _handleError("User ID not found");
        return;
      }

      // Final file size check before upload
      final fileSize = await File(filePath).length();
      LoggerService.log('Final file size before upload: ${(fileSize / (1024 * 1024)).toStringAsFixed(2)} MB');
      
      if (fileSize > maxFileSizeInBytes) {
        _handleError("File is still too large after compression. Please try a different image.");
        return;
      }

      final response = await _uploadUserProfileImage(
        userId: userId,
        filePath: filePath,
        onProgress: (progress) {
          LoggerService.log('Upload progress: ${(progress * 100).toStringAsFixed(1)}%');
        },
      );
      LoggerService.log("response: $response");

      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data != null && data['key'] != null) {
          uploadedImageUrl = data['key'];
          
          await GetStorage().write(LocalStorageKeyStrings.profileImage, uploadedImageUrl);
          
          LoggerService.log("Image uploaded successfully: $uploadedImageUrl");
          ToastServices.success("Success", "Image uploaded successfully");
          update(['profileImage']);
          update();
        } else {
          _handleError("Invalid response format");
        }
      } else {
        // Handle specific error messages
        if (response != null && response['message'] != null) {
          if (response['message'].toString().contains('Too Large')) {
            _handleError("Image file is too large. Please try a smaller image.");
          } else {
            _handleError(response['message'].toString());
          }
        } else {
          _handleError("Failed to upload image");
        }
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('413') || errorMessage.contains('Too Large')) {
        _handleError("Image file is too large. Please try a smaller image.");
      } else {
        _handleError(errorMessage);
      }
    } finally {
      isLoading = false;
      update(['profileImage']);
    }
  }

  Future<dynamic> _uploadUserProfileImage({
    required String userId,
    required String filePath,
    Function(double progress)? onProgress,
  }) async {
    try {
      log("Uploading profile image for user: $userId");
      
      final response = await _service.postFileRequest(
        "/auth/api/public/user/$userId/upload",
        filePath: filePath,
        onProgress: onProgress,
      );
      
      return response;
      
    } catch (e) {
      LoggerService.log("Failed to upload profile image: $e");
      rethrow;
    }
  }

  // Helper method to handle error
  void _handleError(String errorMessage) {
    isLoading = false;
    imageFile = null; 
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
  File? get currentImageFile => imageFile;
}