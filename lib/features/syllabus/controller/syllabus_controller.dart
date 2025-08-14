import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/syllabus/model/syllabus_planner_model.dart';
import 'package:office_book_app/features/syllabus/repo/syllabus_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/networks/toast_services/toast_services.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';

class SyllabusController extends GetxController {
  // Widget Rebuild Keys
  final String syllabusKey = "SyllabusKey";
  final String syllabusTooltipKey = "syllabusTooltipKey";

  // Loading States
  bool isLoading = true;

  String? activeTooltipValue;
  String chapterStatus = '';
  OverlayEntry? _tooltipOverlay;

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

  void _showOverlayTooltip(BuildContext context, String value, double maxWidth,
      LayerLink layerLink) {
    hidetooltip();

    _tooltipOverlay = OverlayEntry(
      builder: (_) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: hidetooltip,
              behavior: HitTestBehavior.translucent,
              child: Container(),
            ),
          ),
          CompositedTransformFollower(
            link: layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, 20),
            child: Material(
              color: AppColors.transparent,
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  value,
                  style: AppTextStyle.mediumHeader
                      .copyWith(color: AppColors.white, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_tooltipOverlay!);
  }

  void toggleTooltip({
    required BuildContext context,
    required String value,
    required double maxWidth,
    required LayerLink layerLink,
  }) {
    if (activeTooltipValue == value) {
      hidetooltip();
    } else {
      activeTooltipValue = value;
      _showOverlayTooltip(context, value, maxWidth, layerLink);
    }
  }

  void hidetooltip() {
    _tooltipOverlay?.remove();
    _tooltipOverlay = null;
    activeTooltipValue = null;
  }
}
