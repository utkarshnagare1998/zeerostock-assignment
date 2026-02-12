import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/download_utility.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
import '../model/get_all_results_model.dart';
import '../model/get_my_exam_model.dart';
import '../model/get_subject_with_class_model.dart';
import '../repo/exam_repo.dart';

class ExamController extends GetxController {
  static const String getExamsKey = 'get-exams-key';
  static const String reportCardKey = 'report-card-key';

  final ExamRepo _repo = ExamRepo();
  bool isLoading = false;
  GetMyExamModel? examModel;

  List<GetAllResultsModel>? allResults;

  Map<String, bool> expandedCards = {};

  Map<String, GetSubjectWithClassModel> subjectResults = {};

  Map<String, bool> loadingSubjects = {};
  @override
  void onInit() {
    super.onInit();
    getMyExams();
    getAllResults();
  }

  Future<void> getMyExams() async {
    isLoading = true;
    update([getExamsKey]);

    String? clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();

    examModel = await _repo.getMyExams(clientId);

    isLoading = false;
    update([getExamsKey]);
  }

  Future<void> getAllResults() async {
    isLoading = true;
    update([reportCardKey]);

    String? clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();

    final result = await _repo.getAllResults(clientId);

    if (result != null) {
      allResults = result;
    }

    isLoading = false;
    update([reportCardKey]);
  }

  Future<void> getSubjectDetails(String classId, String examType) async {
    final key = "${classId}_$examType".toLowerCase();
    
    loadingSubjects[key] = true;
    update([reportCardKey]);

    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();

      final queryParameters = {
        'type': 'myOwn',
        'class_id': classId,
        'examTypes': [examType],
      };

      final result = await _repo.getSubjectWithClass(
        clientId: clientId,
        data: queryParameters,
      );

      if (result != null) {
        subjectResults[key] = result;
      } else {
        LoggerService.log("Received null result for $key");
      }
    } catch (e) {
      LoggerService.log("Error fetching subject details for $key: $e");
    } finally {
      loadingSubjects[key] = false;
      update([reportCardKey]);
    }
  }

  void toggleCard(String classId, String examType) {
    final key = "${classId}_$examType".toLowerCase();
    final isCurrentlyExpanded = expandedCards[key] ?? false;
        if (!isCurrentlyExpanded) {
      expandedCards.clear();
    }
    
    expandedCards[key] = !isCurrentlyExpanded;
    
    if (expandedCards[key]!) {
      getSubjectDetails(classId, examType);
    }

    update([reportCardKey]);
  }

  Future<void> refreshData() async {
    expandedCards.clear();
    subjectResults.clear();
    loadingSubjects.clear();
    await getAllResults();
  }

  String formatStatus(String status) {
    return status.replaceAll('_', ' ').toUpperCase();
  }

  String formatExamType(String text) {
    return text
        .replaceAll('_', ' ')
        .toLowerCase()
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Color getStatusColor(String status) {
    status = status.toUpperCase();
    if (status.contains('CANCELLED')) {
      return AppColors.errorToastBgColor1;
    } else if (status.contains('IN_PROGRESS') || status.contains('PENDING')) {
      return AppColors.warningToastBgColor;
    } else if (status.contains('COMPLETED')) {
      return AppColors.successToastBgColor1;
    }
    return AppColors.textGreyColor;
  }

  Future<void> downloadExamResult(String examType) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      String admissionId =
          GetStorage().read(LocalStorageKeyStrings.admissionId).toString();

      final formatter = DateFormat('dd-MM-yyyy_HHmmss');
      final formattedDate = formatter.format(DateTime.now());
      final filename = 'exam_result_${examType}_$formattedDate.pdf';

      final url =
          'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate?template_type=exam_result&client_id=$clientId&admission_id=$admissionId&type=exam&exam_type=$examType&result_type=myOwn';

      showLoadingDialog();

      await DownloadUtility.downloadFile(
        url: url,
        filename: filename,
      );
      hideLoadingDialog();
      ToastServices.success("Success", "Download Completed \n$filename");
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error("Error", "Failed to start download");
    }
  }
}
