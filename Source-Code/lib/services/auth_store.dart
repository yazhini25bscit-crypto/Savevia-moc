import 'package:material_ui/material_ui.dart';

import 'savevia_database.dart';

class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    this.isGuest = false,
  });

  final String name;
  final String email;
  final bool isGuest;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'isGuest': isGuest,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      name: json['name'] as String? ?? 'Citizen',
      email: json['email'] as String? ?? '',
      isGuest: json['isGuest'] as bool? ?? false,
    );
  }
}

class AuthStore extends ChangeNotifier {
  AuthStore({SaveviaDatabase? database})
      : _db = database ?? SaveviaDatabase.instance {
    const demoSalt = 'demo-citizen-salt';
    _accounts['citizen@savevia.gov'] = StoredUserRecord(
      name: 'Demo Citizen',
      email: 'citizen@savevia.gov',
      salt: demoSalt,
      verifier: SecurityCodec.stretchSecret('Savevia123', demoSalt),
    );
  }

  final SaveviaDatabase _db;
  final Map<String, StoredUserRecord> _accounts = {};
  AuthUser? _currentUser;
  bool _isLoaded = false;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoaded => _isLoaded;

  Future<void> loadFromDisk() async {
    try {
      final storedUsers = await _db.readUsers();
      for (final user in storedUsers) {
        if (user.email.isNotEmpty) {
          _accounts[user.email.toLowerCase()] = user;
        }
      }

      final sessionMap = await _db.readSession();
      if (sessionMap != null) {
        _currentUser = AuthUser.fromJson(sessionMap);
      }
    } catch (_) {
      // Fall back to in-memory session state if storage is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final account = _accounts[normalized];
    if (account == null) {
      return 'No account found for $normalized. Please register or continue as guest.';
    }
    final expected = SecurityCodec.stretchSecret(password, account.salt);
    if (!SecurityCodec.constantTimeEquals(account.verifier, expected)) {
      return 'Incorrect password. Try again or use Forgot Password.';
    }

    _currentUser = AuthUser(name: account.name, email: account.email);
    notifyListeners();
    await _persist();
    return null;
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_accounts.containsKey(normalized)) {
      return 'An account already exists for $normalized. Please sign in instead.';
    }

    final salt = SecurityCodec.generateSalt();
    final account = StoredUserRecord(
      name: fullName.trim(),
      email: normalized,
      salt: salt,
      verifier: SecurityCodec.stretchSecret(password, salt),
    );
    _accounts[normalized] = account;
    _currentUser = AuthUser(name: account.name, email: account.email);
    notifyListeners();
    await _persist();
    return null;
  }

  Future<String?> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final normalized = email.trim().toLowerCase();
    final existing = _accounts[normalized];
    if (existing == null) {
      return 'No registered account found for $normalized.';
    }

    final salt = SecurityCodec.generateSalt();
    _accounts[normalized] = StoredUserRecord(
      name: existing.name,
      email: existing.email,
      salt: salt,
      verifier: SecurityCodec.stretchSecret(newPassword, salt),
    );
    notifyListeners();
    await _persist();
    return null;
  }

  Future<void> continueAsGuest() async {
    _currentUser = const AuthUser(
      name: 'Guest Citizen',
      email: 'guest@savevia.local',
      isGuest: true,
    );
    notifyListeners();
    await _persist();
  }

  Future<String?> updateProfile({
    required String fullName,
    String? email,
  }) async {
    final current = _currentUser;
    if (current == null) return 'No active user session.';
    final trimmedName = fullName.trim();
    if (trimmedName.length < 2) {
      return 'Enter at least 2 characters for full name.';
    }

    if (current.isGuest) {
      _currentUser = AuthUser(
        name: trimmedName,
        email: current.email,
        isGuest: true,
      );
      notifyListeners();
      await _persist();
      return null;
    }

    final oldKey = current.email.toLowerCase();
    final nextEmail = (email?.trim().toLowerCase() ?? oldKey);
    if (nextEmail.isEmpty) {
      return 'Email address is required.';
    }
    if (nextEmail != oldKey && _accounts.containsKey(nextEmail)) {
      return 'Another account already uses $nextEmail.';
    }

    final existing = _accounts.remove(oldKey);
    if (existing != null) {
      _accounts[nextEmail] = StoredUserRecord(
        name: trimmedName,
        email: nextEmail,
        salt: existing.salt,
        verifier: existing.verifier,
      );
    }
    _currentUser = AuthUser(name: trimmedName, email: nextEmail);
    notifyListeners();
    await _persist();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      await _db.writeUsers(_accounts.values.toList());
      await _db.writeSession(_currentUser?.toJson());
    } catch (_) {
      // Ignore persistence failures in restricted test environments.
    }
  }
}
