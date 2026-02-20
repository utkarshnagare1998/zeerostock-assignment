import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/custom_drawer_widget.dart';
import '../../../utils/widgets/data_not_found/data_not_found_button_widget.dart';
import '../../../utils/widgets/footer_widget.dart';
import '../../../utils/widgets/user_header_widget.dart';
import '../controller/employee_pip_controller.dart';
import '../widgets/custom_pip_employee_card.dart';

class EmployeePipScreen extends StatelessWidget {
  EmployeePipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
      final PipController controller = Get.find<PipController>();
  final String? clientId = GetStorage().read(LocalStorageKeyStrings.clientId);


    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BackgroundImageWidget(
                  mobileHeightFactor: 0.25,
                  webHeight: 0.2,
                  imagePath: AppImages.dashboardScreenBgImage,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Text(
                    "My Performance Improvement Plan",
                    style: AppTextStyle.largeHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
                20.height,
                Expanded(
                  child: GetBuilder<PipController>(
                    id: controller.assetWidgetKey,
                    init: controller,
                    initState: (_) {
                      if (clientId != null) {
                        controller.fetchPip(clientId: clientId!);
                      }
                    },
                    builder: (controller) {
                      if (controller.isLoading) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (controller.errorMessage != null &&
                          controller.pipList.isEmpty) {
                        return Center(
                          child: Text(
                            controller.errorMessage!,
                            textAlign: TextAlign.center,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        );
                      }

                      if (controller.pipList.isEmpty) {
                        return const DataNotFoundButtonWidget(
                          title: "No PIP Records Found",
                          des: "",
                          buttonActive: false,
                        );
                      }

                      return RefreshIndicator.adaptive(
                        
                        onRefresh: () async {
                          if (clientId != null) {
                            await controller.refreshData(clientId!);
                          }
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          itemCount: controller.pipList.length,
                          itemBuilder: (context, index) {
                            final pip = controller.pipList[index];

                            return PipCustomCard(
                              pip: pip,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 20.0, bottom: 20),
                  child: FooterWidget(getStart: false),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: UserHeaderWidget(scaffoldKey: scaffoldKey),
            ),
          ],
        ),
      ),
    );
  }
}
