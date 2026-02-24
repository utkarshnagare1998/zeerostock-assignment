import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../controller/my_assets_controller.dart';

class MyAssetRequestList extends StatefulWidget {
  const MyAssetRequestList({super.key});

  @override
  State<MyAssetRequestList> createState() => _MyAssetRequestSheetState();
}

class _MyAssetRequestSheetState extends State<MyAssetRequestList> {
  final MyAssetsController controller = Get.find<MyAssetsController>();

  @override
  void initState() {
    super.initState();
    controller.resetSearch();
    controller.myAssetList();
  }

  @override
  void dispose() {
    controller.debounce?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "My Assets",
                    style: AppTextStyle.largeHeader.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        LocalStorageKeyStrings.appNavKey.currentContext!.pop(),
                    child: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
                style:
                    AppTextStyle.mediumNormalText.copyWith(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search asset or category",
                  hintStyle: AppTextStyle.mediumNormalText
                      .copyWith(color: AppColors.textGreyColor),
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textGreyColor),
                  filled: true,
                  fillColor: AppColors.bottomBarBackColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
              ),
            ),
            16.height,
            const Divider(color: AppColors.divideColor, height: 1),
            Expanded(
              child: GetBuilder<MyAssetsController>(
                id: 'myAssetsKey',
                builder: (controller) {
                  if (controller.isMyAssetsLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                      color: AppColors.parentBgColor,
                    ));
                  }
                  if (controller.isError) {
                    return Center(
                        child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                           
                            Text(
                              controller.errorMessage ?? "An error occurred",
                              textAlign: TextAlign.center,
                              style: AppTextStyle.mediumNormalText
                                  .copyWith(color: AppColors.white),
                            ),
                            16.height,
                            ElevatedButton(
                              onPressed: () => controller.myAssetList(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.parentBgColor,
                                foregroundColor: AppColors.white,
                              ),
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                      ),
                    ));
                  }
                  if (controller.myAssetsList.isEmpty) {
                    return const Center(
                        child: SingleChildScrollView(
                            child: DataNotFoundButtonWidget(
                      title: 'No assets found',
                      des: '',
                      buttonActive: false,
                    )));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: controller.myAssetsList.length,
                    separatorBuilder: (_, __) => 12.height,
                    itemBuilder: (context, index) {
                      final item = controller.myAssetsList[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.bottomBarBackColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.divideColor.withOpacity(0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRow(
                              "Asset Category",
                              item.asset.assetCategory.subType == null ||
                                      item.asset.assetCategory.subType!.isEmpty
                                  ? item.asset.assetCategory.name
                                  : "${item.asset.assetCategory.name} - ${item.asset.assetCategory.subType}",
                            ),
                            const Divider(
                                color: AppColors.divideColor, height: 16),
                            _buildRow("Unique ID",
                                item.asset.uniqueIdentifier ?? "-"),
                            8.height,
                            _buildRow("Serial Number",
                                item.asset.serialNumber ?? "-"),
                            8.height,
                            _buildRow("Assigned Date",
                                controller.formatDate(item.assignedDate)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
