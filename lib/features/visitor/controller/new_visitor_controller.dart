import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class NewVisitorController extends GetxController {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final designationController = TextEditingController();
  final reasonController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  String whomToMeetKey = 'whom_to_meet';
  File? visitorImage;
  String selectedPerson = '';
  final List<String> peopleToMeet = [
    'John Doe',
    'Jane Smith',
    'Mike Johnson',
    'Sarah Williams'
  ];

  bool isWaiting = true;
  bool isApproved = false;
  bool isDenied = true;

  void pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      visitorImage = File(image.path);
      update(['visitor_image']);
    }
  }

  void retakeImage() {
    visitorImage = null;
    update(['visitor_image']);
    pickImage();
  }

  void setPerson(String person) {
    selectedPerson = person;
    update(['whom_to_meet']);
  }

  void requestApproval() {
    if (formKey.currentState!.validate()) {
      isWaiting = true;
      isApproved = false;
      isDenied = false;
      update(['approval_status']);

      // Simulate approval process
      Future.delayed(const Duration(seconds: 2), () {
        isWaiting = false;
        isApproved = true;
        update(['approval_status']);
      });
    }
  }

  void generateGatePass() {
    // Logic for generating gate pass
    Get.snackbar(
      'Success',
      'Gate pass generated successfully',
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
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

  // Validators
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  String? validateDesignation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Designation is required';
    }
    return null;
  }

  String? validateReason(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Reason for visit is required';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    } else if (!RegExp(r'^\d{10}$').hasMatch(value)) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    } else if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }
}
