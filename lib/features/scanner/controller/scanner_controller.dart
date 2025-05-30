import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:location/location.dart' as loc;
import 'package:location/location.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../visitor/controller/image_upload_controller.dart';
import '../repo/scanner_repo.dart';
import 'package:go_router/go_router.dart';

class ScannerController extends GetxController {
  static const String textFieldFocusId = 'textFieldFocus';
  static const String cameraViewId = 'camera_view';
  static const String captureButtonId = 'capture_button';
  final String punchInKey = 'punchInKey';

  // Focus node for the RFID text field
  final FocusNode textFieldFocus = FocusNode();

  // Dependencies
  final ImageUploadController _imageUploadController =
      Get.put(ImageUploadController());
  final ScannerRepo _scannerRepo = ScannerRepo();

  // Camera state variables
  CameraController? cameraController;
  List<CameraDescription> cameras = [];
  bool isCameraInitialized = false;
  File? capturedImage;
  bool isCapturing = false;
  bool isProcessingAttendance = false;

  @override
  void onInit() {
    super.onInit();
    requestCameraPermission();
  }

  void requestTextFieldFocus() {
    if (!textFieldFocus.hasFocus) {
      textFieldFocus.requestFocus();
      update([textFieldFocusId]);
    }
  }

  void backScreenFunction() async {
  // Clear the captured image
  capturedImage = null;

  // Reinitialize camera with front camera
  if (cameras.isNotEmpty && cameras.length > 1) {
    _disposeCamera();
    await initializeFrontCamera();  // Ensure the camera is initialized before navigating
  }

  // Navigate back (check if the context is valid)
  if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
  } else {
    LoggerService.log('Navigation context is null.');
  }
}


  // Camera permission handling
  Future<void> requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      await initializeCamera();
    } else {
      _showCameraPermissionDialog();
    }
  }

  void _showCameraPermissionDialog() {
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

  // Camera initialization
  Future<void> initializeCamera() async {
    try {
      // Get available cameras
      cameras = await availableCameras();
      if (cameras.isEmpty) {
        ToastServices.error("Error", "No camera found on this device");
        return;
      }

      // Initialize with front camera for face detection
      await initializeFrontCamera();
    } catch (e) {
      LoggerService.log('Error initializing camera: $e');
      ToastServices.error("Error", "Failed to initialize camera");
    }
  }

  Future<void> initializeFrontCamera() async {
    try {
      if (cameras.isEmpty) {
        await initializeCamera();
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
      await _initializeCameraWithDescription(frontCamera ?? cameras[0]);
    } catch (e) {
      LoggerService.log('Error initializing front camera: $e');
      ToastServices.error("Error", "Failed to initialize front camera");
    }
  }

  Future<void> _initializeCameraWithDescription(
      CameraDescription cameraDescription) async {
    // Dispose of the previous controller if it exists
    _disposeCamera();

    // Create new controller
    cameraController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      // Initialize the controller
      await cameraController!.initialize();
      isCameraInitialized = true;
      update([cameraViewId]);
    } catch (e) {
      LoggerService.log('Error initializing camera: $e');
      isCameraInitialized = false;
      update([cameraViewId]);
      ToastServices.error("Error", "Failed to initialize camera");
    }
  }

  void _disposeCamera() {
    if (cameraController != null) {
      if (cameraController!.value.isInitialized) {
        cameraController!.dispose();
      }
      cameraController = null;
    }
    isCameraInitialized = false;
  }

  // Image capture and processing
  Future<void> takePicture(String mode, String action) async {
    if (cameraController == null ||
        !cameraController!.value.isInitialized ||
        isCapturing ||
        isProcessingAttendance) {
      return;
    }

    try {
      isCapturing = true;
      update([captureButtonId]);

      // Capture image with maximum quality
      final XFile photo = await cameraController!.takePicture();
      capturedImage = File(photo.path);

      isCapturing = false;
      update([cameraViewId, captureButtonId]);

      // Upload the captured image
      if (capturedImage != null) {
        await _uploadCapturedImage(capturedImage!,mode,action);
      }
    } catch (e) {
      isCapturing = false;
      update([captureButtonId]);
      LoggerService.log('Error taking picture: $e');
      ToastServices.error(
          "Error", "Failed to capture image. Please try again.");
    }
  }

  // Upload captured image to server and process the response
Future<void> _uploadCapturedImage(File imageFile,String mode, String action) async {
  isProcessingAttendance = true;
  showLoadingDialog();
  try {
    if (imageFile == null || !(await imageFile.exists())) {
      ToastServices.error("Error", "Image file not found. Please capture again.");
      return;
    }

    _imageUploadController.imageFile = imageFile;
    _imageUploadController.update(['profileImage']);

    final String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    if (userId == null || userId.isEmpty) {
      ToastServices.error("Error", "User ID not found. Please login again.");
      return;
    }
    LoggerService.log('Uploading image with userId: $userId');

    final result = await _scannerRepo.searchEmployee(imageFile);
    
    if (result['success'] == true) {
      final employeeData = result['data'];

      // final String mode = "in_time";
      // final String action = "punch_in";
      final String shiftId = employeeData['shift_id'] ?? "1";
      
      final punchResult = await puntchInOut(mode, action, shiftId);
      
      if (punchResult) {
        hideLoadingDialog();
LocalStorageKeyStrings.appNavKey.currentContext?.push(
  AppRouter.scnnerDataShowScreen,
  extra: {
    'imageFilePath': imageFile, 
    'name':employeeData['name'] ?? "Unknown",
    'position': employeeData['department'] ?? "Unknown",
    'status': "In Office",
    'message': "You are successfully marked present",
    'date': DateTime.now().toString(),
    'time': DateTime.now().toString(),
  },
);
        ToastServices.success("Success", "Attendance marked successfully");
        return;
      }
    } else {
            hideLoadingDialog();
      ToastServices.error("Error", result['message'] ?? "Failed to recognize face");
    }
  } catch (e, stackTrace) {
          hideLoadingDialog();
    LoggerService.log("Error in _uploadCapturedImage: $e");
    LoggerService.log("StackTrace: $stackTrace");
    ToastServices.error("Error", "Failed to process image. Please try again.");
  } finally {
    if (Get.isDialogOpen ?? false) {
      hideLoadingDialog();
    }
    isProcessingAttendance = false;
    capturedImage = null;
    if (cameras.isNotEmpty) {
      await initializeFrontCamera();
    }
    update([cameraViewId, captureButtonId]);
  }
}

Future<bool> puntchInOut(String mode, String action, String shiftId) async {
  try {
    // showLoadingDialog();
    // Get current location
    LocationData? locationData = await _getCurrentLocation();

    final now = DateTime.now();
    final isoFormattedTime = now.toIso8601String();
    
    final String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    
    Map<String, dynamic> data = {
      mode: isoFormattedTime,
      "client_id": clientId,
      "user_id": userId,
      "action": action,
      "shift_id": shiftId
    };

    // Add location data if available
    if (locationData != null &&
        locationData.latitude != null &&
        locationData.longitude != null) {
      data["latitude"] = locationData.latitude.toString();
      data["longitude"] = locationData.longitude.toString();
    }

    if (mode == "in_time") {
      data["location_type"] = "office";
    }

    print("Data to send: $data");
    final response = await _scannerRepo.puntchInOut(
      data: data,
      clientId: clientId,
      userId: userId, 
    );
    
    if (response['success'] == true) {
      ToastServices.success("Success", response['message'].toString());
      return true;
    } else {
          hideLoadingDialog();
      ToastServices.error("Error", response['message'].toString());
      return false;
    }
  } catch (e) {
    hideLoadingDialog();
    LoggerService.log("Error in puntchInOut: $e");
    ToastServices.error("Error", e.toString());
    return false;
  } finally {
    update([punchInKey]);
  }
}
  final loc.Location location = loc.Location();

  Future<loc.LocationData?> _getCurrentLocation() async {
    bool _serviceEnabled;

    // Check if location service is enabled
    _serviceEnabled = await location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await location.requestService();
      if (!_serviceEnabled) {
        ToastServices.error("Error", "Location services are disabled.");
        return null;
      }
    }

    // Check and request location permission
    loc.PermissionStatus _permissionGranted = await location.hasPermission();
    if (_permissionGranted == loc.PermissionStatus.denied) {
      _permissionGranted = await location.requestPermission();
      if (_permissionGranted != loc.PermissionStatus.granted) {
        ToastServices.error("Error", "Location permission not granted.");
        return null;
      }
    }

    // Get the location
    try {
      return await location.getLocation();
    } catch (e) {
      LoggerService.log('Error getting location: $e');
      return null;
    }
  }

  @override
  void onClose() {
    _disposeCamera();
    textFieldFocus.dispose();
    super.onClose();
  }
}