import 'package:get/get.dart';
import 'package:office_book_app/features/fees/controller/fees_details_controller.dart';
import 'package:office_book_app/features/hostel/fees/model/fees_model_int.dart';
import 'package:office_book_app/features/hostel/fees/repo/fees_repo.dart';

class HostelFeesController extends GetxController {
  final HostelFeesRepository _repository = HostelFeesRepository();

  var isLoading = true.obs;
  var hostelFeeData = Rxn<HostelFeeModel>();


  //  static const String academicSessionId = "academic_session_id";
     bool isLoadingAcademicSessions = true;

  @override
  void onInit() {
    super.onInit();
    fetchHostelFees();
  }

  void fetchHostelFees() async {
    try {
      isLoading.value = true;
      final FeesDetailsController feesDetailsController = Get.find<FeesDetailsController>();
      final response = await _repository.fetchHostelFees(feesDetailsController.academicSessionIds.toString());
      
      hostelFeeData.value = response;
      
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
