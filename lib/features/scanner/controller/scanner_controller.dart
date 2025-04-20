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
  final ImageUploadController _imageUploadController = Get.put(ImageUploadController());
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

  Future<void> _initializeCameraWithDescription(CameraDescription cameraDescription) async {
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
      ToastServices.error("Error", "Failed to capture image. Please try again.");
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
      final String? userId = LocalStorageKeyStrings.loggedInUserId;
      final String? clientId = LocalStorageKeyStrings.clientId;
      
      if (userId == null || userId.isEmpty) {
        hideLoadingDialog();
        isProcessingAttendance = false;
        ToastServices.error("Error", "User ID not found. Please login again.");
        return;
      }
      
      debugPrint('Uploading image with userId: $userId');
      
      // Call the API to mark face attendance
      final result = await _scannerRepo.markFaceAttendace(
        imageFile: imageFile,
        userId: userId,
        clientId: clientId,
      );
      
      if (result['success']) {
        // Extract client ID from the response if available
        var responseData = result['response'];
        String? responseClientId;
        
        // Check if response has client_id
        if (responseData != null && responseData is Map<String, dynamic>) {
          // Try to get client_id from various possible locations in the response
          responseClientId = responseData['client_id'] ?? 
                             responseData['clientId'] ?? 
                             responseData['data']?['client_id'] ?? 
                             responseData['data']?['clientId'];
          
          debugPrint('Extracted client ID from response: $responseClientId');
          
          // If client ID is found in response, call punchInOut
          if (responseClientId != null && responseClientId.isNotEmpty) {
            // Store the client ID for future use if needed
            GetStorage().write(LocalStorageKeyStrings.clientId, responseClientId);
            
            // Call punchInOut with "in_time" mode and "attendance" action
            final punchResult = await puntchInOut("in_time", "attendance");
            
            // Only hide loading dialog after punch in/out process
            hideLoadingDialog();
            isProcessingAttendance = false;
            
            if (punchResult) {
              // Show success message
              ToastServices.success("Success", "Attendance and punch-in marked successfully");
              
              // Navigate to the next screen with the response
              if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
                LocalStorageKeyStrings.appNavKey.currentContext?.push(
                  AppRouter.scnnerDataShowScreen,
                  extra: {
                    'imagePath': imageFile.path,
                    'response': result['response'],
                    'punchInStatus': true,
                  },
                );
              }
            } else {
              // Show specific error for punch in/out
              ToastServices.error(
                "Punch-In Failed", 
                "Face attendance was successful but punch-in failed. Please try again."
              );
            }
          } else {
            // No client ID found in response, just hide loading and navigate
            hideLoadingDialog();
            isProcessingAttendance = false;
            
            // Show success message
            ToastServices.success("Success", "Attendance marked successfully");
            
            // Navigate without punch in/out
            if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                AppRouter.scnnerDataShowScreen,
                extra: {
                  'imagePath': imageFile.path,
                  'response': result['response'],
                },
              );
            }
          }
        } else {
          // No valid response data, just hide loading and navigate
          hideLoadingDialog();
          isProcessingAttendance = false;
          
          // Show success message
          ToastServices.success("Success", "Attendance marked successfully");
          
          // Navigate without punch in/out
          if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
            LocalStorageKeyStrings.appNavKey.currentContext?.push(
              AppRouter.scnnerDataShowScreen,
              extra: {
                'imagePath': imageFile.path,
                'response': result['response'],
              },
            );
          }
        }
      } else {
        // Face attendance failed, hide loading and show error
        hideLoadingDialog();
        isProcessingAttendance = false;
        
        // Show specific error message from the API
        ToastServices.error(
          "Attendance Failed", 
          result['error'] ?? "Failed to mark attendance. Please try again."
        );
      }
    } catch (e) {
      debugPrint('Error in face attendance process: $e');
      hideLoadingDialog();
      isProcessingAttendance = false;
      ToastServices.error("Error", "Failed to mark attendance. Please try again.");
    }
  }

  Future<bool> puntchInOut(String mode, String action) async {
    try {
      showLoadingDialog();

      // Get current location
      LocationData? locationData = await _getCurrentLocation();

      final now = DateTime.now();
      final isoFormattedTime = now.toIso8601String();
      Map<String, dynamic> data = {
        mode: isoFormattedTime,
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "action": action,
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
      
      final response = await _scannerRepo.puntchInOut(data: data);
      if (response['success'] == true) {
        ToastServices.success("Success", response['message'].toString());
        return true;
      } else {
        ToastServices.error("Error", response['message'].toString());
        return false;
      }
    } catch (e) {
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