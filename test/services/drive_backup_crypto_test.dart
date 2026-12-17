import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:laqt/services/drive_backup_crypto.dart';

void main() {
  const passphrase = 'a-long-recovery-phrase-42';

  test('encrypted backup can be decrypted with its recovery phrase', () async {
    final sqliteBytes = Uint8List.fromList([0x53, 0x51, 0x4c, 0x69, 0x74, 0x65]);

    final encrypted = await DriveBackupCrypto.encrypt(sqliteBytes, passphrase);
    final decrypted = await DriveBackupCrypto.decrypt(encrypted, passphrase);

    expect(decrypted, sqliteBytes);
    expect(encrypted, isNot(equals(sqliteBytes)));
  });

  test('wrong recovery phrase is rejected', () async {
    final encrypted = await DriveBackupCrypto.encrypt([1, 2, 3], passphrase);

    await expectLater(
      DriveBackupCrypto.decrypt(encrypted, 'a-different-phrase-123'),
      throwsA(isA<FormatException>()),
    );
  });

  test('modified encrypted data is rejected', () async {
    final encrypted = await DriveBackupCrypto.encrypt([1, 2, 3], passphrase);
    encrypted[encrypted.length - 1] ^= 0x01;

    await expectLater(
      DriveBackupCrypto.decrypt(encrypted, passphrase),
      throwsA(isA<FormatException>()),
    );
  });
}
