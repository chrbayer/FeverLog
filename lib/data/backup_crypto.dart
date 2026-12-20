import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import 'repositories/backup_repository.dart';

const _format = 'feverlog_backup_encrypted';
const _version = 1;

/// OWASP's baseline for Argon2id: 19 MiB, two passes. Stored in the file, so
/// it can be raised later without breaking older backups.
const _memoryKiB = 19456;
const _iterations = 2;
const _keyLength = 32;
const _saltLength = 16;

/// A file may ask for this much and no more; it is read before anything
/// about it can be trusted.
const _maxMemoryKiB = 256 * 1024;
const _maxIterations = 10;

bool isEncryptedBackup(String text) {
  try {
    final data = jsonDecode(text);
    return data is Map && data['format'] == _format;
  } on FormatException {
    return false;
  }
}

/// Encrypts with a key derived from [password]. There is no way back without
/// it. Off the main isolate: deriving the key is slow on purpose.
Future<String> encryptBackup(String json, String password) =>
    Isolate.run(() async {
      final random = Random.secure();
      final header = _Header(_memoryKiB, _iterations,
          [for (var i = 0; i < _saltLength; i++) random.nextInt(256)]);
      final box = await AesGcm.with256bits().encrypt(
        utf8.encode(json),
        secretKey: await header.deriveKey(password),
        aad: header.authenticated,
      );
      return jsonEncode({
        'format': _format,
        'version': _version,
        'kdf': 'argon2id',
        'memoryKiB': header.memoryKiB,
        'iterations': header.iterations,
        'salt': base64Encode(header.salt),
        'cipher': 'aes-256-gcm',
        'nonce': base64Encode(box.nonce),
        'mac': base64Encode(box.mac.bytes),
        'data': base64Encode(box.cipherText),
      });
    });

/// Throws a [BackupFormatException]: wrong password, or not readable at all.
/// A wrong password and a damaged file cannot be told apart.
Future<String> decryptBackup(String text, String password) =>
    Isolate.run(() async {
      try {
        final data = jsonDecode(text) as Map<String, dynamic>;
        if (data['version'] as int > _version) {
          throw const BackupFormatException(BackupError.tooNew);
        }
        List<int> bytes(String key) => base64Decode(data[key] as String);
        final header = _Header(
            data['memoryKiB'] as int, data['iterations'] as int, bytes('salt'));
        if (header.memoryKiB < 8 ||
            header.memoryKiB > _maxMemoryKiB ||
            header.iterations < 1 ||
            header.iterations > _maxIterations) {
          throw const BackupFormatException(BackupError.notABackup);
        }
        final clear = await AesGcm.with256bits().decrypt(
          SecretBox(bytes('data'),
              nonce: bytes('nonce'), mac: Mac(bytes('mac'))),
          secretKey: await header.deriveKey(password),
          aad: header.authenticated,
        );
        return utf8.decode(clear);
      } on BackupFormatException {
        rethrow;
      } on SecretBoxAuthenticationError {
        throw const BackupFormatException(BackupError.wrongPassword);
      } catch (_) {
        throw const BackupFormatException(BackupError.notABackup);
      }
    });

class _Header {
  final int memoryKiB;
  final int iterations;
  final List<int> salt;

  const _Header(this.memoryKiB, this.iterations, this.salt);

  Future<SecretKey> deriveKey(String password) => Argon2id(
        parallelism: 1,
        memory: memoryKiB,
        iterations: iterations,
        hashLength: _keyLength,
      ).deriveKey(
          secretKey: SecretKey(utf8.encode(password)), nonce: salt);

  List<int> get authenticated => utf8.encode(
      '$_format:$_version:$memoryKiB:$iterations:${base64Encode(salt)}');
}
