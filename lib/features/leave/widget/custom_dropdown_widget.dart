import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/leave_controller.dart';

class CustomDropdown extends StatefulWidget {
  final String id;
  final String hint;
  final List<String> items;
  final dynamic Function(String?) onChanged;
  final LeaveController controller;
  final bool border;
  final String? label;
  final String? errorText;
  final bool disabled;

  const CustomDropdown(
      {super.key,
      required this.id,
      required this.hint,
      required this.items,
      required this.onChanged,
      required this.controller,
      this.border = false,
      this.label, 
      this.errorText,
      this.disabled = false,
      });

  @override
  State<CustomDropdown> createState() => _CustomDropdownState();
}

class _CustomDropdownState extends State<CustomDropdown> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    widget.controller.isDropdownOpen = false;
    widget.controller.update(['leaveType']);
  }


  void _toggleDropdown() {
  if (widget.disabled) return;
  if (_isOpen) {
    _removeOverlay();
    widget.controller.isDropdownOpen = false;
  } else {
    _createOverlay();
    widget.controller.isDropdownOpen = true;
  }

  setState(() {
    _isOpen = !_isOpen;
  });
  widget.controller.update(['leaveType']);
}

  void _createOverlay() {
    _overlayEntry = _buildOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  OverlayEntry _buildOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          if (_isOpen) _toggleDropdown();
        },
        child: Stack(
          children: [
            Positioned(
              left: offset.dx,
              top: offset.dy + size.height,
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: const Offset(0.0, 0),
                child: Material(
                  elevation: 4.0,
                  color: Colors.transparent,
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    decoration: const BoxDecoration(
                      color: AppColors.buttonBackgroundColor,
                    ),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      children: widget.items.map<Widget>((String item) {
  final match = RegExp(r"^(.*?)(?:\s+(\d+(?:\.\d+)?))?\s*$").firstMatch(item);
  final String left = (match?.group(1) ?? item).trim();
  final String right = (match?.group(2) ?? '').trim();

final bool showCount = widget.controller.isDropdownOpen;

  return InkWell(
    onTap: () {
      widget.onChanged(item);
      _toggleDropdown();
    },
    child: Container(
      padding: const EdgeInsets.all(15),
      width: double.infinity,
      child: Row(
        children: [
          Expanded(
            child: Text(
              left.capitalizeEachWord(),
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.hintStyle.copyWith(
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          if (showCount && right.isNotEmpty) ...[
            12.width,
            Text(
              right,
              style: AppTextStyle.hintStyle.copyWith(
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String currentValue = widget.id == 'leaveType'
        ? widget.controller.selectedLeaveType ?? ''
        : widget.id == 'targetUser'
            ? widget.controller.selectedTargetUser ?? ''
            : widget.controller.selectedManager ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       if (widget.label != null && widget.label!.isNotEmpty) ...[
  RichText(
    text: TextSpan(
      children: [
        TextSpan(
          text: widget.label!,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.textGreyColor,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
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
        GetBuilder<LeaveController>(
  id: '${widget.id}Error',
  builder: (_) {
    bool hasError = false;
    if (widget.id == 'leaveType') {
      hasError = widget.controller.leaveTypeError.isNotEmpty;
    } else if (widget.id == 'manager') {
      hasError = widget.controller.managerError.isNotEmpty;
    } else if (widget.id == 'targetUser') {
      hasError = widget.controller.targetUserError.isNotEmpty;
    }

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: Container(
          padding: const EdgeInsets.all(7),
             
          decoration: BoxDecoration(
            border: widget.border
                ? Border.all(
                    color: hasError 
                        ? AppColors.redColor 
                        : widget.disabled 
                            ? Colors.grey.shade400 
                            : Colors.grey.shade600,
                    width: 1.2,
                  )
                : Border(
                    bottom: BorderSide(
                      color: hasError
                          ? AppColors.redColor
                          : widget.disabled
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                    ),
                  ),
            borderRadius: widget.border ? BorderRadius.circular(8) : null,
            color: widget.disabled ? Colors.grey.shade800.withValues(alpha:0.3) : Colors.transparent,
          ),
          child: Builder(
            builder: (context) {
              String currentValue = widget.id == 'leaveType'
                  ? widget.controller.selectedLeaveType ?? ''
                  : widget.id == 'targetUser'
                      ? widget.controller.selectedTargetUser ?? ''
                      : widget.controller.selectedManager ?? '';

              if (currentValue.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.hint,
                          style: AppTextStyle.hintStyle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                        const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                    ],
                  ),
                );
              }
                final match = RegExp(r"^(.*?)(?:\s+(\d+(?:\.\d+)?))?\s*$").firstMatch(currentValue);
                final String left = (match?.group(1) ?? currentValue).trim();
              final String right = (match?.group(2) ?? '').trim();
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        left.capitalizeEachWord(),
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: widget.disabled ? AppColors.white.withValues(alpha:0.5) : AppColors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                if (widget.controller.selectedLeaveType == null && right.isNotEmpty) ...[
                  8.width,
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      right,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],           
                    6.width,
                    Icon(
                        _isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: widget.disabled ? Colors.white.withValues(alpha:0.5) : Colors.white,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  },
),

        GetBuilder<LeaveController>(
          id: '${widget.id}Error',
          builder: (_) {
            String errorText = '';
            if (widget.id == 'leaveType') {
              errorText = widget.controller.leaveTypeError;
            } else if (widget.id == 'manager') {
              errorText = widget.controller.managerError;
            } else if (widget.id == 'targetUser') {
              errorText = widget.controller.targetUserError;
            }

            return errorText.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 8.0, left: 0),
                    child: Text(
                      errorText,
                      style: AppTextStyle.hintStyle.copyWith(color: AppColors.redColor),
                    ),
                  )
                : const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}