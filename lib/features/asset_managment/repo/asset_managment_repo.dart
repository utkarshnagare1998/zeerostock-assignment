// asset_repo.dart
import '../../../../utils/dependency_locator.dart';
import '../../../../utils/logger_service.dart';
import '../../../../utils/networks/network_service.dart';
import '../model/asset_response_model.dart';

abstract class IAssetRepo {
  Future<AssetResponse?> getAllAssetMappings({
    required String clientId,
    int page = 1,
    int limit = 10,
  });
}

class AssetRepo implements IAssetRepo {
  static final _instance = AssetRepo._internal();
  AssetRepo._internal();
  factory AssetRepo() => _instance;

  final NetworkService _service = getIt<NetworkService>();

  @override
  Future<AssetResponse?> getAllAssetMappings({
    required String clientId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'page': page,
        'limit': limit,
      };

      final response = await _service.postRequest(
        "/auth/api/asset/client/$clientId/asset-mapping",
        body: requestBody,
      );

      return AssetResponse.fromJson(response);
    } catch (e) {
      LoggerService.error("Error fetching asset mappings: $e");
      return null;
    }
  }
}