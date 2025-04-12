import 'dart:async';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/visitor_model.dart';
import '../model/visitor_reponse_model_by_id.dart';
import '../model/visitor_response_model.dart';
import '../repo/visitor_repo.dart';

class VisitorController extends GetxController {
  // widget rebuild key
  final String visitorUiChangeKey = 'visitorUiChangeKey';
  final String visitorUiApproveChangeKey = 'visitorUiApproveChangeKey';

  // List to store visitors from API
  List<VisitorModel> visitors = [];

  bool isLoading = true;

  // Add response model to store API data
  VisitorResponseModel? _visitorResponseData;
  VisitorResponseModel? get visitorDataResponse => _visitorResponseData;
  final VisitorRepo _visitorRepo = VisitorRepo();

  @override
  void onInit() {
    getAllVisitors();
    super.onInit();
  }

  VisitorModel _convertToVisitorModel(Visitor visitor) {
    return VisitorModel(
      id: visitor.id ?? '',
      name: visitor.name ?? 'Unknown',
      role: visitor.reason ?? 'Guest',
      visitDate: visitor.createdAt != null
          ? '${visitor.createdAt!.day}/${visitor.createdAt!.month}/${visitor.createdAt!.year}'
          : 'Unknown date',
      visitTime: visitor.createdAt != null
          ? '${visitor.createdAt!.hour}:${visitor.createdAt!.minute}'
          : 'Unknown time',
      location: visitor.designation ?? 'Unknown',
      imageUrl: visitor.profile.toString(),
      isApproved: visitor.status == 'approved',
      status: visitor.status.toString(),
    );
  }

  // Get all visitors from API
  Future<void> getAllVisitors({DateTime? startDate, DateTime? endDate}) async {
    try {
      isLoading = true;
      update([visitorUiChangeKey]);
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) {
        throw Exception("Client ID not found");
      }

      Map<String, dynamic> data = {"client_id": clientId};

      if (startDate != null && endDate != null) {
        final DateFormat formatter = DateFormat('yyyy-MM-dd');
        data["startDate"] = formatter.format(startDate);
        data["endDate"] = formatter.format(endDate);
      }
      _visitorResponseData = await _visitorRepo.getVisitorData(data: data);
      visitors.clear();
      if (_visitorResponseData?.visitors != null) {
        for (var visitor in _visitorResponseData!.visitors!) {
          visitors.add(_convertToVisitorModel(visitor));
        }
      }

      isLoading = false;
      update([visitorUiChangeKey]);
    } catch (e) {
      isLoading = false;
      update([visitorUiChangeKey]);
      ToastServices.error(
          "Error", "Something Went Wrong! Please Try After Some Time.");
    }
  }

  VisitorResponseModelById? _visitorResponseDataById;
  VisitorResponseModelById? get visitorResponseDataById =>
      _visitorResponseDataById;

  Future<void> getAllVisitorsById(String visitorId) async {
    try {
      isLoading = true;
      update([visitorUiApproveChangeKey]);
      _visitorResponseDataById =
          await _visitorRepo.getVisitorDataById(visitorId: visitorId);
      visitors.clear();
      isLoading = false;
      print("successfuly api call done");
      print(_visitorResponseDataById);
      update([visitorUiApproveChangeKey]);
    } catch (e) {
      isLoading = false;
      update([visitorUiApproveChangeKey]);
      ToastServices.error(
          "Error", "Something Went Wrong! Please Try After Some Time.");
    }
  }

  // Optional: Method to update visitor status via API
  Future<void> updateVisitorStatus(String visitorId, bool isApproved) async {
    try {
      showLoadingDialog();
      Map<String, dynamic> body = {
        "status": isApproved ? "approved" : "rejected"
      };
      final response = await _visitorRepo.updateVisitor(body, visitorId);
      if (response) {
        getAllVisitorsById(visitorId);
        getAllVisitors();
        ToastServices.success(
            "Success", "Visitor status updated successfully!");
      } else {
        ToastServices.error(
            "Error", "Failed to update visitor status. Please try again.");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to update visitor status. Please try again.");
    } finally {
      hideLoadingDialog();
    }
  }
}
