import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomTextField extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  final bool isPassword;
  final String? suffixIconPath;
  final TextInputType keyboardType;
  final Color cursorColor;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;
  final Function()? ontap;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.isPassword = false,
    this.suffixIconPath,
    this.keyboardType = TextInputType.text,
    this.cursorColor = Colors.green,
    this.onChanged,
    this.validator,
    this.inputFormatters,
    this.autovalidateMode,
    this.ontap,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(
        //   widget.hintText,
        //   style: AppTextStyle.mediumNormalText.copyWith(
        //     color: AppColors.textGreyColor,
        //     fontSize: 15,
        //   ),
        // ),
        // const SizedBox(height: 5),
        TextFormField(
          inputFormatters: widget.inputFormatters ??
              [FilteringTextInputFormatter.deny(RegExp(r'^\s+'))],
          autovalidateMode: widget.autovalidateMode,
          validator: widget.validator,
          controller: widget.controller,
          obscureText: _obscureText,
          cursorColor: widget.cursorColor,
          keyboardType: widget.keyboardType,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontSize: 15,
          ),
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.parentBgColor),
            ),
            hintText: widget.hintText,
            hintStyle: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 15,
            ),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : (widget.suffixIconPath != null
                    ? InkWell(
                        onTap: widget.ontap,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: SvgPicture.asset(
                            widget.suffixIconPath!,
                            colorFilter: const ColorFilter.mode(
                                Colors.white, BlendMode.srcIn),
                          ),
                        ),
                      )
                    : null),
          ),
        ),
      ],
    );
  }
}
