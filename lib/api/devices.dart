import 'json.dart';

/// One signed-in phone from `GET /devices`.
class StaffDevice {
  const StaffDevice({
    required this.id,
    this.name,
    this.appVersion,
    this.lastUsedAt,
    this.thisDevice = false,
  });

  final int id;
  final String? name;
  final String? appVersion;
  final String? lastUsedAt;
  final bool thisDevice;

  /// `31-12-2026 19:51` on this phone's clock.
  String? get lastUsed {
    final at = DateTime.tryParse(lastUsedAt ?? '')?.toLocal();
    if (at == null) return lastUsedAt;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(at.day)}-${two(at.month)}-${at.year} '
        '${two(at.hour)}:${two(at.minute)}';
  }

  factory StaffDevice.fromJson(Object? raw) {
    final m = asMap(raw);
    return StaffDevice(
      id: toNum(m['id'])?.toInt() ?? 0,
      name: pickString(m, const ['device_name', 'name']),
      appVersion: pickString(m, const ['app_version']),
      lastUsedAt: pickString(m, const ['last_used_at']),
      thisDevice: m['this_device'] == true,
    );
  }
}
