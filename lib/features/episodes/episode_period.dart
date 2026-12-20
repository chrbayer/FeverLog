import '../../data/db/app_database.dart';
import '../../domain/analysis.dart';

extension EpisodePeriod on Episode {
  DateTime get startedAt => DateTime.fromMillisecondsSinceEpoch(startedAtMs);
  DateTime? get endedAt => endedAtMs == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(endedAtMs!);

  /// Up to [now] while it is still going on.
  Period period(DateTime now) => Period(startedAt, endedAt ?? now);
}
