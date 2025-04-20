import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/navigation/route_manager.dart';
import '../../visitor/controller/image_upload_controller.dart';

class ScannerController extends GetxController {
  static const String textFieldFocusId = 'textFieldFocus';
  final FocusNode textFieldFocus = FocusNode();
  
  // Add ImageUploadController
  final ImageUploadController imageUploadController = Get.put(ImageUploadController());

  void backScreenFunction() {
    Future.delayed(const Duration(seconds: 5), () {
      // Clear the captured image
      capturedImage = null;

      // Reinitialize camera with front camera
      if (cameras.length > 1) {
        cameraController?.dispose();
        initializeFrontCamera();
      }

      LocalStorageKeyStrings.appNavKey.currentContext?.pop();
    });
  }

  void requestTextFieldFocus() {
    if (!textFieldFocus.hasFocus) {
      textFieldFocus.requestFocus();
      update([textFieldFocusId]);
    }
  }

  /// this is for camera
  static const String cameraViewId = 'camera_view';
  static const String captureButtonId = 'capture_button';

  CameraController? cameraController;
  List<CameraDescription> cameras = [];
  bool isCameraInitialized = false;
  File? capturedImage;
  bool isCapturing = false;

  @override
  void onInit() {
    super.onInit();
    requestCameraPermission();
  }

  Future<void> requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      initializeCamera();
    } else {
      // Show dialog to explain why camera permission is needed
      Get.dialog(
        AlertDialog(
          title: const Text('Camera Permission Required'),
          content: const Text(
              'This feature requires camera access. Please grant camera permission in your device settings.'),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> initializeCamera() async {
    // Get available cameras
    cameras = await availableCameras();
    if (cameras.isEmpty) return;

    // Initialize controller with the first (back) camera
    cameraController = CameraController(
      cameras[0],
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await cameraController!.initialize();
      isCameraInitialized = true;
      update([cameraViewId]);
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  Future<void> initializeFrontCamera() async {
    if (cameras.isEmpty || cameras.length < 2) {
      // If front camera isn't available, initialize the back camera
      initializeCamera();
      return;
    }

    // Find front camera
    CameraDescription? frontCamera;
    for (var camera in cameras) {
      if (camera.lensDirection == CameraLensDirection.front) {
        frontCamera = camera;
        break;
      }
    }

    // If front camera isn't found, use the default camera
    frontCamera ??= cameras[0];

    // Initialize controller with the front camera
    cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await cameraController!.initialize();
      isCameraInitialized = true;
      update([cameraViewId]);
    } catch (e) {
      debugPrint('Error initializing front camera: $e');
    }
  }

  Future<void> takePicture() async {
    if (cameraController == null ||
        !cameraController!.value.isInitialized ||
        isCapturing) {
      return;
    }

    isCapturing = true;
    update([captureButtonId]);

    try {
      final XFile photo = await cameraController!.takePicture();
      capturedImage = File(photo.path);
      isCapturing = false;
      update([cameraViewId, captureButtonId]);

      // Upload the captured image using ImageUploadController
      if (capturedImage != null) {
        await _uploadCapturedImage(capturedImage!);
      }
    } catch (e) {
      isCapturing = false;
      update([captureButtonId]);
      debugPrint('Error taking picture: $e');
    }
  }

  // New method to upload the captured image
  Future<void> _uploadCapturedImage(File imageFile) async {
    showLoadingDialog();
    try {
      // Set the image file in ImageUploadController
      imageUploadController.imageFile = imageFile;
      imageUploadController.update(['profileImage']);
      
      // Get file metadata
      final String imageName = imageFile.path.split('/').last;
      final mimeType = 'image/jpeg'; // Default to JPEG or determine from file
      final bytes = await imageFile.readAsBytes();
      
      // Process the image for upload (index 0 for profile image)
      await imageUploadController.getImageUrl(
        imageName: imageName,
        imageType: mimeType,
        bytes: bytes,
        index: 0,
      );
      hideLoadingDialog();  
      // After successful upload, navigate to the next screen with the URL
      if (imageUploadController.uploadedImageUrl.isNotEmpty) {
        // Using the GoRouter from your original code
        LocalStorageKeyStrings.appNavKey.currentContext?.push(
          AppRouter.scnnerDataShowScreen,
          extra: {
            'imagePath': capturedImage!.path,
            'imageUrl': imageUploadController.uploadedImageUrl,
          },
        );
      }
    } catch (e) {
      debugPrint('Error uploading image: $e');
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }
}