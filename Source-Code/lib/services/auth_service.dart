import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class AuthAccount {
  const AuthAccount({
    required this.name,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
  });

  final String name;
  final String email;
  final String salt;
  final String passwordHash;
  final String createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'createdAt': createdAt,
      };

  factory AuthAccount.fromJson(Map<String, dynamic> json) => AuthAccount(
        name: json['name'] as String? ?? 'Learner',
        email: json['email'] as String? ?? '',
        salt: json['salt'] as String? ?? '',
        passwordHash: json['passwordHash'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? '',
      );
}

class AuthResult {
  const AuthResult._({
    required this.success,
    this.errorMessage,
    this.account,
  });

  const AuthResult.ok(AuthAccount account) : this._(success: true, account: account);
  const AuthResult.fail(String message) : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
  final AuthAccount? account;
}

/// Local offline-first account service backed by SharedPreferences.
///
/// Passwords are never stored in plain text: each account generates a random
/// per-user salt and stores a pure-Dart SHA-256 digest. This can be swapped
/// cleanly with Firebase Auth, Supabase, or a REST backend when online sync
/// is added.
class AuthService {
  static const String _accountsKey = 'calloralang_accounts_v1';

  Future<List<AuthAccount>> _loadAccounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_accountsKey);
      if (raw == null || raw.isEmpty) return <AuthAccount>[];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(AuthAccount.fromJson)
            .where((a) => a.email.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Return empty list if storage is unavailable or corrupted.
    }
    return <AuthAccount>[];
  }

  Future<void> _saveAccounts(List<AuthAccount> accounts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(accounts.map((a) => a.toJson()).toList());
      await prefs.setString(_accountsKey, encoded);
    } catch (_) {
      // Ignore write failures safely.
    }
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _generateSalt() {
    Random rng;
    try {
      rng = Random.secure();
    } catch (_) {
      rng = Random();
    }
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password');
    return _sha256Hex(input);
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = _normalizeEmail(email);

    if (cleanName.length < 2) {
      return const AuthResult.fail('Please enter your full name (at least 2 characters).');
    }
    if (!isValidEmail(cleanEmail)) {
      return const AuthResult.fail('Please enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult.fail('Password must be at least 6 characters long.');
    }

    final accounts = await _loadAccounts();
    if (accounts.any((a) => a.email == cleanEmail)) {
      return const AuthResult.fail('An account with this email already exists. Try signing in.');
    }

    final salt = _generateSalt();
    final account = AuthAccount(
      name: cleanName,
      email: cleanEmail,
      salt: salt,
      passwordHash: _hashPassword(password, salt),
      createdAt: DateTime.now().toIso8601String(),
    );
    accounts.add(account);
    await _saveAccounts(accounts);
    return AuthResult.ok(account);
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = _normalizeEmail(email);

    if (!isValidEmail(cleanEmail)) {
      return const AuthResult.fail('Please enter a valid email address.');
    }
    if (password.isEmpty) {
      return const AuthResult.fail('Please enter your password.');
    }

    final accounts = await _loadAccounts();
    final match = accounts.where((a) => a.email == cleanEmail);
    if (match.isEmpty) {
      return const AuthResult.fail('No account found for this email. Create an account to get started.');
    }

    final account = match.first;
    final candidateHash = _hashPassword(password, account.salt);
    if (candidateHash != account.passwordHash) {
      return const AuthResult.fail('Incorrect password. Please try again.');
    }
    return AuthResult.ok(account);
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final cleanEmail = _normalizeEmail(email);
    if (!isValidEmail(cleanEmail)) {
      return const AuthResult.fail('Please enter a valid email address.');
    }
    if (newPassword.length < 6) {
      return const AuthResult.fail('New password must be at least 6 characters long.');
    }

    final accounts = await _loadAccounts();
    final idx = accounts.indexWhere((a) => a.email == cleanEmail);
    if (idx == -1) {
      return const AuthResult.fail('No local account matches that email address.');
    }

    final old = accounts[idx];
    final newSalt = _generateSalt();
    final updated = AuthAccount(
      name: old.name,
      email: old.email,
      salt: newSalt,
      passwordHash: _hashPassword(newPassword, newSalt),
      createdAt: old.createdAt,
    );
    accounts[idx] = updated;
    await _saveAccounts(accounts);
    return AuthResult.ok(updated);
  }

  Future<void> updateAccountName({
    required String email,
    required String newName,
  }) async {
    final cleanEmail = _normalizeEmail(email);
    final cleanName = newName.trim();
    if (cleanEmail.isEmpty || cleanName.length < 2) return;

    final accounts = await _loadAccounts();
    final idx = accounts.indexWhere((a) => a.email == cleanEmail);
    if (idx == -1) return;

    final old = accounts[idx];
    accounts[idx] = AuthAccount(
      name: cleanName,
      email: old.email,
      salt: old.salt,
      passwordHash: old.passwordHash,
      createdAt: old.createdAt,
    );
    await _saveAccounts(accounts);
  }

  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  /// Pure-Dart FIPS 180-4 SHA-256 returning lowercase hex digest.
  static String _sha256Hex(List<int> message) {
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
      0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
      0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
      0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
      0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
      0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    int ror(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final bitLen = message.length * 8;
    final padded = List<int>.from(message)..add(0x80);
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    for (var shift = 56; shift >= 0; shift -= 8) {
      padded.add((bitLen >> shift) & 0xff);
    }

    final w = List<int>.filled(64, 0);
    for (var offset = 0; offset < padded.length; offset += 64) {
      for (var i = 0; i < 16; i++) {
        final j = offset + i * 4;
        w[i] = ((padded[j] << 24) |
                (padded[j + 1] << 16) |
                (padded[j + 2] << 8) |
                padded[j + 3]) &
            0xffffffff;
      }
      for (var i = 16; i < 64; i++) {
        final s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3);
        final s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = ror(e, 6) ^ ror(e, 11) ^ ror(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = ror(a, 2) ^ ror(a, 13) ^ ror(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    String hex(int v) => v.toRadixString(16).padLeft(8, '0');
    return '${hex(h0)}${hex(h1)}${hex(h2)}${hex(h3)}${hex(h4)}${hex(h5)}${hex(h6)}${hex(h7)}';
  }
}
