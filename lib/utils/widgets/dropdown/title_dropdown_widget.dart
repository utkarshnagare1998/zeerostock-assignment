import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../themes/app_text_style.dart';

class TitleDropdownWidget extends StatelessWidget {
  final String? title;
  final TextStyle? textStyle;
  final bool? isTitleRequired;
  final List<String> items;
  final String? hintText;
  final String? selectedValue;
  final void Function(String?)? onChanged;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final bool? isDropdownOnly;
  final bool? isOptional;
  final double? width;
  final double? paddingLeft;
  final bool? isDence;
  final Color? hintTextColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? paddingRight;
  final Icon? iconsData;
  final Color? dropdownBackgroundColor;
  final Color? itemTextColor;

  const TitleDropdownWidget({
    super.key,
    this.title,
    required this.items,
    required this.selectedValue,
    this.hintText,
    this.onChanged,
    this.textStyle,
    this.isTitleRequired = false,
    this.validator,
    this.autovalidateMode,
    this.isDropdownOnly = true,
    this.isOptional = false,
    this.width,
    this.paddingLeft,
    this.isDence,
    this.hintTextColor,
    this.backgroundColor,
    this.borderColor,
    this.paddingRight,
    this.iconsData,
    this.dropdownBackgroundColor,
    this.itemTextColor, required bool isSearchable,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDropdownOnly ?? false)
          Row(
            children: [
              if (isTitleRequired ?? false)
                Text(
                  "* ",
                  style: TextStyle(
                      color: Colors.red, fontSize: textStyle?.fontSize),
                ),
              Text(
                title ?? "",
                style: textStyle ?? Theme.of(context).textTheme.bodyMedium,
              ),
              2.width,
              if (isOptional ?? false)
                Text(
                  "(Optional)",
                  style: textStyle ?? AppTextStyle.hintStyle,
                ),
            ],
          ),
        if (isDropdownOnly ?? false) const SizedBox(height: 5),

        /// ✅ **Wrap DropdownButton2 inside FormField for Validation**
        FormField<String>(
          autovalidateMode:
              autovalidateMode ?? AutovalidateMode.onUserInteraction,
          validator: validator,
          builder: (FormFieldState<String> state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    isDense: isDence ?? false,
                    hint: hintText != null
                        ? Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              textAlign: TextAlign.left,
                              hintText!,
                              style: AppTextStyle.largeNormalText.copyWith(
                                  color:
                                      hintTextColor ?? AppColors.textGreyColor),
                            ),
                          )
                        : null,
                    items: items
                        .map(
                          (String item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(
                              item,
                              style: AppTextStyle.largeNormalText.copyWith(
                                  fontWeight: FontWeight.w400,
                                  color:
                                      itemTextColor ?? AppColors.textGreyColor),
                            ),
                          ),
                        )
                        .toList(),
                    value: items.contains(selectedValue) ? selectedValue : null,
                    onChanged: (newValue) {
                      onChanged?.call(newValue);
                      state.didChange(newValue);
                    },
                    buttonStyleData: ButtonStyleData(
                      width: width,
                      padding: EdgeInsets.only(
                          left: paddingLeft ?? 0, right: paddingRight ?? 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: borderColor ?? AppColors.lightGreyColor,
                        ),
                        color: backgroundColor ?? AppColors.whiteColor,
                      ),
                      elevation: 0,
                    ),
                    iconStyleData: IconStyleData(
                      icon: iconsData ??
                          SvgPicture.asset(
                            AppImages.downOutlineIcon,
                          ),
                    ),
                    alignment: AlignmentDirectional.center,
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: dropdownBackgroundColor ?? AppColors.whiteColor,
                      ),
                      offset: const Offset(0, 0),
                    ),
                  ),
                ),

                /// ✅ **Show Validation Error Message**
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      state.errorText!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
