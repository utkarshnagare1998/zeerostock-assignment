// import 'package:flutter/material.dart';
// import 'package:dropdown_button2/dropdown_button2.dart';
// import 'package:get/get.dart';
// import 'package:office_book_app/utils/themes/app_text_style.dart';
// import '../../../features/trip/controller/trip_controller.dart';
// import '../../constants/app_colors.dart';

// class TitleDropdownWidget extends StatelessWidget {
//   final String? title;
//   final TextStyle? textStyle;
//   final bool? isTitleRequired;
//   final List<String> items;
//   final String? hintText;
//   final String? selectedValue; // Changed from String to String?
//   final void Function(String?)? onChanged;
//   final FormFieldValidator<String>? validator;
//   final AutovalidateMode? autovalidateMode;
//   final bool? isDropdownOnly;
//   final bool? isOptional;
//   final double? width;
//   final double? paddingLeft;
//   final ScrollController? scrollController;
//   final bool? isDence;
//   final bool isSearchable;

//   final TextEditingController _searchController = TextEditingController();

//   TitleDropdownWidget({
//     super.key,
//     this.title,
//     required this.items,
//     this.selectedValue, // Changed to nullable
//     this.hintText,
//     this.onChanged,
//     this.textStyle,
//     this.isTitleRequired = false,
//     this.validator,
//     this.autovalidateMode,
//     this.isDropdownOnly = true,
//     this.isOptional = false,
//     this.width,
//     this.paddingLeft,
//     this.isDence,
//     this.scrollController,
//     this.isSearchable = false, required Color hintTextColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (isDropdownOnly ?? false)
//           Row(
//             children: [
//               if (isTitleRequired ?? false)
//                 Text(
//                   "* ",
//                   style: AppTextStyle.largeNormalText.copyWith(
//                     color: AppColors.redColor,
//                     fontWeight: FontWeight.w500,
//                     fontSize: textStyle?.fontSize ?? 14,
//                   ),
//                 ),
//               Text(
//                 title ?? "",
//                 style: textStyle ?? AppTextStyle.largeNormalText.copyWith(
//                   fontSize: 14,
//                 ),
//               ),
//               const SizedBox(width: 4),
//               if (isOptional ?? false)
//                 Text(
//                   "(Optional)",
//                   style: AppTextStyle.largeNormalText.copyWith(
//                     color: AppColors.greyTextColor,
//                     fontSize: 14,
//                   ),
//                 ),
//             ],
//           ),
//         if (isDropdownOnly ?? false) const SizedBox(height: 5),
//         Container(
//           width: width ?? double.infinity,
//           constraints: const BoxConstraints(minHeight: 48), // Add minimum height
//           child: DropdownButtonFormField2<String>(
//             isExpanded: true,
//             isDense: isDence ?? false,
//             hint: hintText != null
//                 ? Text(
//                     hintText!,
//                     style: AppTextStyle.largeNormalText.copyWith(
//                       color: AppColors.greyTextColor,
//                     ),
//                   )
//                 : null,
//             items: items.map((String item) {
//               return DropdownMenuItem<String>(
//                 value: item,
//                 child: Text(
//                   item,
//                   style: AppTextStyle.largeNormalText.copyWith(
//                     fontWeight: FontWeight.w400,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               );
//             }).toList(),
//             value: (selectedValue != null && items.contains(selectedValue))
//                 ? selectedValue
//                 : null, // Fixed selectedValue handling
//             onChanged: onChanged,
//             validator: validator,
//             autovalidateMode: autovalidateMode,
//             decoration: InputDecoration(
//               contentPadding: EdgeInsets.only(
//                 left: paddingLeft ?? 12,
//                 right: 8,
//                 top: 8,
//                 bottom: 8,
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: AppColors.textGreyColor.withOpacity(0.3), // Fixed opacity
//                 ),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: AppColors.textGreyColor.withOpacity(0.3), // Fixed opacity
//                 ),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(
//                   color: AppColors.parentBgColor.withOpacity(0.5),
//                   width: 2,
//                 ),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(
//                   color: Colors.red,
//                 ),
//               ),
//               focusedErrorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(
//                   color: Colors.red,
//                   width: 2,
//                 ),
//               ),
//               filled: true,
//               fillColor: Colors.transparent,
//             ),
//             buttonStyleData: ButtonStyleData(
//               padding: const EdgeInsets.only(right: 8),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: Colors.transparent,
//               ),
//               elevation: 0,
//             ),
//             iconStyleData: IconStyleData(
//               icon: Icon(
//                 Icons.arrow_drop_down,
//                 color: AppColors.greyTextColor,
//               ),
//               iconSize: 24,
//             ),
//             dropdownStyleData: DropdownStyleData(
//               maxHeight: 200,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 color: AppColors.white,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               offset: const Offset(0, -5),
//               scrollbarTheme: ScrollbarThemeData(
//                 thumbVisibility: MaterialStateProperty.all(true),
//                 trackVisibility: MaterialStateProperty.all(true),
//                 thickness: MaterialStateProperty.all(6),
//                 radius: const Radius.circular(10),
//                 thumbColor: MaterialStateProperty.all(AppColors.greyTextColor),
//                 trackColor: MaterialStateProperty.all(AppColors.lightGrey),
//               ),
//             ),
//             dropdownSearchData: isSearchable
//                 ? DropdownSearchData(
//                     searchController: _searchController,
//                     searchInnerWidgetHeight: 50,
//                     searchInnerWidget: Container(
//                       height: 50,
//                       padding: const EdgeInsets.symmetric(horizontal: 8),
//                       child: TextFormField(
//                         expands: true,
//                         maxLines: null,
//                         controller: _searchController,
//                         decoration: InputDecoration(
//                           isDense: true,
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 8,
//                           ),
//                           hintText: 'Search',
//                           hintStyle: const TextStyle(fontSize: 12),
//                           border: UnderlineInputBorder(
//                             borderSide: BorderSide(color: AppColors.parentBgColor),
//                           ),
//                           enabledBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: AppColors.parentBgColor),
//                           ),
//                           focusedBorder: UnderlineInputBorder(
//                             borderSide: BorderSide(color: AppColors.parentBgColor),
//                           ),
//                         ),
//                       ),
//                     ),
//                     searchMatchFn: (item, searchValue) {
//                       return item.value
//                           .toString()
//                           .toLowerCase()
//                           .contains(searchValue.toLowerCase());
//                     },
//                   )
//                 : null,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:get/get.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import '../../../features/trip/controller/trip_controller.dart';
import '../../constants/app_colors.dart';

class TitleDropdownWidget extends StatelessWidget {
  final String? title;
  final TextStyle? textStyle;
  final bool? isTitleRequired;
  final List<String> items;
  final String? hintText;
  final String? selectedValue; // Changed from String to String?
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
    this.selectedValue, // Changed to nullable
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
    required Color hintTextColor,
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
                    fontSize: textStyle?.fontSize ?? 14,
                  ),
                ),
              Text(
                title ?? "",
                style: textStyle ??
                    AppTextStyle.largeNormalText.copyWith(
                      fontSize: 14,
                    ),
              ),
              const SizedBox(width: 4),
              if (isOptional ?? false)
                Text(
                  "(Optional)",
                  style: AppTextStyle.largeNormalText.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 14,
                  ),
                ),
            ],
          ),
        if (isDropdownOnly ?? false) const SizedBox(height: 5),
        Container(
          width: width ?? double.infinity,
          constraints:
              const BoxConstraints(minHeight: 48), // Add minimum height
          child: DropdownButtonFormField2<String>(
            isExpanded: true,
            isDense: isDence ?? false,
            hint: hintText != null
                ? Text(
                    hintText!,
                    style: AppTextStyle.largeNormalText.copyWith(
                      color: AppColors.greyTextColor,
                    ),
                  )
                : null,
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: AppTextStyle.largeNormalText.copyWith(
                    fontWeight: FontWeight.w400,
                    color: Colors.black, // Dropdown items will be black
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            value: (selectedValue != null && items.contains(selectedValue))
                ? selectedValue
                : null, // Fixed selectedValue handling
            onChanged: onChanged,
            validator: validator,
            autovalidateMode: autovalidateMode,
            // Custom selected item builder to show selected value in white
            selectedItemBuilder: (BuildContext context) {
              return items.map<Widget>((String item) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      item,
                      style: AppTextStyle.largeNormalText.copyWith(
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        // Selected value will be white
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                );
              }).toList();
            },
            decoration: InputDecoration(
              contentPadding: EdgeInsets.only(
                left: paddingLeft ?? 12,
                right: 8,
                top: 8,
                bottom: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color:
                      AppColors.textGreyColor.withOpacity(0.3), // Fixed opacity
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color:
                      AppColors.textGreyColor.withOpacity(0.3), // Fixed opacity
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppColors.parentBgColor.withOpacity(0.5),
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Colors.red,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Colors.transparent,
            ),
            buttonStyleData: ButtonStyleData(
              padding: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.transparent,
              ),
              elevation: 0,
            ),
            iconStyleData: IconStyleData(
              icon: Icon(
                Icons.arrow_drop_down,
                color: AppColors.greyTextColor,
              ),
              iconSize: 24,
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              offset: const Offset(0, -5),
              scrollbarTheme: ScrollbarThemeData(
                thumbVisibility: MaterialStateProperty.all(true),
                trackVisibility: MaterialStateProperty.all(true),
                thickness: MaterialStateProperty.all(6),
                radius: const Radius.circular(10),
                thumbColor: MaterialStateProperty.all(AppColors.greyTextColor),
                trackColor: MaterialStateProperty.all(AppColors.lightGrey),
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
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          hintText: 'Search',
                          hintStyle: const TextStyle(fontSize: 12),
                          border: UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: AppColors.parentBgColor),
                          ),
                          enabledBorder: UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: AppColors.parentBgColor),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: AppColors.parentBgColor),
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
