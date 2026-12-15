import '../stats/insight_service.dart';
import 'misc.dart';
import '../../core/base_view_model.dart';


class NotificationsViewModel extends BaseViewModel {
  NotificationsViewModel(this._insight);
  final InsightService _insight;

  List<AppNotification> items = [];
  int _page = 1;
  bool hasMore = false;

  Future<void> load() => runLoad(() async {
        _page = 1;
        final r = await _insight.notifications();
        items = r.items;
        hasMore = r.hasMore;
      });

  Future<void> loadMore() async {
    if (!hasMore || loading) return;
    final r = await _insight.notifications(page: ++_page);
    items = [...items, ...r.items];
    hasMore = r.hasMore;
    notifyListeners();
  }

  Future<void> markRead(AppNotification n) => runSave(() async {
        await _insight.markRead(n);
        await load();
      });

  Future<void> markAllRead() => runSave(() async {
        await _insight.markAllRead();
        await load();
      });

  Future<void> open(AppNotification n) => runSave(() async {
        await _insight.markRead(n);
        await load();
      });
}