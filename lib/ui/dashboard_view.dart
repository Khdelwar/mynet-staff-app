import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../api/dashboard.dart';
import '../l10n/app_localizations.dart';
import '../state/providers.dart';
import 'common.dart';
import 'kpi_card.dart';
import 'theme.dart';

final dashboardProvider = FutureProvider.autoDispose<DashboardView>((ref) {
  final lang = ref.watch(localeProvider).languageCode;
  return ref.watch(apiProvider).dashboard(lang: lang);
}, retry: (_, _) => null);

final _whole = NumberFormat('#,##0', 'en');

String _money(num? v) =>
    v == null ? '—' : '${v < 0 ? '-' : ''}৳ ${_whole.format(v.abs())}';

/// The web dashboard, in its order: the solid cards, this month's chart,
/// what needs a look, clients by status, then every figure. Every number and
/// label is the ERP's; a block this login may not see does not arrive.
class DashboardPanels extends ConsumerWidget {
  const DashboardPanels({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final load = ref.watch(dashboardProvider);
    final view = load.value;
    if (view == null) {
      return load.hasError
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MessageBanner(
                  errorText(l, load.error!, l.errGeneric),
                  tone: BannerTone.error,
                ),
                OutlinedButton(
                  onPressed: () => ref.invalidate(dashboardProvider),
                  child: Text(l.retry),
                ),
              ],
            )
          : const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            );
    }
    final statuses = view.statuses;
    final attention = view.attention;
    final empty =
        view.kpis.isEmpty &&
        view.cards.isEmpty &&
        view.trend == null &&
        statuses == null &&
        attention == null;
    return Column(
      key: const ValueKey('dashboard'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (empty) MessageBanner(l.workNoDashboard),
        if (view.cards.isNotEmpty) _Cards(cards: view.cards),
        if (view.trend != null) MonthChart(trend: view.trend!),
        if (attention != null) _Attention(groups: attention),
        if (statuses != null && statuses.any((s) => s.count > 0))
          StatusDonut(statuses: statuses),
        if (view.kpis.isNotEmpty) KpiPanel(kpis: view.kpis),
      ],
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({required this.cards});
  final List<DashCard> cards;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      children: [
        for (var i = 0; i < cards.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _SolidCard(card: cards[i])),
                  const SizedBox(width: 8),
                  Expanded(
                    child: i + 1 < cards.length
                        ? _SolidCard(card: cards[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _SolidCard extends StatelessWidget {
  const _SolidCard({required this.card});
  final DashCard card;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final (color, icon) = switch (card.key) {
      'due' => (const Color(0xFFB45309), Icons.warning_amber_rounded),
      'active' || 'online' => (const Color(0xFF1D4ED8), Icons.people_outline),
      'office-cash' => (const Color(0xFF6D28D9), Icons.inbox_outlined),
      _ => (ErpColors.accent700, Icons.payments_outlined),
    };
    String show(num? v) =>
        card.money ? _money(v) : (v == null ? '—' : _whole.format(v));
    final small = text.bodySmall?.copyWith(color: Colors.white, height: 1.4);
    final progress = card.progress;
    return Container(
      key: ValueKey('card-${card.key}'),
      constraints: const BoxConstraints(minHeight: 128),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  card.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge?.copyWith(color: Colors.white),
                ),
              ),
              Icon(icon, size: 18, color: Colors.white),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              show(card.value),
              style: text.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (progress / 100).clamp(0, 1).toDouble(),
                minHeight: 6,
                color: Colors.white,
                backgroundColor: Colors.white30,
              ),
            ),
          ],
          if (card.note != null) ...[
            const SizedBox(height: 4),
            Text(card.note!, style: small),
          ],
          if (card.admin != null || card.reseller != null) ...[
            const Spacer(),
            const SizedBox(height: 8),
            const Divider(color: Colors.white24),
            const SizedBox(height: 6),
            Text('${l.dashAdmin} ${show(card.admin)}', style: small),
            Text('${l.dashReseller} ${show(card.reseller)}', style: small),
          ],
        ],
      ),
    );
  }
}

class _Attention extends StatelessWidget {
  const _Attention({required this.groups});
  final List<DashAttention> groups;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final shown = [
      for (final g in groups)
        if (g.count > 0) g,
    ];
    return SectionCard(
      key: const ValueKey('attention'),
      title: l.dashAttention,
      icon: Icons.warning_amber_rounded,
      children: [
        if (shown.isEmpty)
          Text(
            l.dashAllClear,
            style: text.bodyMedium?.copyWith(color: ErpColors.slate500),
          ),
        for (final (i, g) in shown.indexed) ...[
          if (i > 0) const Divider(height: 20),
          Row(
            children: [
              Expanded(child: Text(g.label, style: text.titleSmall)),
              CountPillSoft(g.count),
            ],
          ),
          for (final (label, detail) in g.rows)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(detail, style: text.bodySmall),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class CountPillSoft extends StatelessWidget {
  const CountPillSoft(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) =>
      StatusBadge('$count', tone: BadgeTone.danger);
}

// --- This month --------------------------------------------------------

/// The web chart's colours. Income is dashed as well, so the lines can be
/// told apart without colour.
const _collectionColor = ErpColors.accent600;
const _incomeColor = Color(0xFF7C3AED);
const _lastColor = ErpColors.slate400;

/// Collection, income and last month's collection by day, one taka axis.
/// Touch a day to read its numbers.
class MonthChart extends StatefulWidget {
  const MonthChart({super.key, required this.trend});
  final DashTrend trend;

  @override
  State<MonthChart> createState() => _MonthChartState();
}

class _MonthChartState extends State<MonthChart> {
  bool _daily = false;
  int? _day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lines = _daily ? widget.trend.daily : widget.trend.total;
    final days = [
      lines.collection.length,
      lines.income.length,
      lines.last.length,
    ].reduce(math.max);
    final series = [
      (l.dashCollection, _collectionColor, lines.collection),
      (l.dashIncome, _incomeColor, lines.income),
      (l.dashLastMonth, _lastColor, lines.last),
    ];
    final day = _day;
    num? at(List<num?> line, int i) => i < line.length ? line[i] : null;

    return SectionCard(
      key: const ValueKey('month-chart'),
      title: l.dashThisMonth,
      subtitle: l.dashThisMonthHint,
      icon: Icons.bar_chart_outlined,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final (name, color, _) in series)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 14, height: 2, color: color),
                  const SizedBox(width: 6),
                  Text(
                    name,
                    style: text.bodySmall?.copyWith(color: ErpColors.slate600),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentTabs<bool>(
            tabs: [(false, l.dashTotal, null), (true, l.dashDaily, null)],
            selected: _daily,
            light: true,
            keyPrefix: 'chart',
            onSelected: (v) => setState(() => _daily = v),
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, box) {
            void touch(Offset p) {
              if (days < 2) return;
              final plot = box.maxWidth - _TrendPainter.left - 6;
              final i = ((p.dx - _TrendPainter.left) / plot * (days - 1))
                  .round()
                  .clamp(0, days - 1);
              if (i != _day) setState(() => _day = i);
            }

            return GestureDetector(
              onTapDown: (d) => touch(d.localPosition),
              onHorizontalDragUpdate: (d) => touch(d.localPosition),
              child: SizedBox(
                height: 200,
                width: box.maxWidth,
                child: CustomPaint(
                  painter: _TrendPainter(
                    lines: [for (final s in series) (s.$2, s.$3)],
                    days: days,
                    day: day,
                    label: text.bodySmall!.copyWith(
                      fontSize: 11,
                      color: ErpColors.slate500,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (day != null) ...[
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('chart-day'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ErpColors.slate50,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: ErpColors.slate200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.dashDay(day + 1), style: text.titleSmall),
                for (final (name, color, line) in series)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Container(width: 10, height: 2, color: color),
                        const SizedBox(width: 6),
                        Expanded(child: Text(name, style: text.bodySmall)),
                        Text(_money(at(line, day)), style: text.titleSmall),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

String _axis(double v) {
  String trim(double n) =>
      n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(1);
  if (v >= 1e6) return '${trim(v / 1e6)}M';
  if (v >= 1000) return '${trim(v / 1000)}K';
  return trim(v);
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.lines,
    required this.days,
    required this.day,
    required this.label,
  });

  final List<(Color, List<num?>)> lines;
  final int days;
  final int? day;
  final TextStyle label;

  static const left = 38.0;

  @override
  void paint(Canvas canvas, Size size) {
    final top = 8.0;
    final bottom = size.height - 20;
    final right = size.width - 6;
    var biggest = 0.0;
    var least = 0.0;
    for (final (_, line) in lines) {
      for (final v in line.whereType<num>()) {
        biggest = math.max(biggest, v.toDouble());
        least = math.min(least, v.toDouble());
      }
    }
    // Round steps: 1, 2, 2.5 or 5 times a power of ten.
    final raw = math.max(biggest - least, 4) / 4;
    final power = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final step = [1, 2, 2.5, 5, 10].firstWhere((m) => m * power >= raw) * power;
    final low = (least / step).floor() * step;
    final high = math.max((biggest / step).ceil() * step, low + step);
    double x(int i) => left + (right - left) * i / math.max(days - 1, 1);
    double y(num v) => bottom - (bottom - top) * (v - low) / (high - low);

    void write(String s, Offset at, {bool end = false, bool mid = false}) {
      final p = TextPainter(
        text: TextSpan(text: s, style: label),
        textDirection: TextDirection.ltr,
      )..layout();
      p.paint(
        canvas,
        at - Offset(end ? p.width : (mid ? p.width / 2 : 0), p.height / 2),
      );
    }

    final grid = Paint()
      ..color = ErpColors.slate200
      ..strokeWidth = 1;
    for (var v = low; v <= high + step / 2; v += step) {
      canvas.drawLine(Offset(left, y(v)), Offset(right, y(v)), grid);
      write(_axis(v), Offset(left - 6, y(v)), end: true);
    }
    for (var i = 0; i < days; i += 5) {
      write('${i + 1}', Offset(x(i), size.height - 6), mid: true);
    }

    for (final (n, (color, line)) in lines.indexed.toList().reversed) {
      final path = Path();
      int? first;
      int? end;
      for (final (i, v) in line.indexed) {
        if (v == null) continue;
        end = i;
        if (first == null) {
          first = i;
          path.moveTo(x(i), y(v));
        } else {
          path.lineTo(x(i), y(v));
        }
      }
      if (first == null || end == null) continue;
      if (n == 0) {
        canvas.drawPath(
          Path.from(path)
            ..lineTo(x(end), y(math.max(low, 0)))
            ..lineTo(x(first), y(math.max(low, 0)))
            ..close(),
          Paint()..color = color.withValues(alpha: 0.12),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    final d = day;
    if (d == null) return;
    canvas.drawLine(
      Offset(x(d), top),
      Offset(x(d), bottom),
      Paint()
        ..color = ErpColors.slate400
        ..strokeWidth = 1,
    );
    for (final (color, line) in lines) {
      final v = d < line.length ? line[d] : null;
      if (v == null) continue;
      final at = Offset(x(d), y(v));
      canvas
        ..drawCircle(at, 6, Paint()..color = Colors.white)
        ..drawCircle(at, 4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.lines != lines || old.day != day || old.days != days;
}

// --- Clients by status ---------------------------------------------------

Color _statusColor(String key) => switch (key) {
  'paid' => const Color(0xFF10B981),
  'no_expiry' => const Color(0xFFFDE047),
  'partial' => const Color(0xFFFBBF24),
  'unpaid' => const Color(0xFFF97316),
  'pending' => const Color(0xFF38BDF8),
  'expired' => const Color(0xFFF43F5E),
  _ => ErpColors.slate300,
};

class StatusDonut extends StatelessWidget {
  const StatusDonut({super.key, required this.statuses});
  final List<DashStatus> statuses;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final shown = [
      for (final s in statuses)
        if (s.count > 0) s,
    ];
    final total = shown.fold(0, (n, s) => n + s.count);
    return SectionCard(
      key: const ValueKey('status-donut'),
      title: l.dashByStatus,
      icon: Icons.people_outline,
      children: [
        Center(
          child: SizedBox.square(
            dimension: 172,
            child: CustomPaint(
              painter: _DonutPainter([
                for (final s in shown) (_statusColor(s.key), s.count),
              ]),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _whole.format(total),
                      style: text.headlineMedium?.copyWith(height: 1.2),
                    ),
                    Text(l.dashTotal, style: text.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Every slice is named and counted here, so colour is never alone.
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              for (final s in shown)
                SizedBox(
                  width: ((box.maxWidth - 20) / 2).floorToDouble(),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _statusColor(s.key),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          s.label,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: ErpColors.slate600,
                          ),
                        ),
                      ),
                      Text(_whole.format(s.count), style: text.titleSmall),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices);
  final List<(Color, int)> slices;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 24.0;
    final total = slices.fold(0, (n, s) => n + s.$2);
    if (total == 0) return;
    final rect = Offset.zero & size;
    final ring = rect.deflate(width / 2);
    // A 2px gap of the card between slices.
    final gap = slices.length > 1 ? 2 / (ring.width / 2) : 0.0;
    var from = -math.pi / 2;
    for (final (color, count) in slices) {
      final sweep = 2 * math.pi * count / total;
      canvas.drawArc(
        ring,
        from + gap / 2,
        math.max(sweep - gap, 0.01),
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.slices != slices;
}
