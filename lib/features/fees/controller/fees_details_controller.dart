import 'package:get/get.dart';
import 'package:flutter/material.dart';

class FeesModel {
  final String feeType;
  final String dueDate;
  final double amount;
  final String status; // "Paid", "Pending", "Overdue"
  final String paymentDate; // Empty for pending payments

  FeesModel({
    required this.feeType,
    required this.dueDate,
    required this.amount,
    required this.status,
    this.paymentDate = "",
  });
}

class FeesDetailsController extends GetxController {
  // Unique ID for GetBuilder
  static const String feeDetailsId = 'fees_details_id';
  
  // Observable properties
  final RxList<FeesModel> feesList = <FeesModel>[].obs;
  final RxDouble totalAmount = 0.0.obs;
  final RxDouble paidAmount = 0.0.obs;
  final RxDouble pendingAmount = 0.0.obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFeesDetails();
  }

  // Fetch fees details from API or local storage
  void fetchFeesDetails() async {
    try {
      isLoading.value = true;
      
      // Simulate API call with a delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock data for demonstration
      feesList.value = [
        FeesModel(
          feeType: "Tuition Fee - Term 1",
          dueDate: "15 Sep 2024",
          amount: 12500.00,
          status: "Paid",
          paymentDate: "10 Sep 2024",
        ),
        FeesModel(
          feeType: "Library Fee",
          dueDate: "20 Sep 2024",
          amount: 2500.00,
          status: "Paid",
          paymentDate: "18 Sep 2024",
        ),
        FeesModel(
          feeType: "Examination Fee",
          dueDate: "15 Oct 2024",
          amount: 5000.00,
          status: "Pending",
        ),
        FeesModel(
          feeType: "Sports Fee",
          dueDate: "30 Sep 2024",
          amount: 1500.00,
          status: "Overdue",
        ),
        FeesModel(
          feeType: "Tuition Fee - Term 2",
          dueDate: "15 Dec 2024",
          amount: 12500.00,
          status: "Pending",
        ),
      ];
      
      // Calculate summary amounts
      _calculateSummary();
      
      // Update UI
      isLoading.value = false;
      update([feeDetailsId]);
    } catch (e) {
      isLoading.value = false;
      Get.snackbar('Error', 'Failed to load fees details: ${e.toString()}');
      update([feeDetailsId]);
    }
  }

  // Calculate total, paid and pending amounts
  void _calculateSummary() {
    double total = 0.0;
    double paid = 0.0;
    double pending = 0.0;
    
    for (var fee in feesList) {
      total += fee.amount;
      
      if (fee.status == "Paid") {
        paid += fee.amount;
      } else {
        pending += fee.amount;
      }
    }
    
    totalAmount.value = total;
    paidAmount.value = paid;
    pendingAmount.value = pending;
  }
  
  // Method to pay a pending fee
  void payFee(int index) {
    if (index >= 0 && index < feesList.length) {
      if (feesList[index].status != "Paid") {
        // In a real app, integrate payment gateway here
        
        // Update the fee status after successful payment
        final updatedFee = FeesModel(
          feeType: feesList[index].feeType,
          dueDate: feesList[index].dueDate,
          amount: feesList[index].amount,
          status: "Paid",
          paymentDate: "${DateTime.now().day} ${_getMonthName(DateTime.now().month)} ${DateTime.now().year}",
        );
        
        feesList[index] = updatedFee;
        _calculateSummary();
        update([feeDetailsId]);
      }
    }
  }
  
  // Helper method to get month name
  String _getMonthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun", 
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }
}