import '../../environment_config/environment_config.dart';

class EndPoint {
  const EndPoint._();

  // --- App Details ---
  static const int appId = 3498234234232;
  static const String currentAppVersion = '4.0.9';

  // --- Environment URLs ---
  static var appBaseUrl = EnvironmentConfiguration.baseUrlApi!;
  static var faceBaseUrl = EnvironmentConfiguration.faceUrlApi!;
  static const String faveBaseUrl = '13.127.215.111:8000';

  // --- API Base Paths ---
  static const String _apiPath = '/auth/api';
  static const String _apiPathNoSlash = 'auth/api';
  static const String _teaiPath = '/teai';
  static const String _teaiPathNoFirstSlash = 'teai';
  static const String _v1Path = '/auth/v1/api';

  // --- Authentication / Users ---
  static const String loginUrl = '$_apiPath/auth/login';
  static const String groupUrl = '$_apiPath/clients';
  static const String getUserRolePermission = '$_apiPath/permissions/client/';
  static const String getUserInfo = '$_v1Path/user';
  static const String refreshTokenUrl = '$_apiPath/auth/refresh-token';
  static const String profileUserUrl = '$_apiPath/users/';
  static const String sendOtpUrl = '$_apiPath/auth/request-otp';
  static const String verifyOtpUrl = '$_apiPath/auth/verify-otp';
  static const String saveFirebaseToken = '$_apiPath/firebase-tokens';
  static const String forgotPasswordSendOtpUrl = '$_apiPath/auth/reset-password';
  static const String forgotPasswordVerfityOtpUrl = '$_apiPath/auth/verify-password-reset-otp';
  static const String forgotPasswordResetUrl = '$_apiPath/auth/reset-password';
  static const String passwordCheckpasswordUrl = '$_apiPath/auth/check-password';
  static const String userRoleUrl = '$_apiPath/roles/';
  
  // --- Attendance ---
  static const String attendanceInOut = '$_apiPath/attendance/';
  static const String attendanceGetUrl = '$_apiPath/attendance';
  static const String markAttendanceByFace = '$_apiPath/attendance/user';
  static const String breakAdjustmentApprovalUrl = '$_apiPath/attendance-adjustment/client/';
  static const String uploadAdjustmentFileUrl = '$_apiPath/attendance-adjustment/client/';
  static const String breakAttachmentUrl = '$_apiPath/attendance-adjustment/client/';
  static const String invalidAttendanceRequestUrl = '$_apiPath/invalid-attendance-request/client/';

  // --- Leave Management ---
  static const String leaveUrl = '$_apiPath/leave-management/';
  static const String leaveMasterUrl = '$_apiPath/leave-config';
  static const String leaveApproveRejectRequestsUrl = '$_apiPath/leave-management/client/';
  static const String leaveBulkApproveBase = '$_apiPath/leave-management/client/';
  static const String leaveApproveRejectUrl = '$_apiPath/leave-management/status';
  static const String deleteLeaveUrl = '$_apiPath/leave-management/';
  static const String leaveCountUrl = '$_apiPath/leave-management/client/';
  static const String updateLeave = '$_apiPath/leave-management/';
  static const String getManagerResponseUrl = '$_apiPath/users';

  // --- Shift ---
  static const String getAllShiftUrl = '$_teaiPath/worker/shifts';
  static const String shiftLog = '$_teaiPath/shift-log';
  static const String applyShift = '$_teaiPathNoFirstSlash/shift'; 
  static const String acceptRejectShift = '$_teaiPathNoFirstSlash/shift'; 
  static const String shiftGetUrl = '$_apiPathNoSlash/shifts/client/'; 

  // --- Regularizations & Comp Off ---
  static const String regulizationRequestUrl = '$_apiPath/regularizations';
  static const String regularizationConfigUrl = '$_apiPath/regularization-configuration/';
  static const String regulizationPendingRequestBase = '$_apiPath/regularizations/client/';
  static const String compOffUrl = '$_apiPath/compensatory-off';
  static const String comoffRequestUrl = '$_apiPath/compensatory-off/client/';
  static const String compOffApproveRejectUrl = '$_apiPath/compensatory-off/client/';
  static const String regulizationApproveRejectUrl = '$_apiPath/regularizations/client/';

  // --- Workflow ---
  static const String workflowTriggerUrl = '$_apiPath/workflow-trigger/client/';

  // --- Visitors ---
  static const String createVisitorUrl = '$_apiPath/visitors/';
  static const String updateVisitorUrl = '$_apiPath/visitors/approve/visitor';

  // --- Fees Details ---
  static const String getFeesDetailsUrl = '$_apiPath/fees-installment/client/';
  static const String getFeesTotalDetailsUrl = '$_apiPath/fees-installment/client/';
  static const String getFeesDetailsUrlComponents = '$_apiPath/fees-template/';
  static const String admissionDetailsUrl = '$_apiPath/fees-installment/client/';
  static const String initicalPaymentUrl = '$_apiPath/fees-payment/upi/initiate';
  static const String paymentProcessUrl = '$_apiPath/fees-payment/upi/process-response';
  static const String getFeesPaymentHistoryUrl = '$_apiPathNoSlash/fees-payment/client/'; 
   static const String deleteFeesDetails =
      '$_apiPath/fees-installment/installment/';

  // --- Certificate ---
  static const String getApprovedCertificateUrl = '$_apiPath/certificate_requests/approved';
  static const String getAllCertificatesUrl = '$_apiPath/certificate-master';
  static const String requestCertificateUrl = '$_apiPath/certificate_requests';
  static const String certificateDownloadUrl = '$_apiPath/certificate-master';
  static const String createrequestCertificateUrl = '$_apiPath/certificate_requests/client/';
  static const String paymentInitialCertificateUrl = '$_apiPath/certificate_requests/upi/initiate';
  static const String paymentProcessCertificateUrl = '$_apiPath/certificate_requests/upi/process-response';
  static const String deleteCertificate = '$_apiPath/certificate_requests/client/';

  // --- Library ---
  static const String libraryGetAllBooksUrl = '$_apiPath/books/client/';
  static const String libraryGetAllReserveBookUrl = '$_apiPath/reserve-books/client/';
  static const String libraryGetAllIssuedBookUrl = '$_apiPath/book-allotment/client/';
  static const String librarayCancleReservationUrl = '$_apiPath/reserve-books/client/';
  static const String libraryPaymentInitialUrl = '$_apiPath/book-allotment/upi/initiate';
  static const String libraryPaymentProcessUrl = '$_apiPath/book-allotment/upi/process-response';

  // --- Hostel ---
  static const String getAllGatepassesUrl = '$_apiPath/hostel/gatepass/client/';
  static const String getAllHostelFeesUrl = '$_apiPath/fees-installment/getalldetails';
  static const String hostelAdmissionsUrl = '$_apiPath/hostel/admissions/client/';
  static const String hostelAttendanceUrl = '$_apiPath/hostel/attendance/client/';
  static const String hostelAttendanceDetailsUrl = '$_apiPath/hostel/admissions/client';
  static const String getAllHostelCourcesUrl = '$_apiPath/courses/client/';

  // --- Trips ---
  static const String getAllRecentTripsUrl = '$_apiPath/transport-trips/client';
  static const String getTripParticipantsUrl = '$_apiPath/route-participants/client';
  static const String updateActiveTripLocationUrl = '$_apiPath/active/trip/client/';
  static const String getActiveTripUrl = '$_apiPath/active/trip/client/';
  static const String getAllRouteUrl = '$_apiPath/vehicle-driver-mapping/client';
  static const String getNextStopUrl = '$_apiPath/routes/client';
  static const String getStaticsticsUrl = '$_apiPath/routes/client';
  static const String onboardTripStatusParticipents = '$_apiPath/trips-participants/client';

  // --- Documents & Assets ---
  static const String getDocumentsUrl = '$_apiPath/documents/client/';
  static const String getSignedUrlBase = '/doc-upload/signed-url';
  
  static const String assetRequestUrl = '$_apiPath/asset-request/client/';
  static const String assetApprovedUrl = '$_apiPath/asset-request-approver/client/';
  static const String assetCategories = '$_apiPath/asset-categories/client/';
  static const String assetRequests = '$_apiPath/asset-request/client/';
  static const String assetRequestdetail = '$_apiPath/asset-request-detail/client/';

  // --- Config, Planner, Exam & Payroll ---
  static const String getConfigurationUrl = '$_apiPath/configuration/client/';
  static const String hrmsConfigurationUrl = '$_apiPath/hrms-configuration/client/';
  static const String getAllNoticesUrl = '$_apiPath/notices/client/';
  static const String dateFormatDeviceCheck = '$_apiPathNoSlash/auth/device/'; 
  static const String getAppVersionCheckUrl = '$_apiPath/app/version';
  static const String getDeviceUrl = '$_apiPath/clients/';
  static const String getdivisionUrl = '$_apiPath/divisions/client/';
  static const String getClassesUrl = '$_apiPath/classes/client/';
  static const String getPipPermissonUrl = '$_apiPath/hostel/admissions/client/';
  
  static const String syllabusPlannerUrl = '$_apiPath/chapters/client/';
  static const String timeTableUrl = '$_apiPath/timetable/client/';
  static const String timeTebalChapterUrl = '$_apiPath/chapters/client/';
  
  static const String getMyExamUrl = '$_apiPath/exams/client/';
  static const String getExamSubjectsResultUrl = '$_apiPath/exam-subject-results/client/';
  
  static const String payrollPayslipUrl = '$_apiPath/payslip/client/';
  static const String getAllEmployeePIP = '$_apiPath/employee-pip/client/';

  static const String academicSessionUrl = '$_apiPath/addmissions/client/';
  static const String academicSectionUrl = '$_apiPath/academic-session';

  static const String faceDetactionApiUrl = 'search_employee';
  
  static const String hybridWorkRequestUrl = '$_apiPath/hybrid-overide-request/client/';
  static const String outdoorDutyRequestUrl = '$_apiPath/outdoor-duty-requests/client/';
  static const String outdoorDutyRequestDetailsUrl = '$_apiPath/outdoor-duty-requests/client/'; 
  static const String taskDetailsUrl = '$_apiPath/task';
  static const String paymentProviderGatewayUrl = '$_apiPath/payment-provider';

   // --- Health Check ---
  static String healthCheckUrl = 'https://$appBaseUrl/health-check';

}
