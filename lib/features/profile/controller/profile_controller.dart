import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/device_helper.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../dashboard/controller/dashboard_controller.dart';
import '../../visitor/controller/image_upload_controller.dart';
import '../model/profile_user_model.dart';
import '../repo/profile_repo.dart';
import 'package:go_router/go_router.dart';
import 'resignation_controller.dart';
import '../model/get_all_users_response_model.dart' as userModel;
import '../../dashboard/controller/calendar_controller.dart' as import_calendar;

class ProfileController extends GetxController {
  static const String profileUserDataWidgetKey = 'profileUserDataWidgetKey';
  static const String editProfileWidgetKey = 'editProfileWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';
  static const String imageUploadWidgetKey = 'profileImage';
  static const String userEmergencyKey = "userEmergencyKey";
  static const String userGroupKey = "userGroupKey";
  static const String allUsersWidgetKey = 'allUsersWidgetKey';
  static const String attendanceSheetKey = 'attendanceSheetKey';

  final IProfileRepo _profileRepo = ProfileRepo();
  ProfileUserModel? _profileUserResponseData;
  bool isLoading = false;
  bool isEditing = false;
  bool isEmergencyContact = false;
  bool isGroupContact = false;
  bool isMarkAttendanceInitialized = false;

  final resignationController = Get.put(ResignationController());

  // Separate loading states for different operations
  bool isSaveButtonLoading = false; // Only for Save Changes button
  bool isImageUploading = false; // Only for image upload operations

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController empIdController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController roleController = TextEditingController();
  final TextEditingController managerController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  ProfileUserModel? get profileUserDataResponse => _profileUserResponseData;
  final formKey = GlobalKey<FormState>();
  var autoValidateMode = AutovalidateMode.disabled;

  // Search
  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  bool isUserAvailabilityEnabled = false;
  bool isLoadingConfiguration = false;

  bool isSaveButtonEnable = false;

  List<userModel.Datum> allUsers = [];
  int totalUsers = 0;
  int userPageSize = 20;
  bool isUsersLoading = false;
  int currentPage = 1;
  int totalPages = 1;
  final ScrollController scrollController = ScrollController();
  int _searchRequestCount = 0;

  DateTime selectedAttendanceMonth = DateTime.now();
  Map<String, String> currentUserAttendance = {};
  userModel.Datum? selectedUserForAttendance;
  bool isSavingAttendance = false;
  Map<String, String> userMonthlyAttendance = {};
  bool isFetchingAttendance = false;
  DateTime selectedAttendanceDate = DateTime.now();
  Map<String, Map<String, String>> bulkAttendance = {};
  bool isSavingBulkAttendance = false;
  List<userModel.Datum> usersForSelection = [];
  bool isUsersForSelectionLoading = false;
  String selectionSearchQuery = "";

  Map<String, String?> userShiftSelection = {};
  Map<String, String?> initialUserShiftSelection = {};
  Map<String, List<userModel.Shift>> userShiftsByUser = {};
    Map<String, bool> updatingAttendanceUsers = {};
  Timer? _searchDebounce;

  @override
  void onInit() {
    super.onInit();
    firstNameController.addListener(validProfile);
    lastNameController.addListener(validProfile);
    // phoneController.addListener(validProfile);
    // emailController.addListener(validProfile);
    // addressController.addListener(validProfile);
    validProfile();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      if (!isUsersLoading && currentPage < totalPages) {
        currentPage++;
        getAllUsers(currentPage, userPageSize);
      }
    }
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    empIdController.dispose();
    departmentController.dispose();
    roleController.dispose();
    managerController.dispose();
    addressController.dispose();
    searchController.dispose();
    scrollController.dispose();
    _searchDebounce?.cancel();
    super.onClose();
  }

  void emergencyContact() {
    isEmergencyContact = !isEmergencyContact;
    update([userEmergencyKey]);
  }

  void groupContact() {
    isGroupContact = !isGroupContact;
    update([userGroupKey]);
  }

  void validProfile() {
    bool isValid = firstNameController.text.trim().isNotEmpty &&
        lastNameController.text.trim().isNotEmpty;
    // phoneController.text.trim().isNotEmpty &&
    // emailController.text.trim().isNotEmpty &&
    // addressController.text.trim().isNotEmpty;
    isSaveButtonEnable = isValid;
    update([editProfileWidgetKey]);
  }

  Future<void> getAllProfileUserData() async {
    try {
      isEmergencyContact = false;
      update([userEmergencyKey]);
      isLoading = true;
      update([profileUserDataWidgetKey]);
      String? userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());
      if (userId != null) {
        await Future.wait([
          _fetchProfileData(),
          checkUserAvailabilityConfiguration(),
        ]);

        Get.find<DashboardController>()
            .update([DashboardController.punchInKey]);
      }
      isLoading = false;
      update([profileUserDataWidgetKey]);
    } catch (e) {
      isLoading = false;
      update([profileUserDataWidgetKey]);
      ToastServices.error(
          "Error", "Something went wrong. Please try again later.");
    }
  }

  Future<void> _fetchProfileData() async {
    _profileUserResponseData = await _profileRepo.getProfileUserData();

    if (_profileUserResponseData?.user!.userMappings!.first.userAvailability !=
        null) {
      GetStorage().write('user_availability',
          _profileUserResponseData!.user!.userMappings!.first.userAvailability);
    }
  }

  var profileImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();

  void navigateToEditProfile(String uuid) {
    _initializeEditControllers();
    LocalStorageKeyStrings.appNavKey.currentContext
        ?.push("${AppRoutes.editProfileScreen}/$uuid");
  }

  void _initializeEditControllers() {
    if (_profileUserResponseData != null) {
      firstNameController.text = _profileUserResponseData?.user!.firstName ?? '';
      lastNameController.text = _profileUserResponseData?.user!.lastName ?? '';
      phoneController.text = _profileUserResponseData?.user!.phone ?? '';
      emailController.text = _profileUserResponseData?.user!.email ?? '';
      addressController.clear();
      // if (_profileUserResponseData!.officialInformation != null &&
      //     _profileUserResponseData!.officialInformation!.isNotEmpty) {
      //   empIdController.text = _profileUserResponseData!.officialInformation![0].department?.id ?? '';
      //   departmentController.text = _profileUserResponseData!.officialInformation![0].department?.name ?? '';
      //   roleController.text = _profileUserResponseData!.officialInformation![0].role?.name ?? '';
      //   managerController.text = _profileUserResponseData!.officialInformation![0].department?.name ?? ''; // Assuming manager is stored in department
      // }
      final ImageUploadController imageUploadController =
          Get.find<ImageUploadController>();
      imageUploadController.uploadedImageUrl =
          _profileUserResponseData?.user?.profileImage ?? "";
    }
    update([editProfileWidgetKey]);
  }

  Future<void> updateProfileData(
      String uuid, String? profileImage, bool isFromSaveButton) async {
    try {
      // Set appropriate loading state based on operation type
      showLoadingDialog();
      if (isFromSaveButton) {
        isSaveButtonLoading = true;
        update([editProfileWidgetKey]);
      } else {
        isImageUploading = true;
        update([imageUploadWidgetKey]);
      }

      if (profileImage != null && !isFromSaveButton) {
        // Image-only update
        String clientId=GetStorage().read(LocalStorageKeyStrings.clientId).toString();
        final Map<String, dynamic> updateImageData = {
          "profile_image": profileImage,
          "id": uuid,
          "client_id": GetStorage().read(LocalStorageKeyStrings.clientId).toString()
        };
        await _profileRepo.updateProfileUserData(updateImageData, uuid, clientId);
      } else {
        // Full profile update (from Save Changes button)
        final ImageUploadController imageUploadController =
            Get.find<ImageUploadController>();
                    String clientId=GetStorage().read(LocalStorageKeyStrings.clientId).toString();

        final Map<String, dynamic> updateData = {
          // "profile_image": imageUploadController.uploadedImageUrl,
          "id": uuid,
          "client_id": GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
          "first_name": firstNameController.text,
          "last_name": lastNameController.text,
          // "phone": phoneController.text,
          // "email": emailController.text,
          // "address": addressController.text,
        };
        await _profileRepo.updateProfileUserData(updateData, uuid,clientId);
        addressController.clear();
      }

      await getAllProfileUserData();

      if (isFromSaveButton) {
        LocalStorageKeyStrings.appNavKey.currentContext?.pop();
      }

      isEditing = false;
      update([editProfileWidgetKey, profileUserDataWidgetKey]);
      if (isFromSaveButton) {
        ToastServices.success("Success", "Profile updated successfully!");
      } else {
        ToastServices.success("Success", "Image uploaded successfully!");
      }
     
    } catch (e) {
      ToastServices.error("Error", "Failed to update profile. Please try again.");
    } finally {
      hideLoadingDialog();
      // Reset appropriate loading state
      if (isFromSaveButton) {
        isSaveButtonLoading = false;
        update([editProfileWidgetKey]);
      } else {
        isImageUploading = false;
        update([imageUploadWidgetKey]);
      }
    }
  }

  Future<void> checkUserAvailabilityConfiguration() async {
    try {
      isLoadingConfiguration = true;
      update([profileUserDataWidgetKey]);
      isUserAvailabilityEnabled = await _profileRepo.getConfigurationValue('user_availability_enabled');
            
    } catch (e, stackTrace) {
      LoggerService.log("Stack trace: $stackTrace");
      isUserAvailabilityEnabled = false;
    } finally {
      isLoadingConfiguration = false;
      update([profileUserDataWidgetKey]);
    }
  }

  void showImagePickerDialog(BuildContext context) {
    final String? uuid = _profileUserResponseData?.user?.id?.toString();

    if (uuid == null) {
      ToastServices.error("Error", "User ID not found");
      return;
    }

    final ImageUploadController imageUploadController =
        Get.find<ImageUploadController>();

    CommonBottomSheet.show(
      body: SafeArea(
        bottom: true,
        top: false,
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: AppColors.white,
              ),
              title: Text(
                "Camera",
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.white, fontSize: 14),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpdateImage(
                    ImageSource.camera, uuid, imageUploadController);
              },
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: AppColors.white,
                ),
                title: Text("Gallery",
                    style: AppTextStyle.mediumNormalText
                        .copyWith(color: AppColors.white, fontSize: 14)),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndUpdateImage(
                      ImageSource.gallery, uuid, imageUploadController);
                },
              ),
            ),
          ],
        ),
      ),
      constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width,
          maxHeight: MediaQuery.of(context).size.height),
    );
  }

  Future<void> _pickAndUpdateImage(ImageSource source, String uuid,
      ImageUploadController imageUploadController) async {
    try {
   
      isImageUploading = true;
      update([imageUploadWidgetKey]);

      final XFile? pickedFile = await imageUploadController.pickImage(source);

      if (pickedFile != null) {
        String? uploadedUrl = imageUploadController.uploadedImageUrl;

        if (uploadedUrl.isNotEmpty) {
          await updateProfileData(uuid, uploadedUrl, false);

          _profileUserResponseData?.user?.profileImage = uploadedUrl;
          update([profileUserDataWidgetKey]);
        } else {
          ToastServices.error(
              "Error", "Failed to upload image. Please try again.");
        }
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to update profile image. Please try again.");
    } finally {
      isImageUploading = false;
      update([imageUploadWidgetKey]);
    }
  }

  Future<void> removeProfilePhoto() async {
    try {
      showLoadingDialog();
      isImageUploading = true;
      update([imageUploadWidgetKey]);

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final String userId =
          (_profileUserResponseData?.user?.id?.toString().isNotEmpty ?? false)
              ? _profileUserResponseData!.user!.id.toString()
              : GetStorage()
                  .read(LocalStorageKeyStrings.loggedInUserId)
                  .toString();

      final Map<String, dynamic> payload = {
        "id": userId,
        "client_id": clientId,
        "profile_image": "",
      };

      final response =
          await _profileRepo.removeProfilePhoto(payload, userId, clientId);

      if (response != null) {
        final ImageUploadController imageUploadController =
            Get.find<ImageUploadController>();
        await GetStorage().remove(LocalStorageKeyStrings.profileImage);
        imageUploadController.clearImage();
        _profileUserResponseData?.user?.profileImage = "";
        update([profileUserDataWidgetKey, imageUploadWidgetKey]);
        await getAllProfileUserData();

     const message = "Profile photo removed successfully";
        ToastServices.success("Success", message);
      } else {
        ToastServices.error("Error", "Failed to remove profile photo.");
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to remove profile photo.");
    } finally {
      hideLoadingDialog();
      isImageUploading = false;
      update([imageUploadWidgetKey]);
    }
  }

  String? activeTooltipValue;
  String topTooltip = 'topTooltip';
  OverlayEntry? _tooltipOverlay;

  void _showOverlayTooltip(BuildContext context, String value, double maxWidth,
      LayerLink layerLink) {
    hidetooltip();

    _tooltipOverlay = OverlayEntry(
      builder: (_) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: hidetooltip,
              behavior: HitTestBehavior.translucent,
              child: Container(),
            ),
          ),
          CompositedTransformFollower(
            link: layerLink,
            showWhenUnlinked: false,
            followerAnchor: Alignment.topCenter,
            targetAnchor: Alignment.bottomCenter,
            offset: const Offset(0, 5),
            child: Material(
              color: AppColors.transparent,
              child: Container(
                constraints: BoxConstraints(maxWidth: maxWidth),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  value,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.mediumHeader
                      .copyWith(color: AppColors.white, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_tooltipOverlay!);
  }

  void toggleTooltip({
    required BuildContext context,
    required String value,
    required double maxWidth,
    required LayerLink layerLink,
  }) {
    if (activeTooltipValue == value) {
      hidetooltip();
    } else {
      activeTooltipValue = value;
      _showOverlayTooltip(context, value, maxWidth, layerLink);
    }
  }

  void hidetooltip() {
    _tooltipOverlay?.remove();
    _tooltipOverlay = null;
    activeTooltipValue = null;
  }
  String getAttendanceType(UserHrmsConfiguration? config) {
    if (config == null) return '-';

    List<String> activeTypes = [];

    if (config.isGeofencing == true) {
      activeTypes.add('Geofencing');
    }
    if (config.isRemote == true) {
      activeTypes.add('Remote');
    }
    if (config.isMachinePunch == true) {
      activeTypes.add('Machine Punch');
    }
    if (config.isIpAddressBased == true) {
      activeTypes.add('IP Based');
    }
    if (config.isOfficeIpAddressBased == true) {
      activeTypes.add('Office IP Based');
    }
    if (config.isRemoteTracker == true) {
      activeTypes.add('Remote Tracker');
    }

    return activeTypes.isEmpty ? '-' : activeTypes.join(', ');
  }

  Future<void> updateUserAvailability(int availability) async {
    try {
      final int previousAvailability = 
          _profileUserResponseData?.user?.userMappings?.first.userAvailability ?? 1;

      _profileUserResponseData?.user?.userMappings?.first.userAvailability = availability;
      update([profileUserDataWidgetKey]);

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final String userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

    final Map<String, dynamic> payload = await DeviceHelper().generateAvailabilityPayload(
        userId,
        availability,
      );


      final bool success = await _profileRepo.userAvailability(
        clientId,
        userId,
        payload,
      );

      if (success) {
        GetStorage().write('user_availability', availability);

        try {
          final ImageUploadController imageController =
              Get.find<ImageUploadController>();
          imageController.update(['profileImage']);
        } catch (e) {}

        ToastServices.success("Success", "Availability status updated!");
      } else {
        _profileUserResponseData?.user?.userMappings?.first.userAvailability =
            previousAvailability;
        update([profileUserDataWidgetKey]);
        ToastServices.error("Error", "Failed to update availability status");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "An error occurred while updating availability");
      update([profileUserDataWidgetKey]);
    }
  }
  Future<void> handleLogoutWithAvailability() async {
    try {
    final String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
    final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      if (clientId != null && clientId.isNotEmpty) {
      final Map<String, dynamic> offlinePayload = await DeviceHelper().generateAvailabilityPayload(
          userId,
          4,
        );

        await _profileRepo.userAvailability(clientId, userId, offlinePayload);
      }
    } catch (e) {}
  }

  void _normalizeUserData(dynamic res) {
    if (res is! Map<String, dynamic> || res['data'] is! List) return;
    for (var i in res['data']) {
      final uId = i['user_id'] ??= "";
      i['date_in_iso_format'] = (i['date_in_iso_format']?.isEmpty ?? true) ? DateTime.now().toIso8601String() : i['date_in_iso_format'];
      i['status'] ??= "";
      i['is_late'] ??= false;
      i['total_break'] ??= "00:00:00";
      i['total_break_count'] ??= 0;

      final u = i['user'] ??= {};
      u['id'] ??= uId;
      u['first_name'] ??= "Unknown";
      u['last_name'] ??= "";

      i['leave'] ??= {"id": null};
      if (i['attendance_shift'] is Map) {
        i['attendance_shift']['id'] ??= "default";
        i['attendance_shift']['name'] ??= "Default";
      }
    }
    res['pagination'] ??= {"limit": 20, "totalPages": 1, "totalCount": 0};
  }

  Future<void> getAllUsers(int page, int limit) async {
    final int currentRequest = ++_searchRequestCount;
    try {
      isUsersLoading = true;
      update([allUsersWidgetKey]);

      String? storageClientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      String clientId = storageClientId?.toString() ?? "";

      if (clientId.isEmpty || clientId == "null") {
        isUsersLoading = false;
        update([allUsersWidgetKey]);
        return;
      }

      final Map<String, dynamic> queryParams = {
        "page": page.toString(),
        "limit": limit.toString(),
        "date_in_iso_format": "${selectedAttendanceDate.year}-${selectedAttendanceDate.month.toString().padLeft(2, '0')}-${selectedAttendanceDate.day.toString().padLeft(2, '0')}",
      };

      if (searchQuery.isNotEmpty) {
        queryParams["k"] = searchQuery;
      }

      final   raw = await _profileRepo.getHierarchyUsers(clientId: clientId, page: page, limit: limit, data: queryParams);
      if (currentRequest != _searchRequestCount || raw == null) return;
      _normalizeUserData(raw);
      final response = userModel.GetAllUsersResponseModel.fromJson(raw);

      for (final u in response.data) {
        final String? uid = u.user.id ?? u.userId;
        if (uid == null) {
          continue;
        }

        final List<userModel.Shift> shifts =
            List<userModel.Shift>.from(u.user.shifts ?? []);

        if (u.attendanceShift != null && u.attendanceShift?.id != null) {
          if (!shifts.any((s) => s.id == u.attendanceShift!.id)) {
            shifts.add(userModel.Shift(
              id: u.attendanceShift!.id,
              shiftType: u.attendanceShift!.name ,
              isCurrent: false,
            ));
          }
        }
        userShiftsByUser[uid] = shifts;

        if (shifts.isNotEmpty && !userShiftSelection.containsKey(uid)) {
          final String? shiftId = (u.attendanceShift != null &&
                  shifts.any((s) => s.id == u.attendanceShift!.id))
              ? u.attendanceShift!.id
              : (shifts.firstWhereOrNull((s) => s.isCurrent == true)?.id ??
                  (shifts.isNotEmpty ? shifts.first.id : null));

          if (shiftId != null) {
            userShiftSelection[uid] = shiftId;
            initialUserShiftSelection[uid] = shiftId;
          }
        } else if (userShiftSelection[uid] != null &&
            !shifts.any((s) => s.id == userShiftSelection[uid])) {
          final String? shiftId = (u.attendanceShift != null &&
                  shifts.any((s) => s.id == u.attendanceShift!.id))
              ? u.attendanceShift!.id
              : (shifts.firstWhereOrNull((s) => s.isCurrent == true)?.id ??
                  (shifts.isNotEmpty ? shifts.first.id : null));

          userShiftSelection[uid] = shiftId;
          initialUserShiftSelection[uid] = shiftId;
        } else if (shifts.isNotEmpty &&
            !initialUserShiftSelection.containsKey(uid)) {
          initialUserShiftSelection[uid] = userShiftSelection[uid];
        }
      }

      if (page == 1) {
        allUsers = response.data;
      } else {
        allUsers.addAll(response.data);
      }
      totalPages = response.pagination.totalPages ;
      totalUsers = response.pagination.totalCount ;
    
      isUsersLoading = false;
      update([allUsersWidgetKey]);
    } catch (e) {
      if (currentRequest != _searchRequestCount) return;
      isUsersLoading = false;
      update([allUsersWidgetKey]);
    }
  }

  void updateSelectedAttendanceDate(DateTime date) {
    selectedAttendanceDate = date;
    bulkAttendance.clear();
    userShiftsByUser.clear();
    userShiftSelection.clear();
    update([allUsersWidgetKey]);
    refreshUsers();
  }
  Future<void> getSelectionUsers({String? query}) async {
    try {
      isUsersForSelectionLoading = true;
      usersForSelection = [];
      selectionSearchQuery = query ?? "";
      update([allUsersWidgetKey]);

      String? storageClientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String clientId = storageClientId?.toString() ?? "";
      if (clientId.isEmpty || clientId == "null") {
        isUsersForSelectionLoading = false;
        update([allUsersWidgetKey]);
        return;
      }

      final Map<String, dynamic> queryParams = {
        "page": "1",
        "limit": "20",
        "date_in_iso_format": "${selectedAttendanceDate.year}-${selectedAttendanceDate.month.toString().padLeft(2, '0')}-${selectedAttendanceDate.day.toString().padLeft(2, '0')}",
      };

      if (selectionSearchQuery.isNotEmpty) {
        queryParams["k"] = selectionSearchQuery;
      }

      final raw = await _profileRepo.getHierarchyUsers(clientId: clientId, page: 1, limit: 20, data: queryParams);
      if (raw == null) return;
      _normalizeUserData(raw);
      final response = userModel.GetAllUsersResponseModel.fromJson(raw);

      usersForSelection = response.data;
      LoggerService.log("Fetched ${usersForSelection.length} users for selection");
    
      isUsersForSelectionLoading = false;
      update([allUsersWidgetKey]);
    } catch (e) {
      LoggerService.log("Error fetching selection users: $e");
      isUsersForSelectionLoading = false;
      usersForSelection = [];
      update([allUsersWidgetKey]);
    }
  }

  void searchSelectionUsers(String query) {
    if (_searchDebounce?.isActive ?? false) _searchDebounce?.cancel();
    selectionSearchQuery = query;
    isUsersForSelectionLoading = true;
    update([allUsersWidgetKey]);

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      getSelectionUsers(query: query);
    });
  }

  String _getOriginalEffectiveStatus(userModel.Datum user) {
    final String originalStatus = user.status;
    final String originalStatusUpper = originalStatus.trim().toUpperCase();

    String? originalHalfDayType;
    if (user.leave.id != null) {
      final date = user.dateInIsoFormat;
      final from = user.leave.leaveFrom;
      final till = user.leave.leaveTill;

      if (from != null &&
          date.year == from.year &&
          date.month == from.month &&
          date.day == from.day) {
        originalHalfDayType = user.leave.startHalfDayType;
      } else if (till != null &&
          date.year == till.year &&
          date.month == till.month &&
          date.day == till.day) {
        originalHalfDayType = user.leave.endHalfDayType?.toString();
      }
    }

    if (originalHalfDayType?.trim().toUpperCase() == 'F' ||
        originalHalfDayType?.trim().toUpperCase() == 'FH') {
      return 'FH';
    } else if (originalHalfDayType?.trim().toUpperCase() == 'S' ||
        originalHalfDayType?.trim().toUpperCase() == 'SH') {
      return 'SH';
    } else {
      return originalStatusUpper;
    }
  }

  void onShiftChanged(String userId, String shiftId, userModel.Datum user,{BuildContext? context}) {
    if (userShiftSelection[userId] == shiftId) return;

    final String? initialShift = initialUserShiftSelection[userId];
    userShiftSelection[userId] = shiftId;

    final String originalEff = _getOriginalEffectiveStatus(user);
    final String? localStatus = bulkAttendance[userId]?["status"];

    final String effectiveStatus = localStatus ?? originalEff;

    final List<String> validAttendanceStatuses = ["P", "A", "FH", "SH", "HUL"];

    if (shiftId != initialShift && validAttendanceStatuses.contains(effectiveStatus)) {
      _markForUpdate(userId, effectiveStatus);
    } else if (shiftId == initialShift) {
       if (localStatus != null && (localStatus == originalEff || (originalEff.isEmpty && localStatus == "A"))) {
        bulkAttendance.remove(userId);
      }
    }
    update([allUsersWidgetKey]);
      if (bulkAttendance.isNotEmpty) {
      saveBulkAttendance(context);
    }
  }

  void _markForUpdate(String userId, String status) {
    bulkAttendance[userId] = {
      "status": status == "FH" || status == "SH" ? "HUL" : status,
    };
    if (status == "FH" || status == "SH") {
      bulkAttendance[userId]!["leave_half"] = status;
    }
  }

  void markUserBulkAttendance(String userId, String status, userModel.Datum user, {BuildContext? context}) {
    final String originalStatus = _getOriginalEffectiveStatus(user);
    final String? initialShift = initialUserShiftSelection[userId];
    final String? currentShift = userShiftSelection[userId];

    final bool shiftChanged = initialShift != currentShift;

    if (status == originalStatus && !shiftChanged) {
      bulkAttendance.remove(userId);
    } else {
      if (status.isEmpty && shiftChanged) {
        bulkAttendance.remove(userId);
      } else {
        _markForUpdate(userId, status);
      }
    }
    if (bulkAttendance.containsKey(userId)) {
      updatingAttendanceUsers[userId] = true;
    }
    update([allUsersWidgetKey]);
      if (bulkAttendance.isNotEmpty) {
      saveBulkAttendance(context);
    }
    else {
      updatingAttendanceUsers.remove(userId);
      update([allUsersWidgetKey]);
    }
  }

  Future<void> saveBulkAttendance(BuildContext? context) async {
    if (bulkAttendance.isEmpty) {
      ToastServices.info("Info", "No attendance changes to save");
      return;
    }

    try {
      isSavingBulkAttendance = true;
      // update([allUsersWidgetKey]);

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final String dateKey =
          "${selectedAttendanceDate.year}-${selectedAttendanceDate.month.toString().padLeft(2, '0')}-${selectedAttendanceDate.day.toString().padLeft(2, '0')}";

      final List<Map<String, dynamic>> attendanceData = [];
            final List<String> userIdsBeingSaved = bulkAttendance.keys.toList();
      bool missingShiftForUser = false;
      bulkAttendance.forEach((userId, record) {
        final Map<String, dynamic> recordData = {
          "date": dateKey,
          "status": record["status"]!,
        };

        if (record.containsKey("leave_half")) {
          recordData["leave_half"] = record["leave_half"];
        }

        final List<userModel.Shift> shiftsForUser =
            userShiftsByUser[userId] ?? const [];
        final String? shiftIdForUser = userShiftSelection[userId];
        if (shiftsForUser.isNotEmpty &&
            (shiftIdForUser == null || shiftIdForUser.isEmpty)) {
          missingShiftForUser = true;
        }
        if (shiftIdForUser != null && shiftIdForUser.isNotEmpty) {
          recordData["shift_id"] = shiftIdForUser;
        }

        attendanceData.add({
          "user_id": userId,
          "records": [recordData],
        });
      });

      final Map<String, dynamic> payload = {
        "attendance": attendanceData,
      };

      if (missingShiftForUser) {
        ToastServices.error(
          "Error",
          "Please select shift for all users who have shifts before saving attendance",
        );
        isSavingBulkAttendance = false;
        update([allUsersWidgetKey]);
        return;
      }

      bool success = false;
      String? errorMessage;
      String? successMessage;

      try {
        final response = await _profileRepo.updateUserAttendance(payload, clientId);
        success = response['success'] ?? false;
        successMessage = response['message'];
        errorMessage = response['error'];
      } catch (e) {
        errorMessage = e.toString();
        success = false;
      }

      isSavingBulkAttendance = false;
      update([allUsersWidgetKey]);

      if (success) {
       

        bulkAttendance.clear();

        await getAllUsers(1, userPageSize);

        try {
          if (Get.isRegistered<import_calendar.CalendarController>()) {
            await Get.find<import_calendar.CalendarController>().getAttendanceData();
          }
        } catch (_) {}
          ToastServices.success(
          "Success",
          successMessage ?? "Attendance saved successfully",
        );
      } else {
        ToastServices.error(
          "Error",
          errorMessage ?? "Failed to save attendance",
        );
      }
    } catch (e) {
      LoggerService.log("Error saving bulk attendance: $e");
      isSavingBulkAttendance = false;
      } finally {
      updatingAttendanceUsers.clear();
      update([allUsersWidgetKey]);
      
    }
  }
  void resetMarkAttendanceState() {
    isMarkAttendanceInitialized = false;
    bulkAttendance.clear();
    selectedAttendanceDate = DateTime.now();
    searchController.clear();
    searchQuery = "";
    currentPage = 1;
    allUsers.clear();
    totalUsers = 0;
    isUsersLoading = false;
    userShiftsByUser.clear();
    userShiftSelection.clear();
    update([allUsersWidgetKey]);
  }

  Future<void> refreshUsers() async {
    currentPage = 1;
    allUsers.clear();
    bulkAttendance.clear();
    userShiftsByUser.clear();
    userShiftSelection.clear();
    update([allUsersWidgetKey]);
    await getAllUsers(1, userPageSize);
  }

  void searchUsers(String query) {
    _searchRequestCount++; // Invalidate ongoing requests
    if (_searchDebounce?.isActive ?? false) _searchDebounce?.cancel();

    searchQuery = query;
    currentPage = 1;

    if (scrollController.hasClients) {
      scrollController.jumpTo(0.0);
    }

    isUsersLoading = true;
    allUsers.clear();
    update([allUsersWidgetKey]);

    if (query.isEmpty) {
      getAllUsers(1, userPageSize);
    } else {
      _searchDebounce = Timer(const Duration(milliseconds: 500), () {
        getAllUsers(1, userPageSize);
      });
    }
  }

  void initializeMarkAttendanceScreen() {
    selectedAttendanceDate = DateTime.now();
    searchController.clear();
    searchQuery = "";
    bulkAttendance.clear();
    allUsers.clear();
    totalUsers = 0;
    currentPage = 1;
    isUsersLoading = true;
    userShiftsByUser.clear();
    userShiftSelection.clear();
    update([allUsersWidgetKey]);

    getAllUsers(1, userPageSize);
  }

  void clearSearch() {
    searchController.clear();
    searchQuery = "";
  }

  void resetMarkAttendanceFlag() {
    isMarkAttendanceInitialized = false;
    _searchDebounce?.cancel();
    bulkAttendance.clear();
    searchQuery = "";
    searchController.clear();
    allUsers.clear();
    currentPage = 1;
    selectedAttendanceDate = DateTime.now();
    userShiftsByUser.clear();
    userShiftSelection.clear();
    update([allUsersWidgetKey]);
  }

  Future<void> selectUserForAttendance(userModel.Datum user) async {
    selectedUserForAttendance = user;
    selectedAttendanceMonth = DateTime.now();
    currentUserAttendance.clear();
    userMonthlyAttendance.clear();
    update([attendanceSheetKey]);
    await fetchUserAttendanceForMonth();
  }

  void changeAttendanceMonth(int monthDelta) async {
    selectedAttendanceMonth = DateTime(
      selectedAttendanceMonth.year,
      selectedAttendanceMonth.month + monthDelta,
    );
    currentUserAttendance.clear();
    userMonthlyAttendance.clear();
    update([attendanceSheetKey]);
    await fetchUserAttendanceForMonth();
  }

  Future<void> fetchUserAttendanceForMonth() async {
    if (selectedUserForAttendance == null) return;

    try {
      isFetchingAttendance = true;
      update([attendanceSheetKey]);

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final String month =
          selectedAttendanceMonth.month.toString().padLeft(2, '0');
      final String year = selectedAttendanceMonth.year.toString();

      final Map<String, dynamic> params = {
        "client_id": clientId,
        "month": month,
        "year": year,
        "user_id": selectedUserForAttendance?.userId ?? "",
      };

      final response = await _profileRepo.getUserAttendance(params);

      if (response != null && response.attendances != null) {
        userMonthlyAttendance.clear();
        for (var att in response.attendances!) {
          if (att.dateInIsoFormat != null && att.status != null) {
            userMonthlyAttendance[att.dateInIsoFormat!] = att.status.toString();
          }
        }
      }
    } catch (e) {
      LoggerService.log("Error fetching user attendance: $e");
    } finally {
      isFetchingAttendance = false;
      update([attendanceSheetKey]);
    }
  }

  void markUserAttendance(DateTime date, String status) {
    final dateKey =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    if (currentUserAttendance[dateKey] == status) {
      currentUserAttendance.remove(dateKey);
    } else {
      currentUserAttendance[dateKey] = status;
    }
    update([attendanceSheetKey]);
  }

  Future<void> saveAttendance() async {
    if (selectedUserForAttendance == null || currentUserAttendance.isEmpty) {
      ToastServices.info("Info", "No attendance changes to save");
      return;
    }

    try {
      isSavingAttendance = true;
      update([attendanceSheetKey]);

      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();

      final List<Map<String, String>> recordsList = [];
      final String? uid = selectedUserForAttendance?.userId;
      if (uid == null) return;
      final List<userModel.Shift> shiftsForUser =
          userShiftsByUser[uid] ?? (selectedUserForAttendance?.user.shifts ?? []);
      final String? shiftIdForUser = userShiftSelection[uid];

      if (shiftsForUser.isNotEmpty &&
          (shiftIdForUser == null || shiftIdForUser.isEmpty)) {
        ToastServices.error("Error", "Please select shift before saving attendance");
        isSavingAttendance = false;
        update([attendanceSheetKey]);
        return;
      }

      currentUserAttendance.forEach((dateKey, status) {
        if (status.isNotEmpty) {
          final record = <String, String>{
            "date": dateKey,
            "status": status,
          };

          if (shiftIdForUser != null && shiftIdForUser.isNotEmpty) {
            record["shift_id"] = shiftIdForUser;
          }

          recordsList.add(record);
        }
      });

      final Map<String, dynamic> payload = {
        "attendance": [
          {
            "user_id": selectedUserForAttendance?.userId ?? "",
            "records": recordsList,
          }
        ],
      };

      final Map<String, dynamic> response =
          await _profileRepo.updateUserAttendance(payload, clientId);

      if (response['success'] == true) {
        ToastServices.success(
    "Success", 
    response['message'] ?? "Attendance saved successfully"
  );

        currentUserAttendance.clear();
        try {
          if (Get.isRegistered<import_calendar.CalendarController>()) {
            Get.find<import_calendar.CalendarController>().getAttendanceData();
          }
        } catch (_) {}

        await fetchUserAttendanceForMonth();
      } else {
        ToastServices.error(
    "Error", 
    response['error'] ?? "Failed to save attendance"
  );
      }
    } catch (e) {
      LoggerService.log("Error saving attendance: $e");
      ToastServices.error("Error", "Something went wrong");
    } finally {
      isSavingAttendance = false;
      update([attendanceSheetKey]);
    }
  }

  List<DateTime> getDaysInMonth(DateTime month) {
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    return List.generate(
        lastDay, (index) => DateTime(month.year, month.month, index + 1));
  }

  String getNanes(String firstName, String? lastName) {
    final firstInitial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';

    final lastInitial = (lastName != null && lastName.isNotEmpty)
        ? lastName[0].toUpperCase()
        : '';

    return (firstInitial + lastInitial).isNotEmpty
        ? firstInitial + lastInitial
        : '?';
  }

  Color getAvailabilityColor(int? availability) {
    if (availability == null) {
      return Colors.grey;
    }

    switch (availability) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.red;
      case 4:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

}
