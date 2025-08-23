import 'package:get_storage/get_storage.dart';

class GroupHelper {
  static const String _userGroupsKey = 'user_groups';
  static const String _selectedGroupKey = 'selected_group';
  
  static void saveUserGroups(List<dynamic> groups) {
    GetStorage().write(_userGroupsKey, groups);
  }
  
  static List<dynamic>? getUserGroups() {
    return GetStorage().read(_userGroupsKey);
  }
  
  static bool hasMultipleGroups() {
    final groups = getUserGroups();
    return groups != null && groups.length > 1;
  }
  
  static bool hasSingleGroup() {
    final groups = getUserGroups();
    return groups != null && groups.length == 1;
  }
  
  static void saveSelectedGroup(dynamic group) {
    GetStorage().write(_selectedGroupKey, group);
  }
  
  static dynamic getSelectedGroup() {
    return GetStorage().read(_selectedGroupKey);
  }
  
  static void autoSelectSingleGroup() {
    final groups = getUserGroups();
    if (groups != null && groups.length == 1) {
      saveSelectedGroup(groups[0]);
    }
  }
}