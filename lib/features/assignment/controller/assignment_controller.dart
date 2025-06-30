// assignment_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/features/assignment/model/assignment_model.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../repo/assignment_repo.dart';

class AssignmentController extends GetxController {
  // Keys for UI updates
  final String assignmentUiChangeKey = 'assignmentUiChangeKey';
  final String assignmentDetailUiChangeKey = 'assignmentDetailUiChangeKey';

  // Data and pagination properties
  final List<AssignmentModel> assignments = [];
  bool isLoading = true;
  int currentPage = 1;
  int pageSize = 10;
  int totalAssignments = 0;

  // Repository and response data
  final AssignmentRepo _repo = AssignmentRepo();
  AssignmentResponseModel? _assignmentResponseData;
  
  // Getters
  AssignmentResponseModel? get assignmentDataResponse => _assignmentResponseData;

  @override
  void onInit() {
    super.onInit();
    getAllAssignments(page: 1);
  }

  void resetPagination() {
    assignments.clear();
    currentPage = 1;
    totalAssignments = 0;
    update([assignmentUiChangeKey]);
  }

  Future<void> getAllAssignments({
    int page = 1, 
    int? pageSize,
  }) async {
    try {
      isLoading = true;
      update([assignmentUiChangeKey]);
      
      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) throw Exception("Client ID not found");
      
      _assignmentResponseData = await _repo.getAssignmentData(
        clientId: clientId,
        page: page,
        pageSize: pageSize ?? this.pageSize,
      );
      
      currentPage = page;
      this.pageSize = pageSize ?? this.pageSize;
      
      if (_assignmentResponseData?.data?.assignments != null) {
        if (page == 1) assignments.clear();
        
        for (var assignment in _assignmentResponseData!.data!.assignments!) {
          assignments.add(assignment);
        }
        
        totalAssignments = _assignmentResponseData?.data?.pagination?.totalItems ?? 0;
      }
    } catch (e) {
      ToastServices.error("Error", "Something went wrong! Please try again later.");
    } finally {
      isLoading = false;
      update([assignmentUiChangeKey]);
    }
  }

  // Get assignment status color
  Color getStatusColor(String? status) {
    switch (status?.toUpperCase()) {
      case 'A': // Active
        return Colors.green;
      case 'P': // Pending
        return Colors.orange;
      case 'C': // Completed
        return Colors.blue;
      case 'I': // Inactive
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get assignment status text
  String getStatusText(String? status) {
    switch (status?.toUpperCase()) {
      case 'A':
        return 'Active';
      case 'P':
        return 'Pending';
      case 'C':
        return 'Completed';
      case 'I':
        return 'Inactive';
      default:
        return 'Unknown';
    }
  }

  // Format due date
  String formatDueDate(String? dueDate) {
    if (dueDate == null) return 'No due date';
    
    try {
      final DateTime date = DateTime.parse(dueDate);
      final DateFormat formatter = DateFormat('dd/MM/yyyy');
      return formatter.format(date);
    } catch (e) {
      return dueDate;
    }
  }

  // Check if assignment is overdue
  bool isOverdue(String? dueDate) {
    if (dueDate == null) return false;
    
    try {
      final DateTime date = DateTime.parse(dueDate);
      return date.isBefore(DateTime.now());
    } catch (e) {
      return false;
    }
  }
}