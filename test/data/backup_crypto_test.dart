import 'dart:convert';

import 'package:feverlog/data/backup_crypto.dart';
import 'package:feverlog/data/repositories/backup_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const json = '{"format":"feverlog_backup","name":"Änne 🤒"}';
  late String file;
  setUpAll(() async => file = await encryptBackup(json, 'geheim-öäü'));

  Matcher fails(BackupError error) => throwsA(
      isA<BackupFormatException>().having((e) => e.error, 'error', error));

  test('comes back with the password and shows nothing without it', () async {
    expect(isEncryptedBackup(file), isTrue);
    expect(isEncryptedBackup(json), isFalse);
    expect(isEncryptedBackup('no json'), isFalse);
    expect(file, isNot(contains('nne')));
    expect(await decryptBackup(file, 'geheim-öäü'), json);
  });

  test('the same data never looks the same twice', () async {
    final other = jsonDecode(await encryptBackup(json, 'geheim-öäü')) as Map;
    final first = jsonDecode(file) as Map;
    for (final key in ['salt', 'nonce', 'data']) {
      expect(other[key], isNot(first[key]), reason: key);
    }
  });

  test('a wrong password is told', () async {
    await expectLater(
        decryptBackup(file, 'geheim'), fails(BackupError.wrongPassword));
  });

  test('changed, broken or excessive files are refused', () async {
    Future<String> open(Map<String, Object> change) => decryptBackup(
        jsonEncode({...jsonDecode(file) as Map<String, dynamic>, ...change}),
        'geheim-öäü');
    await expectLater(
        open({'data': base64Encode([1, 2, 3])}), fails(BackupError.wrongPassword));
    await expectLater(open({'iterations': 3}), fails(BackupError.wrongPassword));
    await expectLater(open({'memoryKiB': 1 << 30}), fails(BackupError.notABackup));
    await expectLater(open({'iterations': 99999}), fails(BackupError.notABackup));
    await expectLater(open({'salt': 5}), fails(BackupError.notABackup));
    await expectLater(open({'version': 2}), fails(BackupError.tooNew));
  });
}
