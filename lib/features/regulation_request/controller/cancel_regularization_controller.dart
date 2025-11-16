import 'package:get/get.dart';

class RegulationCancelController extends GetxController {
  String approverName = '';
  bool isLoadingApprover = false;

  Future<void> fetchApprover(String regularizationId, Function(String) onFetchApprover) async {
    isLoadingApprover = true;
    update();
    
    try {
      final approver = await onFetchApprover(regularizationId);
      approverName = approver;
      isLoadingApprover = false;
      update();
    } catch (e) {
      approverName = 'N/A';
      isLoadingApprover = false;
      update();
    }
  }

  void reset() {
    approverName = '';
    isLoadingApprover = false;
    update();
  }
}


