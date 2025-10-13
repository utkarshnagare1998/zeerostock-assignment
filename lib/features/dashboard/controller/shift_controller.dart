import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../model/shift_response_model.dart';
import '../repo/dashboard_repo.dart';

class ShiftController extends GetxController {
  static const String shiftDropdownKey = "shiftDropdownKey";

  bool isShiftsLoading = false;
  List<Shift> availableShifts = [];
  String? selectShift;

  final IDashboardRepo dashboardRepo = DashboardRepo();

  Future<void> fetchShifts() async {
    try {
      isShiftsLoading = true;
      update([shiftDropdownKey]);
      final String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      final String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();
      if (clientId == null || userId == null) {
        isShiftsLoading = false;
        update([shiftDropdownKey]);
        return;
      }
      final ShiftResponseModel? response =
          await dashboardRepo.getShiftData(clientId: clientId, userId: userId);
      availableShifts = response?.shifts ?? [];

      final Shift? current = availableShifts.firstWhere(
        (s) => s.isCurrent == true,
        orElse: () => Shift(),
      );
      final String? currentId = current?.id?.toString();
      if (currentId != null && currentId.isNotEmpty) {
        final String? currentName = current?.shiftType?.toString();
        selectShift = currentId;
        GetStorage()
            .write(LocalStorageKeyStrings.shiftId.toString(), currentId);
        if (currentName != null && currentName.isNotEmpty) {
          GetStorage()
              .write(LocalStorageKeyStrings.shiftName.toString(), currentName);
        }
      } else {
        final storedShiftId =
            GetStorage()
                .read(LocalStorageKeyStrings.shiftId.toString());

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
}
