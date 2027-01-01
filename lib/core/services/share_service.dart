import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the system share sheet. Files are passed as bytes, so this works on
/// the web as well, where it falls back to a download.
class ShareService {
  const ShareService();

  /// [origin] anchors the popover that iPads show.
  Future<void> shareText(String text, {Rect? origin}) =>
      Share.share(text, sharePositionOrigin: origin);

  Future<void> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    required String text,
    Rect? origin,
  }) => Share.shareXFiles(
    [XFile.fromData(bytes, name: name, mimeType: mimeType)],
    fileNameOverrides: [name],
    text: text,
    sharePositionOrigin: origin,
  );
}

final shareServiceProvider = Provider<ShareService>(
  (ref) => const ShareService(),
);
