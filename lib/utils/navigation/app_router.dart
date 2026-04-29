import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../features/asset_managment/controller/add_allocation_controller.dart';
import '../../features/asset_managment/controller/asset_checkout_controller.dart';
import '../../features/asset_managment/controller/asset_management_controller.dart';
import '../../features/asset_managment/controller/assets_requiest_controller.dart';
import '../../features/asset_managment/controller/new_asset_manager_action_controller.dart';
import '../../features/asset_managment/controller/repair_manager_action_controller.dart';
import '../../features/asset_managment/controller/retired_manager_action_controller.dart';
import '../../features/asset_managment/controller/return_manager_action_controller.dart';
import '../../features/asset_managment/controller/replacement_manager_action_controller.dart';
import '../../features/asset_managment/view/add_allocation_screen.dart';
import '../../features/asset_managment/view/add_checkout_screen.dart';
import '../../features/asset_managment/view/asset_checkout_in_out_screen.dart';
import '../../features/asset_managment/view/user_asset_check_in_out_logs_screen.dart';
import '../../features/asset_managment/view/assets_requiest_screen.dart';
import '../../features/assignment/controller/assignment_controller.dart';
import '../../features/assignment/view/assignment_screen.dart';
import '../../features/dashboard/controller/shift_controller.dart';
import '../../features/dashboard/view/mark_attendance_screen.dart';
import '../../features/document/controller/document_controller.dart';
import '../../features/document/view/document_screen.dart';
import '../../features/employeepip/controller/employee_pip_controller.dart';
import '../../features/employeepip/model/employee_pip_model.dart';
import '../../features/exam/controller/exam_controller.dart';
import '../../features/exam/view/exam_screen.dart';
import '../../features/exam/view/report_card_screen.dart';
import '../../features/holiday_calendar/controller/holiday_calendar_controller.dart';
import '../../features/holiday_calendar/view/holiday_screen.dart';
import '../../features/hostel/hoste_fees/controller/hostel_fee_controller.dart';
import '../../features/hostel/hoste_fees/view/hoste_fees_screen.dart';
import '../../features/hostel_attendance/controller/hostel_attendance_screen.dart';
import '../../features/leave/view/leave_types_screen.dart';
import '../../features/login/controller/forgot_controller.dart';
import '../../features/login/view/forgot_password_screen.dart';
import '../../features/notice_board/view/notice_screen.dart';
import '../../features/payroll/controller/payroll_controller.dart';
import '../../features/payroll/view/payroll_screen.dart';
import '../../features/profile/controller/resignation_controller.dart';
import '../../features/profile/widgets/create_resignation_request_screen.dart';
import '../../features/syllabus/view/syllabus_screen.dart';
import '../../features/timetable/controller/time_table_calendar_controller.dart';
import '../../features/timetable/view/time_table_screen.dart';
import '../../features/trip_details/controller/trip_details_controller.dart';
import '../../features/trip_details/view/trip_details_screen.dart';
import '../../features/employeepip/view/employee_pip_screen.dart';
import '../../features/employeepip/view/employee_pip_task_screen.dart';
import '../../features/maintenance/maintenance_screen.dart';

import '../../features/asset_managment/controller/asset_draaggable_fab_controller.dart';
import '../../features/asset_managment/controller/asset_filter_controller.dart';
import '../../features/asset_managment/controller/my_assets_controller.dart';
import '../../features/asset_managment/controller/new_assets_controller.dart';
import '../../features/asset_managment/view/asset_request_details_screen.dart';
import '../../features/asset_managment/view/new_assets_screen.dart';
import '../../features/asset_managment/widget/add_new_asset_widget.dart';
import '../../features/asset_managment/widget/asset_detail_request_with_tabs_screen.dart';
import '../../features/asset_managment/widget/checkout_details_screen.dart';
import '../../features/bottom_nav_bar/bottom_nav_bar.dart';
import '../../features/bottom_nav_bar/bottom_nav_bar_controller.dart';
import '../../features/bottom_nav_bar/permission_denied_screen.dart';
import '../../features/certificates/controller/certificate_controller.dart';
import '../../features/certificates/view/certificate_screen.dart';
import '../../features/dashboard/controller/attendance_regularization_controller.dart';
import '../../features/dashboard/controller/calendar_controller.dart';
import '../../features/dashboard/controller/dashboard_controller.dart';
import '../../features/dashboard/controller/break_adjustment_controller.dart';
import '../../features/dashboard/controller/invalid_attendance_controller.dart';
import '../../features/dashboard/view/dashboard_screen.dart';
import '../../features/dashboard/widget/break_adjustment_widget.dart';
import '../../features/dashboard/widget/mark_attendance_apply_leave_screen.dart';
import '../../features/fees/controller/fees_details_controller.dart';
import '../../features/fees/controller/fees_payment_history_controller.dart';
import '../../features/fees/view/fees_components_screen.dart';
import '../../features/fees/view/fees_details_screen.dart';
import '../../features/fees/view/pending_fees_screen.dart';
import '../../features/fees/view/fees_payment_history_screen.dart';
import '../../features/fees/widgets/fees_components_screen.dart';
import '../../features/first/view/first_screen.dart';
import '../../features/group/controller/group_controller.dart';
import '../../features/group/view/group_screen.dart';

import '../../features/hostel/getpass/controller/gatepass_request_controller.dart';
import '../../features/hostel/getpass/controller/getpass_controller.dart';
import '../../features/hostel/getpass/model/getpass_response_model.dart';
import '../../features/hostel/getpass/view/create_gatepass_screen.dart';
import '../../features/hostel/getpass/view/gate_pass_request_screen.dart';
import '../../features/hostel/getpass/view/gatepass_screen.dart';
import '../../features/hostel_attendance/view/hostel_attendance_screen.dart';
import '../../features/hostel_attendance_calender/controller/hostel_attendance_data_controller.dart';
import '../../features/hostel_attendance_calender/screen/hostel_attendance_screen.dart';
import '../../features/leave/controller/leave_controller.dart';
import '../../features/leave/view/leave_screen.dart';
import '../../features/leave/widget/apply_leave_widget.dart';
import '../../features/leave_request/controller/leave_request_controller.dart';
import '../../features/leave_request/view/leave_request_screen.dart';
import '../../features/library/controller/library_controller.dart';
import '../../features/library/view/book_details_screen.dart';
import '../../features/library/view/library_screen.dart';
import '../../features/login/controller/login_controller.dart';
import '../../features/login/view/login_fields.dart';
import '../../features/login/view/login_screen.dart';
import '../../features/notice_board/controller/notice_controller.dart';
import '../../features/notifications/screen/notification_screen.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/profile/view/delete_account_screen.dart';
import '../../features/profile/view/edit_profile_screen.dart';
import '../../features/profile/view/my_approval_resignation_request_screen.dart';
import '../../features/profile/view/profile_screen.dart';
import '../../features/regulation_request/controller/regularization_controller.dart';
import '../../features/regulation_request/view/leave_workflow_screen.dart';
import '../../features/regulation_request/view/regularization_request_screen.dart';
import '../../features/scanner/controller/scanner_controller.dart';
import '../../features/scanner/view/scanner_data_show_screen.dart';
import '../../features/scanner/view/scanner_screen.dart';
import '../../features/splash/controllers/splash_controller.dart';
import '../../features/splash/view/splash_screen.dart';
import '../../features/syllabus/controller/syllabus_controller.dart';
import '../../features/trip/controller/current_trip_controller.dart';
import '../../features/trip/controller/trip_controller.dart';
import '../../features/trip/view/current_trip_screen.dart';
import '../../features/trip/view/main_trip_screen.dart';
import '../../features/trip/view/recent_trip_screen.dart';
import '../../features/visitor/controller/image_upload_controller.dart';
import '../../features/leave/view/apply_hybrid_work_request_screen.dart';
import '../../features/leave/view/apply_outdoor_duty_request_screen.dart';
import '../../features/leave/view/outdoor_duty_details_screen.dart';
import '../../features/leave/view/cancel_outdoor_duty_screen.dart';
import '../../features/dashboard/view/invalid_attendance_screen.dart';
import '../constants/local_storage_key_strings.dart';
import 'app_routes.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: LocalStorageKeyStrings.appNavKey,
    initialLocation: AppRoutes.defaultLocation,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Text('404 - No route defined for ${state.uri.path}'),
      ),
    ),
    routes: [
      GoRoute(
        name: AppRoutes.defaultLocation,
        path: AppRoutes.defaultLocation,
        builder: (context, state) {
          Get.put<BottomNavBarController>(BottomNavBarController(),
              permanent: true);
          Get.lazyPut<SplashController>(() => SplashController());
          return const SplashScreen();
        },
      ),
      GoRoute(
        name: AppRoutes.bottomBar,
        path: AppRoutes.bottomBar,
        pageBuilder: (context, state) {
          Get.put<BottomNavBarController>(BottomNavBarController(),
              permanent: true);
          return hcCustomTransitionPage(const BottomNavBar());
        },
      ),
      GoRoute(
        name: AppRoutes.feesDetailsScreen,
        path: AppRoutes.feesDetailsScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<FeesDetailsController>(
            () => FeesDetailsController(),
          );
          return hcCustomTransitionPage(const FeesDetailsScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.feesPaymentScreen,
        path: AppRoutes.feesPaymentScreen,
        pageBuilder: (context, state) {
          final type = state.uri.queryParameters['type'] ?? '';
          final templateTypetype =
              state.uri.queryParameters['template_type'] ?? '';

          Get.lazyPut<FeesPaymentHistoryController>(() => FeesPaymentHistoryController());
          return hcCustomTransitionPage(
            FeesPaymentHistoryScreen(templeteType: type,type: templateTypetype,),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.certificateScreen,
        path: AppRoutes.certificateScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          Get.lazyPut<CertificatesController>(
            () => CertificatesController(),
          );

          return hcCustomTransitionPage(const CertificateScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.login,
        path: AppRoutes.login,
        pageBuilder: (context, state) {
          Get.lazyPut<LoginController>(
            () => LoginController(),
          );
          return hcCustomTransitionPage(const LoginScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.loginFields,
        path: AppRoutes.loginFields,
        pageBuilder: (context, state) {
          Get.lazyPut<LoginController>(
            () => LoginController(),
          );
          return hcCustomTransitionPage(const LoginFields());
        },
      ),
      GoRoute(
        name: AppRoutes.group,
        path: AppRoutes.group,
        pageBuilder: (context, state) {
          Get.lazyPut<GroupController>(
            () => GroupController(),
          );
          Get.lazyPut<LoginController>(() => LoginController());
          return hcCustomTransitionPage(const GroupScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.dashboardScreen,
        path: AppRoutes.dashboardScreen,
        pageBuilder: (context, state) {
          Get.put<BottomNavBarController>(BottomNavBarController(),
              permanent: true);
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          Get.lazyPut<DashboardController>(
            () => DashboardController(),
          );
          Get.lazyPut<AttendanceRegularizationController>(
            () => AttendanceRegularizationController(),
          );
          Get.lazyPut<CalendarController>(
            () => CalendarController(),
          );
          Get.lazyPut<ProfileController>(
            () => ProfileController(),
          );
          Get.lazyPut<ShiftController>(
            () => ShiftController(),
          );
          Get.lazyPut<ImageUploadController>(() => ImageUploadController());
          Get.lazyPut<BreakAdjustmentController>(
              () => BreakAdjustmentController());
          return hcCustomTransitionPage(const DashboardScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.markAttendanceScreen,
        path: AppRoutes.markAttendanceScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ProfileController>(
            () => ProfileController(),
          );
          Get.lazyPut<DashboardController>(
            () => DashboardController(),
          );
          return hcCustomTransitionPage(const MarkAttendanceScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.leave,
        path: AppRoutes.leave,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveController>(
            () => LeaveController(),
          );
          return hcCustomTransitionPage(const LeaveScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.markAttendanceLeaveScreen,
        path: AppRoutes.markAttendanceLeaveScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveController>(
            () => LeaveController(),
          );
          return hcCustomTransitionPage(const MarkAttendanceApplyLeaveScreen());
        },
      ),
      GoRoute(
        path: "${AppRoutes.editProfileScreen}/:id",
        pageBuilder: (context, state) {
          Get.lazyPut<ProfileController>(
            () => ProfileController(),
          );
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          return hcCustomTransitionPage(
              EditProfileScreen(uuid: state.pathParameters['id']!));
        },
      ),
      GoRoute(
        name: AppRoutes.leaveRequest,
        path: AppRoutes.leaveRequest,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveRequestController>(
            () => LeaveRequestController(),
          );
          return hcCustomTransitionPage(const LeaveRequest());
        },
      ),
      GoRoute(
        name: AppRoutes.libraryScreen,
        path: AppRoutes.libraryScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          Get.lazyPut<LibraryController>(
            () => LibraryController(),
          );
          return hcCustomTransitionPage(const LibraryScreen());
        },
      ),
      GoRoute(
        path: '/book-details',
        pageBuilder: (context, state) {
          return hcCustomTransitionPage(const BookDetailsScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.profileScreen,
        path: AppRoutes.profileScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ProfileController>(() => ProfileController());
          Get.lazyPut<ImageUploadController>(
            () => ImageUploadController(),
          );
          Get.lazyPut<ResignationController>(
            () => ResignationController(),
          );
          Get.lazyPut<BottomNavBarController>(
            () => BottomNavBarController(),
          );
          Get.lazyPut<DashboardController>(() => DashboardController());
          Get.lazyPut<MyAssetsController>(() => MyAssetsController());
          return hcCustomTransitionPage(const ProfileScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.leaveApplyScreen,
        path: AppRoutes.leaveApplyScreen,
           pageBuilder: (context, state) {
          Get.lazyPut<LeaveController>(
            () => LeaveController(),
          );
          Get.lazyPut<CalendarController>(
            () => CalendarController(),
          );
          Get.lazyPut<HolidayController>(
            () => HolidayController(),
          );
          return hcCustomTransitionPage(const ApplyLeaveWidget());
        },
      ),
      GoRoute(
        name: AppRoutes.resignationSheet,
        path: AppRoutes.resignationSheet,
        pageBuilder: (context, state) {
          Get.lazyPut<ResignationController>(
            () => ResignationController(),
          );

          return hcCustomTransitionPage(const CreateResignationRequestScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.feesDetailsComponentsScreen,
        path: AppRoutes.feesDetailsComponentsScreen,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String templateId = extra?['templateId'];
          final String? templateName = extra?['templateName'];
          Get.lazyPut<FeesDetailsController>(
            () => FeesDetailsController(),
          );

          return hcCustomTransitionPage(
            FeeComponentsWidget(
              templateId: templateId,
              templateName: templateName,
            ),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.myApprovalResignationRequestScreen,
        path: AppRoutes.myApprovalResignationRequestScreen,
        pageBuilder: (context, state) {
          return hcCustomTransitionPage(const MyApprovalResignationRequestScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.feesComponentsScreen,
        path: AppRoutes.feesComponentsScreen,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final templateId = extra?['templateId'] ?? "";
          final templateName = extra?['templateName'] ?? "Unknown Template";

          return hcCustomTransitionPage(
            FeeComponentsScreen(
              templateId: templateId,
              templateName: templateName,
            ),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.recentTripScreen,
        path: AppRoutes.recentTripScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TripController>(
            () => TripController(),
          );
          return hcCustomTransitionPage(const RecentTripScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.currentTripScreen,
        path: AppRoutes.currentTripScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TripController>(
            () => TripController(),
          );
          Get.lazyPut<CurrentTripController>(
            () => CurrentTripController(),
          );
          return hcCustomTransitionPage(const CurrentTripScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.tripMainScreen,
        path: AppRoutes.tripMainScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TripController>(
            () => TripController(),
          );
          return hcCustomTransitionPage(const TripMainScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.scannerDataShowScreen,
        path: AppRoutes.scannerDataShowScreen,
        pageBuilder: (context, state) {
          final Map<String, dynamic> imageData =
              state.extra as Map<String, dynamic>;
          return hcCustomTransitionPage(
            ScannerDataShowScreen(imageData: imageData),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.scannerScreen,
        path: AppRoutes.scannerScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<ScannerController>(
            () => ScannerController(),
          );
          return hcCustomTransitionPage(const ScannerScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.regularizationRequestScreen,
        path: AppRoutes.regularizationRequestScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<RegularizationController>(() => RegularizationController());
          Get.lazyPut<LeaveRequestController>(() => LeaveRequestController());
          return hcCustomTransitionPage(
            const RegularizationRequestScreen(),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.splash,
        path: AppRoutes.splash,
          pageBuilder: (context, state) {
            Get.lazyPut<SplashController>(
              () => SplashController(),
            );
            return hcCustomTransitionPage(const SplashScreen());
          }),
      GoRoute(
        name: AppRoutes.firstScreen,
        path: AppRoutes.firstScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const FirstScreen()),
      ),
      GoRoute(
        name: AppRoutes.notificationScreen,
        path: AppRoutes.notificationScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const NotificationScreen()),
      ),
      GoRoute(
        name: AppRoutes.accountDeleteScreen,
        path: AppRoutes.accountDeleteScreen,
        pageBuilder: (context, state) =>
            hcCustomTransitionPage(const DeleteAccountScreen()),
      ),

      // hostel model
      GoRoute(
        name: AppRoutes.gatePassScreen,
        path: AppRoutes.gatePassScreen,
          pageBuilder: (context, state) {
            final type = state.uri.queryParameters['type'] ?? '';
            Get.lazyPut<GatepassController>(() => GatepassController());
            return hcCustomTransitionPage( GatepassScreen(templeteType: type,));
          }),

      GoRoute(
        name: AppRoutes.createGatePassScreen,
        path: AppRoutes.createGatePassScreen,
             pageBuilder: (context, state) {
            final gatepass = state.extra as Gatepass?;
            Get.lazyPut<GatepassController>(() => GatepassController());
            return hcCustomTransitionPage(CreateGatepassScreen(
              gatepass: gatepass,
            ));
          }),
      GoRoute(
        name: AppRoutes.gatePassRequestScreen,
        path: AppRoutes.gatePassRequestScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<GatepassRequestController>(
                () => GatepassRequestController());
            return hcCustomTransitionPage(const GatePassRequestScreen());
          }),
      GoRoute(
        name: AppRoutes.addAssetRequestScreen,
        path: AppRoutes.addAssetRequestScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<AssetController>(() => AssetController());
            Get.lazyPut<AssetsController>(() => AssetsController());
            Get.lazyPut<AddAllocationController>(
                () => AddAllocationController());
                   Get.lazyPut<BottomNavBarController>(
                () => BottomNavBarController());
            Get.lazyPut<AssetDraggableFabController>(
                () => AssetDraggableFabController());
                  Get.lazyPut<AssetFilterController>(
                () => AssetFilterController());
            return hcCustomTransitionPage(const AssetRequestScreen());
          }),
      GoRoute(
        path: '/checkout-details-screen',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;

          String rawEmployeeName = extra['employeeName'] as String;
          String cleanedName = rawEmployeeName
              .replaceAll('FirstName.', '')
              .replaceAll('LastName.', '')
              .trim();

          return CheckoutDetailsScreen(
            assetName: extra['assetName'] as String,
            assetCategory: extra['assetCategory'] as String,
            status: extra['status'] as String,
            employeeName: cleanedName,
            email: extra['email']?.toString() ?? '',
            phone: extra['phone']?.toString() ?? '',
            serialNumber: extra['serialNumber'] as String,
            uniqueIdentifier: extra['uniqueIdentifier'] as String,
            assetCode: extra['assetCode'] as String,
            createdDate: extra['createdDate'] as DateTime,
            validFrom: extra['validFrom'] as DateTime,
            validTill: extra['validTill'] as DateTime?,
            description: extra['description'] as String?,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.assetRequestDetailsScreen,
        path: AppRoutes.assetRequestDetailsScreen,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          return AssetRequestDetailsScreen(data: data);
        },
      ),
      GoRoute(
        name: AppRoutes.assetRequestDetailWithTabsScreen,
        path: AppRoutes.assetRequestDetailWithTabsScreen,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          Get.lazyPut<NewAssetsController>(() => NewAssetsController());
          Get.lazyPut<AssetsController>(() => AssetsController());
        Get.lazyPut<NewAssetManagerActionController>(() => NewAssetManagerActionController());
        Get.lazyPut<RepairManagerActionController>(() => RepairManagerActionController());
        Get.lazyPut<ReturnManagerActionController>(() => ReturnManagerActionController());
        Get.lazyPut<ReplacementManagerActionController>(() => ReplacementManagerActionController());
        Get.lazyPut<RetiredManagerActionController>(() => RetiredManagerActionController());
          Get.lazyPut<AssetCheckoutController>(() => AssetCheckoutController());

          return AssetRequestDetailWithTabsScreen(
            requestId: extra?['requestId'] as String? ?? '',
            request: extra?['request'] as String?,
            isCheckout: extra?['isCheckout'] as bool? ?? false,
          );
        },
      ),


      GoRoute(
        name: AppRoutes.documentScreen,
        path: AppRoutes.documentScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<DocumentController>(
                () => DocumentController());
            return hcCustomTransitionPage(const DocumentScreen());
          }),
      GoRoute(
        name: AppRoutes.noticeBoardScreen,
        path: AppRoutes.noticeBoardScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<NoticeController>(() => NoticeController());
            return hcCustomTransitionPage(const NoticeScreen());
          }),
      GoRoute(
        name: AppRoutes.permissionDeniedScreen,
        path: AppRoutes.permissionDeniedScreen,
        builder: (context, state) => NoPermissionScreen(
          title: 'Access Restricted',
          message:
              'You have limited access to this application. Your current permissions only allow basic functionality.',
          featureName: 'Application Features',
          icon: Icons.security,
          onBackPressed: () => AppRoutes.defaultLocation,
        ),
      ),


      // Hostel Fees Route
      GoRoute(
        name: AppRoutes.hostelFees,
        path: AppRoutes.hostelFees,
          pageBuilder: (context, state) {
            Get.lazyPut<HostelFeeController>(() => HostelFeeController());
            return hcCustomTransitionPage(const HostelFeeDetailScreen());
          }),
      // aissgment screen
      GoRoute(
        name: AppRoutes.assignmentScreen,
        path: AppRoutes.assignmentScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<AssignmentController>(() => AssignmentController());
            return hcCustomTransitionPage(const AssignmentScreen());
          }),
      GoRoute(
        name: AppRoutes.forgotPasswordScreen,
        path: AppRoutes.forgotPasswordScreen,
          pageBuilder: (context, state) {
            final extras = state.extra as Map?;
            Get.lazyPut<ForgotPasswordController>(() => ForgotPasswordController());
            return hcCustomTransitionPage( ForgotPasswordScreen(
              isSetText: extras?['isSet'],
            ));
          }),

      // SYLLABUS SCREEN
      GoRoute(
        name: AppRoutes.syllabusScreen,
        path: AppRoutes.syllabusScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<SyllabusController>(() => SyllabusController());
            Get.lazyPut<BottomNavBarController>(() => BottomNavBarController());
            return hcCustomTransitionPage(const SyllabusScreen());
          }),
      // SYLLABUS SCREEN
      GoRoute(
        name: AppRoutes.timeTableScreen,
        path: AppRoutes.timeTableScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<TimetableController>(() => TimetableController());
            return hcCustomTransitionPage(const TimetableScreen());
          }),
      GoRoute(
        name: AppRoutes.assetManagementScreen,
        path: AppRoutes.assetManagementScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<NewAssetsController>(() => NewAssetsController());
                        Get.lazyPut<AssetCheckoutController>(() => AssetCheckoutController());
      Get.lazyPut<AddAllocationController>(() => AddAllocationController());
            return hcCustomTransitionPage(const NewAssetsScreen());
          }),
      GoRoute(
        name: AppRoutes.assignAssetScreen,
        path: AppRoutes.assignAssetScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<NewAssetsController>(() => NewAssetsController());
          return hcCustomTransitionPage(const AddNewAssetWidget());
        },
      ),

      GoRoute(
        name: AppRoutes.leaveTypeScreen,
        path: AppRoutes.leaveTypeScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveController>(() => LeaveController());
          return hcCustomTransitionPage(const LeaveTypesScreen());
        },
      ),

      // PayRollScreen
      GoRoute(
        name: AppRoutes.payrollScreen,
        path: AppRoutes.payrollScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<PayrollController>(() => PayrollController());
          return hcCustomTransitionPage(const PayRollScreen());
        },
      ),


      // Trip Details Screen
      GoRoute(
        name: AppRoutes.tripDetailsScreen,
        path: AppRoutes.tripDetailsScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<TripDetailsController>(() => TripDetailsController());
          return hcCustomTransitionPage( TripDetailsScreen());
        },
      ),

      // Hostel Attendance Screen
      GoRoute(
        name: AppRoutes.hostelAttendanceScreen,
        path: AppRoutes.hostelAttendanceScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<HostelAttendanceScreenController>(() => HostelAttendanceScreenController());
          Get.lazyPut<BottomNavBarController>(() => BottomNavBarController());

          return hcCustomTransitionPage( const HostelAttendanceScreen());
        },
      ),

      // Hostel Attendance detail Screen
      GoRoute(
        name: AppRoutes.hostelAttendanceDetailScreen,
        path: AppRoutes.hostelAttendanceDetailScreen,
        pageBuilder: (context, state) {
        Get.lazyPut<HostelAttendanceDataController>(() => HostelAttendanceDataController());

          return hcCustomTransitionPage( const HostelAttendanceDetailsScreen());
        },
      ),



      GoRoute(
        name: AppRoutes.addAllocationScreen,
        path: AppRoutes.addAllocationScreen,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;

          final String? memberName = extra?['memberName'];
          final String? assetType = extra?['assetType'];
          final String? assetRequestId = extra?['assetRequestId'];
          Get.lazyPut<AddAllocationController>(() => AddAllocationController());
          Get.lazyPut<AssetsController>(() => AssetsController());

          return hcCustomTransitionPage(AddAllocationScreen(
            memberName: memberName,
            assetType: assetType,
            assetRequestId: assetRequestId,
          ));
        },
      ),
      GoRoute(
        name: AppRoutes.addCheckoutScreen,
        path: AppRoutes.addCheckoutScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<AssetCheckoutController>(() => AssetCheckoutController());
          return hcCustomTransitionPage(const AddCheckoutScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.assetCheckoutInOutScreen,
        path: AppRoutes.assetCheckoutInOutScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<AssetCheckoutController>(() => AssetCheckoutController());
          return hcCustomTransitionPage(const AssetCheckoutInOutScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.userAssetCheckInOutLogs,
        path: AppRoutes.userAssetCheckInOutLogs,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          final userId = extra['userId'] as String;
          final userName = extra['userName'] as String;
          Get.lazyPut<AssetCheckoutController>(() => AssetCheckoutController());
          return hcCustomTransitionPage(UserAssetCheckInOutLogsScreen(
            userId: userId,
            userName: userName,
          ));
        },
      ),
      GoRoute(
        name: AppRoutes.holidayCalendarScreen,
        path: AppRoutes.holidayCalendarScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<HolidayController>(() => HolidayController());
          return hcCustomTransitionPage(const HolidayScreen());
        },
      ),
      GoRoute(
        path: '/leave-workflow',
        builder: (context, state) {
          final triggerId = state.extra as String;
          return LeaveWorkflowScreen(
            triggerId: triggerId,
            title: 'Leave Approval Workflow',
          );
        },
      ),

      GoRoute(
        name: AppRoutes.examScreen,
        path: AppRoutes.examScreen,
        pageBuilder: (context, state) {
            Get.lazyPut<ExamController>(
                () => ExamController());
          return hcCustomTransitionPage(const ExamScreen());
          }),
      GoRoute(
        name: AppRoutes.resultScreen,
        path: AppRoutes.resultScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<ExamController>(
                () => ExamController());
            return hcCustomTransitionPage(const ReportCardScreen());
          }),
      GoRoute(
        name: AppRoutes.employeePipScreen,
        path: AppRoutes.employeePipScreen,
          pageBuilder: (context, state) {
            Get.lazyPut<PipController>(() => PipController());
            return hcCustomTransitionPage(const EmployeePipScreen());
          }),
      GoRoute(
        name: AppRoutes.employeePipTaskScreen,
        path: AppRoutes.employeePipTaskScreen,
          pageBuilder: (context, state) {
            final pip = state.extra as Pip;
            return hcCustomTransitionPage(EmployeePipTaskScreen(pip: pip));
          }),
      GoRoute(
        name: AppRoutes.breakAdjustmentScreen,
        path: AppRoutes.breakAdjustmentScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<BreakAdjustmentController>(
            () => BreakAdjustmentController(),
          );
          return hcCustomTransitionPage(const BreakAdjustmentWidget());
        },
      ),
      GoRoute(
        name: AppRoutes.pendingFeesScreen,
        path: AppRoutes.pendingFeesScreen,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final sessionId = extra?['sessionId'];
          final sessionName = extra?['sessionName'];

          return hcCustomTransitionPage(PendingFeesScreen(
            sessionId: sessionId,
            sessionName: sessionName,
          ));
        },
      ),
      GoRoute(
        name: AppRoutes.hybridApplyScreen,
        path: AppRoutes.hybridApplyScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveController>(() => LeaveController());
          return hcCustomTransitionPage(const ApplyHybridWorkRequestScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.outdoorDutyApplyScreen,
        path: AppRoutes.outdoorDutyApplyScreen,
        pageBuilder: (context, state) {
          Get.lazyPut<LeaveController>(() => LeaveController());
          return hcCustomTransitionPage(const ApplyOutdoorDutyRequestScreen());
        },
      ),
      GoRoute(
        name: AppRoutes.outdoorDutyCancelScreen,
        path: AppRoutes.outdoorDutyCancelScreen,
        pageBuilder: (context, state) {
          final requestId = state.extra as String?;
          Get.lazyPut<LeaveController>(() => LeaveController());
          return hcCustomTransitionPage(CancelOutdoorDutyScreen(requestId: requestId ?? ''));
        },
      ),
      GoRoute(
        name: AppRoutes.outdoorDutyDetailsScreen,
        path: AppRoutes.outdoorDutyDetailsScreen,
        pageBuilder: (context, state) {
          final Map<String, dynamic> extra = state.extra as Map<String, dynamic>;
          final requestId = extra['requestId'] as String;
          final userName = extra['userName'] as String;
          return hcCustomTransitionPage(OutdoorDutyDetailsScreen(
            requestId: requestId,
            userName: userName,
          ));
        },
      ),
      GoRoute(
        name: AppRoutes.invalidAttendanceScreen,
        path: AppRoutes.invalidAttendanceScreen,
        pageBuilder: (context, state) {
          final extras = state.extra as Map<String, dynamic>?;
          final attendanceId = extras?['attendance_id'] as String? ?? '';
          final date = extras?['date'] as String? ?? '';
          final isEditMode = extras?['is_edit_mode'] as bool? ?? false;
          final requestId = extras?['request_id'] as String?;
          final reason = extras?['reason'] as String?;

          Get.lazyPut<InvalidAttendanceController>(
              () => InvalidAttendanceController());
          return hcCustomTransitionPage(
              InvalidAttendanceScreen(
                attendanceId: attendanceId,
                date: date,
                isEditMode: isEditMode,
                requestId: requestId,
                reason: reason,
              ));
        },
      ),
      GoRoute(
        name: AppRoutes.maintenance,
        path: AppRoutes.maintenance,
        pageBuilder: (context, state) {
          return hcCustomTransitionPage(const MaintenanceScreen());
        },
      ),
    ],
  );
}

CustomTransitionPage<dynamic> hcCustomTransitionPage(Widget widget) {
  return CustomTransitionPage(
    child: widget,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
