import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import '../../../core/annotations/debug_properties.dart';
import '../../../core/annotations/ephermal.dart';
import '../../../core/annotations/widget_description.dart';

typedef FetchDataCallback = Future<void> Function(int page, int pageSize);
typedef ScrollMaxExtent = int;
typedef AddAutomaticKeepAlive = bool;
typedef AddRepaintBoundary = bool;
typedef PreCacheExtentHeight = double;
typedef ShimmerWhilePaginationInProcess = Widget;

@WidgetDescription(
  usage: '''
    A reusable pagination widget that handles loading data in chunks as the user scrolls.
    Automatically manages scroll state and loading indicators while fetching new data.
  ''',
  uniqueKey: 'pagination_list_widget',
  figmaUrl: "https://www.figma.com/design/Zt2W3hj6beUfHDFKTJmFbe/Candidate-Revamp?node-id=4624-18255&t=05BFa42xCZ1gLxj0-0"
)
class PaginationWidget extends StatefulWidget {
  final int totalRecords;
  final int itemCount;
  final FetchDataCallback fetchData;
  final Widget Function(BuildContext, int) itemBuilder;
  final Widget Function(BuildContext, int)? separatorBuilder;
  final Widget noResultFound;
  final int pageSize;
  final ScrollMaxExtent maxExtent;
  final AddAutomaticKeepAlive addAutomaticKeepAlives;
  final PreCacheExtentHeight? cacheExtent;
  final AddRepaintBoundary addRepaintBoundary;
  final ShimmerWhilePaginationInProcess shimmer;
  final bool shrinkWrap;

  const PaginationWidget({
    super.key,
    required this.totalRecords,
    required this.fetchData,
    required this.itemBuilder,
    required this.itemCount,
    required this.noResultFound,
    required this.shimmer,
    this.shrinkWrap = true,
    this.maxExtent = 500,
    this.separatorBuilder,
    this.pageSize = 10,
    this.addAutomaticKeepAlives = true,
    this.addRepaintBoundary = true,
    this.cacheExtent,
  });

  @override
  State<PaginationWidget> createState() => _PaginationWidgetState();

  @DebugProperties(
    purpose:
        'Provides debugging information for pagination configuration and state',
    trackedProperties: [
      'totalRecords - Total number of records available',
      'itemCount - Current number of loaded items',
      'pageSize - Number of items per page',
      'maxExtent - Scroll threshold for loading more items',
      'cacheExtent - Extent of item caching',
      'shrinkWrap - ListView shrink wrap status',
      'addAutomaticKeepAlives - Keep alive status',
      'addRepaintBoundary - Repaint boundary status',
      'separatorBuilder - Custom separator presence'
    ],
    notes:
        'These properties are crucial for understanding pagination behavior and performance optimization',
  )
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('totalRecords', totalRecords));
    properties.add(IntProperty('itemCount', itemCount));
    properties.add(IntProperty('pageSize', pageSize));
    properties.add(IntProperty('maxExtent', maxExtent));
    properties.add(DoubleProperty('cacheExtent', cacheExtent));
    properties.add(FlagProperty('shrinkWrap',
        value: shrinkWrap,
        ifTrue: 'shrinkWrap: enabled',
        ifFalse: 'shrinkWrap: disabled'));
    properties.add(FlagProperty('addAutomaticKeepAlives: ',
        value: addAutomaticKeepAlives,
        ifTrue: 'addAutomaticKeepAlives: enabled',
        ifFalse: 'addAutomaticKeepAlives: disabled'));
    properties.add(FlagProperty('addRepaintBoundary',
        value: addRepaintBoundary,
        ifTrue: 'addRepaintBoundary: enabled',
        ifFalse: 'addRepaintBoundary: disabled'));
    properties.add(ObjectFlagProperty<Widget Function(BuildContext, int)?>.has(
        'separatorBuilder', separatorBuilder));
  }
}

@Ephemeral('Handles scroll state and pagination loading logic')
class _PaginationWidgetState extends State<PaginationWidget> {
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = false;
  late PreCacheExtentHeight _cacheExtent;
  @override
  void didChangeDependencies() {
    _cacheExtent =
        widget.cacheExtent ?? MediaQuery.sizeOf(context).height * 0.75;
    final storedScrollOffset =
        PageStorage.of(context).readState(context) as double?;
    if (storedScrollOffset != null) {
      _scrollController.jumpTo(storedScrollOffset);
    }
    super.didChangeDependencies();
  }

  @override
  void initState() {
    super.initState();
    _setupScrollListener();
  }

  void _setupScrollListener() {
    if (_scrollController.hasClients) {
      PageStorage.of(context)
          .writeState(context, _scrollController.position.pixels);
    }
    _scrollController
        .addListener(() => _shouldFetchNextPage ? _fetchNextPage() : null);
  }

  bool get _shouldFetchNextPage =>
      _scrollController.position.extentAfter < widget.maxExtent &&
      widget.itemCount < widget.totalRecords &&
      !_isLoading;

  Future<void> _fetchNextPage() async {
    setState(() => _isLoading = true);
    try {
      final currentPage = (widget.itemCount ~/ widget.pageSize) + 1;
      await widget.fetchData(currentPage, widget.pageSize);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemCount < 1) return Center(child: widget.noResultFound);
    int itemCount = _isLoading ? widget.itemCount + 1 : widget.itemCount;
    return ListView.separated(
      shrinkWrap: widget.shrinkWrap,
      cacheExtent: _cacheExtent,
      addAutomaticKeepAlives: widget.addAutomaticKeepAlives,
      addRepaintBoundaries: widget.addRepaintBoundary,
      controller: _scrollController,
      itemCount: itemCount,
      separatorBuilder: widget.separatorBuilder ?? (_, __) => 10.toHeight(),
      itemBuilder: (context, index) {
        if (_isLoading && index == itemCount - 1) return widget.shimmer;
        return widget.itemBuilder(context, index);
      },
    );
  }
}
