import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import 'package:office_book_app/utils/widgets/loader/show_loading_dialog.dart';
import '../../../utils/mic/payment_webview_screen.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/book_model.dart';
import '../model/reserve_book_model.dart';
import '../model/issued_book_model.dart';
import '../repo/library_repo.dart';

class LibraryController extends GetxController
    with GetTickerProviderStateMixin {
  static const String libraryShimmerKey = 'library_shimmer';
  static const String tabKey = 'tab_controller';

  TabController? tabController;
  bool isLoading = false;

  // Search functionality
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool isSearching = false;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 3, vsync: this);
    tabController?.addListener(_onTabChanged);
    searchController.addListener(_onSearchChanged);
    getAllBooksData();
  }

  @override
  void onClose() {
    tabController?.dispose();
    searchController.dispose();
    super.onClose();
  }

  void _onSearchChanged() {
    final query = searchController.text.trim();
    if (query != searchQuery) {
      searchQuery = query;
      _performSearch();
    }
  }

  void _performSearch() {
    if (searchQuery.isEmpty) {
      _loadCurrentTabData();
    } else {
      switch (tabController?.index) {
        case 0:
          searchAllBooks(searchQuery);
          break;
        case 1:
          searchReservedBooks(searchQuery);
          break;
        case 2:
          searchIssuedBooks(searchQuery);
          break;
      }
    }
  }

  void _loadCurrentTabData() {
    switch (tabController?.index) {
      case 0:
        getAllBooksData();
        break;
      case 1:
        getAllReserveBooks();
        break;
      case 2:
        getIssuedBooks();
        break;
    }
  }

  void _onTabChanged() {
    if (tabController?.indexIsChanging == false) {
      if (searchQuery.isNotEmpty) {
        searchController.clear();
        searchQuery = '';
      }

      switch (tabController?.index) {
        case 0:
          break;
        case 1:
          if (reservedBooks.isEmpty) {
            getAllReserveBooks();
          }
          break;
        case 2:
          if (issuedBooks.isEmpty) {
            getIssuedBooks();
          }
          break;
      }
    }
  }

  final LibraryRepo _libraryRepo = LibraryRepo();

  // All Books Data
  BookModel? _bookModel;
  final bookUpdateWidgetKey = "bookUpdateWidgetKey";
  BookModel? get bookModel => _bookModel;
  List<Book> get allBooks => _bookModel?.books ?? [];

  // Reserved Books Data
  ReserveBookModel? _reserveBookModel;
  final reserveBookUpdateWidgetKey = "reserveBookUpdateWidgetKey";
  ReserveBookModel? get reserveBookModel => _reserveBookModel;
  List<Datum> get reservedBooks => _reserveBookModel?.data ?? [];

  // Issued Books Data (Already issued books)
  IssuedBookModelResponse? _issuedBookModelResponse;
  final issuedBookUpdateWidgetKey = "issuedBookUpdateWidgetKey";
  IssuedBookModelResponse? get issuedBookModelResponse =>
      _issuedBookModelResponse;
  List<Allotment> get issuedBooks => _issuedBookModelResponse?.allotment ?? [];

  /// Get All Books Data
  Future getAllBooksData() async {
    try {
      isLoading = true;
      update([bookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {};

      _bookModel =
          await _libraryRepo.getAllBooks(data: data, clientId: clientId);

      isLoading = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong! Please try after some time!");
    }
  }

  /// Search All Books
  Future searchAllBooks(String query) async {
    try {
      isLoading = true;
      isSearching = true;
      update([bookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "k": query,
      };

      _bookModel =
          await _libraryRepo.searchAllBooks(data: data, clientId: clientId);

      isLoading = false;
      isSearching = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      isSearching = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong while searching books!");
    }
  }

  /// Get All Reserved Books Data
  Future getAllReserveBooks() async {
    try {
      isLoading = true;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {};

      _reserveBookModel =
          await _libraryRepo.getAllReserveBooks(data: data, clientId: clientId);

      isLoading = false;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong! Please try after some time!");
    }
  }

  /// Search Reserved Books
  Future searchReservedBooks(String query) async {
    try {
      isLoading = true;
      isSearching = true;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "k": query,
      };

      _reserveBookModel = await _libraryRepo.searchReservedBooks(
          data: data, clientId: clientId);

      isLoading = false;
      isSearching = false;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      isSearching = false;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong while searching reserved books!");
    }
  }

  /// Get Issued Books Data
  Future getIssuedBooks() async {
    try {
      isLoading = true;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {};

      _issuedBookModelResponse =
          await _libraryRepo.getIssuedBooks(data: data, clientId: clientId);

      isLoading = false;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong loading issued books!");
    }
  }

  /// Search Issued Books
  Future searchIssuedBooks(String query) async {
    try {
      isLoading = true;
      isSearching = true;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "k": query,
      };

      _issuedBookModelResponse =
          await _libraryRepo.searchIssuedBooks(data: data, clientId: clientId);

      isLoading = false;
      isSearching = false;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      isSearching = false;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong while searching issued books!");
    }
  }

  /// Clear Search
  void clearSearch() {
    searchController.clear();
    searchQuery = '';
    isSearching = false;
    _loadCurrentTabData();
  }

  /// Reserve Book Action
  Future<void> reserveBook(dynamic book) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      String? loggedInUserId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId.toString());

      if (clientId == null || loggedInUserId == null) {
        ToastServices.error("Error", "Missing user or client information.");
        return;
      }

      if (book is! Book) {
        ToastServices.error("Error", "Invalid book data.");
        return;
      }
      showLoadingDialog();
      final data = {
        "book_id": book.bookId.toString(),
        "user_id": loggedInUserId,
        "client_id": clientId,
      };
      bool response = await _libraryRepo.createBookReservation(
        data: data,
        clientId: clientId,
      );

      if (response) {
        book.isReserved = true;
        book.availableCount = (book.availableCount ?? 1) - 1;
        await refreshData();
        hideLoadingDialog();
        ToastServices.success("Success", "Book reserved successfully!");
      } else {
        ToastServices.error("Error", "Failed to reserve book.");
        hideLoadingDialog();
      }
    } catch (e, stackTrace) {
      debugPrint('ReserveBook Error: $e\n$stackTrace');
      ToastServices.error("Error", "An unexpected error occurred.");
      hideLoadingDialog();
    }
  }

  Future<void> returnBook(String? allotmentId) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (allotmentId == null || allotmentId.isEmpty) {
        debugPrint("Invalid allotmentId: $allotmentId");
        ToastServices.error("Error", "Invalid allotmentId provided.");
        return;
      }
      if (clientId == null) {
        ToastServices.error("Error", "Missing  client information.");
        return;
      }
      final String currentDate =
          DateFormat('yyyy-MM-dd').format(DateTime.now());

      showLoadingDialog();
      final data = {
        "returned_date": currentDate,
      };
      bool response = await _libraryRepo.returnBookReservation(
          data: data, clientId: clientId, allotmentId: allotmentId);

      if (response) {
        await refreshData();
        hideLoadingDialog();
        ToastServices.success("Success", "Book returned successfully!");
      } else {
        ToastServices.error("Error", "Failed to returned book.");
        hideLoadingDialog();
      }
    } catch (e, stackTrace) {
      debugPrint('ReserveBook Error: $e\n$stackTrace');
      ToastServices.error("Error", "An unexpected error occurred.");
      hideLoadingDialog();
    }
  }

  /// Return Book Action (from Issued Books tab)
  Future<void> unreserveBook(String reservationId) async {
    try {
      if (reservationId == null) {
        ToastServices.error("Error", "Invalid reservationId data.");
        return;
      }
      showLoadingDialog();
      bool response = await _libraryRepo.cancelBookReservation(
          bookId: reservationId.toString());

      if (response) {
        await refreshData();
        hideLoadingDialog();
        ToastServices.success("Success", "Book reservation cancelled!");
      } else {
        hideLoadingDialog();
        ToastServices.error("Error", "Failed to cancel reservation.");
      }
    } catch (e, stackTrace) {
      hideLoadingDialog();
      debugPrint('UnreserveBook Error: $e\n$stackTrace');
      ToastServices.error("Error", "An unexpected error occurred.");
    }
  }

Future<void> payFine(String allotmentId, String providerId, String mode) async {
  try {
    if (allotmentId.isEmpty || providerId.isEmpty || mode.isEmpty) {
      ToastServices.error(
          "Error", "Invalid allotment or providerId or mode id missing!");
      return;
    }

    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId.toString());

    final String returnUrl =
        "https://baapcompany.com/payment-return/library"
        "?clientId=${Uri.encodeComponent(clientId)}"
        "&allotmentId=${Uri.encodeComponent(allotmentId)}";

    Map<String, dynamic> data = {
      "client_id": clientId,
      "allotment_id": allotmentId,
      "provider_id": providerId,
      "payment_mode": mode,
      "return_url": returnUrl,
    };

    showLoadingDialog();

    final response = await _libraryRepo.payFineReturnBook(data: data);

    hideLoadingDialog();

    if (response != null && response['url'] != null) {
      // Use the new PaymentWebView instead of external browser
      _openPaymentWebView(response['url'], allotmentId, clientId);
      ToastServices.success("Success", "Payment initialized successfully!");
    } else {
      ToastServices.error("Error", "Failed to initialize payment.");
    }
  } catch (e, stackTrace) {
    hideLoadingDialog();
    debugPrint('payFine Error: $e\n$stackTrace');
    ToastServices.error("Error", "Failed to initialize payment.");
  }
}


void _openPaymentWebView(String paymentUrl, String allotmentId, String clientId) {
  Navigator.push(
    LocalStorageKeyStrings.appNavKey.currentContext!,
    MaterialPageRoute(
      builder: (context) => PaymentWebView(
        paymentUrl: paymentUrl,
        paymentType: PaymentType.library,
        onPaymentComplete: (bool success, Map<String, String>? params) async {
          Navigator.of(context).pop(); // Close the WebView
          
          if (success && params != null) {
            // Process the library fine payment
            await _processLibraryFinePayment(params, allotmentId);
          } else {
            ToastServices.error("Payment", "Payment was cancelled or failed");
          }
        },
      ),
    ),
  );
}
// Add this method to handle library payment processing:
Future<void> _processLibraryFinePayment(Map<String, String> params, String allotmentId) async {
  try {
    showLoadingDialog();
    
    // Extract payload parameter (main requirement for payment processing)
    final payload = params['payload'];
    
    if (payload != null && payload.isNotEmpty) {
      // Call library fine payment processing API
      bool success = await _processLibraryPayment(allotmentId, payload);
      
      hideLoadingDialog();
      
      if (success) {
        ToastServices.success("Payment", "Fine payment processed successfully!");
        await refreshData(); // Refresh the library data
      } else {
        ToastServices.error("Payment", "Failed to process fine payment");
      }
    } else {
      hideLoadingDialog();
      ToastServices.error("Payment", "Invalid payment response - missing payload");
    }
  } catch (e) {
    hideLoadingDialog();
    debugPrint('Error processing library fine payment: $e');
    ToastServices.error("Error", "An unexpected error occurred while processing payment");
  }
}
Future<bool> _processLibraryPayment(String allotmentId, String payload) async {
  try {
    final response = await NetworkService().postRequest(
      EndPoint.libraryPaymentProcessUrl, // You need to add this endpoint
      body: {
        "allotment_id": allotmentId,
        "payload": payload,
      },
    );

    dev.log("Library payment process response: $response");

    return response is Map<String, dynamic> && 
           (response['success'] == true || response['status'] == 'success');
           
  } catch (e) {
    dev.log("Library payment processing failed: $e");
    return false;
  }
}

    

  /// Refresh All Data
  Future<void> refreshData() async {
    if (searchQuery.isNotEmpty) {
      clearSearch();
      return;
    }

    await getAllBooksData();
    await getAllReserveBooks();
    await getIssuedBooks();
  }

  /// Get current tab index
  int get currentTabIndex => tabController?.index ?? 0;

  /// Calculate fine amount for overdue books
  int calculateFine(Allotment allotment) {
    if (allotment.returnDate != null && allotment.returnedDate == null) {
      final returnDate = allotment.returnDate!;
      final currentDate = DateTime.now();
      if (currentDate.isAfter(returnDate)) {
        final overdueDays = currentDate.difference(returnDate).inDays;
        return overdueDays * 10; // Assuming 10 units fine per day
      }
    }
    return allotment.fineAmount ?? 0;
  }

  /// Check if book is overdue
  bool isBookOverdue(Allotment allotment) {
    if (allotment.returnDate != null && allotment.returnedDate == null) {
      return DateTime.now().isAfter(allotment.returnDate!);
    }
    return false;
  }

  /// Get search placeholder text based on current tab
  String get searchPlaceholder {
    switch (tabController?.index) {
      case 0:
        return 'Search books by title, author, ISBN...';
      case 1:
        return 'Search reserved books...';
      case 2:
        return 'Search issued books...';
      default:
        return 'Search books...';
    }
  }
}
