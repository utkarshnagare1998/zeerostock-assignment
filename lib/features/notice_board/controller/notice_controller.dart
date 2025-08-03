import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../model/notice_model.dart';
import '../repo/notice_repo.dart';

class NoticeController extends GetxController {
  // GetBuilder IDs
  static const String noticeListId = 'notice_list';
  static const String createButtonId = 'create_button';
  static const String filterId = 'filter';

  final INoticeRep _noticeRepo = NoticeRepo();

  // State
  List<Notice> noticeList = [];
  bool isLoading = false;
  bool hasError = false;
  String errorMessage = '';
  
  // Pagination
  int currentPage = 1;
  int totalPages = 1;
  int totalRecords = 0;
  final int pageSize = 10;
  bool isLoadingMore = false;

  // Filter
  String selectedFilter = 'all';

  String get clientId => GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

  @override
  void onInit() {
    super.onInit();
    LoggerService.log("NoticeController initialized");
  }

  // Main data fetch
  Future<void> getAllNotices({bool isRefresh = false}) async {
    if (clientId.isEmpty) {
      _setError('Client ID not found. Please login again.');
      return;
    }

    try {
      if (isRefresh) {
        currentPage = 1;
        noticeList.clear();
      }
      
      _setLoading(true);

      final response = await _noticeRepo.getAllGatepasses(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
      );
      
      if (response?.success == true) {
        if (isRefresh) {
          noticeList = response!.data.notices;
        } else {
          noticeList.addAll(response!.data.notices);
        }
        
        totalRecords = response.data.pagination.totalItems;
        totalPages = response.data.pagination.totalPages;
        currentPage = response.data.pagination.currentPage;
        
        hasError = false;
        LoggerService.log("Loaded ${noticeList.length} notices");
      } else {
        _setError(response?.message ?? 'Failed to load notices');
      }
    } catch (e) {
      _setError('An error occurred while loading notices');
      LoggerService.log("Exception in getAllNotices: $e");
    } finally {
      _setLoading(false);
    }
  }

  // Load more for pagination
  Future<bool> loadMore() async {
    if (isLoadingMore || currentPage >= totalPages || clientId.isEmpty) return false;

    try {
      isLoadingMore = true;
      currentPage++;
      
      final response = await _noticeRepo.getAllGatepasses(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
      );
      
      if (response?.success == true) {
        noticeList.addAll(response!.data.notices);
        update([noticeListId]);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      isLoadingMore = false;
    }
  }

  // Refresh data
  Future<void> refreshData() async {
    await getAllNotices(isRefresh: true);
  }

  // Filter methods
  void setFilter(String filter) {
    selectedFilter = filter;
    update([filterId]);
  }

  List<Notice> get filteredNotices {
    switch (selectedFilter) {
      case 'active':
        return noticeList.where((n) => 
          n.status.toLowerCase() == 'active' && !_isExpired(n.validTill)
        ).toList();
      case 'expired':
        return noticeList.where((n) => _isExpired(n.validTill)).toList();
      default:
        return noticeList;
    }
  }

  // Utility methods
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active': return Colors.green;
      case 'inactive': return Colors.red;
      case 'expired': return Colors.grey;
      default: return Colors.orange;
    }
  }

  IconData getAttachmentIcon(String type) {
    switch (type.toLowerCase()) {
      case 'image': return Icons.image;
      case 'pdf': return Icons.picture_as_pdf;
      case 'document': return Icons.description;
      default: return Icons.attach_file;
    }
  }

  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  String formatDateTime(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${formatDate(dateString)} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateString;
    }
  }

  Notice? getNoticeById(String id) {
    try {
      return noticeList.firstWhere((n) => n.noticeId == id);
    } catch (e) {
      return null;
    }
  }

  // Private helpers
  void _setLoading(bool loading) {
    isLoading = loading;
    update([noticeListId]);
  }

  void _setError(String message) {
    hasError = true;
    errorMessage = message;
    update([noticeListId]);
  }

  bool _isExpired(String validTill) {
    try {
      return DateTime.now().isAfter(DateTime.parse(validTill));
    } catch (e) {
      return false;
    }
  }
}