import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/syllabus/model/syllabus_planner_model.dart';
import 'package:office_book_app/features/syllabus/repo/syllabus_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

import '../../../utils/widgets/loader/show_loading_dialog.dart';

class SyllabusController extends GetxController {
  // Widget Rebuild Keys
  final String syllabusKey = "SyllabusKey";

  // Loading States
  bool isLoading = true;

  String chapterStatus = '';

  // Api Response
  SyllabusPlannerResponse? _syllabusPlannerResponse;
  SyllabusPlannerResponse? get syllabusPlannerResponse =>
      _syllabusPlannerResponse;

  final ISyllabusRepo syllabusRepo = SyllabusRepo();

  List<Chapter> allChapters = [];

  // Pagination Properties
  int currentPage = 1;
  int pageSize = 10;
  int totalChapterss = 0;
  bool hasMoreData = true;

  @override
  void onInit() {
    super.onInit();
    getAllChapters(page: 1);
  }

  Future<void> refreshData() async {
    getAllChapters(page: 1);
  }

  Future<void> getAllChapters({int page = 1, int? pageSize}) async {
    try {
      isLoading = true;
      update([syllabusKey]);
      String? clientId = GetStorage().read(
        LocalStorageKeyStrings.clientId.toString(),
      );
      _syllabusPlannerResponse = await syllabusRepo.getSyllabus(
          clientId: clientId.toString(),
          page: page,
          pageSize: pageSize ?? this.pageSize);

      currentPage = page;
      this.pageSize = pageSize ?? this.pageSize;
      if (_syllabusPlannerResponse?.chapters != null) {
        if (page == 1) allChapters.clear();
        allChapters.addAll(_syllabusPlannerResponse!.chapters!);
        totalChapterss = _syllabusPlannerResponse!.totalChapters ?? 0;
      }

      isLoading = false;
      update([syllabusKey]);
    } catch (e) {
      isLoading = false;
      update([syllabusKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later!");
    }
  }

  Future<void> updateChapterStatus(
      String chapterId, String currentStatus) async {
    String? newStatus;

    if (currentStatus.toUpperCase() == 'P') {
      newStatus = 'I';
    } else if (currentStatus.toUpperCase() == 'I') {
      newStatus = 'C';
    } else {
      return;
    }

    try {
      showLoadingDialog();
      isLoading = true;
      update([syllabusKey]);
      String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      await syllabusRepo.getSyllabusStatus(
        clientId: clientId,
        chapterId: chapterId,
        data: {"status": newStatus},
      );

      int index = allChapters.indexWhere((c) => c.chapterId == chapterId);
      if (index != -1) {
        allChapters[index].status = newStatus;
      }
      switch (newStatus) {
        case 'I':
          ToastServices.success(
            "Success",
            "Chapter has been successfully moved to In Progress",
          );
          break;
        case 'C':
          ToastServices.success(
            "Success",
            "Chapter has been successfully marked as Completed",
          );
          break;
      }
      isLoading = false;
      update([syllabusKey]);
    } catch (e) {
      isLoading = false;
      update([syllabusKey]);
      ToastServices.error("Error", "Failed to update chapter status.");
    } finally {
      hideLoadingDialog();
    }
  }
}
