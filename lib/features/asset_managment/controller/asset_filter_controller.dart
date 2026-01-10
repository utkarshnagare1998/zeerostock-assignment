import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../repo/asset_managment_repo.dart';

class AssetFilterController extends GetxController {
  final IAssetRepo _assetRepo = AssetRepo();
  
  final String filterKey = 'filter_key';
  
  String? selectedUserId;
  String? selectedPriority;
  String? selectedRequestType;
  String? selectedStatus;
  
  List<Map<String, String>> users = [];
  
  bool isLoadingUsers = false;
  
  List<String> priorities = ['low', 'medium', 'high', 'urgent'];
  List<String> requestTypes = ['new', 'replace', 'repair', 'return', 'checkout'];
  List<String> statuses = [
    'pending', 
    'pending_approval', 
    'approved', 
    'rejected', 
    'allocated', 
    'disallocated', 
    'returned', 
    'in_progress', 
    'resolved', 
    'repaired', 
    'replaced'
  ];
  
  @override
  void onInit() {
    super.onInit();
    loadUsers();
  }
  
 Future<void> loadUsers() async {
  try {
    isLoadingUsers = true;
    update([filterKey]);
    
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId) ?? '';
    
    if (clientId.isEmpty) {
      LoggerService.error("❌ Client ID is empty");
      isLoadingUsers = false;
      update([filterKey]);
      return;
    }
    
    LoggerService.log("🔄 Loading users for clientId: $clientId");
    
    final response = await _assetRepo.getAssetUsers(
      clientId: clientId,
      page: 1, 
      limit: 100, 
      data: {'status': 'active'}, 
    );
    
    
    if (response != null && response.data != null && response.data.isNotEmpty) {
      List<Map<String, String>> fetchedUsers = [];
      
      
      for (var user in response.data) {
        String firstName = user.firstName ?? '';
        String lastName = user.lastName ?? '';
        String fullName = "$firstName $lastName".trim();
        String userId = user.id;
        
        if (fullName.isNotEmpty && userId.isNotEmpty) {
          fetchedUsers.add({
            'id': userId,
            'name': fullName,
          });
        }
      }
      
      users = fetchedUsers;
    } else {
      users = [];
    }
    
    isLoadingUsers = false;
    update([filterKey]);
    
  } catch (e, stackTrace) {
    LoggerService.error("❌ Error loading users: $e");
    LoggerService.error("StackTrace: $stackTrace");
    users = [];
    isLoadingUsers = false;
    update([filterKey]);
  }
}
  void setUserId(String? userId) {
    selectedUserId = userId;
    update([filterKey]);
  }
  
  void setPriority(String? priority) {
    selectedPriority = priority;
    update([filterKey]);
  }
  
  void setRequestType(String? type) {
    selectedRequestType = type;
    update([filterKey]);
  }
  
  void setStatus(String? status) {
    selectedStatus = status;
    update([filterKey]);
  }
  
  void clearAllFilters() {
    selectedUserId = null;
    selectedPriority = null;
    selectedRequestType = null;
    selectedStatus = null;
    update([filterKey]);
  }
  
  Map<String, dynamic> getFilters() {
    Map<String, dynamic> filters = {};
    
    if (selectedUserId != null && selectedUserId!.isNotEmpty) {
      filters['userId'] = selectedUserId;
    }
    if (selectedPriority != null && selectedPriority!.isNotEmpty) {
      filters['priority'] = selectedPriority;
    }
    if (selectedRequestType != null && selectedRequestType!.isNotEmpty) {
      filters['requestType'] = selectedRequestType;
    }
    if (selectedStatus != null && selectedStatus!.isNotEmpty) {
      filters['status'] = selectedStatus;
    }
    
    return filters;
  }
  
  String? getUserNameById(String? userId) {
    if (userId == null || userId.isEmpty) return null;
    try {
      return users.firstWhere((user) => user['id'] == userId)['name'];
    } catch (e) {
      return null;
    }
  }
}