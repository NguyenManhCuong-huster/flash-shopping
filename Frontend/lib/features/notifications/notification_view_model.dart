import '../stats/insight_service.dart';
import 'misc.dart';
import '../../core/base_view_model.dart';

class NotificationsViewModel extends BaseViewModel {
  NotificationsViewModel(this._insight);
  final InsightService _insight;

  List<AppNotification> notifications = [];
  int _page = 1;
  bool hasMore = false;

  Future<void> _fetchData() async {
    _page = 1;
    final r = await _insight.notifications();
    notifications = r.notifications;
    hasMore = r.hasMore;
  }

  Future<void> load() => runLoad(_fetchData);

  Future<void> refresh() async {
    try {
      await _fetchData();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadMore() async {
    if (!hasMore || loading) return;
    final r = await _insight.notifications(page: ++_page);
    notifications = [...notifications, ...r.notifications];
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
