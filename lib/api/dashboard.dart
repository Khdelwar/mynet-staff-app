import 'json.dart';
import 'work.dart';

/// One solid card of the web dashboard (`cards`, STF-15).
class DashCard {
  const DashCard({
    required this.key,
    required this.label,
    this.value,
    this.money = false,
    this.note,
    this.progress,
    this.admin,
    this.reseller,
  });

  final String key;
  final String label;
  final num? value;
  final bool money;
  final String? note;

  /// Percent, only on the month's collection.
  final num? progress;
  final num? admin;
  final num? reseller;

  factory DashCard.fromJson(Object? raw) {
    final m = asMap(raw);
    final split = asMap(m['split']);
    return DashCard(
      key: pickString(m, const ['key']) ?? '',
      label: pickString(m, const ['label']) ?? '',
      value: toNum(m['value']),
      money: m['money'] == true,
      note: pickString(m, const ['note']),
      progress: toNum(m['progress']),
      admin: toNum(split['admin']),
      reseller: toNum(split['reseller']),
    );
  }
}

/// Three lines, one number per day; a day not reached yet is null.
class TrendLines {
  const TrendLines(this.collection, this.income, this.last);
  final List<num?> collection;
  final List<num?> income;
  final List<num?> last;

  factory TrendLines.fromJson(Object? raw) {
    final m = asMap(raw);
    List<num?> line(String key) => [for (final v in asList(m[key])) toNum(v)];
    return TrendLines(line('collection'), line('income'), line('last'));
  }
}

class DashTrend {
  const DashTrend({required this.daily, required this.total});
  final TrendLines daily;
  final TrendLines total;
}

class DashStatus {
  const DashStatus(this.key, this.label, this.count);
  final String key;
  final String label;
  final int count;
}

class DashAttention {
  const DashAttention(this.key, this.label, this.count, this.rows);
  final String key;
  final String label;
  final int count;
  final List<(String, String)> rows;
}

/// `GET /dashboard`. An ERP before STF-15 sends only [kpis].
class DashboardView {
  const DashboardView({
    this.kpis = const [],
    this.cards = const [],
    this.trend,
    this.statuses,
    this.attention,
  });

  final List<Kpi> kpis;
  final List<DashCard> cards;
  final DashTrend? trend;
  final List<DashStatus>? statuses;
  final List<DashAttention>? attention;

  factory DashboardView.fromJson(Object? raw) {
    final m = asMap(raw);
    final trend = m['trend'] is Map ? asMap(m['trend']) : null;
    return DashboardView(
      kpis: [for (final k in asList(m['kpis'])) Kpi.fromJson(k)],
      cards: [for (final c in asList(m['cards'])) DashCard.fromJson(c)],
      trend: trend == null
          ? null
          : DashTrend(
              daily: TrendLines.fromJson(trend['daily']),
              total: TrendLines.fromJson(trend['total']),
            ),
      statuses: m['statuses'] is! List
          ? null
          : [
              for (final s in asList(m['statuses']).map(asMap))
                DashStatus(
                  pickString(s, const ['key']) ?? '',
                  pickString(s, const ['label']) ?? '',
                  toNum(s['count'])?.toInt() ?? 0,
                ),
            ],
      attention: m['attention'] is! List
          ? null
          : [
              for (final g in asList(m['attention']).map(asMap))
                DashAttention(
                  pickString(g, const ['key']) ?? '',
                  pickString(g, const ['label']) ?? '',
                  toNum(g['count'])?.toInt() ?? 0,
                  [
                    for (final r in asList(g['rows']).map(asMap))
                      (
                        pickString(r, const ['label']) ?? '',
                        pickString(r, const ['detail']) ?? '',
                      ),
                  ],
                ),
            ],
    );
  }
}

/// `GET /pending`: the web header's bell.
class PendingWork {
  const PendingWork({this.total = 0, this.items = const []});
  final int total;
  final List<({String key, String label, int count})> items;

  int count(Iterable<String> keys) => [
    for (final i in items)
      if (keys.contains(i.key)) i.count,
  ].fold(0, (a, b) => a + b);

  factory PendingWork.fromJson(Object? raw) {
    final m = asMap(raw);
    return PendingWork(
      total: toNum(m['total'])?.toInt() ?? 0,
      items: [
        for (final i in asList(m['items']).map(asMap))
          (
            key: pickString(i, const ['key']) ?? '',
            label: pickString(i, const ['label']) ?? '',
            count: toNum(i['count'])?.toInt() ?? 0,
          ),
      ],
    );
  }
}
