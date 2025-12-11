import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/mic/office_book_webluncher.dart';
import '../model/get_active_notices.dart' as active_model;
import '../model/get_all_notices.dart' as all_model;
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
      allNotices.clear();
    }

    _setLoading(true);


    if (selectedFilter == 'active') {
      final response = await _noticeRepo.getActiveNotices(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
      );

      if (response?.success == true) {
        final converted = response!.notices.map(_mapActiveNotice).toList();
                
        if (isRefresh) {
          allNotices = converted;
          noticeList = converted; 
        } else {
          allNotices.addAll(converted);
          noticeList.addAll(converted);
        }
        
        totalRecords = response.totalCount;
        totalPages = response.totalPages;
        currentPage = response.page;
        hasError = false;
        
      } else {
        _setError(response?.message ?? 'Failed to load active notices');
      }
    } else {
      final response = await _noticeRepo.getAllNotices(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
      );

      if (response?.success == true) {
        final converted = response!.notices.map(_mapAllNotice).toList();
                
        if (isRefresh) {
          allNotices = converted;
        } else {
          allNotices.addAll(converted);
        }
        
        // ✅ Apply client-side filtering as backup
        _applyClientSideFiltering();
        
        totalRecords = response.totalCount;
        totalPages = response.totalPages;
        currentPage = response.page;
        hasError = false;
        
        LoggerService.log("📊 Final noticeList count: ${noticeList.length}");
      } else {
        _setError(response?.message ?? 'Failed to load notices');
        LoggerService.log("❌ API Error: ${response?.message}");
      }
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

  noticeList = filtered;
  update([noticeListId]);
}

  // Load more for pagination
  Future<bool> loadMore() async {
  if (isLoadingMore || currentPage >= totalPages || clientId.isEmpty) return false;

  try {
    isLoadingMore = true;
    currentPage++;

    LoggerService.log("📄 Loading more notices - Page: $currentPage");

    if (selectedFilter == 'active') {
      final response = await _noticeRepo.getActiveNotices(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
      );

      if (response?.success == true) {
        final converted = response!.notices.map(_mapActiveNotice).toList();
        allNotices.addAll(converted);
        noticeList.addAll(converted); 
        update([noticeListId]);
        return true;
      }
    } else {
      final response = await _noticeRepo.getAllNotices(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
        searchQuery: searchQuery.isNotEmpty ? searchQuery : null,
      );

      if (response?.success == true) {
        final converted = response!.notices.map(_mapAllNotice).toList();
        allNotices.addAll(converted);
        _applyClientSideFiltering();
        update([noticeListId]);
        return true;
      }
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
    _searchDebounceTimer?.cancel();
    searchController.clear();
    searchQuery = '';
    currentPage = 1;
    noticeList.clear();
    allNotices.clear();
    getAllNotices(isRefresh: true);
    update([filterId, noticeListId]);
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

  Notice _mapAllNotice(all_model.Notice n) {
    return Notice(
      noticeId: n.noticeId,
      clientId: n.clientId,
      title: n.title,
      message: n.message,
      validTill: n.validTill.toIso8601String(),
      status: n.status,
      createdAt: n.createdAt.toIso8601String(),
      noticeTargets: n.noticeTargets
          .map((t) => NoticeTarget(
                noticeTargetId: t.noticeTargetId,
                targetType: t.targetType.toString().split('.').last,
                targetId: t.targetId,
              ))
          .toList(),
      attachments: n.noticeAttachments
          .map((a) => Attachment(
                id: a.id,
                attachmentType: a.attachmentType,
                attachmentLink: a.attachmentLink,
              ))
          .toList(),
    );
  }

  Notice _mapActiveNotice(active_model.Notice n) {
    return Notice(
      noticeId: n.noticeId,
      clientId: n.clientId,
      title: n.title,
      message: n.message,
      validTill: n.validTill.toIso8601String(),
      status: n.status,
      createdAt: n.createdAt.toIso8601String(),
      noticeTargets: n.noticeTargets
          .map((t) => NoticeTarget(
                noticeTargetId: t.noticeTargetId,
                targetType: t.targetType.toString(),
                targetId: t.targetId,
              ))
          .toList(),
      attachments: n.noticeAttachments
          .map((a) => Attachment(
                id: a.id,
                attachmentType: a.attachmentType,
                attachmentLink: a.attachmentLink,
              ))
          .toList(),
    );
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    super.dispose();
  }
}