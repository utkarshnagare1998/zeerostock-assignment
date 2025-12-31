import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/mic/download_utility.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/widgets/loader/show_loading_dialog.dart';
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
  int currentTabIndex = 0; 
  int totalItems = 0;
  final int pageSize = 10;
  int currentPage = 1;
  int lastFetchedPage = 0;
  bool isFetchingMore = false;
  List<Book> paginatedBooks = [];

  // Search functionality
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  bool isSearching = false;
  Timer? _debounceTimer;

  @override
  void onInit() {
    super.onInit();
     searchController.addListener(_onSearchChanged);
    getAllBooksData();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    tabController?.dispose();
    searchController.dispose();
    super.onClose();
  }
  
 Future<void> loadMoreBooks() async {
    if (searchQuery.isNotEmpty) {
      if ((_bookModel?.books?.length ?? 0) >= totalItems) {
        LoggerService.log("No more search data to load");
        return;
      }
      await searchAllBooks(searchQuery, isInitial: false);
    } else {
      if (paginatedBooks.length >= totalItems) {
        LoggerService.log("No more data to load");
        return;
      }
      await getAllBooksData(isInitial: false);
    }
  }

  void _onSearchChanged() {
    final query = searchController.text.trim();
    LoggerService.log('Search text changed: "$query"');
    if (query != searchQuery) {
      searchQuery = query;
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 500), () {
        LoggerService.log('Performing search for: "$searchQuery" on tab $currentTabIndex');
        _performSearch();
      });
    }
  }

  void _performSearch() {
    if (searchQuery.isEmpty) {
      _loadCurrentTabData();
    } else {
      switch (currentTabIndex) {
        case 0:
          searchAllBooks(searchQuery);
          break;
        case 1:
          searchIssuedBooks(searchQuery);
          break;
        case 2:
          searchReservedBooks(searchQuery);
          break;
      }
    }
  }
  void onTabChanged(int tabIndex) {
   currentTabIndex = tabIndex; 
  if (searchQuery.isNotEmpty) {
    searchController.clear();
    searchQuery = '';
  }

  switch (tabIndex) {
    case 0:
      getAllBooksData();     
      break;
    case 1:
     getAllIshuBooks();   
       
      break;
    case 2:
        getAllReserveBooks();   
      break;
  }
}


  void _loadCurrentTabData() {
    switch (currentTabIndex) {
      case 0:
        getAllBooksData();
        break;
      case 1:
        getAllIshuBooks();
        break;
      case 2:
        getAllReserveBooks();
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
            getAllIshuBooks();
          }
          break;
      }
    }
  }

final ILibraryRepo _libraryRepo = LibraryRepo();

  // All Books Data
  BookModel? _bookModel;
  final bookUpdateWidgetKey = "bookUpdateWidgetKey";
  BookModel? get bookModel => _bookModel;
  List<Book> get allBooks => searchQuery.isNotEmpty ? (_bookModel?.books ?? []) : paginatedBooks;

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
  List<book> get issuedBooks => _issuedBookModelResponse?.data ?? [];

  /// Get All Books Data
  Future getAllBooksData({bool isInitial = true}) async {
    try {
      if (isInitial) {
        isLoading = true;
        currentPage = 1;
        lastFetchedPage = 0;
        paginatedBooks.clear();
        isFetchingMore = false;
        update([bookUpdateWidgetKey, libraryShimmerKey]);
      } else {
        int nextPage = (paginatedBooks.length ~/ pageSize) + 1;

        if (isFetchingMore ||
            nextPage <= lastFetchedPage ||
            paginatedBooks.length >= totalItems) {
            LoggerService.log("Skipping fetch: Already loading or no new data");
          return;
        }

        currentPage = nextPage;
        isFetchingMore = true;
      }

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "page": currentPage.toString(),
        "limit": pageSize.toString(),
      };

      _bookModel =
          await _libraryRepo.getAllBooks(data: data, clientId: clientId);

      if (_bookModel != null && _bookModel!.books != null) {
        if (isInitial) {
          paginatedBooks = List.from(_bookModel!.books!);
        } else {
          paginatedBooks.addAll(_bookModel!.books!);
        }
        
        if (_bookModel!.totalBooks != null) {
          totalItems = _bookModel!.totalBooks!;
        }
        
        lastFetchedPage = currentPage;
      }

      isLoading = false;
      isFetchingMore = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      isLoading = false;
      isFetchingMore = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
      ToastServices.error(
          "Error", "Something went wrong! Please try after some time!");
    }
  }

  /// Search All Books
  Future<void> searchAllBooks(String query, {bool isInitial = true}) async {
    if (query.trim().isEmpty) {
      getAllBooksData(); 
      return;
    }

    try {
      LoggerService.log('searchAllBooks called with query: "$query", isInitial: $isInitial');
      
      if (isInitial) {
        isLoading = true;
        isSearching = true;
        currentPage = 1;
        lastFetchedPage = 0;
        _bookModel = null; 
        update([bookUpdateWidgetKey, libraryShimmerKey]);
      } else {
         int currentCount = _bookModel?.books?.length ?? 0;
         int nextSearchPage = (currentCount ~/ pageSize) + 1;
         
         if (nextSearchPage <= lastFetchedPage || currentCount >= totalItems) {
             LoggerService.log("Skipping search fetch: Already loading or no new data");
             return;
         }
         currentPage = nextSearchPage;
      }

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "page": currentPage.toString(),
        "limit": pageSize.toString(),
        "k": query,
      };

      LoggerService.log('Calling search API with data: $data, clientId: $clientId');
      BookModel? searchResult =
          await _libraryRepo.searchAllBooks(data: data, clientId: clientId);

      LoggerService.log('Search completed. Found ${searchResult?.books?.length ?? 0} books');
      
      if (isInitial) {
        _bookModel = searchResult;
        if (_bookModel?.totalBooks != null) {
           totalItems = _bookModel!.totalBooks!;
        } else {
           totalItems = _bookModel?.books?.length ?? 0;
        }
      } else {
        if (searchResult?.books != null && _bookModel?.books != null) {
          _bookModel!.books!.addAll(searchResult!.books!);
        }
      }
      
      lastFetchedPage = currentPage;
      isLoading = false;
      isSearching = false;
      update([bookUpdateWidgetKey, libraryShimmerKey]);
    } catch (e) {
      LoggerService.log('Search error: $e');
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
      Map<String, dynamic> data = {
        "type": "reserve",
        "page": 1.toString(),
        "limit": 100.toString(),
      };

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

  Future getAllIshuBooks() async {
    try {
      isLoading = true;
      update([reserveBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "type": "allotted",
         "page": 1.toString(),
        "limit": 100.toString(),
      };

      _issuedBookModelResponse =
          await _libraryRepo.getAllIshuBooks(mydata: data, clientId: clientId);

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
        "page": 1.toString(),
        "limit": 10.toString(),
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


  /// Search Issued Books
  Future searchIssuedBooks(String query) async {
    try {
      isLoading = true;
      isSearching = true;
      update([issuedBookUpdateWidgetKey, libraryShimmerKey]);

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      Map<String, dynamic> data = {
        "page": 1.toString(),
        "limit": 10.toString(),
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

      await _libraryRepo.createBookReservation(
        data: data,
        clientId: clientId,
      );

      hideLoadingDialog();
      ToastServices.success("Success", "Book reserved successfully!");
      
      _loadCurrentTabData();
    } catch (e) {
      hideLoadingDialog();
      ToastServices.error("Error", e.toString());
    }
  }

  Future<void> returnBook(String? allotmentId) async {
    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());
      if (allotmentId == null || allotmentId.isEmpty) {
        LoggerService.log("Invalid allotmentId: $allotmentId");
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
        hideLoadingDialog();
        ToastServices.success("Success", "Book returned successfully!");
      } else {
        ToastServices.error("Error", "Failed to returned book.");
        hideLoadingDialog();
      }
    } catch (e, stackTrace) {
      LoggerService.log('ReserveBook Error: $e\n$stackTrace');
      ToastServices.error("Error", "An unexpected error occurred.");
      hideLoadingDialog();
    }
  }

  Future<void> unreserveBook(String reservationId) async {
    try {
      if (reservationId == null) {
        ToastServices.error("Error", "Invalid reservation ID.");
        return;
      }

      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId.toString());

      if (clientId == null) {
        ToastServices.error("Error", "Missing client information.");
        return;
      }

      showLoadingDialog();

      final bool response = await _libraryRepo.cancelBookReservation(
        clientId: clientId,
        reservationId: reservationId.toString(),
      );

      hideLoadingDialog();

      if (response) {
        _reserveBookModel?.data
            ?.removeWhere((item) => item.reservationId.toString() == reservationId.toString());

        update([reserveBookUpdateWidgetKey, libraryShimmerKey]);

        ToastServices.success("Success", "Book reservation cancelled!");
      } else {
        ToastServices.error("Error", "Failed to cancel reservation.");
      }
    } catch (e, stackTrace) {
      hideLoadingDialog();
      LoggerService.log('UnreserveBook Error: $e\n$stackTrace');
      ToastServices.error("Error", e.toString());
    }
  }

  /// Calculate fine amount for overdue books
  int calculateFine(book allotment) {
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
  bool isBookOverdue(book allotment) {
    if (allotment.returnDate != null && allotment.returnedDate == null) {
      return DateTime.now().isAfter(allotment.returnDate!);
    }
    return false;
  }

  /// Get search placeholder text based on current tab
  String get searchPlaceholder {
    switch (tabController?.index) {
      case 0:
        return 'Search books by name ...';
      case 1:
        return 'Search reserved books...';
      case 2:
        return 'Search issued books...';
      default:
        return 'Search books...';
    }
  }

    Future<void> downloadPaymentRecipt(String paymentId,String allotmentId) async {

  if (allotmentId == null || allotmentId.toString().isEmpty) {
    ToastServices.error("Error", "Admission ID is missing. Cannot generate receipt.");
    return;
  }

    final formatter = DateFormat('dd-MM-yyyy_HHmmss');
    final formattedDate = formatter.format(DateTime.now());
    final filename = 'payment_recipt$formattedDate.pdf';
    
    final url =
        'https://${EndPoint.appBaseUrl}/auth/api/pdf-templates/generate';
     Map<String,dynamic> quaryparams = {
      'template_type':'library',  
      'client_id' :GetStorage().read(LocalStorageKeyStrings.clientId),
      'admission_id': allotmentId,
      'payment_id': paymentId,
      'type':'library'
    };
    await DownloadUtility.downloadFile(
      url: url, 
      filename: filename,
      queryParams: quaryparams,
    );
  }

}
