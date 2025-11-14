import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';

class AddReasonSheet {
  static showCommentSheet({required Function(String) addCallBack}) {
    CommonBottomSheet.show(body: BottomSheetContent(addCallBack: addCallBack));
    // showModalBottomSheet(
    //   context: LocalStorageKeyStrings.appNavKey.currentContext!,
    //   isScrollControlled: true,
    //   shape: const RoundedRectangleBorder(
    //     borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    //   ),
    //   builder: (context) => BottomSheetContent(
    //     addCallBack: addCallBack,
    //   ),
    // );
  }
}

class BottomSheetContent extends StatefulWidget {
  final Function(String) addCallBack;

  const BottomSheetContent({super.key, required this.addCallBack});

  @override
  State<BottomSheetContent> createState() => _BottomSheetContentState();
}

class _BottomSheetContentState extends State<BottomSheetContent> {
  final TextEditingController _textController = TextEditingController();
  late ValueNotifier<bool> isButtonEnabled;

  @override
  void initState() {
    super.initState();
    isButtonEnabled = ValueNotifier(false);
    _textController.addListener(() {
      isButtonEnabled.value = _textController.text.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: SingleChildScrollView(
        child: Padding(
          padding:
              const EdgeInsets.only(top: 30, left: 15, right: 15, bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Confirm Reject",
                      style: AppTextStyle.largeHeader.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: " *",
                      style: AppTextStyle.largeHeader.copyWith(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              20.height,
              TextFormField(
                controller: _textController,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-Z0-9\s.,!?'-]"),
                  ),
                ],
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                cursorColor: AppColors.parentBgColor,
                decoration: InputDecoration(
                  hintText: "Enter reason for rejection",
                  hintStyle: AppTextStyle.hintStyle,
                  border: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightGreyColor),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.parentBgColor),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightGreyColor),
                  ),
                  disabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightGreyColor),
                  ),
                ),
                maxLines: 2,
              ),
              16.height,
              SafeArea(
                bottom: kIsWeb ? true : Platform.isAndroid,
                maintainBottomViewPadding: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    PrimaryElevatedButton(
                        label: "Cancel",
                        borderColor: Colors.red,
                        fontSize: 12,
                        textColor: Colors.red,
                        borderRadius: 8,
                        onPressed: () {
                          Navigator.pop(context);
                          widget.addCallBack('');
                        }),
                    10.width,
                    ValueListenableBuilder<bool>(
                        valueListenable: isButtonEnabled,
                        builder: (context, value, child) {
                          return PrimaryElevatedButton(
                            buttonColor: AppColors.parentBgColor,
                            label: 'Save',
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 5),
                            onPressed: value
                                ? () {
                                    Navigator.pop(context);
                                    widget.addCallBack(_textController.text);
                                  }
                                : null,
                          );
                        })
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(String text, Color color, Color buttonTextColor,
      VoidCallback? onPressed, BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.backgroundColor,
        foregroundColor: buttonTextColor,
        side: BorderSide(
          color: buttonTextColor,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        minimumSize: const Size(60, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        text,
        style: AppTextStyle.largeHeader.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: buttonTextColor,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    isButtonEnabled.dispose();
    super.dispose();
  }
}
