import 'package:flutter/material.dart';

import '../api/staff_api.dart';
import '../config.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

/// Text safe to show for a failed call. API paths and HTTP codes appear only
/// in debug builds; short ERP messages (validation, "not allowed") pass through.
String errorText(AppLocalizations l, Object error, String fallback) {
  if (error is! ApiException) return fallback;
  if (AppConfig.debugApi) {
    return '$fallback [${error.status} ${error.path}] ${error.message}';
  }
  if (error.isNetwork) return l.errNetwork;
  final fromErp =
      const [400, 401, 403, 409, 422, 429].contains(error.status) &&
      error.message.isNotEmpty &&
      error.message.length < 200 &&
      !RegExp(r'[<{]|https?:', caseSensitive: false).hasMatch(error.message);
  return fromErp ? error.message : fallback;
}

/// ERP card: white, thin slate border, 8px corners, title in semibold.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    required this.children,
  });
  final String? title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: ErpColors.slate500),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title!,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: ErpColors.slate900,
                          ),
                        ),
                        if (subtitle != null)
                          Text(subtitle!, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            const Divider(),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value == null || value!.isEmpty ? '—' : value!,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 12500 → `12,500`; paisa only when there is any.
String groupAmount(num value) {
  final whole = value == value.roundToDouble();
  final text = value.abs().toStringAsFixed(whole ? 0 : 2);
  final parts = text.split('.');
  final grouped = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return [grouped, ...parts.skip(1)].join('.');
}

/// Money as staff read it: `৳ 12,500`, `-৳ 600`.
String taka(num? value) {
  if (value == null) return '—';
  return '${value < 0 ? '-' : ''}৳ ${groupAmount(value)}';
}

/// The big figure of a page on the brand green, small ones under it.
class AmountHero extends StatelessWidget {
  const AmountHero({
    super.key,
    required this.label,
    required this.value,
    this.stats = const [],
  });

  final String label;
  final String value;
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const soft = ErpColors.accent100;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: brandPanel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: text.bodyMedium?.copyWith(color: soft)),
          const SizedBox(height: 2),
          Text(
            value,
            style: text.headlineMedium?.copyWith(
              color: Colors.white,
              fontSize: 32,
            ),
          ),
          if (stats.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (name, amount) in stats)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          amount,
                          style: text.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          name,
                          style: text.bodySmall?.copyWith(color: soft),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

const brandPanel = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ErpColors.accent700, ErpColors.accent900],
  ),
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

/// A tap target with its icon above the words, for the main jobs of a page.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.section = ErpSection.overview,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final ErpSection section;

  @override
  Widget build(BuildContext context) {
    final tone = section.of(context);
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(
              children: [
                IconChip(icon: icon, tone: tone),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four small buttons per row on one card.
class IconTileGrid extends StatelessWidget {
  const IconTileGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
      child: LayoutBuilder(
        builder: (context, box) {
          final perRow = box.maxWidth >= 560 ? 6 : 4;
          return Wrap(
            children: [
              for (final child in children)
                SizedBox(
                  width: (box.maxWidth / perRow).floorToDouble(),
                  child: child,
                ),
            ],
          );
        },
      ),
    ),
  );
}

class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.section = ErpSection.overview,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final ErpSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
        child: Column(
          children: [
            IconChip(icon: icon, tone: section.of(context)),
            const SizedBox(height: 6),
            SizedBox(
              // Two lines for every name, so the rows stay level.
              height: 36,
              child: Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IconChip extends StatelessWidget {
  const IconChip({super.key, required this.icon, required this.tone});

  final IconData icon;
  final ({Color bg, Color bgEnd, Color border, Color fg, Color chip}) tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: tone.bgEnd,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [tone.bg, tone.bgEnd],
      ),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: tone.fg, size: 23),
  );
}

enum BannerTone { info, success, warning, error }

/// ERP `x-ui.alert`: tinted box, matching border, icon, dark text.
class MessageBanner extends StatelessWidget {
  const MessageBanner(this.text, {super.key, this.tone = BannerTone.info});
  final String text;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // [background, border, text] light; dark keeps the hue on charcoal.
    final (bg, line, fg, icon) = switch (tone) {
      BannerTone.error => (
        const Color(0xFFFFF1F2),
        const Color(0xFFFECDD3),
        const Color(0xFF881337),
        Icons.error_outline,
      ),
      BannerTone.success => (
        ErpColors.accent50,
        ErpColors.accent200,
        ErpColors.accent900,
        Icons.check_circle_outline,
      ),
      BannerTone.warning => (
        const Color(0xFFFFFBEB),
        const Color(0xFFFCD34D),
        const Color(0xFF451A03),
        Icons.warning_amber_rounded,
      ),
      BannerTone.info => (
        const Color(0xFFF0F9FF),
        const Color(0xFFBAE6FD),
        const Color(0xFF0C4A6E),
        Icons.info_outline,
      ),
    };
    final background = dark
        ? Color.alphaBlend(line.withValues(alpha: 0.14), ErpColors.sidebarBg)
        : bg;
    final border = dark ? line.withValues(alpha: 0.45) : line;
    final color = dark ? line : fg;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

enum BadgeTone { neutral, success, warning, danger, info }

/// ERP `x-ui.badge`: a small rounded chip that always holds a word.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.text, {super.key, this.tone = BadgeTone.neutral});
  final String text;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, ring, fg) = switch (tone) {
      BadgeTone.neutral => (ErpColors.slate100, null, ErpColors.slate700),
      BadgeTone.success => (
        ErpColors.accent50,
        ErpColors.accent200,
        ErpColors.accent800,
      ),
      BadgeTone.warning => (
        const Color(0xFFFFFBEB),
        const Color(0xFFFDE68A),
        const Color(0xFF78350F),
      ),
      BadgeTone.danger => (
        const Color(0xFFFFF1F2),
        const Color(0xFFFECDD3),
        const Color(0xFF9F1239),
      ),
      BadgeTone.info => (
        const Color(0xFFF0F9FF),
        const Color(0xFFBAE6FD),
        const Color(0xFF075985),
      ),
    };
    final hue = ring ?? ErpColors.slate300;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: dark
            ? Color.alphaBlend(hue.withValues(alpha: 0.16), ErpColors.sidebarBg)
            : bg,
        borderRadius: BorderRadius.circular(999),
        border: ring == null && !dark
            ? null
            : Border.all(color: dark ? hue.withValues(alpha: 0.4) : ring!),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: dark ? hue : fg, fontWeight: FontWeight.w500),
      ),
    );
  }
}

/// ERP page header (`x-page-hero`): a soft tint in the section's colour,
/// the section name, title and help line. As on the web, the icon chip
/// shows only when the screen is wide.
class PageHero extends StatelessWidget {
  const PageHero({
    super.key,
    required this.title,
    this.eyebrow,
    this.help,
    this.icon = Icons.dashboard_outlined,
    this.section = ErpSection.overview,
    this.children = const [],
  });
  final String title;
  final String? eyebrow;
  final String? help;
  final IconData icon;
  final ErpSection section;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tone = section.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 640;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [tone.bg, tone.bgEnd]),
        border: Border.all(color: tone.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (wide) ...[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tone.chip,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: tone.border),
              ),
              child: Icon(icon, color: tone.fg, size: 22),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (eyebrow != null && eyebrow!.isNotEmpty)
                  Text(
                    eyebrow!.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(
                      color: tone.fg,
                      letterSpacing: 0.4,
                    ),
                  ),
                Text(title, style: text.titleLarge),
                if (help != null && help!.isNotEmpty)
                  Text(
                    help!,
                    style: text.bodyMedium?.copyWith(
                      color: ErpColors.slate600,
                      fontSize: 13,
                    ),
                  ),
                if (children.isNotEmpty) const SizedBox(height: 10),
                ...children,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The web profile's fold: a tinted bar in the section colour, open at first.
class FoldCard extends StatefulWidget {
  const FoldCard({
    super.key,
    required this.title,
    required this.icon,
    required this.section,
    required this.children,
  });

  final String title;
  final IconData icon;
  final ErpSection section;
  final List<Widget> children;

  @override
  State<FoldCard> createState() => _FoldCardState();
}

class _FoldCardState extends State<FoldCard> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final tone = widget.section.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: tone.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: tone.bgEnd,
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Row(
                  children: [
                    Icon(widget.icon, size: 19, color: tone.fg),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(color: tone.fg),
                      ),
                    ),
                    Icon(
                      _open ? Icons.expand_less : Icons.expand_more,
                      color: tone.fg,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
        ],
      ),
    );
  }
}

/// ERP list: one white card, its rows parted by hairlines.
class Panel extends StatelessWidget {
  const Panel({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Text(
              title!,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: ErpColors.slate900),
            ),
          ),
          const Divider(),
        ],
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(),
          child,
        ],
      ],
    ),
  );
}

/// One line of a [Panel]: words left, a figure, badge or button right.
class PanelTile extends StatelessWidget {
  const PanelTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.mono = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  /// The subtitle is a code: the web sets those in a fixed-width face.
  final bool mono;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleSmall?.copyWith(color: ErpColors.slate900),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    style: mono ? monoStyle(context) : text.bodySmall,
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
    return onTap == null
        ? row
        : Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: onTap, child: row),
          );
  }
}

/// The web's client square: the name's first letter on the brand's tint.
class Initial extends StatelessWidget {
  const Initial(this.name, {super.key, this.size = 40});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: ErpColors.accent50,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: ErpColors.accent100),
    ),
    child: Text(
      name.isEmpty ? '' : name.characters.first.toUpperCase(),
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: ErpColors.accent800, fontSize: size * 0.42),
    ),
  );
}

/// Client codes and PPPoE names, as the web's `font-mono`.
TextStyle? monoStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .bodySmall
    ?.copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['NotoSansBengali'],
    );

/// ERP tabs: a grey tray, the chosen one filled, each with its count.
class SegmentTabs<T> extends StatelessWidget {
  const SegmentTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.light = false,
    this.keyPrefix = 'tab',
  });

  /// Value, label, count (null: no number).
  final List<(T, String, int?)> tabs;
  final T selected;
  final ValueChanged<T> onSelected;

  /// The chart's switch: the chosen one is white, not green.
  final bool light;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: ErpColors.slate100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        children: [
          for (final (value, label, count) in tabs)
            () {
              final on = value == selected;
              return Semantics(
                selected: on,
                button: true,
                child: Material(
                  color: on
                      ? (light ? Colors.white : ErpColors.accent800)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  child: InkWell(
                    key: ValueKey('$keyPrefix-$value'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => onSelected(value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      child: Text(
                        count == null ? label : '$label $count',
                        style: style?.copyWith(
                          color: on
                              ? (light ? ErpColors.slate900 : Colors.white)
                              : ErpColors.slate600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }(),
        ],
      ),
    );
  }
}

/// ERP list-row button on slate-100 ("Call", "Profile").
class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 42),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      backgroundColor: ErpColors.slate100,
      foregroundColor: ErpColors.slate800,
    ),
    child: Text(label),
  );
}

/// ERP sidebar section heading: small, uppercase, muted, spaced.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 8),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

/// A green "it worked" message, so a save is never silent.
SnackBar successSnack(String text) => SnackBar(
  backgroundColor: ErpColors.accent700,
  content: Row(
    children: [
      const Icon(Icons.check_circle, color: Colors.white),
      const SizedBox(width: 10),
      Expanded(
        child: Text(text, style: const TextStyle(color: Colors.white)),
      ),
    ],
  ),
);

/// The ERP sidebar's brand: a green square with the network mark.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ErpColors.accent600, ErpColors.accent800],
        ),
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Icon(Icons.wifi_tethering, color: Colors.white, size: size * 0.56),
    );
  }
}
