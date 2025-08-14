import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/syllabus/model/syllabus_planner_model.dart';
import 'package:office_book_app/features/syllabus/repo/syllabus_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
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

  Future<bool> updateChapterStatus(
      String chapterId, String currentStatus) async {
    String? newStatus;

    if (currentStatus.toUpperCase() == 'P') {
      newStatus = 'I';
    } else if (currentStatus.toUpperCase() == 'I') {
      newStatus = 'C';
    } else {
      return false;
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
      isLoading = false;
      update([syllabusKey]);
      return true;
    } catch (e) {
      isLoading = false;
      update([syllabusKey]);
      return false;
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

  void confirmAndUpdateStatus(
    BuildContext context,
    String chapterId,
    String currentStatus,
  ) {
    bool isStart = currentStatus.toUpperCase() == 'P';

    _showConfirmationDialogue(
      context,
      isStart ? "Start" : "Complete",
      () async {
        isLoading = true;
        update([syllabusKey]);

        await updateChapterStatus(chapterId, currentStatus);
        isLoading = false;
        update([syllabusKey]);
      },
      () async {
        isLoading = true;
        update([syllabusKey]);

        await updateChapterStatus(chapterId, currentStatus);
        isLoading = false;
        update([syllabusKey]);
      },
      () {
        hidetooltip();
      },
    );
  }

  void _showConfirmationDialogue(
    BuildContext context,
    String status,
    VoidCallback onStart,
    VoidCallback onCompleted,
    VoidCallback onCancel,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        final isStart = status == "Start";

        return AlertDialog(
          backgroundColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Container(
            decoration: BoxDecoration(
              color: AppColors.bottomBarBackColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isStart ? ' Start  Chapter' : ' Complete Chapter',
                    style: AppTextStyle.hintStyle.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.white,
                    ),
                  ),
                  16.height,
                  Text(
                    isStart
                        ? 'Are you sure you want to start this chapter?'
                        : 'Are you sure you want to mark this chapter as completed?',
                    style: AppTextStyle.hintStyle.copyWith(
                      fontSize: 16,
                      color: AppColors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  20.height,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Cancel Button
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(
                                  color: AppColors.white,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: AppTextStyle.hintStyle.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            onPressed: () {
                              onCancel();
                              Navigator.of(context).pop(false);
                            },
                          ),
                        ),
                      ),
                      // Action Button
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(left: 8),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.parentBgColor,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 3,
                            ),
                            child: Text(
                              isStart ? 'Start' : 'Complete',
                              style: AppTextStyle.hintStyle.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.white,
                              ),
                            ),
                            onPressed: () {
                              if (isStart) {
                                onStart();
                                ToastServices.success(
                                  "Success",
                                  "Chapter has been started successfully",
                                );
                              } else {
                                onCompleted();
                                ToastServices.success(
                                  "Success",
                                  "Chapter has been completed successfully",
                                );
                              }
                              Navigator.of(context).pop(true);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
