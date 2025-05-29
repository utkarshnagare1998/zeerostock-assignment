import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/book_model.dart';
import '../model/reserve_book_model.dart';
import '../model/issue_book_model.dart';
import '../model/issued_book_model.dart';
import '../repo/library_repo.dart';

class LibraryController extends GetxController with GetTickerProviderStateMixin {
  static const String libraryShimmerKey = 'library_shimmer';
  static const String tabKey = 'tab_controller';
  static const String issueTabKey = 'issue_tab_controller';

  TabController? tabController;
  TabController? issueTabController;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    // Main tabs: All Books, Reserved Books, Issue Books
    tabController = TabController(length: 3, vsync: this);
    // Issue sub-tabs: Issue, Issued
    issueTabController = TabController(length: 2, vsync: this);
    
    // Listen to tab changes to load data accordingly
    tabController?.addListener(_onTabChanged);
    issueTabController?.addListener(_onIssueTabChanged);
    
    // Load initial data
    getAllBooksData();
  }

  @override
  void onClose() {
    tabController?.dispose();
    issueTabController?.dispose();
    super.onClose();
  }

  void _onTabChanged() {
    if (tabController?.indexIsChanging == false) {
      switch (tabController?.index) {
        case 0:
          // All Books tab - data already loaded
          break;
        case 1:
          // Reserved Books tab
          if (reservedBooks.isEmpty) {
            getAllReserveBooks();
          }
          break;
        case 2:
          // Issue Books tab
          // Load issue/issued books data when tab is selected
          _loadIssueTabData();
          break;
      }
    }
  }

  void _onIssueTabChanged() {
    if (issueTabController?.indexIsChanging == false) {
      _loadIssueTabData();
    }
  }

  void _loadIssueTabData() {
    // Load data based on current issue sub-tab
    switch (issueTabController?.index) {
      case 0:
        // Issue tab - load books available for issuing
        if (issueBooks.isEmpty) {
          getIssueBooks();
        }
        break;
      case 1:
        // Issued tab - load issued books
        if (issuedBooks.isEmpty) {
          getIssuedBooks();
        }
        break;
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

  // Issue Books Data (Books available for issuing)
  IssueBookModel? _issueBookModel;
  final issueBookUpdateWidgetKey = "issueBookUpdateWidgetKey";
  IssueBookModel? get issueBookModel => _issueBookModel;
  List<IssueBook> get issueBooks => _issueBookModel?.data ?? [];

  // Issued Books Data (Already issued books)
  IssuedBookModelResponse? _issuedBookModelResponse;
  final issuedBookUpdateWidgetKey = "issuedBookUpdateWidgetKey";
  IssuedBookModelResponse? get issuedBookModelResponse => _issuedBookModelResponse;
  List<Allotment> get issuedBooks => _issuedBookModelResponse?.allotment ?? [];

  /// Get All Books Data
  Future getAllBooksData() async {
    try {
      isLoading = true;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
      
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};

      _bookModel = await _libraryRepo.getAllBooks(data: data,clientId:clientId );
      
      isLoading = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong! Please try after some time!");
    }
  }

  /// Get All Reserved Books Data
  Future getAllReserveBooks() async {
    try {
      isLoading = true;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};

      _reserveBookModel = await _libraryRepo.getAllReserveBooks(data: data,clientId: clientId);
      
      isLoading = false;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong! Please try after some time!");
    }
  }

  /// Get Issue Books Data (Books available for issuing)
  Future getIssueBooks() async {
    try {
      isLoading = true;
      update([issueBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};

      _issueBookModel = await _libraryRepo.getIssueBooks(data: data,clientId: clientId);
      
      isLoading = false;
      update([issueBookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      update([issueBookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong loading issue books!");
    }
  }

  /// Get Issued Books Data
  Future getIssuedBooks() async {
    try {
      isLoading = true;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {"client_id": clientId};

      _issuedBookModelResponse = await _libraryRepo.getIssuedBooks(data: data,clientId: clientId);
      
      isLoading = false;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong loading issued books!");
    }
  }

  /// Reserve Book Action
  Future<void> reserveBook(dynamic book) async {
    try {
      // TODO: Implement reserve book API call
      ToastServices.success("Success", "Book reserved successfully!");
      
      // Update local state
      if (book is Book) {
        book.isReserved = true;
        book.availableCount = (book.availableCount ?? 0) - 1;
      }
      
      // Refresh data
      await refreshData();
    } catch (e) {
      ToastServices.error("Error", "Failed to reserve book!");
    }
  }

  /// Unreserve Book Action
  Future<void> unreserveBook(dynamic book) async {
    try {
      // TODO: Implement unreserve book API call
      ToastServices.success("Success", "Book reservation cancelled!");
      
      // Update local state
      if (book is Book) {
        book.isReserved = false;
        book.availableCount = (book.availableCount ?? 0) + 1;
      }
      
      // Refresh data
      await refreshData();
    } catch (e) {
      ToastServices.error("Error", "Failed to cancel reservation!");
    }
  }

  /// Issue Book Action (from Issue tab)
  Future<void> issueBookFromReservation(IssueBook issueBook) async {
    try {
      // TODO: Implement issue book API call
      ToastServices.success("Success", "Book issued successfully!");
      
      // Refresh data to update both tabs
      await getIssueBooks();
      await getIssuedBooks();
    } catch (e) {
      ToastServices.error("Error", "Failed to issue book!");
    }
  }

  /// Return Book Action (from Issued tab)
  Future<void> returnBook(Allotment allotment) async {
    try {
      // TODO: Implement return book API call
      ToastServices.success("Success", "Book returned successfully!");
      
      // Refresh data to update both tabs
      await getIssueBooks();
      await getIssuedBooks();
    } catch (e) {
      ToastServices.error("Error", "Failed to return book!");
    }
  }

  /// Refresh All Data
  Future<void> refreshData() async {
    await getAllBooksData();
    await getAllReserveBooks();
    await getIssueBooks();
    await getIssuedBooks();
  }

  /// Get current tab index
  int get currentTabIndex => tabController?.index ?? 0;
  int get currentIssueTabIndex => issueTabController?.index ?? 0;

  /// Check if book is available for issue
  bool isBookAvailableForIssue(IssueBook issueBook) {
    return issueBook.isAllocated != true && issueBook.isDeleted != true;
  }

  /// Calculate fine amount for overdue books
  int calculateFine(Allotment allotment) {
    if (allotment.returnDate != null && allotment.returnedDate == null) {
      final returnDate = allotment.returnDate!;
      final currentDate = DateTime.now();
      if (currentDate.isAfter(returnDate)) {
        // Book is overdue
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
}