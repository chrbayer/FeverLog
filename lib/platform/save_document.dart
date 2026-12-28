import 'package:flutter/services.dart';

const _system = MethodChannel('com.chrbayer.feverlog/system');

/// Lets the user choose where to keep [bytes] as a file, on the device or in
/// a cloud app; true once it is written. Throws a [PlatformException] if
/// that failed.
Future<bool> saveDocument(
        String name, String mimeType, Uint8List bytes) async =>
    await _system.invokeMethod<bool>('saveDocument',
        {'name': name, 'mimeType': mimeType, 'bytes': bytes}) ??
    false;
