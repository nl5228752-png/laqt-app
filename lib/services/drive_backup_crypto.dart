import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

class DriveBackupCrypto {
  static const _magic = 'LAQTDB01';
  static const _saltLength = 16;
  static const _nonceLength = 12;
  static const _macLength = 16;
  static const _iterations = 310000;

  static final _keyDerivation = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _iterations,
    bits: 256,
  );
  static final _cipher = AesGcm.with256bits();

  static Future<Uint8List> encrypt(
    List<int> plaintext,
    String passphrase,
  ) async {
    _validatePassphrase(passphrase);
    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));
    final nonce = List<int>.generate(_nonceLength, (_) => random.nextInt(256));
    final key = await _keyDerivation.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );
    final box = await _cipher.encrypt(
      plaintext,
      secretKey: key,
      nonce: nonce,
      aad: utf8.encode(_magic),
    );

    return Uint8List.fromList([
      ...utf8.encode(_magic),
      ...salt,
      ...box.nonce,
      ...box.cipherText,
      ...box.mac.bytes,
    ]);
  }

  static Future<Uint8List> decrypt(
    List<int> envelope,
    String passphrase,
  ) async {
    _validatePassphrase(passphrase);
    final headerLength = utf8.encode(_magic).length;
    final minimumLength =
        headerLength + _saltLength + _nonceLength + _macLength;
    if (envelope.length < minimumLength ||
        utf8.decode(envelope.take(headerLength).toList(), allowMalformed: true) !=
            _magic) {
      throw const FormatException('صيغة النسخة الاحتياطية غير صالحة.');
    }

    var offset = headerLength;
    final salt = envelope.sublist(offset, offset + _saltLength);
    offset += _saltLength;
    final nonce = envelope.sublist(offset, offset + _nonceLength);
    offset += _nonceLength;
    final ciphertext = envelope.sublist(offset, envelope.length - _macLength);
    final mac = envelope.sublist(envelope.length - _macLength);
    final key = await _keyDerivation.deriveKey(
      secretKey: SecretKey(utf8.encode(passphrase)),
      nonce: salt,
    );

    try {
      final plaintext = await _cipher.decrypt(
        SecretBox(
          ciphertext,
          nonce: nonce,
          mac: Mac(mac),
        ),
        secretKey: key,
        aad: utf8.encode(_magic),
      );
      return Uint8List.fromList(plaintext);
    } on SecretBoxAuthenticationError {
      throw const FormatException(
        'عبارة الاستعادة غير صحيحة أو أن النسخة تالفة.',
      );
    }
  }

  static void _validatePassphrase(String passphrase) {
    if (passphrase.trim().length < 12) {
      throw const FormatException(
        'استخدم عبارة استعادة لا تقل عن 12 حرفاً أو رقماً.',
      );
    }
  }
}
