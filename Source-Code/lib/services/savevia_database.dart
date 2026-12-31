import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_language.dart';
import '../models/scheme_bookmark.dart';
import '../models/scheme_notification.dart';

class ActivityRecord {
  const ActivityRecord({
    required this.id,
    required this.type,
    required this.schemeId,
    required this.summary,
    required this.timestampIso,
  });

  final String id;
  final String type;
  final String schemeId;
  final String summary;
  final String timestampIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'schemeId': schemeId,
        'summary': summary,
        'timestampIso': timestampIso,
      };

  factory ActivityRecord.fromJson(Map<String, dynamic> json) {
    return ActivityRecord(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'event',
      schemeId: json['schemeId'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      timestampIso: json['timestampIso'] as String? ?? '',
    );
  }
}

class StoredUserRecord {
  const StoredUserRecord({
    required this.name,
    required this.email,
    required this.salt,
    required this.verifier,
    this.isGuest = false,
  });

  final String name;
  final String email;
  final String salt;
  final String verifier;
  final bool isGuest;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'salt': salt,
        'verifier': verifier,
        'isGuest': isGuest,
      };

  factory StoredUserRecord.fromJson(Map<String, dynamic> json) {
    return StoredUserRecord(
      name: json['name'] as String? ?? 'Citizen',
      email: json['email'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      verifier: json['verifier'] as String? ?? '',
      isGuest: json['isGuest'] as bool? ?? false,
    );
  }
}

class DatabasePreferencesSnapshot {
  const DatabasePreferencesSnapshot({
    this.language = AppLanguage.english,
    this.onboardingCompleted = false,
    this.notificationSettings = const NotificationSettings(),
  });

  final AppLanguage language;
  final bool onboardingCompleted;
  final NotificationSettings notificationSettings;

  Map<String, dynamic> toJson() => {
        'language': language.code,
        'onboardingCompleted': onboardingCompleted,
        'notificationSettings': notificationSettings.toJson(),
      };

  factory DatabasePreferencesSnapshot.fromJson(Map<String, dynamic> json) {
    final code = json['language'] as String? ?? 'en';
    final language = AppLanguage.values.firstWhere(
      (item) => item.code == code,
      orElse: () => AppLanguage.english,
    );
    final rawNotif = json['notificationSettings'];
    return DatabasePreferencesSnapshot(
      language: language,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      notificationSettings: rawNotif is Map<String, dynamic>
          ? NotificationSettings.fromJson(rawNotif)
          : const NotificationSettings(),
    );
  }
}

class DatabaseChecklistSnapshot {
  const DatabaseChecklistSnapshot({
    this.completedSteps = const [],
    this.readyDocuments = const [],
    this.guideDocuments = const ['id-proof'],
  });

  final List<String> completedSteps;
  final List<String> readyDocuments;
  final List<String> guideDocuments;

  Map<String, dynamic> toJson() => {
        'completedSteps': completedSteps,
        'readyDocuments': readyDocuments,
        'guideDocuments': guideDocuments,
      };

  factory DatabaseChecklistSnapshot.fromJson(Map<String, dynamic> json) {
    return DatabaseChecklistSnapshot(
      completedSteps: List<String>.from(
        json['completedSteps'] as List? ?? const [],
      ),
      readyDocuments: List<String>.from(
        json['readyDocuments'] as List? ?? const [],
      ),
      guideDocuments: List<String>.from(
        json['guideDocuments'] as List? ?? const ['id-proof'],
      ),
    );
  }
}

class DatabaseActivitySnapshot {
  const DatabaseActivitySnapshot({
    this.recentSchemeIds = const [],
    this.applicationStages = const {},
    this.notifications = const [],
    this.events = const [],
  });

  final List<String> recentSchemeIds;
  final Map<String, String> applicationStages;
  final List<SchemeNotification> notifications;
  final List<ActivityRecord> events;

  Map<String, dynamic> toJson() => {
        'recentSchemeIds': recentSchemeIds,
        'applicationStages': applicationStages,
        'notifications': notifications.map((n) => n.toJson()).toList(),
        'events': events.map((e) => e.toJson()).toList(),
      };

  factory DatabaseActivitySnapshot.fromJson(Map<String, dynamic> json) {
    final rawStages = json['applicationStages'];
    final stages = <String, String>{};
    if (rawStages is Map) {
      for (final entry in rawStages.entries) {
        stages[entry.key.toString()] = entry.value.toString();
      }
    }
    final rawNotifs = json['notifications'] as List? ?? const [];
    final rawEvents = json['events'] as List? ?? const [];
    return DatabaseActivitySnapshot(
      recentSchemeIds: List<String>.from(
        json['recentSchemeIds'] as List? ?? const [],
      ),
      applicationStages: stages,
      notifications: rawNotifs
          .whereType<Map<String, dynamic>>()
          .map(SchemeNotification.fromJson)
          .toList(),
      events: rawEvents
          .whereType<Map<String, dynamic>>()
          .map(ActivityRecord.fromJson)
          .toList(),
    );
  }
}

class DatabaseStats {
  const DatabaseStats({
    required this.usersCount,
    required this.schemesCount,
    required this.bookmarksCount,
    required this.checklistItemsCount,
    required this.activityEventsCount,
  });

  final int usersCount;
  final int schemesCount;
  final int bookmarksCount;
  final int checklistItemsCount;
  final int activityEventsCount;
}

abstract final class SecurityCodec {
  static const _envelopeVersion = 'sv1';
  static const _masterKey = 'Savevia::LocalDB::2026::CivicVault';

  static String generateSalt([int byteLength = 12]) {
    final rng = _safeRandom();
    final bytes = List<int>.generate(byteLength, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String stretchSecret(String secret, String salt) {
    var stateA = 0x811c9dc5;
    var stateB = 0x9e3779b9;
    final seedBytes = utf8.encode('$salt::$secret::$_masterKey');
    for (var round = 0; round < 640; round++) {
      stateA ^= round & 0xFF;
      for (final b in seedBytes) {
        stateA = ((stateA ^ b) * 0x01000193) & 0xFFFFFFFF;
        stateB = ((stateB + stateA + b) * 0x85ebca6b) & 0xFFFFFFFF;
      }
    }
    return '${stateA.toRadixString(16).padLeft(8, '0')}${stateB.toRadixString(16).padLeft(8, '0')}';
  }

  static bool constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String seal(String plaintext) {
    final rng = _safeRandom();
    final nonce = List<int>.generate(12, (_) => rng.nextInt(256));
    final nonceB64 = base64UrlEncode(nonce);
    final keyBytes = utf8.encode('$_masterKey::$nonceB64');
    final plainBytes = utf8.encode(plaintext);
    final cipher = List<int>.generate(plainBytes.length, (i) {
      final keyByte = keyBytes[i % keyBytes.length];
      final mask = (keyByte ^ ((i * 31) & 0xFF)) & 0xFF;
      return plainBytes[i] ^ mask;
    });
    final cipherB64 = base64UrlEncode(cipher);
    final mac = _computeMac('$nonceB64.$cipherB64');
    return '$_envelopeVersion.$nonceB64.$cipherB64.$mac';
  }

  static String? open(String envelope) {
    final parts = envelope.split('.');
    if (parts.length != 4 || parts[0] != _envelopeVersion) {
      return null;
    }
    final nonceB64 = parts[1];
    final cipherB64 = parts[2];
    final providedMac = parts[3];
    final expectedMac = _computeMac('$nonceB64.$cipherB64');
    if (!constantTimeEquals(providedMac, expectedMac)) {
      return null;
    }
    try {
      final cipher = base64Url.decode(cipherB64);
      final keyBytes = utf8.encode('$_masterKey::$nonceB64');
      final plainBytes = List<int>.generate(cipher.length, (i) {
        final keyByte = keyBytes[i % keyBytes.length];
        final mask = (keyByte ^ ((i * 31) & 0xFF)) & 0xFF;
        return cipher[i] ^ mask;
      });
      return utf8.decode(plainBytes);
    } catch (_) {
      return null;
    }
  }

  static String _computeMac(String payload) {
    return stretchSecret(payload, 'mac-v1');
  }

  static Random _safeRandom() {
    try {
      return Random.secure();
    } catch (_) {
      return Random();
    }
  }
}

class SaveviaDatabase {
  SaveviaDatabase._();

  static final SaveviaDatabase instance = SaveviaDatabase._();

  static const schemaVersion = 1;
  static const _schemaKey = 'savevia_db_schema_v1';
  static const _usersTableKey = 'savevia_db_users_v1';
  static const _sessionTableKey = 'savevia_db_session_v1';
  static const _schemesTableKey = 'savevia_db_custom_schemes_v1';
  static const _bookmarksTableKey = 'savevia_db_bookmarks_v1';
  static const _checklistTableKey = 'savevia_db_checklist_v1';
  static const _preferencesTableKey = 'savevia_db_preferences_v1';
  static const _activityTableKey = 'savevia_db_activity_v1';

  Future<SharedPreferences> _prefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_schemaKey)) {
      await prefs.setInt(_schemaKey, schemaVersion);
    }
    return prefs;
  }

  // Users & Session (sealed with integrity check)
  Future<List<StoredUserRecord>> readUsers() async {
    final prefs = await _prefs();
    final sealed = prefs.getString(_usersTableKey);
    if (sealed == null) return [];
    final opened = SecurityCodec.open(sealed);
    if (opened == null) return [];
    final list = jsonDecode(opened) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map(StoredUserRecord.fromJson)
        .toList();
  }

  Future<void> writeUsers(List<StoredUserRecord> users) async {
    final prefs = await _prefs();
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(_usersTableKey, SecurityCodec.seal(encoded));
  }

  Future<Map<String, dynamic>?> readSession() async {
    final prefs = await _prefs();
    final sealed = prefs.getString(_sessionTableKey);
    if (sealed == null) return null;
    final opened = SecurityCodec.open(sealed);
    if (opened == null) return null;
    return jsonDecode(opened) as Map<String, dynamic>;
  }

  Future<void> writeSession(Map<String, dynamic>? session) async {
    final prefs = await _prefs();
    if (session == null) {
      await prefs.remove(_sessionTableKey);
    } else {
      await prefs.setString(
        _sessionTableKey,
        SecurityCodec.seal(jsonEncode(session)),
      );
    }
  }

  // Custom Schemes Table
  Future<List<Map<String, dynamic>>> readCustomSchemes() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_schemesTableKey);
    if (raw == null) return [];
    final opened = SecurityCodec.open(raw);
    if (opened == null) return [];
    final list = jsonDecode(opened) as List<dynamic>;
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> writeCustomSchemes(List<Map<String, dynamic>> schemes) async {
    final prefs = await _prefs();
    await prefs.setString(
      _schemesTableKey,
      SecurityCodec.seal(jsonEncode(schemes)),
    );
  }

  // Bookmarks Table
  Future<List<String>?> readBookmarkedIds() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_bookmarksTableKey);
    if (raw == null) return null;
    final opened = SecurityCodec.open(raw);
    if (opened == null) return null;
    return List<String>.from(jsonDecode(opened) as List<dynamic>);
  }

  Future<void> writeBookmarkedIds(List<String> ids) async {
    final prefs = await _prefs();
    await prefs.setString(
      _bookmarksTableKey,
      SecurityCodec.seal(jsonEncode(ids)),
    );
  }

  // Checklist Table
  Future<DatabaseChecklistSnapshot?> readChecklist() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_checklistTableKey);
    if (raw == null) return null;
    final opened = SecurityCodec.open(raw);
    if (opened == null) return null;
    return DatabaseChecklistSnapshot.fromJson(
      jsonDecode(opened) as Map<String, dynamic>,
    );
  }

  Future<void> writeChecklist(DatabaseChecklistSnapshot snapshot) async {
    final prefs = await _prefs();
    await prefs.setString(
      _checklistTableKey,
      SecurityCodec.seal(jsonEncode(snapshot.toJson())),
    );
  }

  // Preferences Table
  Future<DatabasePreferencesSnapshot?> readPreferences() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_preferencesTableKey);
    if (raw == null) return null;
    final opened = SecurityCodec.open(raw);
    if (opened == null) return null;
    return DatabasePreferencesSnapshot.fromJson(
      jsonDecode(opened) as Map<String, dynamic>,
    );
  }

  Future<void> writePreferences(DatabasePreferencesSnapshot snapshot) async {
    final prefs = await _prefs();
    await prefs.setString(
      _preferencesTableKey,
      SecurityCodec.seal(jsonEncode(snapshot.toJson())),
    );
  }

  // Activity History Table
  Future<DatabaseActivitySnapshot?> readActivityHistory() async {
    final prefs = await _prefs();
    final raw = prefs.getString(_activityTableKey);
    if (raw == null) return null;
    final opened = SecurityCodec.open(raw);
    if (opened == null) return null;
    return DatabaseActivitySnapshot.fromJson(
      jsonDecode(opened) as Map<String, dynamic>,
    );
  }

  Future<void> writeActivityHistory(DatabaseActivitySnapshot snapshot) async {
    final prefs = await _prefs();
    await prefs.setString(
      _activityTableKey,
      SecurityCodec.seal(jsonEncode(snapshot.toJson())),
    );
  }

  Future<DatabaseStats> readStats({int defaultSchemesCount = 7}) async {
    final users = await readUsers();
    final customSchemes = await readCustomSchemes();
    final bookmarks = await readBookmarkedIds();
    final checklist = await readChecklist();
    final activity = await readActivityHistory();
    return DatabaseStats(
      usersCount: users.length,
      schemesCount: defaultSchemesCount + customSchemes.length,
      bookmarksCount: bookmarks?.length ?? 0,
      checklistItemsCount: (checklist?.completedSteps.length ?? 0) +
          (checklist?.readyDocuments.length ?? 0),
      activityEventsCount: activity?.events.length ?? 0,
    );
  }
}
