// asset_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../../utils/constants/local_storage_key_strings.dart';
import '../model/asset_response_model.dart';
import '../repo/asset_managment_repo.dart';

class AssetController extends GetxController {
  // Keys for GetBuilder
  final String assetListKey = 'assetListKey';
  final String createButtonKey = 'createButtonKey';

  // Loading states
  bool isLoading = false;
  bool isPaginating = false;
  bool initialLoaded = false;

  // Pagination properties
  int currentPage = 1;
  int pageSize = 10;
  int totalRecords = 0;
  bool hasMoreData = true;

  // Data
  List<AssetMapping> assetMappingList = [];
  AssetResponse? assetResponse;

  @override
  void onInit() {
    super.onInit();
    getAllAssetMappings();
  }

  final IAssetRepo _assetRepo = AssetRepo();

  // Get all asset mappings - initial load
  Future<void> getAllAssetMappings() async {
    try {
      isLoading = true;
      currentPage = 1;
      assetMappingList.clear();
      hasMoreData = true;
      update([assetListKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _assetRepo.getAllAssetMappings(
        clientId: clientId,
        page: currentPage,
        limit: pageSize,
      );

      if (response != null) {
        assetResponse = response;
        assetMappingList = response.data ?? [];
        totalRecords = response.totalRecord ?? 0;
        hasMoreData = assetMappingList.length < totalRecords;
      }

      isLoading = false;
      initialLoaded = true;
      update([assetListKey]);
    } catch (e) {
      isLoading = false;
      update([assetListKey]);
      Get.snackbar('Error', 'Failed to fetch asset mappings: $e');
    }
  }

  // Fetch more asset mappings for pagination
  Future<void> fetchMoreAssetMappings(int page, int pageSize) async {
    if (isPaginating || !hasMoreData) return;

    try {
      isPaginating = true;

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final nextPage = currentPage + 1;

      final response = await _assetRepo.getAllAssetMappings(
        clientId: clientId,
        page: nextPage,
        limit: pageSize,
      );

      if (response != null && response.data != null && response.data!.isNotEmpty) {
        // Add new items without duplicates
        final newItems = response.data!.where((newItem) =>
            !assetMappingList.any((existing) => existing.id == newItem.id)
        ).toList();
        
        if (newItems.isNotEmpty) {
          assetMappingList.addAll(newItems);
          currentPage = nextPage;
          totalRecords = response.totalRecord ?? totalRecords;
          hasMoreData = assetMappingList.length < totalRecords;
        } else {
          hasMoreData = false;
        }
      } else {
        hasMoreData = false;
      }

      isPaginating = false;
      update([assetListKey]);
      
    } catch (e) {
      isPaginating = false;
      update([assetListKey]);
      Get.snackbar('Error', 'Failed to load more asset mappings: $e');
    }
  }

  // Refresh data
  Future<void> refreshData() async {
    await getAllAssetMappings();
  }

  // Get status color based on asset status
  Color getAssetStatusColor(String? status) {
    if (status == null) return Colors.grey;
    
    switch (status.toLowerCase()) {
      case 'available':
        return Colors.green;
      case 'assigned':
        return Colors.blue;
      case 'in_maintenance':
        return Colors.orange;
      case 'lost':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Get formatted asset status
  String getFormattedAssetStatus(String? status) {
    if (status == null) return 'Unknown';
    
    switch (status.toLowerCase()) {
      case 'available':
        return 'Available';
      case 'assigned':
        return 'Assigned';
      case 'in_maintenance':
        return 'In Maintenance';
      case 'lost':
        return 'Lost';
      default:
        return status.toUpperCase();
    }
  }
}