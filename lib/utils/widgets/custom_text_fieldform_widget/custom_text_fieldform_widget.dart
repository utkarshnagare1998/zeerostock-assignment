import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final bool isPassword;
  final String? suffixIconPath;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final Color cursorColor;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;
  final Function()? ontap;
  final bool obscureText;
  final VoidCallback? toggleObscureText;
  final FocusNode? focusNode;
  final int? maxLines;
  final bool expands;
  final bool? readOnly;
  final double? suffixIconHeight;
  final String? errorText;
  final bool? enabled; // NEW LINE
  final bool border;
  final String? labelText;
  final bool isMandatory;
  final VoidCallback? onFieldTap;
  final Color? textColor;


  const CustomTextField({
    super.key,
      required this.hintText,
      this.controller,
      this.isPassword = false,
      this.suffixIconPath,
      this.suffixIcon,
      this.keyboardType = TextInputType.text,
      this.cursorColor = Colors.green,
      this.onChanged,
      this.validator,
      this.inputFormatters,
      this.autovalidateMode,
      this.ontap,
      this.obscureText = false,
      this.toggleObscureText,
      this.focusNode,
      this.maxLines = 1,
      this.expands = false,
      this.readOnly,
      this.suffixIconHeight,
      this.errorText,
      this.enabled,
      this.isMandatory = true,
      this.textColor,
      this.border = false, this.labelText,this.onFieldTap,});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
     
        if (labelText != null && labelText!.isNotEmpty) ...[
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: labelText,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.textGreyColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                if (isMandatory)
                  TextSpan(
                    text: " *",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.redColorDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
              ],
            ),
          ),
          5.height,
        ],

        TextFormField(
          readOnly: readOnly ?? false,
          textAlign: TextAlign.start,
          inputFormatters: inputFormatters ??
              [FilteringTextInputFormatter.deny(RegExp(r'^\s+'))],
          autovalidateMode: autovalidateMode,
          validator: validator,
          controller: controller,
          obscureText: isPassword ? obscureText : false,
          cursorColor: cursorColor,
          keyboardType: keyboardType,
          enabled: enabled ?? true,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: textColor ??
                ((readOnly ?? false) ? AppColors.textGreyColor : AppColors.white),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
          focusNode: focusNode,
          onTap: onFieldTap,
          onChanged: onChanged,
          maxLines: isPassword ? 1 : maxLines,
          expands: expands,
          decoration: InputDecoration(
            enabledBorder: border
                ? OutlineInputBorder(
                    borderSide:
                        const BorderSide(color: AppColors.greyTextColor, width: 1.2),
                    borderRadius: BorderRadius.circular(8),
                  )
                : const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.greyTextColor),
                  ),
            focusedBorder: border
                ? OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: AppColors.greyTextColor, width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                  )
                : const UnderlineInputBorder(
                    borderSide:
                        BorderSide(color: AppColors.greyTextColor, width: 1.5),
                  ),
            errorBorder: border
                ? OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: AppColors.redColor, width: 1.2),
                    borderRadius: BorderRadius.circular(8),
                  )
                : const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.redColor),
                  ),
            focusedErrorBorder: border
                ? OutlineInputBorder(
                    borderSide: const BorderSide(
                        color: AppColors.redColor, width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                  )
                : const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.redColor, width: 1.5),
                  ),
            hintText: hintText,
            hintStyle: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 15,
            ),
            errorText: errorText?.isNotEmpty == true ? errorText : null,
            errorStyle: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.redColor,
              fontSize: 14,
            ),
            suffixIcon: _buildSuffixIcon(),
          ),
          contextMenuBuilder: (context, editableTextState) {
            // ignore: prefer_const_constructors
            return SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget? _buildSuffixIcon() {
    if (suffixIcon != null) {
      return suffixIcon;
    }

    // Password visibility toggle
    if (isPassword) {
      return IconButton(
        icon: Icon(
          obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.white,
        ),
        onPressed: toggleObscureText,
      );
    }

    // SVG icon path
    if (suffixIconPath != null) {
      return InkWell(
        onTap: ontap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SvgPicture.asset(
            height: suffixIconHeight,
            suffixIconPath!,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      );
    }

    return null;
  }
}
