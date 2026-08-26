import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Generates and persists the raw encryption key used to open the local
/// SQLCipher database, backed by the platform keystore (Android Keystore /
/// iOS Keychain via `flutter_secure_storage`) so the key never sits in
/// app-readable storage, SharedPreferences, or plaintext backups.
class SecureKeyProvider {
  SecureKeyProvider({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              // Defaults to AES-GCM + RSA-OAEP Keystore wrapping on Android.
              aOptions: AndroidOptions(),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  static const _storageKey = 'hpp_db_encryption_key_v1';

  final FlutterSecureStorage _storage;

  /// Returns the database key as a SQLCipher raw-key literal
  /// (`x'<64 hex chars>'`), generating a random 256-bit key on first run.
  /// Using a raw key (rather than a passphrase) skips PBKDF2 key
  /// derivation on every open, since the key is already high-entropy.
  Future<String> getOrCreateRawKeyLiteral() async {
    final existing = await _storage.read(key: _storageKey);
    if (existing != null) return existing;

    final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    final literal = "x'$hex'";
    await _storage.write(key: _storageKey, value: literal);
    return literal;
  }
}
