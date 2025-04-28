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

  void backScreenFunction() {
    // Clear the captured image
    capturedImage = null;

    // Reinitialize camera with front camera
    if (cameras.isNotEmpty && cameras.length > 1) {
      _disposeCamera();
      initializeFrontCamera();
    }

    // Navigate back
    LocalStorageKeyStrings.appNavKey.currentContext?.pop();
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
      debugPrint('Error initializing camera: $e');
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
      debugPrint('Error initializing front camera: $e');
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
      debugPrint('Error initializing camera: $e');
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
  Future<void> takePicture() async {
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
        await _uploadCapturedImage(capturedImage!);
      }
    } catch (e) {
      isCapturing = false;
      update([captureButtonId]);
      debugPrint('Error taking picture: $e');
      ToastServices.error(
          "Error", "Failed to capture image. Please try again.");
    }
  }

  // Upload captured image to server and process the response
Future<void> _uploadCapturedImage(File imageFile) async {
  isProcessingAttendance = true;
  showLoadingDialog();
  try {
    // Set the image file in ImageUploadController for UI preview
    _imageUploadController.imageFile = imageFile;
    _imageUploadController.update(['profileImage']);

    // Prepare data for face attendance API
    final String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    if (userId == null || userId.isEmpty) {
      ToastServices.error("Error", "User ID not found. Please login again.");
      return;
    }
    debugPrint('Uploading image with userId: $userId');
    
    // Call the API to mark face attendance
    final result = await _scannerRepo.searchEmployee(imageFile);
    
    if (result['success'] == true) {
      final employeeData = result['data'];
      
      // Get the proper mode and action for attendance
      final String mode = "in_time"; // or out_time based on your logic
      final String action = "punch_in"; // or punch_out based on your logic
      
      // Extract shift_id from the employee data (adjust according to your API response structure)
      final String shiftId = employeeData['shift_id'] ?? "1";
      
      // Call punch in/out API
      final punchResult = await puntchInOut(mode, action, shiftId);
      
       if (punchResult) {
        // Prepare data for the result screen
        final Map<String, dynamic> attendanceData = {
          'imageFilePath': imageFile.path, // Pass the local image file path
          'name': employeeData['name'] ?? 'UNKNOWN',
          'position': employeeData['department'] ?? 'EMPLOYEE',
          'userId': employeeData['user_id'] ?? '',
          'shiftId': employeeData['shift_id'] ?? '',
          'date': DateTime.now().toString(),
          'time': DateTime.now().toString(),
          'status': mode == 'in_time' ? 'In Office' : 'Out Office',
          'message': 'You are marked present now'
        };
        
        // Navigate to the result screen
        Get.toNamed(AppRouter.scnnerDataShowScreen, arguments: attendanceData);
        
        // Display success message
        ToastServices.success("Success", "Attendance marked successfully");
      }
    } else {
      ToastServices.error("Error", result['message'] ?? "Failed to recognize face");
    }
  } catch (e) {
    debugPrint("Error in _uploadCapturedImage: $e");
    ToastServices.error("Error", "Failed to process image. Please try again.");
  } finally {
    // Regardless of success or failure:
    hideLoadingDialog();
    isProcessingAttendance = false;
    
    // Clear the captured image
    capturedImage = null;
    
    // Reinitialize camera with front camera
    if (cameras.isNotEmpty) {
      await initializeFrontCamera();
    }
    
    // Update UI to reflect camera is ready again
    update([cameraViewId, captureButtonId]);
  }
}
Future<bool> puntchInOut(String mode, String action, String shiftId) async {
  try {
    showLoadingDialog();
    // Get current location
    LocationData? locationData = await _getCurrentLocation();

    final now = DateTime.now();
    final isoFormattedTime = now.toIso8601String();
    
    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    final String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    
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

    final response = await _scannerRepo.puntchInOut(
      data: data,
      client_id: clientId,
      user_id: userId
    );
    
    if (response['success'] == true) {
      ToastServices.success("Success", response['message'].toString());
      return true;
    } else {
      ToastServices.error("Error", response['message'].toString());
      return false;
    }
  } catch (e) {
    debugPrint("Error in puntchInOut: $e");
    ToastServices.error("Error", e.toString());
    return false;
  } finally {
    hideLoadingDialog();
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
      debugPrint('Error getting location: $e');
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