import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/date_conversion.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/visitor_model.dart';
import '../model/visitor_reponse_model_by_id.dart';
import '../model/visitor_response_model.dart';
import '../repo/visitor_repo.dart';

class VisitorController extends GetxController {
  // Keys for UI updates
  final String visitorUiChangeKey = 'visitorUiChangeKey';
  final String visitorUiApproveChangeKey = 'visitorUiApproveChangeKey';

  // Data and pagination properties
  final List<VisitorModel> visitors = [];
  bool isLoading = true;
  int currentPage = 1;
  int pageSize = 10;
  int totalVisitors = 0;
  DateTime? startDate;
  DateTime? endDate;

  // Repository and response data
  final VisitorRepo _repo = VisitorRepo();
  VisitorResponseModel? _visitorResponseData;
  VisitorResponseModelById? _visitorResponseDataById;
  
  // Getters
  VisitorResponseModel? get visitorDataResponse => _visitorResponseData;
  VisitorResponseModelById? get visitorResponseDataById => _visitorResponseDataById;

  @override
  void onInit() {
    super.onInit();
    getAllVisitors(page: 1);
  }

  void resetPagination() {
    visitors.clear();
    currentPage = 1;
    totalVisitors = 0;
    update([visitorUiChangeKey]);
  }

  Future<void> getAllVisitors({
    int page = 1, 
    int? pageSize,
    DateTime? startDate, 
    DateTime? endDate
  }) async {
    try {
      isLoading = true;
      update([visitorUiChangeKey]);
      if (startDate != null && endDate != null) {
        this.startDate = startDate;
        this.endDate = endDate;
      }
      final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (clientId == null) throw Exception("Client ID not found");
      
      final Map<String, dynamic> data = {
        "client_id": clientId,
        "page": page,
        "pageSize": pageSize ?? this.pageSize,
      };
      if (this.startDate != null && this.endDate != null) {
        final DateFormat formatter = DateFormat('yyyy-MM-dd');
        data["startDate"] = formatter.format(this.startDate!);
        data["endDate"] = formatter.format(this.endDate!);
      }
      _visitorResponseData = await _repo.getVisitorData(data: data);
      currentPage = page;
      this.pageSize = pageSize ?? this.pageSize;
      if (_visitorResponseData?.visitors != null) {
        if (page == 1) visitors.clear();
        for (var visitor in _visitorResponseData!.visitors!) {
          visitors.add(_convertToVisitorModel(visitor));
        }
        totalVisitors = _visitorResponseData?.totalVisitors ?? 0;
      }
    } catch (e) {
      ToastServices.error("Error", "Something went wrong! Please try again later.");
    } finally {
      isLoading = false;
      update([visitorUiChangeKey]);
    }
  }

  // Get visitor details by ID
  Future<void> getAllVisitorsById(String visitorId) async {
    try {
      isLoading = true;
      update([visitorUiApproveChangeKey]);
      
      _visitorResponseDataById = await _repo.getVisitorDataById(visitorId: visitorId);
    } catch (e) {
      ToastServices.error("Error", "Something went wrong! Please try again later.");
    } finally {
      isLoading = false;
      update([visitorUiApproveChangeKey]);
    }
  }

  // Update visitor status
  Future<void> updateVisitorStatus(String visitorId, bool isApproved) async {
    try {
      showLoadingDialog();
      final Map<String, dynamic> body = {"status": isApproved ? "approved" : "rejected"};
      
      final success = await _repo.updateVisitor(body, visitorId);
      if (success) {
        await getAllVisitorsById(visitorId);
        await getAllVisitors(page: 1); // Refresh first page
        ToastServices.success("Success", "Visitor status updated successfully!");
      } else {
        ToastServices.error("Error", "Failed to update visitor status.");
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to update visitor status.");
    } finally {
      hideLoadingDialog();
    }
  }

  // Helper method to convert API model to UI model
  VisitorModel _convertToVisitorModel(Visitor visitor) {
    return VisitorModel(
      id: visitor.id ?? '',
      name: visitor.name ?? 'Unknown',
      role: visitor.reason ?? 'Guest',
      visitDate: visitor.createdAt != null
          ? DateTimeConversion.formatShiftRangeDate(visitor.createdAt.toString())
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
}