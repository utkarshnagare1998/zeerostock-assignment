import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/features/group/model/group_reponse_model.dart';
import 'package:office_book_app/features/group/repo/group_repo.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';

class GroupController extends GetxController {
  /// Widget Id
  static const String groupDataWidgetKey = 'groupDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';

  /// Network Service
  GroupRepo shiftDetailRepo = GroupRepo();

  @override
  void onInit() {
    getAllGroupData();
    super.onInit();
  }

  GroupResponseModel? _groupResopnsedata;
  bool isLoading = false; // Add loading state

  /// Getter for _groupResopnsedata
  GroupResponseModel? get groupDataResponse => _groupResopnsedata;

  Future getAllGroupData() async {
    print("call");
    isLoading = true;
    update([groupDataWidgetKey]); // Update UI to show loader

    String? userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
    print("getting userid $userId");

    _groupResopnsedata = await shiftDetailRepo.getGroupData(userId: userId);
    print("call end");

    isLoading = false;
    update([groupDataWidgetKey]); // Update UI to hide loader
  }
}
