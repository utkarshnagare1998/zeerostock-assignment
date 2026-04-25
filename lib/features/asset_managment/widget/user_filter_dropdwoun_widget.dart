import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/asset_filter_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
 
class UserFilterDropdownWidget extends StatelessWidget {
  final AssetFilterController controller;
  final String? title;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onOpened;
 
  const UserFilterDropdownWidget({
    Key? key,
    required this.controller,
    this.title,
    this.onChanged,
    this.onOpened,
  }) : super(key: key);
 
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetFilterController>(
      init: controller,
      id: 'user_dropdown_update',
      builder: (ctrl) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title ?? 'User',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            8.height,
            TextFormField(
              controller: ctrl.userSearchController,
              onChanged: (value) {
                ctrl.onUserSearchChanged(value);
                // Parent callback should only be called on selection or clear
                if (value.isEmpty && onChanged != null) {
                   onChanged!('');
                }
              },

              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.white,
              ),
              decoration: InputDecoration(
                hintText: ctrl.selectedUserName ?? "Select user",
                hintStyle: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                ),
                fillColor: AppColors.cardBackgroundColor,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha: 0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AppColors.textGreyColor.withValues(alpha: 0.3),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.parentBgColor,
                  ),
                ),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ctrl.selectedUserId != null)
                      IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () {
                          ctrl.clearUser();
                          if (onChanged != null) {
                            onChanged!('');
                          }
                        },
                      ),
                    IconButton(
                      icon: Icon(
                        ctrl.isUserListVisible
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        if (!ctrl.isUserListVisible) {
                          onOpened?.call();
                          ctrl.openUserList();
                          return;
                        }
                        ctrl.closeUserList();
                      },
                    ),
                  ],
                ),
              ),
              onTap: () {
                if (!ctrl.isUserListVisible) {
                  onOpened?.call();
                  ctrl.openUserList();
                }
              },
            ),
            // Loading indicator
            if (ctrl.isLoadingUsers && ctrl.isUserListVisible)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha:0.1)),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.parentBgColor,
                    ),
                  ),
                ),
              ),
            // User list
            if (ctrl.isUserListVisible && 
                !ctrl.isLoadingUsers && 
                ctrl.filteredUsers.isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 200),
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha:0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha:0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: ctrl.filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = ctrl.filteredUsers[index];
                    final isSelected = user['id'] == ctrl.selectedUserId;
                    return InkWell(
                      onTap: () {
                        ctrl.updateSelectedUser(
                          user['id'],
                          user['name'],
                        );
                        // Trigger the callback when user is selected
                        if (onChanged != null && user['id'] != null) {
                          onChanged!(user['id']!);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.parentBgColor.withValues(alpha:0.1)
                              : Colors.transparent,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                user['name'] ?? '',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: isSelected
                                      ? AppColors.parentBgColor
                                      :Colors.white,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.parentBgColor,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            // Empty state
            if (ctrl.isUserListVisible && 
                !ctrl.isLoadingUsers && 
                ctrl.filteredUsers.isEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withValues(alpha:0.1)),
                ),
                child: Center(
                  child: Text(
                    'Data Not Found',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
