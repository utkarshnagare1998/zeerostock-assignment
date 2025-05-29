import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:office_book_app/utils/constants/local_storage_key_strings.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/book_model.dart';
import '../model/reserve_book_model.dart';
import '../model/issued_book_model.dart';
import '../repo/library_repo.dart';

class LibraryController extends GetxController with GetTickerProviderStateMixin {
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
    // Main tabs: All Books, Reserved Books, Issued Books (no nested tabs)
    tabController = TabController(length: 3, vsync: this);
    
    // Listen to tab changes to load data accordingly
    tabController?.addListener(_onTabChanged);
    
    // Listen to search changes
    searchController.addListener(_onSearchChanged);
    
    // Load initial data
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
      // Clear search and load normal data
      _loadCurrentTabData();
    } else {
      // Perform search based on current tab
      switch (tabController?.index) {
        case 0:
          // Search in All Books
          searchAllBooks(searchQuery);
          break;
        case 1:
          // Search in Reserved Books
          searchReservedBooks(searchQuery);
          break;
        case 2:
          // Search in Issued Books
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
      // Clear search when switching tabs
      if (searchQuery.isNotEmpty) {
        searchController.clear();
        searchQuery = '';
      }
      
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
          // Issued Books tab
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
  IssuedBookModelResponse? get issuedBookModelResponse => _issuedBookModelResponse;
  List<Allotment> get issuedBooks => _issuedBookModelResponse?.allotment ?? [];

  /// Get All Books Data
  Future getAllBooksData() async {
    try {
      isLoading = true;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
      
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {};

      _bookModel = await _libraryRepo.getAllBooks(data: data, clientId: clientId);
      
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

      _bookModel = await _libraryRepo.searchAllBooks(data: data, clientId: clientId);
      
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

      _reserveBookModel = await _libraryRepo.getAllReserveBooks(data: data, clientId: clientId);
      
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

      _reserveBookModel = await _libraryRepo.searchReservedBooks(data: data, clientId: clientId);
      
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

      _issuedBookModelResponse = await _libraryRepo.getIssuedBooks(data: data, clientId: clientId);
      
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

      _issuedBookModelResponse = await _libraryRepo.searchIssuedBooks(data: data, clientId: clientId);
      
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

  /// Return Book Action (from Issued Books tab)
  Future<void> returnBook(Allotment allotment) async {
    try {
      // TODO: Implement return book API call
      ToastServices.success("Success", "Book returned successfully!");
      
      // Refresh data
      await getIssuedBooks();
    } catch (e) {
      ToastServices.error("Error", "Failed to return book!");
    }
  }

  /// Refresh All Data
  Future<void> refreshData() async {
    // Clear search when refreshing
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