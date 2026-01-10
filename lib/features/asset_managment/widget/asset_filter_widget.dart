import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../controller/assets_requiest_controller.dart';

class AssetFilterWidget extends StatefulWidget {
  final Function(Map<String, dynamic> filters) onApplyFilters;
  final Function() onClose;
  final Function() onClearAll;
  final Map<String, dynamic>? initialFilters;
  
  const AssetFilterWidget({
    Key? key,
    required this.onApplyFilters,
    required this.onClose,
    required this.onClearAll,
    this.initialFilters,
  }) : super(key: key);

  @override
  State<AssetFilterWidget> createState() => _AdvancedFilterWidgetState();
}

class _AdvancedFilterWidgetState extends State<AssetFilterWidget> {
  String? selectedUser;
  String? selectedPriority;
  String? selectedRequestType;
  String? selectedStatus;
  
  List<String> priorities = ['low', 'medium', 'high', 'urgent'];
  List<String> requestTypes = ['new', 'replace', 'repair', 'return', 'checkout'];
  List<String> statuses = [
    'pending', 'pending_approval', 'approved', 'rejected', 
    'allocated', 'disallocated', 'returned', 'in_progress', 
    'resolved', 'repaired', 'replaced'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialFilters != null) {
      selectedUser = widget.initialFilters!['user'];
      selectedPriority = widget.initialFilters!['priority'];
      selectedRequestType = widget.initialFilters!['requestType'];
      selectedStatus = widget.initialFilters!['status'];
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Get.find<AssetsController>();
      if (controller.users.isEmpty) {
        controller.getAssetUsers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AssetsController>(
      init: Get.find<AssetsController>(),
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 8,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.parentBgColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.filter_alt_rounded,
                          color: AppColors.parentBgColor,
                          size: 24,
                        ),
                      ),
                      12.width,
                      Text(
                        'Advanced Filters',
                        style: AppTextStyle.mediumHeader.copyWith(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: widget.onClose,
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  20.height,
                  
                  _buildFilterSection(
                    title: 'User',
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textGreyColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: GetBuilder<AssetsController>(
                        id: controller.assetsKey,
                        builder: (ctrl) {
                          if (ctrl.users.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.parentBgColor,
                                      ),
                                    ),
                                  ),
                                  16.width,
                                  Text(
                                    'Loading users...',
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.textGreyColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          
                          return DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              border: InputBorder.none,
                              hintText: 'Select user',
                              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.textGreyColor,
                              ),
                            ),
                            dropdownColor: AppColors.cardBackgroundColor,
                            value: selectedUser,
                            isExpanded: true,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.white,
                            ),
                            items: ctrl.users
                                .map((user) => DropdownMenuItem<String>(
                                      value: user['id'],
                                      child: Text(
                                        user['name'] ?? 'Unknown',
                                        style: AppTextStyle.mediumNormalText.copyWith(
                                          color: AppColors.white,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedUser = value;
                              });
                            },
                            selectedItemBuilder: (context) {
                              return ctrl.users
                                  .map((user) => Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          user['name'] ?? 'Unknown',
                                          style: AppTextStyle.mediumNormalText.copyWith(
                                            color: AppColors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ))
                                  .toList();
                            },
                          );
                        },
                      ),
                    ),
                  ),
                  16.height,
                  
                  _buildFilterSection(
                    title: 'Priority',
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textGreyColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          border: InputBorder.none,
                          hintText: 'Select priority',
                          hintStyle: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                        dropdownColor: AppColors.cardBackgroundColor,
                        value: selectedPriority,
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.white,
                        ),
                        items: priorities
                            .map((priority) => DropdownMenuItem<String>(
                                  value: priority,
                                  child: Text(
                                    priority.toUpperCase(),
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedPriority = value;
                          });
                        },
                        selectedItemBuilder: (context) {
                          return priorities
                              .map((priority) => Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      priority.toUpperCase(),
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList();
                        },
                      ),
                    ),
                  ),
                  16.height,
                  
                  _buildFilterSection(
                    title: 'Request Type',
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textGreyColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          border: InputBorder.none,
                          hintText: 'Select request type',
                          hintStyle: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                        dropdownColor: AppColors.cardBackgroundColor,
                        value: selectedRequestType,
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.white,
                        ),
                        items: requestTypes
                            .map((type) => DropdownMenuItem<String>(
                                  value: type,
                                  child: Text(
                                    type.toUpperCase(),
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedRequestType = value;
                          });
                        },
                        selectedItemBuilder: (context) {
                          return requestTypes
                              .map((type) => Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      type.toUpperCase(),
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList();
                        },
                      ),
                    ),
                  ),
                  16.height,
                  
                  _buildFilterSection(
                    title: 'Status',
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.textGreyColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          border: InputBorder.none,
                          hintText: 'Select status',
                          hintStyle: AppTextStyle.mediumNormalText.copyWith(
                            color: AppColors.textGreyColor,
                          ),
                        ),
                        dropdownColor: AppColors.cardBackgroundColor,
                        value: selectedStatus,
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.white,
                        ),
                        items: statuses
                            .map((status) => DropdownMenuItem<String>(
                                  value: status,
                                  child: Text(
                                    status.replaceAll('_', ' ').toUpperCase(),
                                    style: AppTextStyle.mediumNormalText.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedStatus = value;
                          });
                        },
                        selectedItemBuilder: (context) {
                          return statuses
                              .map((status) => Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      status.replaceAll('_', ' ').toUpperCase(),
                                      style: AppTextStyle.mediumNormalText.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList();
                        },
                      ),
                    ),
                  ),
                  20.height,
                  
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            side: BorderSide(color: AppColors.redColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () {
                            setState(() {
                              selectedUser = null;
                              selectedPriority = null;
                              selectedRequestType = null;
                              selectedStatus = null;
                            });
                            widget.onClearAll();
                          },
                          child: Text(
                            'Clear All',
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.redColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      12.width,
                      Expanded(
                        flex: 2,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.parentBgColor,
                                AppColors.parentBgColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.parentBgColor.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: () {
                              Map<String, dynamic> filters = {
                                if (selectedUser != null) 'user': selectedUser,
                                if (selectedPriority != null) 'priority': selectedPriority,
                                if (selectedRequestType != null) 'requestType': selectedRequestType,
                                if (selectedStatus != null) 'status': selectedStatus,
                              };
                              widget.onApplyFilters(filters);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                8.width,
                                Text(
                                  'Apply Filters',
                                  style: AppTextStyle.mediumNormalText.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        8.height,
        child,
      ],
    );
  }
}