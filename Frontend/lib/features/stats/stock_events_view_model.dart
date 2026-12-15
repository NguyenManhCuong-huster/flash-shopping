import '../../core/base_view_model.dart';
import '../notifications/misc.dart';
import 'insight_service.dart';

/// ViewModel cho trang lịch sử biến động kho (NFR08).
/// Quản lý phân trang, lọc theo loại sự kiện và trạng thái tải/lỗi.
class StockEventsViewModel extends BaseViewModel {
  StockEventsViewModel(this._insightService);
  final InsightService _insightService;

  final List<StockEvent> _events = [];
  int _page = 0;
  bool _hasMore = true;
  DateTime? _from;
  DateTime? _to;
  String? _type;

  /// Danh sách sự kiện đã tải.
  List<StockEvent> get events => _events;

  /// Có trang tiếp theo hay không.
  bool get hasMore => _hasMore;

  /// Loại sự kiện đang lọc (null = tất cả).
  String? get type => _type;

  /// Tải lại từ trang đầu, tuỳ chọn lọc theo loại sự kiện.
  Future<void> load({
    required DateTime from,
    required DateTime to,
    String? type,
  }) async {
    _from = from;
    _to = to;
    _type = type;
    _page = 0;
    _hasMore = true;
    _events.clear();
    await _loadMore(from, to);
  }

  /// Tải thêm trang tiếp theo (dùng khi cuộn gần hết danh sách).
  Future<void> loadMore({required DateTime from, required DateTime to}) async {
    if (loading || !_hasMore) return;
    await _loadMore(_from!, _to!);
  }

  /// Thay đổi bộ lọc loại sự kiện và báo UI rebuild ngay lập tức.
  Future<void> setType(String? type) async {
    _type = type;
    notifyListeners();
    if (_from != null && _to != null) {
      await load(from: _from!, to: _to!, type: _type);
    }
  }

  Future<void> _loadMore(DateTime from, DateTime to) async {
    await runLoad(() async {
      final r = await _insightService.events(
        from,
        to,
        type: _type,
        page: _page + 1,
      );
      _page = r.page;
      _hasMore = r.hasMore;
      _events.addAll(r.items);
    });
  }
}
