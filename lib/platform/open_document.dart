import 'package:flutter/services.dart';

const _system = MethodChannel('com.chrbayer.feverlog/system');

/// Lets the user pick a file, also from cloud apps, and returns its bytes;
/// null if nothing was picked. Throws a [PlatformException] if the file
/// could not be read.
Future<Uint8List?> openDocument() =>
    _system.invokeMethod<Uint8List>('openDocument');
