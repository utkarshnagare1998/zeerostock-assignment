import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

import '../../constants/app_colors.dart';


class TitleDropdownWidget extends StatelessWidget {
  final String? title;
  final TextStyle? textStyle;
  final bool? isTitleRequired;
  final List<String> items;
  final String? hintText;
  final String selectedValue;
  final void Function(String?)? onChanged;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final bool? isDropdownOnly;
  final bool? isOptional;
  final double? width;
  final double? paddingLeft;
  final ScrollController? scrollController;
  final bool? isDence;
  final bool isSearchable;

  final TextEditingController _searchController = TextEditingController();

  TitleDropdownWidget({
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
    this.scrollController,
    this.isSearchable = false,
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
                  style: AppTextStyle.largeNormalText.copyWith(
                
                      color: AppColors.redColor,
                      fontWeight: FontWeight.w500,
                      fontSize: textStyle?.fontSize ?? 14),
                      
                ),
              Text(
                title ?? "",
                style: AppTextStyle.largeNormalText.copyWith(
                
                      fontSize: textStyle?.fontSize ?? 14),
                      
              ),
              SizedBox(width: 4),
              if (isOptional ?? false)
                 Text(
                  "(Optional)",
                   style: AppTextStyle.largeNormalText.copyWith(
                
                      color: AppColors.greyTextColor,
                      fontSize: 14),
                      
                
                ),
            ],
          ),
        if (isDropdownOnly ?? false) SizedBox(height: 5),
        DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            isExpanded: true,
            isDense: isDence ?? false,
            hint: hintText != null
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      hintText!,
                      style: AppTextStyle.largeNormalText.copyWith(
                
                      color: AppColors.greyTextColor,
                  ),
                      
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
                     ),
                      
                   
                    ),
                  ),
                )
                .toList(),
            value: items.contains(selectedValue) ? selectedValue : null,
            onChanged: onChanged,
            buttonStyleData: ButtonStyleData(
              width: width,
              padding: EdgeInsets.only(left: paddingLeft ?? 0, right: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.textGreyColor.withOpacity(3.0)),
                color: AppColors.transparent,
              ),
              elevation: 0,
            ),
            iconStyleData: IconStyleData(
              icon: Icon(Icons.arrow_drop_down, color:AppColors.greyTextColor),
            ),
            alignment: AlignmentDirectional.center,
            dropdownStyleData: DropdownStyleData(
              maxHeight: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color:AppColors.white,
              ),
              offset: const Offset(0, 0),
              scrollbarTheme: ScrollbarThemeData(
                thumbVisibility: MaterialStateProperty.all(true),
                trackVisibility: MaterialStateProperty.all(true),
                thickness: MaterialStateProperty.all(6),
                radius: const Radius.circular(10),
                thumbColor: MaterialStateProperty.all(AppColors.greyTextColor),
                trackColor:
                    MaterialStateProperty.all(AppColors.lightGrey),
              ),
            ),
            dropdownSearchData: isSearchable
                ? DropdownSearchData(
                    searchController: _searchController,
                    searchInnerWidgetHeight: 50,
                    searchInnerWidget: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: TextFormField(
                        expands: true,
                        maxLines: null,
                        controller: _searchController,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          hintText: 'Search',
                          hintStyle: TextStyle(fontSize: 12),
                          border: UnderlineInputBorder(
                            borderSide: BorderSide(color: AppColors.parentBgColor),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: AppColors.parentBgColor),
                          ),
                          focusedBorder: UnderlineInputBorder(
                             borderSide: BorderSide(color: AppColors.parentBgColor),
                          ),
                        ),
                      ),
                    ),
                    searchMatchFn: (item, searchValue) {
                      return item.value
                          .toString()
                          .toLowerCase()
                          .contains(searchValue.toLowerCase());
                    },
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
