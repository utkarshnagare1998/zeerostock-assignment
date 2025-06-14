// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/backgourn_image_widget.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/custom_text_fieldform_widget/custom_text_fieldform_widget.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/scanner_controller.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  late final ScannerController controller;
  final RxString mode = RxString('in_time'); // Default is "in_time"
  final RxString action = RxString('punch_in'); // Default action is "punch_in"

  @override
  void initState() {
    super.initState();
    // Register this class as an observer for app lifecycle changes
    WidgetsBinding.instance.addObserver(this);

    // Find the controller or create if not exists
    controller = Get.isRegistered<ScannerController>()
        ? Get.find<ScannerController>()
        : Get.put(ScannerController());

    // Request text field focus after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.requestTextFieldFocus();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle app lifecycle changes
    if (controller.cameraController == null ||
        !controller.cameraController!.value.isInitialized) {
      return;
    }

    // When app is inactive or paused, dispose camera resources
    if (state == AppLifecycleState.inactive) {
      controller.onClose();
    }
    // When app is resumed, reinitialize camera if needed
    else if (state == AppLifecycleState.resumed) {
      if (controller.cameraController == null ||
          !controller.cameraController!.value.isInitialized) {
        controller.initializeCamera();
      }
    }
  }

  @override
  void dispose() {
    // Remove observer when screen is disposed
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        controller.backScreenFunction();
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Stack(
          children: [
            const BackgroundImageWidget(
              imagePath: AppImages.firstScreenBgImage,
              mobileHeightFactor: 0.5,
              webHeight: 0.5,
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  HcNormalAppbarWidget(
                    title: 'Visitor Screen',
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            30.height,
                            _inOutButtons(),
                            30.height,
                            _buildStatusText(),
                            40.height,
                            _buildCameraPreview(),
                            30.height,
                            _buildCaptureButton(),
                            30.height,
                            _buildRfidTextField(),
                            30.height,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Status text above the camera preview
  Widget _buildStatusText() {
    return GetBuilder<ScannerController>(
      id: ScannerController.cameraViewId,
      builder: (controller) {
        return Text(
          controller.capturedImage == null
              ? AppStrings.sTANDSTILLText
              : AppStrings.cAPTUREDText,
          style: AppTextStyle.largeHeader.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        );
      },
    );
  }

  Widget _inOutButtons() {
    return Row(
      children: [
        Expanded(
          child: Obx(() {
            return PrimaryElevatedButton(
              buttonColor: mode.value == 'in_time'
                  ? AppColors.bottomBarBackColor
                  : AppColors.parentBgColor
                      .withOpacity(0.2), // Active button color
              label: "In",
              onPressed: mode.value == 'in_time'
                  ? () {}
                  : () {
                      mode.value = 'in_time';
                      action.value = 'punch_in';
                    },
            );
          }),
        ),
        10.width,
        Expanded(
          child: Obx(() {
            return PrimaryElevatedButton(
              buttonColor: mode.value == 'out_time'
                  ? AppColors.bottomBarBackColor
                  : AppColors.parentBgColor
                      .withOpacity(0.3), // Active button color
              label: "Out",
              onPressed: mode.value == 'out_time'
                  ? () {}
                  : () {
                      mode.value = 'out_time';
                      action.value = 'punch_out';
                    },
            );
          }),
        ),
      ],
    );
  }

  // Camera preview or captured image
  Widget _buildCameraPreview() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double size = (constraints.maxWidth * 0.8).clamp(100.0, 400.0);
        return Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: GetBuilder<ScannerController>(
              id: ScannerController.cameraViewId,
              builder: (controller) {
                if (controller.capturedImage != null) {
                  return Image.file(
                    controller.capturedImage!,
                    fit: BoxFit.cover,
                  );
                } else if (controller.isCameraInitialized &&
                    controller.cameraController != null &&
                    controller.cameraController!.value.isInitialized) {
                  return AspectRatio(
                    aspectRatio: controller.cameraController!.value.aspectRatio,
                    child: CameraPreview(controller.cameraController!),
                  );
                } else {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                    ),
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }

  // Capture button
  Widget _buildCaptureButton() {
    return GetBuilder<ScannerController>(
      id: ScannerController.captureButtonId,
      builder: (controller) {
        return Column(
          children: [
            InkWell(
              onTap: controller.isCapturing
                  ? null
                  : () async {
                      await controller.takePicture(mode.value, action.value);
                    },
              child: SvgPicture.asset(
                AppImages.fingerPrint,
                color: AppColors.white,
              ),
            ),
            if (controller.isCapturing) ...[
              10.height,
              const CircularProgressIndicator(
                color: Colors.white,
              ),
            ],
          ],
        );
      },
    );
  }

  // RFID text field
  Widget _buildRfidTextField() {
    return GetBuilder<ScannerController>(
      id: ScannerController.textFieldFocusId,
      builder: (controller) {
        return GestureDetector(
          onTap: controller.requestTextFieldFocus,
          child: const CustomTextField(
            hintText: "RFID Details",
            // focusNode: controller.textFieldFocus,
          ),
        );
      },
    );
  }
}
