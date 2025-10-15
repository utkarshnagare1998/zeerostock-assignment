// holiday_controller.dart
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../model/holiday_response_model.dart';
import '../repo/holiday_repo.dart';

class HolidayController extends GetxController {
  final HolidayRepo _holidayRepo = HolidayRepo();
  final String uiUpdate = 'holiday_ui_update';

  List<Holiday> allHolidays = [];
  bool isLoading = false;
  bool isPaginationLoading = false;
  int currentPage = 1;
  int pageSize = 10;
  int totalHolidays = 0;
  int totalPages = 0;
  int selectedYear = DateTime.now().year;
  List<int> availableYears = [];

  @override
  void onInit() {
    super.onInit();
    _initializeYears();
  }

  void _initializeYears() {
    final currentYear = DateTime.now().year;
    availableYears = List.generate(5, (index) => currentYear - 2 + index);
  }

  void changeYear(int year) {
    selectedYear = year;
    getAllHolidays(page: 1, pageSize: pageSize, reset: true);
    update([uiUpdate]);
  }

  Future<void> getAllHolidays({
    required int page,
    required int pageSize,
    bool reset = false,
  }) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId == null || clientId.isEmpty) {
        LoggerService.error("❌ Client ID is null or empty");
        return;
      }

      if (reset) {
        isLoading = true;
        allHolidays.clear();
        currentPage = 1;
        update([uiUpdate]);
      } else {
        isPaginationLoading = true;
        update([uiUpdate]);
      }

      final response = await _holidayRepo.getAllHolidays(
        clientId: clientId,
        page: page.toString(),
        limit: pageSize.toString(),
        year: selectedYear.toString(),
      );

      if (response!.holidays != null) {
        if (reset) {
          allHolidays = response.holidays!;
        } else {
          allHolidays.addAll(response.holidays!);
        }

        totalHolidays = response.pagination?.totalRecords ?? 0;
        totalPages = response.pagination?.totalPages ?? 0;
        currentPage = response.pagination?.currentPage ?? 1;

        LoggerService.log(
            "✅ Holidays fetched successfully: ${allHolidays.length} holidays");
      } else {
        LoggerService.error("❌ Failed to fetch holidays");
      }
    } catch (e) {
      LoggerService.error("❌ Error in getAllHolidays: $e");
    } finally {
      isLoading = false;
      isPaginationLoading = false;
      update([uiUpdate]);
    }
  }

  Future<void> fetchHolidays() async {
    if (currentPage < totalPages && !isPaginationLoading) {
      await getAllHolidays(
        page: currentPage + 1,
        pageSize: pageSize,
        reset: false,
      );
    }
  }

  bool isHolidayInFuture(DateTime? date) {
    if (date == null) return false;
    try {
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      final holidayDate = DateTime(date.year, date.month, date.day);
      return holidayDate.isAfter(todayDate) ||
          holidayDate.isAtSameMomentAs(todayDate);
    } catch (e) {
      LoggerService.error("❌ Error parsing date: $e");
      return false;
    }
  }

  @override
  void onClose() {
    allHolidays.clear();
    super.onClose();
  }
}