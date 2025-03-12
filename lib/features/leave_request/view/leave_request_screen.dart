import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_colors.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../leave_request/widget/leave_request_container_widget.dart';


class LeaveRequest extends StatelessWidget {
  const LeaveRequest({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Leave Requests", style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold)),
                Divider(),
                10.height,
                const LeaveRequestContainerWidget(
                  name: "Abhay Roham",
                  leaveType: "Casual Leave",
                  fromDate: "12/03/2025",
                  toDate: "12/05/2025",
                  reason: "My bike was punctured so I was late.",
                  showApprovalButtons: true,
                ),
                const LeaveRequestContainerWidget(
                  name: "Abhay Roham",
                  leaveType: "Casual Leave",
                  fromDate: "12/03/2025",
                  toDate: "12/05/2025",
                  reason: "My bike was punctured so I was late.",
                  showApprovalButtons: false,
                  isApproved: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}