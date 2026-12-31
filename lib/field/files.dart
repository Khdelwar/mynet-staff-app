import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Any file from the phone (PDF, Excel …) for an upload box on an ERP page.
abstract class DocumentPicker {
  Future<List<String>> pick({required bool multiple});
}

class DeviceDocuments implements DocumentPicker {
  const DeviceDocuments();

  @override
  Future<List<String>> pick({required bool multiple}) async {
    try {
      if (multiple) return [for (final f in await openFiles()) f.path];
      final file = await openFile();
      return [?file?.path];
    } catch (_) {
      return const [];
    }
  }
}

final documentPickerProvider = Provider<DocumentPicker>(
  (ref) => const DeviceDocuments(),
);

/// True when an upload box takes pictures only (`image/*`, `.jpg` …).
bool picturesOnly(List<String> accept) {
  final types = [
    for (final part in accept)
      for (final t in part.split(',')) t.trim().toLowerCase(),
  ].where((t) => t.isNotEmpty);
  return types.isNotEmpty &&
      types.every(
        (t) =>
            t.startsWith('image/') ||
            const {'.jpg', '.jpeg', '.png', '.webp', '.heic'}.contains(t),
      );
}
