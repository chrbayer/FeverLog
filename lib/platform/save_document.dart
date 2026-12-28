import 'package:flutter/services.dart';

const _system = MethodChannel('com.chrbayer.feverlog/system');

/// Lets the user choose where to keep [bytes] as a file, on the device or in
/// a cloud app. Empty once it is written and reads back the same, otherwise
/// why that could not be confirmed; null if no place was chosen. Throws a
/// [PlatformException] if writing failed.
Future<String?> saveDocument(String name, String mimeType, Uint8List bytes) =>
    _system.invokeMethod<String>('saveDocument',
        {'name': name, 'mimeType': mimeType, 'bytes': bytes});
