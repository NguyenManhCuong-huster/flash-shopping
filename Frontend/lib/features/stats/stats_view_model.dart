import '../../core/base_view_model.dart';
import '../../core/utils/format.dart';
import '../notifications/misc.dart';
import 'insight_service.dart';

class StatsViewModel extends BaseViewModel {
  StatsViewModel(this._insightService) {setSelectedRange(7);}
  final InsightService _insightService;
  int? selectedRange = 30;
  late DateTime from;
  late DateTime to;
  StatsReport? report;

  Future<void> load() =>
      runLoad(() async {
        final r = await _insightService.stats(from, to);
        report = r;
      });
  void setSelectedRange(int range) {
    selectedRange = range;
    final today = FormatUtils.dateOnly(DateTime.now());
    from = today.subtract(Duration(days: range - 1));
    to = today;
    load();
  }

  void setRange(DateTime f, DateTime t) {
    selectedRange = null;
    from = FormatUtils.dateOnly(f);
    to = FormatUtils.dateOnly(t);
    load();
  }
}