import 'json.dart';

/// STF-14: the packages a client may move to.
class PackageOptions {
  const PackageOptions({
    this.packages = const [],
    this.currentId,
    this.changesLeft,
    this.downgrade = true,
  });

  final List<PackageOption> packages;
  final int? currentId;

  /// Changes left this month; null = no limit.
  final int? changesLeft;
  final bool downgrade;

  factory PackageOptions.fromJson(Object? raw) {
    final m = asMap(raw);
    return PackageOptions(
      packages: [
        for (final p in asList(m['packages'])) PackageOption.fromJson(p),
      ],
      currentId: toNum(m['current_id'])?.toInt(),
      changesLeft: toNum(m['changes_left'])?.toInt(),
      downgrade: m['downgrade'] != false,
    );
  }
}

class PackageOption {
  const PackageOption({required this.id, required this.name, this.price});

  final int id;
  final String name;
  final num? price;

  factory PackageOption.fromJson(Object? raw) {
    final m = asMap(raw);
    return PackageOption(
      id: toNum(m['id'])?.toInt() ?? 0,
      name: pickString(m, const ['name']) ?? '—',
      price: toNum(m['price']),
    );
  }
}

/// What a package change costs today, as the ERP counts it.
class PackageQuote {
  const PackageQuote({
    required this.upgrade,
    this.amount,
    this.remainingDays,
    this.share,
  });

  final bool upgrade;
  final num? amount;
  final int? remainingDays;

  /// A reseller's wallet share.
  final num? share;

  static PackageQuote? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final m = asMap(raw);
    return PackageQuote(
      upgrade: m['kind'] == 'upgrade',
      amount: toNum(m['amount']),
      remainingDays: toNum(m['remaining_days'])?.toInt(),
      share: toNum(m['share']),
    );
  }
}

class ClientHistoryPage {
  const ClientHistoryPage({this.tabs = const [], this.lines = const []});

  final List<String> tabs;
  final List<HistoryLine> lines;

  factory ClientHistoryPage.fromJson(Object? raw) {
    final m = asMap(raw);
    return ClientHistoryPage(
      tabs: [for (final t in asList(m['tabs'])) t.toString()],
      lines: [for (final x in asList(m['lines'])) HistoryLine.fromJson(x)],
    );
  }
}

class HistoryLine {
  const HistoryLine({
    this.date,
    this.title,
    this.detail,
    this.by,
    this.amount,
    this.status,
  });

  final String? date;
  final String? title;
  final String? detail;
  final String? by;

  /// Signed: money in is plus, a bill is minus.
  final num? amount;
  final String? status;

  factory HistoryLine.fromJson(Object? raw) {
    final m = asMap(raw);
    return HistoryLine(
      date: pickString(m, const ['date']),
      title: pickString(m, const ['title']),
      detail: pickString(m, const ['detail']),
      by: pickString(m, const ['by']),
      amount: toNum(m['amount']),
      status: pickString(m, const ['status']),
    );
  }

  /// `30-12-2026`, with the time when the ERP sent one.
  String get when {
    final at = DateTime.tryParse(date ?? '');
    if (at == null) return date ?? '';
    final d = date!.contains('T') ? at.toLocal() : at;
    String two(int n) => n.toString().padLeft(2, '0');
    final day = '${two(d.day)}-${two(d.month)}-${d.year}';
    return date!.contains('T') ? '$day ${two(d.hour)}:${two(d.minute)}' : day;
  }
}
