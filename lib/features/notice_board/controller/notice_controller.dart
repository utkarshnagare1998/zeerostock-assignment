import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/mic/office_book_webluncher.dart';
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
  List<Notice> allNotices = [];
  bool isLoading = false;
  bool hasError = false;
  String errorMessage = '';

  // Pagination
  int currentPage = 1;
  int totalPages = 1;
  int totalRecords = 0;
  final int pageSize = 10;
  bool isLoadingMore = false;

  // Filter & Search
  String selectedFilter = 'all';
  String searchQuery = '';

  // Search controller for the text field
  final TextEditingController searchController = TextEditingController();

  String get clientId =>
      GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

  @override
  void onInit() {
    super.onInit();
    LoggerService.log("NoticeController initialized");
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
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
        allNotices.clear(); // ✅ Clear all notices on refresh
      }

      _setLoading(true);

      // ✅ First try with API search
      LoggerService.log("📡 Making API call with search: '$searchQuery', filter: '$selectedFilter'");

      final response = await _noticeRepo.getAllGatepasses(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        status: selectedFilter == 'all' ? null : selectedFilter,
        searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
      );

      if (response?.success == true) {
        LoggerService.log("✅ API Response received: ${response!.data.notices.length} notices");

        if (isRefresh) {
          allNotices = response.data.notices;
        } else {
          allNotices.addAll(response.data.notices);
        }

        // ✅ Apply client-side filtering as backup
        _applyClientSideFiltering();

        totalRecords = response.data.pagination.totalItems;
        totalPages = response.data.pagination.totalPages;
        currentPage = response.data.pagination.currentPage;

        hasError = false;
        LoggerService.log("📊 Final filtered notices: ${noticeList.length}");

        // ✅ Debug log the first few notice titles
        if (noticeList.isNotEmpty) {
          for (int i = 0; i < (noticeList.length > 3 ? 3 : noticeList.length); i++) {
            LoggerService.log("📝 Notice ${i + 1}: ${noticeList[i].title}");
          }
        }
        
      } else {
        _setError(response?.message ?? 'Failed to load notices');
        LoggerService.log("❌ API Error: ${response?.message}");
      }
    } catch (e) {
      _setError('An error occurred while loading notices');
      LoggerService.log("💥 Exception in getAllNotices: $e");
    } finally {
      _setLoading(false);
    }
  }

  // ✅ Client-side filtering as backup
  void _applyClientSideFiltering() {
    List<Notice> filtered = List.from(allNotices);

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      LoggerService.log("🔍 Applying client-side search for: '$searchQuery'");
      filtered = filtered.where((notice) {
        final searchLower = searchQuery.toLowerCase();
        return notice.title.toLowerCase().contains(searchLower) ||
            notice.message.toLowerCase().contains(searchLower);
      }).toList();
      LoggerService.log("🔍 Client-side search result: ${filtered.length} notices");
    }

    // Apply status filter
    if (selectedFilter != 'all') {
      LoggerService.log("📋 Applying status filter: $selectedFilter");
      filtered = filtered.where((notice) {
        if (selectedFilter == 'active') {
          // Check if notice is active and not expired
          try {
            final validTill = DateTime.parse(notice.validTill);
            final isNotExpired = DateTime.now().isBefore(validTill);
            final isActive = notice.status.toLowerCase() == 'active';
            return isActive && isNotExpired;
          } catch (e) {
            return notice.status.toLowerCase() == 'active';
          }
        } else if (selectedFilter == 'expired') {
          try {
            final validTill = DateTime.parse(notice.validTill);
            return DateTime.now().isAfter(validTill);
          } catch (e) {
            return false;
          }
        }
        return notice.status.toLowerCase() == selectedFilter;
      }).toList();
      LoggerService.log("📋 Status filter result: ${filtered.length} notices");
    }

    noticeList = filtered;
  }

  // Load more for pagination
  Future<bool> loadMore() async {
    if (isLoadingMore || currentPage >= totalPages || clientId.isEmpty) return false;

    try {
      isLoadingMore = true;
      currentPage++;

      LoggerService.log("📄 Loading more notices - Page: $currentPage");

      final response = await _noticeRepo.getAllGatepasses(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        status: selectedFilter == 'all' ? null : selectedFilter,
        searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
      );

      if (response?.success == true) {
        allNotices.addAll(response!.data.notices);
        _applyClientSideFiltering(); // ✅ Reapply filtering
        update([noticeListId]);
        return true;
      }
      return false;
    } catch (e) {
      LoggerService.log("❌ Load more error: $e");
      return false;
    } finally {
      isLoadingMore = false;
    }
  }

  // Refresh data
  Future<void> refreshData() async {
    LoggerService.log("🔄 Refreshing notices data");
    await getAllNotices(isRefresh: true);
  }

  void onSearchChanged(String query) {
    final trimmedQuery = query.trim();
    LoggerService.log("🔍 Search query changed: '$query' -> '$trimmedQuery'");

    searchQuery = trimmedQuery;
    currentPage = 1;
    noticeList.clear();
    allNotices.clear();

    if (_searchDebounceTimer != null) {
      _searchDebounceTimer!.cancel();
    }

    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      getAllNotices(isRefresh: true);
    });
  }

  /// View Notice
  Future viewNoticeDocument(String noticeKey) async {
    LoggerService.log("Opening notice: $noticeKey");
    try {
      final presignedUrl =
          await _noticeRepo.getPresignedUrl(noticeKey: noticeKey);

      if (presignedUrl != null &&
          presignedUrl is String &&
          presignedUrl.isNotEmpty) {
        LoggerService.log("Presigned URL to launch: $presignedUrl");
        await launchWebUrl(presignedUrl);
      } else {
        LoggerService.log("Invalid or empty presigned URL");
      }
    } catch (e, stackTrace) {
      LoggerService.log("Failed to open notice: $e");
      LoggerService.log(stackTrace.toString());
    }
  }

  Timer? _searchDebounceTimer;

  void clearSearch() {
    LoggerService.log("🧹 Clearing search");
    searchController.clear();
    searchQuery = '';
    currentPage = 1;
    noticeList.clear();
    allNotices.clear();
    getAllNotices(isRefresh: true);
  }

  void setFilter(String filter) {
    LoggerService.log("📋 Filter changed from '$selectedFilter' to '$filter'");
    selectedFilter = filter;
    currentPage = 1;
    noticeList.clear();
    allNotices.clear();
    getAllNotices(isRefresh: true);
    update([filterId]);
  }

  // Utility methods
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.red;
      case 'expired':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  IconData getAttachmentIcon(String type) {
    switch (type.toLowerCase()) {
      case 'image':
        return Icons.image;
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'document':
        return Icons.description;
      default:
        return Icons.attach_file;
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
    LoggerService.log("❌ Error set: $message");
    update([noticeListId]);
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    super.dispose();
  }
}