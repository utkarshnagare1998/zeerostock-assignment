// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:office_book_app/utils/extension/sized_box_extension.dart';
// import '../../../utils/constants/app_colors.dart';
// import '../../utils/constants/app_images.dart';
// import '../../utils/widgets/backgourn_image_widget.dart';
// import '../../utils/widgets/hc_normal_appbar_widget.dart';
// import '../regulation_request/widget/regulation_widget.dart';
// import '../visitor/controller/new_visitor_controller.dart';

// class NewVisitorScreen extends StatelessWidget {
//   NewVisitorScreen({super.key});

//   final NewVisitorController controller = Get.put(NewVisitorController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       body: Stack(
//         children: [
//           const Column(
//             children: [
//               BackgroundImageWidget(
//                 mobileHeightFactor: 0.25,
//                 webHeight: 0.2,
//                 imagePath: AppImages.dashboardScreenBgImage,
//               ),
//             ],
//           ),
//           Padding(
//             padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 HcNormalAppbarWidget(title: 'Regularization'),
//                 20.height,
//                 Expanded(
//                   child: ListView.builder(
//                     physics: const BouncingScrollPhysics(), // Bouncing effect
//                     itemCount: 10, // Showing 10 items
//                     itemBuilder: (context, index) {
//                       return Padding(
//                         padding: const EdgeInsets.only(
//                             bottom: 15.0), // Space between items
//                         child: RegulationWidget(
//                           employeeName: "Abhay Roham",
//                           status: index % 2 == 0
//                               ? "Pending"
//                               : "Approve", // Alternating status
//                           date: "12/03/2025",
//                           inTime: "10:10",
//                           outTime: "10:30",
//                           reason: "My bike was punctured so I was late.",
//                           isApproved: index % 2 != 0,
//                           onApprove: () {},
//                           onReject: () {},
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Widget _buildHeader() {
//   //   return Stack(
//   //     clipBehavior: Clip.none,
//   //     alignment: Alignment.bottomCenter,
//   //     children: [
//   //       Container(
//   //         height: 180,
//   //         width: double.infinity,
//   //         decoration: const BoxDecoration(
//   //           color: Color(0xFF9CBE3B),
//   //           borderRadius: BorderRadius.only(
//   //             bottomLeft: Radius.circular(30),
//   //             bottomRight: Radius.circular(30),
//   //           ),
//   //         ),
//   //       ),
//   //       Positioned(
//   //         bottom: -50,
//   //         child: GetBuilder<NewVisitorController>(
//   //           id: 'visitor_image',
//   //           builder: (controller) {
//   //             return Container(
//   //               width: 100,
//   //               height: 100,
//   //               decoration: BoxDecoration(
//   //                 color: Colors.grey[800],
//   //                 borderRadius: BorderRadius.circular(10),
//   //               ),
//   //               child: controller.visitorImage == null
//   //                   ? InkWell(
//   //                       onTap: controller.pickImage,
//   //                       child: const Column(
//   //                         mainAxisAlignment: MainAxisAlignment.center,
//   //                         children: [
//   //                           Icon(Icons.camera_alt,
//   //                               color: Colors.white, size: 32),
//   //                           SizedBox(height: 8),
//   //                           Text(
//   //                             'Click Picture',
//   //                             style:
//   //                                 TextStyle(color: Colors.white, fontSize: 12),
//   //                           ),
//   //                         ],
//   //                       ),
//   //                     )
//   //                   : Stack(
//   //                       children: [
//   //                         ClipRRect(
//   //                           borderRadius: BorderRadius.circular(10),
//   //                           child: Image.file(
//   //                             controller.visitorImage!,
//   //                             width: 100,
//   //                             height: 100,
//   //                             fit: BoxFit.cover,
//   //                           ),
//   //                         ),
//   //                         Positioned(
//   //                           top: 5,
//   //                           right: 5,
//   //                           child: InkWell(
//   //                             onTap: controller.retakeImage,
//   //                             child: Container(
//   //                               padding: const EdgeInsets.all(4),
//   //                               decoration: BoxDecoration(
//   //                                 color: Colors.black.withOpacity(0.7),
//   //                                 borderRadius: BorderRadius.circular(4),
//   //                               ),
//   //                               child: const Text(
//   //                                 'Retake',
//   //                                 style: TextStyle(
//   //                                   color: Colors.white,
//   //                                   fontSize: 10,
//   //                                 ),
//   //                               ),
//   //                             ),
//   //                           ),
//   //                         ),
//   //                       ],
//   //                     ),
//   //             );
//   //           },
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   // }

//   // Widget _buildNameField() {
//   //   return CustomTextField(
//   //     hintText: 'Name',
//   //     controller: controller.nameController,
//   //     validator: controller.validateName,
//   //     autovalidateMode: AutovalidateMode.onUserInteraction,
//   //   );
//   // }

//   // Widget _buildDesignationField() {
//   //   return CustomTextField(
//   //     hintText: 'Type Designation',
//   //     controller: controller.designationController,
//   //     validator: controller.validateDesignation,
//   //     autovalidateMode: AutovalidateMode.onUserInteraction,
//   //   );
//   // }

//   // Widget _buildReasonField() {
//   //   return CustomTextField(
//   //     hintText: 'Reason for Visit',
//   //     controller: controller.reasonController,
//   //     validator: controller.validateReason,
//   //     autovalidateMode: AutovalidateMode.onUserInteraction,
//   //   );
//   // }

//   // Widget _buildWhomToMeetDropdown() {
//   //   return GetBuilder<NewVisitorController>(
//   //     id: 'whom_to_meet',
//   //     builder: (controller) {
//   //       return Column(
//   //         crossAxisAlignment: CrossAxisAlignment.start,
//   //         children: [
//   //           InkWell(
//   //             onTap: () {
//   //               Get.bottomSheet(
//   //                 Container(
//   //                   padding: const EdgeInsets.all(20),
//   //                   decoration: const BoxDecoration(
//   //                     color: Color(0xFF2C2E33),
//   //                     borderRadius: BorderRadius.only(
//   //                       topLeft: Radius.circular(20),
//   //                       topRight: Radius.circular(20),
//   //                     ),
//   //                   ),
//   //                   child: Column(
//   //                     mainAxisSize: MainAxisSize.min,
//   //                     children: [
//   //                       const Text(
//   //                         'Select Person to Meet',
//   //                         style: TextStyle(
//   //                           color: Colors.white,
//   //                           fontSize: 18,
//   //                           fontWeight: FontWeight.bold,
//   //                         ),
//   //                       ),
//   //                       const SizedBox(height: 16),
//   //                       ...controller.peopleToMeet.map((person) => ListTile(
//   //                             title: Text(
//   //                               person,
//   //                               style: const TextStyle(color: Colors.white),
//   //                             ),
//   //                             onTap: () {
//   //                               controller.setPerson(person);
//   //                               Get.back();
//   //                             },
//   //                           )),
//   //                     ],
//   //                   ),
//   //                 ),
//   //               );
//   //             },
//   //             child: Column(
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 Row(
//   //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//   //                   children: [
//   //                     Text(
//   //                       controller.selectedPerson.isEmpty
//   //                           ? 'Whom to Meet?'
//   //                           : controller.selectedPerson,
//   //                       style: AppTextStyle.mediumNormalText.copyWith(
//   //                         color: AppColors.textGreyColor,
//   //                         fontSize: 15,
//   //                       ),
//   //                     ),
//   //                     const Icon(
//   //                       Icons.arrow_drop_down,
//   //                       color: Colors.white,
//   //                     ),
//   //                   ],
//   //                 ),
//   //                 Container(
//   //                   height: 1,
//   //                   color: Colors.grey,
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //         ],
//   //       );
//   //     },
//   //   );
//   // }

//   // Widget _buildPhoneField() {
//   //   return CustomTextField(
//   //     hintText: 'Phone Number',
//   //     controller: controller.phoneController,
//   //     keyboardType: TextInputType.phone,
//   //     validator: controller.validatePhone,
//   //     autovalidateMode: AutovalidateMode.onUserInteraction,
//   //     inputFormatters: [
//   //       FilteringTextInputFormatter.digitsOnly,
//   //       LengthLimitingTextInputFormatter(10),
//   //     ],
//   //   );
//   // }

//   // Widget _buildEmailField() {
//   //   return CustomTextField(
//   //     hintText: 'Email',
//   //     controller: controller.emailController,
//   //     keyboardType: TextInputType.emailAddress,
//   //     validator: controller.validateEmail,
//   //     autovalidateMode: AutovalidateMode.onUserInteraction,
//   //   );
//   // }

//   // Widget _buildApprovalStatus() {
//   //   return GetBuilder<NewVisitorController>(
//   //     id: 'approval_status',
//   //     builder: (controller) {
//   //       return Column(
//   //         children: [
//   //           if (controller.isWaiting)
//   //             const Row(
//   //               children: [
//   //                 Icon(Icons.watch_later_outlined, color: Colors.white),
//   //                 SizedBox(width: 8),
//   //                 Text(
//   //                   'Waiting for Approval',
//   //                   style: TextStyle(
//   //                     color: Colors.white,
//   //                     fontSize: 16,
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           const SizedBox(height: 16),
//   //           Row(
//   //             children: [
//   //               Opacity(
//   //                 opacity: controller.isApproved ? 1.0 : 0.5,
//   //                 child: Row(
//   //                   children: [
//   //                     Container(
//   //                       decoration: BoxDecoration(
//   //                         color: const Color(0xFF9CBE3B),
//   //                         borderRadius: BorderRadius.circular(20),
//   //                       ),
//   //                       padding: const EdgeInsets.all(4),
//   //                       child: const Icon(Icons.check,
//   //                           color: Colors.white, size: 16),
//   //                     ),
//   //                     const SizedBox(width: 8),
//   //                     const Text(
//   //                       'Request Approved',
//   //                       style: TextStyle(
//   //                         color: Color(0xFF9CBE3B),
//   //                         fontSize: 16,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //               const SizedBox(width: 24),
//   //               Opacity(
//   //                 opacity: controller.isDenied ? 1.0 : 0.5,
//   //                 child: Row(
//   //                   children: [
//   //                     Container(
//   //                       decoration: BoxDecoration(
//   //                         color: Colors.red,
//   //                         borderRadius: BorderRadius.circular(20),
//   //                       ),
//   //                       padding: const EdgeInsets.all(4),
//   //                       child: const Icon(Icons.close,
//   //                           color: Colors.white, size: 16),
//   //                     ),
//   //                     const SizedBox(width: 8),
//   //                     const Text(
//   //                       'Request Denied',
//   //                       style: TextStyle(
//   //                         color: Colors.red,
//   //                         fontSize: 16,
//   //                       ),
//   //                     ),
//   //                   ],
//   //                 ),
//   //               ),
//   //             ],
//   //           ),
//   //         ],
//   //       );
//   //     },
//   //   );
//   // }

//   // Widget _buildActionButtons() {
//   //   return Row(
//   //     children: [
//   //       Expanded(
//   //         child: ElevatedButton(
//   //           onPressed: controller.requestApproval,
//   //           style: ElevatedButton.styleFrom(
//   //             backgroundColor: Colors.grey[800],
//   //             foregroundColor: Colors.white,
//   //             padding: const EdgeInsets.symmetric(vertical: 16),
//   //             shape: RoundedRectangleBorder(
//   //               borderRadius: BorderRadius.circular(10),
//   //             ),
//   //           ),
//   //           child: const Row(
//   //             mainAxisAlignment: MainAxisAlignment.center,
//   //             children: [
//   //               Text('Request Approval'),
//   //               SizedBox(width: 8),
//   //               Icon(Icons.arrow_forward),
//   //             ],
//   //           ),
//   //         ),
//   //       ),
//   //       const SizedBox(width: 16),
//   //       Expanded(
//   //         child: ElevatedButton(
//   //           onPressed: controller.generateGatePass,
//   //           style: ElevatedButton.styleFrom(
//   //             backgroundColor: const Color(0xFF9CBE3B),
//   //             foregroundColor: Colors.white,
//   //             padding: const EdgeInsets.symmetric(vertical: 16),
//   //             shape: RoundedRectangleBorder(
//   //               borderRadius: BorderRadius.circular(10),
//   //             ),
//   //           ),
//   //           child: const Row(
//   //             mainAxisAlignment: MainAxisAlignment.center,
//   //             children: [
//   //               Text('Gate Pass & Allow'),
//   //               SizedBox(width: 8),
//   //               Icon(Icons.arrow_forward),
//   //             ],
//   //           ),
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   // }
// }
