import 'package:get/get.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../controller/add_allocation_controller.dart';
import '../controller/new_assets_controller.dart';
import '../repo/asset_managment_repo.dart' as asset_repo;

class UniqueIdentifierController extends GetxController {
  final String uniqueIdentifierKey = 'unique_identifier_key';

  final AddAllocationController addAllocationController =
      Get.find<AddAllocationController>();
  final NewAssetsController newAssetsController = Get.find<NewAssetsController>();
  final asset_repo.AssetRepo _assetRepo = asset_repo.AssetRepo();

  List<Map<String, dynamic>> assetDropdownItems = [];
  bool isLoadingAssets = false;
  String? assetCategoryId;
  String? requestId;

  @override
  void onInit() {
    super.onInit();
  }

  void initializeData(String requestId, String? assetCategoryId) {
    this.requestId = requestId;
    this.assetCategoryId = assetCategoryId;
    loadAssets();
  }

  Future<void> loadAssets() async {
    isLoadingAssets = true;
    update([uniqueIdentifierKey]);

    try {
      final requestDetails = newAssetsController.selectedAssetDetails;
      if (requestDetails != null && requestDetails.allocations.isNotEmpty) {
        final Map<String, Map<String, dynamic>> uniqueAssets = {};
        
        for (var allocation in requestDetails.allocations) {
          final asset = allocation.asset;
          if (asset != null) {
            final uniqueIdentifier = asset.uniqueIdentifier.isNotEmpty
                ? asset.uniqueIdentifier
                : asset.serialNumber.isNotEmpty
                    ? asset.serialNumber
                    : allocation.assetId;
            
            uniqueAssets[allocation.assetId] = {
              "id": allocation.assetId,
              "name": uniqueIdentifier,
              "categoryId": asset.assetCategory.assetCategoryId,
              "assetName": asset.assetCategory.name ?? '',
            };
          }
        }
        
        if (uniqueAssets.isNotEmpty) {
          assetDropdownItems = uniqueAssets.values.toList();
          isLoadingAssets = false;
          update([uniqueIdentifierKey]);
          return;
        }
      }

      if (assetCategoryId == null || assetCategoryId!.isEmpty) {
        assetDropdownItems = [];
        isLoadingAssets = false;
        update([uniqueIdentifierKey]);
        return;
      }

      await addAllocationController.allocateAssetSerialNo(
        assetCategoryId: assetCategoryId,
        status: 'available',
        isActive: true,
      );

      final Map<String, Map<String, dynamic>> uniqueAssets = {};

      for (var item in addAllocationController.assetDropdownItems) {
        final id = item['id']?.toString();
        if (id != null && !uniqueAssets.containsKey(id)) {
          uniqueAssets[id] = Map<String, dynamic>.from(item);
        }
      }

      assetDropdownItems = uniqueAssets.values.toList();
    } catch (e) {
      ToastServices.error('Error', 'Failed to load assets');
      assetDropdownItems = [];
    } finally {
      isLoadingAssets = false;
      update([uniqueIdentifierKey]);
    }
  }
}

