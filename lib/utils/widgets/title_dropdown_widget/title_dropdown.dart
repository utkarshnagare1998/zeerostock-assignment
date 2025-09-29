// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import '../../constants/app_colors.dart';
import '../../themes/app_text_style.dart';

class TitleDropdown extends StatelessWidget {
  final String? title;
  final TextStyle? textStyle;
  final bool? isTitleRequired;
  final List<Map<String, dynamic>> items;
  final String? hintText;
  final String? selectedValue;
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
  final FocusNode? searchNode;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  TitleDropdown({
    super.key,
    this.title,
    required this.items,
    this.selectedValue,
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
    this.searchNode,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDropdownOnly ?? false)
            Row(
              children: [
                
                Text(
                  title ?? "",
                  style: textStyle ??
                      AppTextStyle.largeNormalText.copyWith(
                        fontSize: 14,
                      ),
                ),
                if (isTitleRequired ?? false)
                  Text(
                    "* ",
                    style: AppTextStyle.largeNormalText.copyWith(
                      color: AppColors.redColor,
                      fontWeight: FontWeight.w500,
                      fontSize: textStyle?.fontSize ?? 14,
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
            constraints: const BoxConstraints(minHeight: 48),
            child: DropdownButtonFormField2<String>(
              isExpanded: true,
              isDense: true,
              alignment: Alignment.centerLeft,
              hint: hintText != null
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        hintText!,
                        style: AppTextStyle.largeNormalText.copyWith(
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    )
                  : null,
              items: items.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return DropdownMenuItem<String>(
                  enabled:  item["enable"] ?? true,
                  value: item["id"]?.toString() ?? "INDEX_$index",
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: Text(
                        item["name"] ?? "",
                        style: AppTextStyle.largeNormalText.copyWith(
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        softWrap: true,
                      ),
                    ),
                  ),
                );
              }).toList(),
              value: selectedValue,
              onChanged: (value) {
                if (onChanged != null) {
                  onChanged!(value);
                }
                searchFocusNode.unfocus();
              },
              validator: validator,
              autovalidateMode: autovalidateMode,
              selectedItemBuilder: (BuildContext context) {
                return items.map<Widget>((entry) {
                  return Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      entry["name"] ?? "",
                      style: AppTextStyle.largeNormalText.copyWith(
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis, 
                      maxLines: 1,
                    ),
                  );
                }).toList();
              },
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.only(left: 0, right: 0),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.textGreyColor),
                ),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.textGreyColor),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.textGreyColor),
                ),
                errorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.textGreyColor),
                ),
                focusedErrorBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.textGreyColor),
                ),
                filled: true,
                fillColor: Colors.transparent,
              ),
              buttonStyleData: ButtonStyleData(
                padding: EdgeInsets.zero,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.transparent,
                ),
                elevation: 0,
              ),
              iconStyleData: const IconStyleData(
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
                  color: AppColors.bottomBarBackColor,
                boxShadow:const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                offset: const Offset(0, -5),
                scrollbarTheme: ScrollbarThemeData(
                  thumbVisibility: MaterialStateProperty.all(true),
                  trackVisibility: MaterialStateProperty.all(true),
                  thickness: MaterialStateProperty.all(5),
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
                        height: 60,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: TextFormField(
                          scrollPadding: EdgeInsets.zero,
                          focusNode: searchFocusNode,
                          expands: false,
                          maxLines: null,
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white),
                          decoration:  InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 18,
                            ),
                            hintText: 'Search',
                            hintStyle: AppTextStyle.hintStyle.copyWith(
                              fontSize: 12,
                              color: AppColors.greyTextColor,
                            ),
                            border: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                            ),
                            enabledBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                            ),
                            focusedBorder: const UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.white),
                            ),
                          ),
                        ),
                      ),
                      searchMatchFn: (item, searchValue) {
                        final name = items
                            .firstWhere((e) => e["id"] == item.value)["name"]
                            ?.toLowerCase();
                        return name?.contains(searchValue.toLowerCase()) ?? false;
                      },
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
