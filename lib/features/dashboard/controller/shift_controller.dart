import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/date_conversion.dart';
import '../../../utils/themes/app_text_style.dart';
import '../model/shift_response_model.dart';
import '../repo/dashboard_repo.dart';
import 'package:collection/collection.dart';

class ShiftController extends GetxController {
  static const String shiftDropdownKey = "shiftDropdownKey";
  String? selectedShiftForRegularization;
  bool hasCurrentShifts = false;
  bool isShiftsLoading = false;
  List<Shift> availableShifts = [];
  String? selectShift;
  bool get hasCurrentShift => availableShifts.any((s) => s.isCurrent == true);

  @override
  void onInit() {
    super.onInit();
    fetchShifts();
  }

  final IDashboardRepo dashboardRepo = DashboardRepo();

  Future<void> fetchShifts({String? targetUserId}) async {
    try {
      isShiftsLoading = true;
      update([shiftDropdownKey]);
      final String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      final String? loggedInUserId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();
      
      final String? userId = targetUserId ?? loggedInUserId;
      
      if (clientId == null || userId == null) return;

      final ShiftResponseModel? response =
          await dashboardRepo.getShiftData(clientId: clientId, userId: userId);
      availableShifts = response?.shifts ?? [];

      final bool isSelf = targetUserId == null || targetUserId == loggedInUserId;

      final Shift? current =
          availableShifts.firstWhereOrNull((s) => s.isCurrent == true);
      if (current != null) {
        final String? currentId = current.id?.toString();
        final String? currentName = current.shiftType?.toString();
        if (currentId != null && currentId.isNotEmpty) {
          selectShift = currentId;
          if (isSelf) {
            GetStorage()
                .write(LocalStorageKeyStrings.shiftId.toString(), currentId);
          }
        }
        if (currentName != null && currentName.isNotEmpty) {
          if (isSelf) {
            GetStorage()
                .write(LocalStorageKeyStrings.shiftName.toString(), currentName);
          }
        }
      } else if (availableShifts.length == 1) {
        final Shift onlyShift = availableShifts.first;
        final String? shiftId = onlyShift.id?.toString();
        final String? shiftName = onlyShift.shiftType?.toString();

        if (shiftId != null && shiftId.isNotEmpty) {
          selectShift = shiftId;
          if (isSelf) {
            GetStorage()
                .write(LocalStorageKeyStrings.shiftId.toString(), shiftId);
          }
        }

        if (shiftName != null && shiftName.isNotEmpty) {
          if (isSelf) {
            GetStorage()
                .write(LocalStorageKeyStrings.shiftName.toString(), shiftName);
          }
        }
      } else {
        final storedShiftId =
            GetStorage().read(LocalStorageKeyStrings.shiftId.toString());

        if (storedShiftId != null && storedShiftId.isNotEmpty) {
          final exists =
              availableShifts.any((s) => s.id?.toString() == storedShiftId);
          if (exists) {
            selectShift = storedShiftId;
          }
        }
      }
    } catch (_) {
    } finally {
      isShiftsLoading = false;
      update([shiftDropdownKey]);
    }
  }
  String formatToHoursMinutess(String time) {
    try {
      final t = time.trim();
      if (t.isEmpty || t == 'N/A' || t == '--') return '--';
      final parts = t.split(' ');
      final timePart = parts[0];
      final hm = timePart.split(':');
      if (hm.length >= 2) {
        final hour = hm[0];
        final minute = hm[1];
        return parts.length > 1 ? '$hour:$minute ${parts[1]}' : '$hour:$minute';
      }
      return t;
    } catch (_) {
      return time;
    }
  }

  Future<Shift?> showShiftSelectionSheet(
      BuildContext context, List<Shift> shifts,
      {String? preSelectedShiftId}) async {
    final Completer<Shift?> completer = Completer<Shift?>();
    String? selectedId = preSelectedShiftId ?? shifts.firstWhereOrNull((s) => s.isCurrent == true)?.id;

    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Shift',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    25.height,
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: shifts.length,
                        separatorBuilder: (_, __) => 10.height,
                        itemBuilder: (_, i) {
                          final s = shifts[i];
                          final bool checked = selectedId == s.id;
                          return InkWell(
                            onTap: () => setState(() => selectedId = s.id),
                            child: Container(
                              
                                     padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                     
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: AppColors.white.withOpacity(0.1)
                                    ),),
                              child: Row(
                                children: [
                                  Checkbox(
                                    
                                    value: checked,
                                    onChanged: (_) =>
                                        setState(() => selectedId = s.id),
                                    activeColor: AppColors.parentBgColor,
                                    side: BorderSide(         
    color: AppColors.white.withOpacity(00.1),    
    width: 2.0,            
  ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s.shiftType ?? 'Unnamed shift',
                                          style: AppTextStyle.mediumNormalText
                                              .copyWith(color: AppColors.white),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'In Time: ${formatToHoursMinutess(DateTimeConversion.formatTimeStringWithIST(s.inTime.toString())) ?? '--'}    Out Time: ${formatToHoursMinutess(DateTimeConversion.formatTimeStringWithIST(s.outTime.toString())) ?? '--'}',
                                          style: AppTextStyle.smallNormalText
                                              .copyWith(
                                                  color: AppColors.white
                                                      .withOpacity(0.7)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    25.height,
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              completer.complete(null);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side:  BorderSide(
                                  color: AppColors.whiteColor.withOpacity(0.1),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: AppTextStyle.mediumNormalText
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                        12.width,
                        Expanded(
                          child: TextButton(
                            onPressed: selectedId == null
                                ? null
                                : () {
                                    final sel = shifts.firstWhereOrNull(
                                        (e) => e.id == selectedId);
                                    Navigator.of(context).pop();
                                    completer.complete(sel);
                                  },
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.parentBgColor,
                              disabledBackgroundColor:
                                  AppColors.textGreyColor.withOpacity(0.2),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: Text(
                              'Punch In',
                              style: AppTextStyle.mediumNormalText
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    return completer.future;
  }
   void initializeShiftForRegularization() {
    selectedShiftForRegularization = null;
    hasCurrentShifts = false;   
    final Shift? currentShift = availableShifts.firstWhereOrNull(
      (s) => s.isCurrent == true,
    );
    if (currentShift?.id != null && currentShift!.id!.isNotEmpty) {
      selectedShiftForRegularization = currentShift.id.toString();
      hasCurrentShifts = true;
    } else if (availableShifts.length == 1) {
      final singleShift = availableShifts.first;
      if (singleShift.id != null && singleShift.id!.isNotEmpty) {
        selectedShiftForRegularization = singleShift.id.toString();
        hasCurrentShifts = true;
      }
    } else {
      hasCurrentShifts = false;
    }
    
    update([shiftDropdownKey]);
  }
  void updateShiftForRegularization(String? shiftId) {
    if (shiftId == null || shiftId.isEmpty) {
      selectedShiftForRegularization = null;
      update([shiftDropdownKey]);
      return;
    }
    
    final shiftExists = availableShifts.any((shift) => shift.id?.toString() == shiftId);
    
    if (shiftExists) {
      if (!hasCurrentShift) {
        selectedShiftForRegularization = shiftId;
        update([shiftDropdownKey]);
      }
    } else {
      selectedShiftForRegularization = null;
      update([shiftDropdownKey]);
    }
  }
  String? getSelectedShiftId() {
    return selectedShiftForRegularization;
  }

  String getShiftNameById(String? shiftId) {
    if (shiftId == null) return 'Unknown Shift';
    final shift = availableShifts.firstWhere(
      (s) => s.id?.toString() == shiftId,
      orElse: () => Shift(),
    );
    return shift?.shiftType ?? 'Unknown Shift';
  }

  bool isShiftDropdownEnabled() {
    return !hasCurrentShift;
  }
}


  

