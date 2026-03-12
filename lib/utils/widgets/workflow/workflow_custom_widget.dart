import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/date_conversion.dart';

class WorkflowLevel {
  final String id;
  final int placementOrder;
  final String? roleName;
  final String status;
  final List<WorkflowApprover> approvers;

  WorkflowLevel({
    required this.id,
    required this.placementOrder,
    this.roleName,
    required this.status,
    required this.approvers,
  });
}

class WorkflowApprover {
  final String id;
  final String firstName;
  final String lastName;
  final String? recipientType;
  final String status;
  final bool canApprove;
  final String? reason;
  final DateTime? updatedAt;
  final String? approvedByFirstName;
  final String? approvedByLastName;
  final String currentUserId;
  final String? userId;
  final String? inactiveMessage;

  WorkflowApprover({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.recipientType,
    required this.status,
    required this.canApprove,
    this.reason,
    this.updatedAt,
    this.approvedByFirstName,
    this.approvedByLastName,
    required this.currentUserId,
    this.userId,
    this.inactiveMessage,
  });

  String get fullName {
    final first = firstName.trim();
    final last = lastName.trim();
    return (first.isNotEmpty || last.isNotEmpty) ? '$first $last'.trim() : '-';
  }

  String get approverName {
    return '${approvedByFirstName ?? ''} ${approvedByLastName ?? ''}'.trim();
  }

  bool get isCurrentUser => userId == currentUserId;
}

typedef OnApproveCallback = Future<void> Function(String approverId);
typedef OnRejectCallback = Future<void> Function(
    String approverId, String reason);

class WorkflowCustomWidget extends StatefulWidget {
  final String title;
  final List<WorkflowLevel> levels;
  final OnApproveCallback? onApprove;
  final OnRejectCallback? onReject;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRefresh;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry listPadding;

  const WorkflowCustomWidget({
    super.key,
    required this.title,
    required this.levels,
    this.onApprove,
    this.onReject,
    this.isLoading = false,
    this.errorMessage,
    this.onRefresh,
    this.shrinkWrap = false,
    this.physics,
    this.listPadding = const EdgeInsets.all(20.0),
  });

  @override
  State<WorkflowCustomWidget> createState() => _WorkflowCustomWidgetState();
}

class _WorkflowCustomWidgetState extends State<WorkflowCustomWidget> {
  final Set<int> _expandedLevels = {};

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.parentBgColor,
        ),
      );
    }

    if (widget.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 60,
                color: AppColors.textGreyColor,
              ),
              20.height,
              Text(
                widget.errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
              if (widget.onRefresh != null) ...[
                20.height,
                ElevatedButton.icon(
                  onPressed: widget.onRefresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.parentBgColor,
                    foregroundColor: AppColors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (widget.levels.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.work_history_outlined,
                size: 60,
                color: AppColors.textGreyColor,
              ),
              20.height,
              Text(
                'No workflow information available',
                textAlign: TextAlign.center,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.textGreyColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: widget.listPadding,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      children: [
        Text(
          widget.title,
          style: AppTextStyle.mediumHeader.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        16.height,
        ...widget.levels.asMap().entries.map((entry) {
          final index = entry.key;
          final level = entry.value;
          final isLast = index == widget.levels.length - 1;
          return _buildWorkflowLevelCard(level, isLast, index);
        }).toList(),
      ],
    );
  }

  Widget _buildWorkflowLevelCard(
      WorkflowLevel level, bool isLast, int levelIndex) {
    final actualStatus = _calculateLevelStatus(level, levelIndex);
    final hasRejectedApprover = level.approvers.any(
      (approver) => approver.status.toLowerCase() == 'rejected',
    );

    final isCompleted = actualStatus.toLowerCase() == 'completed' ||
        actualStatus.toLowerCase() == 'approved';
    final isRejected =
        actualStatus.toLowerCase() == 'rejected' || hasRejectedApprover;
    final isCancelled = actualStatus.toLowerCase() == 'cancelled';
    final isPending = actualStatus.toLowerCase() == 'pending';
    final isNotStarted = actualStatus.toLowerCase() == 'not started';
    final isExpanded = _expandedLevels.contains(levelIndex);

    Color borderColor;
    if (isRejected) {
      borderColor = Colors.red;
    } else if (isCancelled) {
      borderColor = Colors.grey;
    } else if (isCompleted) {
      borderColor = Colors.green;
    } else if (isPending) {
      borderColor = Colors.orange;
    } else {
      borderColor = AppColors.textGreyColor.withValues(alpha: 0.3);
    }
    Color statusColor;
    if (isRejected) {
      statusColor = const Color(0xffef4444); // Red color for rejected
    } else if (isCancelled) {
      statusColor = const Color(0xff9ca3af);
    } else {
      statusColor = _getStatusColor(actualStatus);
    }

    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedLevels.remove(levelIndex);
              } else {
                _expandedLevels.add(levelIndex);
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isRejected
                            ? Icons.cancel
                            : isCancelled
                                ? Icons.block
                                : isCompleted
                                    ? Icons.check_circle
                                    : isPending
                                        ? Icons.schedule
                                        : Icons.lock_outline,
                        color: statusColor,
                        size: 20,
                      ),
                    ),
                    12.width,
                    // Expanded(
                    // child: Column(

                    // children: [
                    //  child:        Text(
                    //   'Level ${level.placementOrder}',
                    //   style: AppTextStyle.mediumNormalText.copyWith(
                    //     fontSize: 16,
                    //     fontWeight: FontWeight.bold,
                    //     color: AppColors.white,
                    //   ),
                    // ),
                    // if (level.roleName != null)
                    //   Text(
                    //     level.roleName!,
                    //     style: AppTextStyle.mediumNormalText.copyWith(
                    //       fontSize: 12,
                    //       color: AppColors.textGreyColor,
                    //     ),
                    //   ),

                    Expanded(
                      child: Text(
                        'Level ${level.placementOrder}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    //   ],
                    // ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        actualStatus.toUpperCase(),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 11,
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    8.width,
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.white,
                      size: 24,
                    ),
                  ],
                ),
                if (isExpanded && level.approvers.isNotEmpty) ...[
                  const Divider(color: AppColors.textGreyColor, height: 24),
                  ...level.approvers.map((approver) {
                    final showButtons = _shouldShowActionButtons(
                      levelIndex: levelIndex,
                      approver: approver,
                      levelStatus: actualStatus,
                    );

                    return _buildApproverRow(
                      approver,
                      showButtons,
                      level.roleName,
                      actualStatus,
                    );
                  }).toList(),
                ],
              ],
            ),
          ),
        ),
        if (!isLast)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            height: 30,
            width: 2,
            color: AppColors.textGreyColor.withOpacity(0.3),
          ),
      ],
    );
  }

  String _calculateLevelStatus(WorkflowLevel currentLevel, int currentIndex) {
    final String currentStatus = currentLevel.status.toLowerCase();

    if (currentStatus == 'completed' ||
        currentStatus == 'approved' ||
        currentStatus == 'rejected' ||
        currentStatus == 'cancelled') {
      return currentLevel.status;
    }

    if (currentIndex > 0) {
      for (int i = 0; i < currentIndex; i++) {
        final previousLevel = widget.levels[i];
        final previousStatus = _calculateLevelStatus(previousLevel, i);

        if (previousStatus.toLowerCase() == 'cancelled') {
          return 'cancelled';
        }

        if (previousStatus.toLowerCase() != 'completed' &&
            previousStatus.toLowerCase() != 'approved') {
          return 'not started';
        }
      }
    }

    if (currentLevel.status.isNotEmpty) {
      return currentLevel.status;
    }
    final hasRejected = currentLevel.approvers.any(
      (approver) => approver.status.toLowerCase() == 'rejected',
    );
    if (hasRejected) return 'rejected';

    final hasCancelled = currentLevel.approvers.any(
      (approver) => approver.status.toLowerCase() == 'cancelled',
    );
    if (hasCancelled) return 'cancelled';

    final allApproversCompleted = currentLevel.approvers.isNotEmpty &&
        currentLevel.approvers.every(
          (approver) =>
              approver.status.toLowerCase() == 'approved' ||
              approver.status.toLowerCase() == 'completed',
        );

    if (allApproversCompleted) {
      return 'completed';
    }

    final hasPending = currentLevel.approvers.any(
      (approver) => approver.status.toLowerCase() == 'pending',
    );

    return hasPending ? 'pending' : 'not started';
  }

  bool _shouldShowActionButtons({
    required int levelIndex,
    required WorkflowApprover approver,
    required String levelStatus,
  }) {
    // First check if callbacks are provided
    if (widget.onApprove == null || widget.onReject == null) {
      return false;
    }
    if (!approver.canApprove) {
      return false;
    }

    if (approver.status.toLowerCase() != 'pending') {
      return false;
    }

    if (levelStatus.toLowerCase() != 'pending') {
      return false;
    }

    return true;
  }

  Widget _buildApproverRow(
    WorkflowApprover approver,
    bool showActionButtons,
    String? levelApprover,
    String levelStatus,
  ) {
    final isApproved = approver.status.toLowerCase() == 'approved' ||
        approver.status.toLowerCase() == 'completed';
    final isRejected = approver.status.toLowerCase() == 'rejected';
    final isPending = approver.status.toLowerCase() == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.parentBgColor.withValues(alpha: 0.3),
                child: Text(
                  approver.fullName != '-' && approver.fullName.isNotEmpty
                      ? approver.fullName[0].toUpperCase()
                      : 'U',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              12.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      approver.fullName,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 15,
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (levelApprover != null) ...[
                      4.height,
                      Text(
                        levelApprover,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 13,
                          color: AppColors.textGreyColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (showActionButtons) ...[
            10.height,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  height: 36,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (widget.onApprove != null) {
                        await widget.onApprove!(approver.id);
                      }
                    },
                    icon: const Icon(Icons.check_circle, size: 16),
                    label:
                        const Text('Approve', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff4ade80),
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (widget.onReject != null) {
                        _showRejectDialog(approver.id);
                      }
                    },
                    icon: const Icon(Icons.cancel, size: 16),
                    label: const Text('Reject', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffef4444),
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ] else if (approver.inactiveMessage != null &&
              isPending &&
              levelStatus.toLowerCase() == 'pending') ...[
            10.height,
            Text(
              approver.inactiveMessage!,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: const Color(0xffef4444),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (!isPending && (isApproved || isRejected)) ...[
            12.height,
            Row(
              children: [
                Icon(
                  isApproved ? Icons.check_circle : Icons.cancel,
                  size: 16,
                  color: _getStatusColor(approver.status),
                ),
                8.width,
                Text(
                  isApproved ? "Approved By :" : "Rejected By :",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 13,
                    color: _getStatusColor(approver.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                8.width,
                Flexible(
                  child: Text(
                    approver.approverName.isNotEmpty
                        ? approver.approverName
                        : 'N/A',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 12,
                      color: AppColors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (approver.updatedAt != null) ...[
              4.height,
              Row(
                children: [
                  Text(
                    "Date Information :",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 12,
                      color: AppColors.white,
                    ),
                  ),
                  6.width,
                  Text(
                    _formatWorkflowDate(approver.updatedAt!),
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 11,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ],
              ),
            ],
          ],
          if (isRejected &&
              approver.reason != null &&
              approver.reason!.trim().isNotEmpty) ...[
            12.height,
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xffef4444).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xffef4444).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Color(0xffef4444),
                  ),
                  8.width,
                  Expanded(
                    child: Text(
                      'Reason: ${approver.reason}',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 12,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showRejectDialog(String approverId) {
    showDialog(
      context: context,
      builder: (context) => _RejectDialogContent(
        onSubmit: (reason) async {
          if (widget.onReject != null) {
            await widget.onReject!(approverId, reason);
          }
        },
      ),
    );
  }

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.grey;

    switch (status.toLowerCase()) {
      case 'not started':
        return const Color(0xff6b7280);
      case 'pending':
        return const Color(0xfffacc15);
      case 'approved':
      case 'completed':
        return const Color(0xff4ade80);
      case 'rejected':
        return const Color(0xffef4444);
      case 'cancelled':
        return const Color(0xff9ca3af);
      default:
        return AppColors.lightGrey;
    }
  }

  String _formatWorkflowDate(DateTime date) {
    try {
      return DateTimeConversion.formatBackendDateTimeWithIST(
          date.toIso8601String());
    } catch (e) {
      return 'Invalid Date';
    }
  }
}

class _RejectDialogContent extends StatefulWidget {
  final Function(String reason) onSubmit;

  const _RejectDialogContent({required this.onSubmit});

  @override
  State<_RejectDialogContent> createState() => _RejectDialogContentState();
}

class _RejectDialogContentState extends State<_RejectDialogContent> {
  final TextEditingController _reasonController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackgroundColor,
      title: Text(
        'Reject Request',
        style: AppTextStyle.mediumHeader.copyWith(
          color: AppColors.white,
          fontSize: 18,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Please provide a reason for rejection:',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
            ),
          ),
          16.height,
          TextField(
            controller: _reasonController,
            maxLines: 3,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
            ),
            decoration: InputDecoration(
              hintText: 'Enter rejection reason...',
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.textGreyColor.withValues(alpha:0.5),
              ),
              filled: true,
              fillColor: AppColors.backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _errorMessage != null
                      ? const Color(0xffef4444)
                      : AppColors.textGreyColor.withValues(alpha: 0.3),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _errorMessage != null
                      ? const Color(0xffef4444)
                      : AppColors.textGreyColor.withValues(alpha: 0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _errorMessage != null
                      ? const Color(0xffef4444)
                      : AppColors.parentBgColor,
                  width: 2,
                ),
              ),
            ),
            onChanged: (value) {
              if (_errorMessage != null && value.trim().isNotEmpty) {
                setState(() {
                  _errorMessage = null;
                });
              }
            },
          ),
          if (_errorMessage != null) ...[
            8.height,
            Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Color(0xffef4444),
                  size: 16,
                ),
                8.width,
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: const Color(0xffef4444),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(
            'Cancel',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.textGreyColor,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final reason = _reasonController.text.trim();

            if (reason.isEmpty) {
              setState(() {
                _errorMessage = "Please enter a rejection reason";
              });
              return;
            }

            Navigator.pop(context);
            widget.onSubmit(reason);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xffef4444),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            'Reject',
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}
