import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Offers [bytes] as a file to other apps; true if one was chosen. The
/// plugin hands out a copy of its own, so ours does not stay behind.
Future<bool> shareFile(String name, String mimeType, Uint8List bytes) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$name');
  try {
    await file.writeAsBytes(bytes, flush: true);
    final result = await SharePlus.instance
        .share(ShareParams(files: [XFile(file.path, mimeType: mimeType)]));
    return result.status == ShareResultStatus.success;
  } finally {
    if (file.existsSync()) file.deleteSync();
  }
}
