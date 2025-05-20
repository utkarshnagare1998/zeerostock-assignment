import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../leave/model/get_manager_response_model.dart';
import '../repo/visitor_repo.dart';

class NewVisitorController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final BottomNavBarController bottomNavBarController =
      Get.find<BottomNavBarController>();

  final VisitorRepo _visitorRepo = VisitorRepo();

  final nameController = TextEditingController();
  final designationController = TextEditingController();
  final reasonController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  static const String visitorImageId = 'visitor_image';
  static const String whomToMeetId = 'whom_to_meet';
  static const String approvalStatusId = 'approval_status';
  String visitorTypeId = 'visitorType';
  static const String managerId = 'manager';
  static const String visitorTypeErrorId = 'visitorTypeError';
  static const String managerErrorId = 'managerError';
  

  File? visitorImage;
  String selectedPerson = '';

  final List<String> peopleToMeet = [
    "Raosaheb Ghuge",
    "Vaibhav Baddhe",
    "Saiprasad Jaybhay",
    "Neha Padwal",
    "Raosaheb Sanap"
  ];

  bool isWaiting = true;
  bool isApproved = false;
  bool isDenied = true;

  final List<String> visitorTypes = [
    'Guest',
    'Employee',
    'Contractor',
    'Delivery Personnel'
  ];

  String? selectedVisitorType;
  String? selectedManager;

  String visitorTypeError = '';
  String managerError = '';

  // Map to hold selected items for visitor types and managers
  Map<String, List<String>> selectedItemsMap = {};

  /// Picks an image from camera or gallery
  void pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      visitorImage = File(image.path);
      update([visitorImageId]);
    }
  }

  /// Retakes image using the camera
  void retakeImage() {
    visitorImage = null;
    update([visitorImageId]);
    pickImage();
  }

  /// Selects the person whom the visitor wants to meet
  void setPerson(String person) {
    selectedPerson = person;
    update([whomToMeetId]);
  }

  /// Validates and submits the approval request
  void requestApproval(String imageUrl) {
    if (formKey.currentState!.validate()) {
      isWaiting = true;
      isApproved = false;
      isDenied = false;
      update([approvalStatusId]);
      createVisitor(imageUrl);
    }
  }

  /// Generates the gate pass
  void generateGatePass() {
    Get.snackbar(
      AppStrings.success,
      AppStrings.gatePassGenerated,
      backgroundColor: AppColors.greenColor,
      colorText: AppColors.white,
    );
  }

  /// Selects the visitor type
  void selectVisitorType(String? type) {
    selectedVisitorType = type;
    validateVisitorType();
    update([visitorTypeId, visitorTypeErrorId]);
  }

  // /// Selects the manager
  // void selectManager(String? manager) {
  //   selectedManager = manager;
  //   validateManager();
  //   update([managerId, managerErrorId]);
  // }

  /// Validates visitor type
  bool validateVisitorType() {
    if (selectedVisitorType == null) {
      visitorTypeError = 'Please select a visitor type';
      update([visitorTypeErrorId]);
      return false;
    }
    visitorTypeError = '';
    update([visitorTypeErrorId]);
    return true;
  }

  /// Validates manager selection
  bool validateManager() {
    if (selectedManager == null) {
      managerError = 'Please select a manager';
      update([managerErrorId]);
      return false;
    }
    managerError = '';
    update([managerErrorId]);
    return true;
  }

  /// Clears the error for a specific field
  void clearError(String id) {
    if (id == visitorTypeId) {
      visitorTypeError = '';
      update([visitorTypeErrorId]);
    } else if (id == managerId) {
      managerError = '';
      update([managerErrorId]);
    }
  }

  /// Sets an error message for a specific field
  void setError(String id, String error) {
    if (id == visitorTypeId) {
      visitorTypeError = error;
      update([visitorTypeErrorId]);
    } else if (id == managerId) {
      managerError = error;
      update([managerErrorId]);
    }
  }

  /// Updates selected items for a specific dropdown
  void updateSelectedItems(String id, List<String> values) {
    selectedItemsMap[id] = values;
    update([id]);
  }

// Update getSelectedItems to return all selected managers
List<String> getSelectedItems(String id) {
  if (id == 'manager') {
    return selectedManagers;
  }
  return selectedItemsMap[id] ?? [];
}


  @override
  void onClose() {
    nameController.dispose();
    designationController.dispose();
    reasonController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.onClose();
  }

  /// Validators
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.nameRequired;
    return null;
  }

  String? validateDesignation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.designationRequired;
    }
    return null;
  }

  String? validateReason(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.reasonRequired;
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.phoneRequired;
    if (!RegExp(r'^\d{10}$').hasMatch(value)) {
      return AppStrings.validPhoneRequired;
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.emailRequired;
    if (!GetUtils.isEmail(value)) return AppStrings.validEmailRequired;
    return null;
  }

  List<String> selectedManagers = []; // Store the selected manager names
List<String> selectedManagerIds = []; // Store the selected manager IDs

// 4. Update the selectManager method to properly update the UI
void updateSelectedManagers(List<String> managerNames) {
  if (managerNames.isNotEmpty && _managerResponseModelData?.users != null) {
    // Clear previous selections
    selectedManagers = managerNames;
    selectedManagerIds = [];
    
    // Find the IDs for all selected managers
    for (String managerName in managerNames) {
      final matchingUser = _managerResponseModelData!.users!.firstWhere(
        (user) =>
            '${user.user?.firstName ?? ''} ${user.user?.lastName ?? ''}'
                .trim() ==
            managerName,
        orElse: () => UserElement(),
      );
      
      if (matchingUser.user?.id != null) {
        selectedManagerIds.add(matchingUser.user!.id!);
      }
    }
    
    LoggerService.log('Selected Manager Names: $selectedManagers');
    LoggerService.log('Selected Manager IDs: $selectedManagerIds');
  } else {
    selectedManagers = [];
    selectedManagerIds = [];
  }
  
  validateManagerSelection();
  update(['manager']);
}

bool validateManagerSelection() {
  if (selectedManagers.isEmpty) {
    managerError = 'Please select at least one manager';
    update([managerErrorId]);
    return false;
  }
  managerError = '';
  update([managerErrorId]);
  return true;
}



  GetManagerResponseModel? _managerResponseModelData;
  GetManagerResponseModel? get managerResponseModelData =>
      _managerResponseModelData;
// Get only manager names as strings
  List<String> get managerNames {
    if (_managerResponseModelData?.users != null &&
        _managerResponseModelData!.users!.isNotEmpty) {
      return _managerResponseModelData!.users!
          .map((user) =>
              '${user.user?.firstName ?? ''} ${user.user?.lastName ?? ''}'
                  .trim())
          .where((name) => name.isNotEmpty)
          .toList();
    }
    return [];
  }

  Future<void> getAllManagerResponse() async {
    try {
      showLoadingDialog(); // Show loading if you have this method
      _managerResponseModelData = await _visitorRepo.getManagerResponse();
      update(['manager']); // Update specifically for the manager dropdown
    } catch (e) {
      ToastServices.error("Error", "$e");
    } finally {
      hideLoadingDialog(); // Hide loading if you have this method
    }
  }

  Future<void> createVisitor(String imageUrl) async {
    showLoadingDialog();
    try {
      Map<String, dynamic> visitorPayload = {
        "name": nameController.text,
        "profile": imageUrl,
        "designation": designationController.text,
        "reason": reasonController.text,
        "whom_to_meet": selectedManagerIds.isNotEmpty 
          ? selectedManagerIds 
          : [],
        "approver_by": GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
        "phone": phoneController.text,
        "email": emailController.text,
        "client_id":
            GetStorage().read(LocalStorageKeyStrings.clientId).toString()
      };
       await _visitorRepo.createVisitor(data: visitorPayload);
      clearForm
      ();
      bottomNavBarController.updateBottomNavIndex(1);
      LocalStorageKeyStrings.appNavKey.currentContext
          ?.go(AppRouter.visitorScreen);
      Future.delayed(const Duration(seconds: 2), () {
        isWaiting = false;
        isApproved = true;
        update([approvalStatusId]);
      });
      ToastServices.success("Success", "Visitor Created Successfully !");
    } catch (e) {
      ToastServices.success(
          "Error", "Somethings Went's Wrong Please Try After Sometime !");
    } finally {
      hideLoadingDialog();
    }
  }

  void clearForm() {
  nameController.clear();
  designationController.clear();
  reasonController.clear();
  phoneController.clear();
  emailController.clear();

  selectedVisitorType = null;
  selectedManager = null;
  selectedManagers.clear();
  selectedManagerIds.clear();

  visitorImage = null;
  selectedPerson = '';

  visitorTypeError = '';
  managerError = '';

  selectedItemsMap.clear();

  isWaiting = true;
  isApproved = false;
  isDenied = true;

  update([
    visitorImageId,
    visitorTypeId,
    visitorTypeErrorId,
    managerId,
    managerErrorId,
    whomToMeetId,
    approvalStatusId
  ]);
}

}
