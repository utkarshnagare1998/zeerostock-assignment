import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/themes/app_text_style.dart';

class LeaveRequestContainerWidget extends StatelessWidget {
  final String name;
  final String leaveType;
  final String fromDate;
  final String toDate;
  final String reason;
  final bool showApprovalButtons;
  final bool isApproved;

  const LeaveRequestContainerWidget({
    Key? key,
    required this.name,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    this.showApprovalButtons = true,
    this.isApproved = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style:  AppTextStyle.largeHeader.copyWith(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  10.height,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        "From Date",
                        style: AppTextStyle.largeHeader.copyWith(color: Colors.grey, fontSize:13),
                      ),
                      Text(
                        fromDate,
                        style:  AppTextStyle.largeHeader.copyWith(
                            color: Colors.green, fontWeight: FontWeight.bold,fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      leaveType,
                      style: AppTextStyle.largeHeader.copyWith(color: Colors.black,fontSize: 14),
                    ),
                  ),
                  10.height,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text(
                        "To Date",
                        style: AppTextStyle.largeHeader.copyWith(color: Colors.grey,fontSize: 13),
                      ),
                      Text(
                        toDate,
                        style:  AppTextStyle.largeHeader.copyWith(
                            color: Colors.green, fontWeight: FontWeight.bold,fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
              if (showApprovalButtons)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                   MaterialButton(
                      color: Colors.grey[800],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onPressed: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                           vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Reject",
                                style: AppTextStyle.largeHeader.copyWith(color: Colors.white,fontSize: 14)),
                            25.width,
                            Icon(Icons.arrow_forward,
                                size: 16, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                    8.height,
                    MaterialButton(
                      color: Colors.grey[800],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onPressed: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                             vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("Approve",
                                style: AppTextStyle.largeHeader.copyWith(color: Colors.white,fontSize: 14)),
                            15.width,
                            Icon(Icons.arrow_forward,
                                size: 16, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MaterialButton(
                      color: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onPressed: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                             vertical: 7),
                        child:Text("Approved",
                                style: AppTextStyle.largeHeader.copyWith(color: Colors.white,fontSize: 14)),
                      ),
                    ),
                    47.height,
                  ],
                ),
            ],
          ),
         16.width,
           Text(
            "Reason",
            style: AppTextStyle.largeHeader.copyWith(color: Colors.grey,fontSize: 13),
          ),
          Text(
            reason,
            style: AppTextStyle.largeHeader.copyWith(color: Colors.white,fontSize: 16),
          ),
        ],
      ),
    );
  }
}
