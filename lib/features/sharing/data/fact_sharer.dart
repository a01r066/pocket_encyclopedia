import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a picture to the phone's share sheet.
abstract interface class FactSharer {
  Future<void> sharePng(Uint8List png, {required String text, required String fileName, Rect? origin});
}

class SystemFactSharer implements FactSharer {
  @override
  Future<void> sharePng(
    Uint8List png, {
    required String text,
    required String fileName,
    Rect? origin,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'image/png')],
      text: text,
      // iPad needs an anchor for the share popover.
      sharePositionOrigin: origin,
    ));
  }
}

final factSharerProvider = Provider<FactSharer>((ref) => SystemFactSharer());
