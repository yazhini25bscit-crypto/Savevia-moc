import 'package:material_ui/material_ui.dart';

import '../models/app_language.dart';
import '../models/scheme_bookmark.dart';
import '../models/scheme_notification.dart';
import 'savevia_database.dart';

class BookmarkStore extends ChangeNotifier {
  BookmarkStore({
    List<SchemeBookmark>? initialSchemes,
    List<SchemeNotification>? initialNotifications,
    SaveviaDatabase? database,
  })  : _schemes = List<SchemeBookmark>.from(initialSchemes ?? kSampleSchemes),
        _notifications = List<SchemeNotification>.from(
          initialNotifications ?? kDefaultNotifications,
        ),
        _db = database ?? SaveviaDatabase.instance;

  final SaveviaDatabase _db;
  final List<SchemeBookmark> _schemes;
  final List<SchemeNotification> _notifications;
  final Set<String> _readyDocuments = {};
  final Set<String> _readyGuideDocuments = {'id-proof'};
  final List<String> _recentSchemeIds = [];
  final Map<String, ApplicationStage> _applicationStages = {};
  final List<ActivityRecord> _activityEvents = [];
  NotificationSettings _notificationSettings = const NotificationSettings();
  String _searchQuery = '';
  SchemeCategory? _selectedCategory;
  bool _bookmarkedOnly = false;
  bool _isLoaded = false;
  AppLanguage _selectedLanguage = AppLanguage.english;
  bool _hasCompletedOnboarding = false;

  List<SchemeBookmark> get schemes => List.unmodifiable(_schemes);
  List<ActivityRecord> get activityEvents => List.unmodifiable(_activityEvents);
  NotificationSettings get notificationSettings => _notificationSettings;
  List<SchemeNotification> get notifications => _notifications
      .where(
        (item) =>
            !item.isArchived &&
            _notificationSettings.isCategoryEnabled(item.category),
      )
      .toList();
  List<SchemeNotification> get notificationHistory =>
      List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      notifications.where((item) => !item.isRead).length;
  String get searchQuery => _searchQuery;
  SchemeCategory? get selectedCategory => _selectedCategory;
  bool get bookmarkedOnly => _bookmarkedOnly;
  bool get isLoaded => _isLoaded;
  AppLanguage get selectedLanguage => _selectedLanguage;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  Set<String> get readyGuideDocuments => Set.unmodifiable(_readyGuideDocuments);

  List<SchemeBookmark> get recentlyViewedSchemes {
    final result = <SchemeBookmark>[];
    for (final id in _recentSchemeIds) {
      final index = _schemes.indexWhere((s) => s.id == id);
      if (index != -1) {
        result.add(_schemes[index]);
      }
    }
    return result;
  }

  List<SchemeBookmark> get completedChecklistSchemes {
    return _schemes
        .where(
          (s) =>
              s.checklist.isNotEmpty &&
              s.completedStepsCount == s.checklist.length,
        )
        .toList();
  }

  ApplicationStage applicationStageFor(String schemeId) =>
      _applicationStages[schemeId] ?? ApplicationStage.saved;

  double schemeCombinedProgress(SchemeBookmark scheme) {
    final stageWeight = applicationStageFor(scheme.id).weight;
    final docPart = scheme.documentsRequired.isEmpty
        ? 1.0
        : documentProgress(scheme);
    final stepPart = scheme.checklist.isEmpty ? 1.0 : scheme.progress;
    return ((stageWeight * 0.4) + (docPart * 0.3) + (stepPart * 0.3)).clamp(
      0.0,
      1.0,
    );
  }

  double get overallApplicationProgress {
    final tracked = bookmarkedSchemes;
    if (tracked.isEmpty) return 0;
    final sum = tracked.fold<double>(
      0,
      (acc, scheme) => acc + schemeCombinedProgress(scheme),
    );
    return sum / tracked.length;
  }

  List<SchemeBookmark> get bookmarkedSchemes =>
      _schemes.where((scheme) => scheme.isBookmarked).toList();

  List<SchemeBookmark> searchSchemes(String rawQuery) {
    return _schemes.where((scheme) => scheme.matchesQuery(rawQuery)).toList();
  }

  List<SchemeBookmark> get filteredSchemes {
    return _schemes.where((scheme) {
      if (_bookmarkedOnly && !scheme.isBookmarked) {
        return false;
      }
      if (_selectedCategory != null && scheme.category != _selectedCategory) {
        return false;
      }
      return scheme.matchesQuery(_searchQuery);
    }).toList();
  }

  int get totalBookmarkedChecklistSteps => bookmarkedSchemes.fold(
        0,
        (total, scheme) => total + scheme.checklist.length,
      );

  int get completedBookmarkedChecklistSteps => bookmarkedSchemes.fold(
        0,
        (total, scheme) => total + scheme.completedStepsCount,
      );

  double get overallChecklistProgress {
    final total = totalBookmarkedChecklistSteps;
    if (total == 0) {
      return 0;
    }
    return completedBookmarkedChecklistSteps / total;
  }

  Future<void> loadFromDisk() async {
    try {
      final prefsSnap = await _db.readPreferences();
      if (prefsSnap != null) {
        _selectedLanguage = prefsSnap.language;
        _hasCompletedOnboarding = prefsSnap.onboardingCompleted;
        _notificationSettings = prefsSnap.notificationSettings;
      }

      final customList = await _db.readCustomSchemes();
      for (final decoded in customList) {
        final id = decoded['id'] as String? ?? '';
        if (id.isNotEmpty && !_schemes.any((item) => item.id == id)) {
          _schemes.insert(0, _customFromJson(decoded));
        }
      }

      final savedBookmarks = await _db.readBookmarkedIds();
      final checklistSnap = await _db.readChecklist();
      final completedSteps =
          (checklistSnap?.completedSteps ?? const []).toSet();
      if (checklistSnap != null) {
        _readyDocuments
          ..clear()
          ..addAll(checklistSnap.readyDocuments);
        _readyGuideDocuments
          ..clear()
          ..addAll(checklistSnap.guideDocuments);
      }

      final activitySnap = await _db.readActivityHistory();
      if (activitySnap != null) {
        _recentSchemeIds
          ..clear()
          ..addAll(activitySnap.recentSchemeIds);
        _applicationStages.clear();
        for (final entry in activitySnap.applicationStages.entries) {
          final stage = ApplicationStage.values.firstWhere(
            (item) => item.name == entry.value,
            orElse: () => ApplicationStage.saved,
          );
          _applicationStages[entry.key] = stage;
        }
        if (activitySnap.notifications.isNotEmpty) {
          _notifications
            ..clear()
            ..addAll(activitySnap.notifications);
        }
        _activityEvents
          ..clear()
          ..addAll(activitySnap.events);
      }

      for (var i = 0; i < _schemes.length; i++) {
        final scheme = _schemes[i];
        final isBookmarked = savedBookmarks != null
            ? savedBookmarks.contains(scheme.id)
            : scheme.isBookmarked;
        final updatedChecklist = scheme.checklist
            .map(
              (step) => step.copyWith(
                isCompleted: completedSteps.contains('${scheme.id}::${step.id}'),
              ),
            )
            .toList();
        _schemes[i] = scheme.copyWith(
          isBookmarked: isBookmarked,
          checklist: updatedChecklist,
        );
      }
    } catch (_) {
      // Fall back to in-memory defaults if storage is unavailable.
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  void setSelectedCategory(SchemeCategory? category) {
    if (_selectedCategory == category) {
      _selectedCategory = null;
    } else {
      _selectedCategory = category;
    }
    notifyListeners();
  }

  void setBookmarkedOnly(bool value) {
    if (_bookmarkedOnly == value) return;
    _bookmarkedOnly = value;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _bookmarkedOnly = false;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_selectedLanguage == language) return;
    _selectedLanguage = language;
    notifyListeners();
    await _persistPreferences();
  }

  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _persistPreferences();
  }

  Future<void> markNotificationRead(String notificationId) async {
    final index =
        _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
    await _persistState();
  }

  Future<void> markAllNotificationsRead() async {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
      await _persistState();
    }
  }

  Future<void> archiveNotification(String notificationId) async {
    final index =
        _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1) return;
    _notifications[index] = _notifications[index].copyWith(
      isRead: true,
      isArchived: true,
    );
    notifyListeners();
    await _persistState();
  }

  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    _notificationSettings = settings;
    notifyListeners();
    await _persistState();
  }

  Future<void> triggerLocalReminder({
    required SchemeBookmark scheme,
    NotificationCategory category = NotificationCategory.reminder,
    String? customMessage,
  }) async {
    final pendingDocs =
        scheme.documentsRequired.length - readyDocumentCount(scheme);
    final message = customMessage ??
        switch (category) {
          NotificationCategory.pendingDocument =>
            '$pendingDocs document(s) still pending for ${scheme.title}.',
          NotificationCategory.deadline =>
            'Deadline reminder (${_notificationSettings.reminderLeadDays}d lead): ${scheme.deadlineLabel} for ${scheme.title}.',
          NotificationCategory.schemeUpdate =>
            'Saved status checked for ${scheme.title} (${scheme.department}).',
          NotificationCategory.reminder =>
            'Reminder to complete next steps for ${scheme.title}.',
        };
    _notifications.insert(
      0,
      SchemeNotification(
        id: 'local-${DateTime.now().millisecondsSinceEpoch}',
        title: '${scheme.title} • ${category.label}',
        message: message,
        timeLabel: 'Just now',
        schemeId: scheme.id,
        category: category,
        isUrgent: category == NotificationCategory.deadline,
      ),
    );
    notifyListeners();
    await _persistState();
  }

  Future<int> syncPendingDocumentAlerts() async {
    if (!_notificationSettings.pendingDocumentsEnabled) return 0;
    var added = 0;
    for (final scheme in bookmarkedSchemes) {
      final pending =
          scheme.documentsRequired.length - readyDocumentCount(scheme);
      if (pending <= 0) continue;
      final alreadyActive = _notifications.any(
        (n) =>
            !n.isArchived &&
            n.schemeId == scheme.id &&
            n.category == NotificationCategory.pendingDocument,
      );
      if (!alreadyActive) {
        _notifications.insert(
          0,
          SchemeNotification(
            id: 'doc-sync-${scheme.id}-${DateTime.now().millisecondsSinceEpoch}',
            title: 'Pending Documents: ${scheme.title}',
            message:
                '$pending required document(s) remaining before application submission.',
            timeLabel: 'Just now',
            schemeId: scheme.id,
            category: NotificationCategory.pendingDocument,
          ),
        );
        added++;
      }
    }
    if (added > 0) {
      notifyListeners();
      await _persistState();
    }
    return added;
  }

  Future<void> clearNotificationHistory() async {
    if (_notifications.isEmpty) return;
    _notifications.clear();
    notifyListeners();
    await _persistState();
  }

  Future<void> setBookmarked(
    String schemeId, {
    required bool bookmarked,
  }) async {
    final index = _schemes.indexWhere((scheme) => scheme.id == schemeId);
    if (index == -1 || _schemes[index].isBookmarked == bookmarked) return;
    _schemes[index] = _schemes[index].copyWith(isBookmarked: bookmarked);
    _recordActivity(
      type: bookmarked ? 'bookmark_add' : 'bookmark_remove',
      schemeId: schemeId,
      summary: bookmarked
          ? 'Bookmarked ${_schemes[index].title}'
          : 'Removed ${_schemes[index].title} from bookmarks',
    );
    notifyListeners();
    await _persistState();
  }

  Future<void> addBookmark(String schemeId) =>
      setBookmarked(schemeId, bookmarked: true);

  Future<void> removeBookmark(String schemeId) =>
      setBookmarked(schemeId, bookmarked: false);

  Future<void> clearAllBookmarks() async {
    var changed = false;
    for (var i = 0; i < _schemes.length; i++) {
      if (_schemes[i].isBookmarked) {
        _schemes[i] = _schemes[i].copyWith(isBookmarked: false);
        changed = true;
      }
    }
    if (!changed) return;
    notifyListeners();
    await _persistState();
  }

  Future<void> toggleBookmark(String schemeId) async {
    final index = _schemes.indexWhere((scheme) => scheme.id == schemeId);
    if (index == -1) return;
    await setBookmarked(
      schemeId,
      bookmarked: !_schemes[index].isBookmarked,
    );
  }

  bool isDocumentReady(String schemeId, String documentName) {
    return _readyDocuments.contains('$schemeId::$documentName');
  }

  int readyDocumentCount(SchemeBookmark scheme) {
    return scheme.documentsRequired
        .where((doc) => isDocumentReady(scheme.id, doc))
        .length;
  }

  double documentProgress(SchemeBookmark scheme) {
    if (scheme.documentsRequired.isEmpty) return 0;
    return readyDocumentCount(scheme) / scheme.documentsRequired.length;
  }

  Future<void> toggleDocumentReady(String schemeId, String documentName) async {
    final key = '$schemeId::$documentName';
    if (_readyDocuments.contains(key)) {
      _readyDocuments.remove(key);
    } else {
      _readyDocuments.add(key);
    }
    notifyListeners();
    await _persistState();
  }

  bool isGuideDocumentReady(String docId) =>
      _readyGuideDocuments.contains(docId);

  Future<void> toggleGuideDocument(String docId) async {
    if (_readyGuideDocuments.contains(docId)) {
      _readyGuideDocuments.remove(docId);
    } else {
      _readyGuideDocuments.add(docId);
    }
    notifyListeners();
    await _persistState();
  }

  Future<void> recordSchemeView(String schemeId) async {
    _recentSchemeIds.remove(schemeId);
    _recentSchemeIds.insert(0, schemeId);
    if (_recentSchemeIds.length > 10) {
      _recentSchemeIds.removeRange(10, _recentSchemeIds.length);
    }
    _recordActivity(
      type: 'view',
      schemeId: schemeId,
      summary: 'Viewed $schemeId',
    );
    notifyListeners();
    await _persistState();
  }

  Future<void> setApplicationStage(
    String schemeId,
    ApplicationStage stage,
  ) async {
    if (_applicationStages[schemeId] == stage) return;
    _applicationStages[schemeId] = stage;
    _recordActivity(
      type: 'stage',
      schemeId: schemeId,
      summary: 'Updated stage to ${stage.label}',
    );
    notifyListeners();
    await _persistState();
  }

  Future<void> toggleChecklistStep(String schemeId, String stepId) async {
    final schemeIndex = _schemes.indexWhere((scheme) => scheme.id == schemeId);
    if (schemeIndex == -1) return;
    final scheme = _schemes[schemeIndex];
    final updatedSteps = scheme.checklist.map((step) {
      if (step.id == stepId) {
        return step.copyWith(isCompleted: !step.isCompleted);
      }
      return step;
    }).toList();
    _schemes[schemeIndex] = scheme.copyWith(checklist: updatedSteps);
    notifyListeners();
    await _persistState();
  }

  Future<void> addCustomScheme({
    required String title,
    required String department,
    required SchemeCategory category,
    required String summary,
    required String requirement,
    required String nextStep,
  }) async {
    final id = 'custom-${DateTime.now().millisecondsSinceEpoch}';
    final scheme = SchemeBookmark(
      id: id,
      title: title.trim(),
      department: department.trim().isEmpty
          ? 'Citizen Custom Bookmark'
          : department.trim(),
      category: category,
      summary: summary.trim(),
      benefitHighlight: 'Custom Citizen Bookmark',
      exampleUseCase:
          'Example: Saved personally so requirements and next actions stay organized in one place.',
      eligibility: [
        requirement.trim().isEmpty
            ? 'Check local eligibility criteria before applying'
            : requirement.trim(),
      ],
      documentsRequired: [
        'Government photo ID',
        'Address / income proof (if applicable)',
      ],
      nextSteps: [
        nextStep.trim().isEmpty
            ? 'Confirm office deadline and submit verification documents'
            : nextStep.trim(),
      ],
      checklist: [
        ChecklistStep(
          id: '$id-step-1',
          title: nextStep.trim().isEmpty
              ? 'Verify official scheme requirements'
              : nextStep.trim(),
          detail: 'Saved from your custom scheme bookmark entry.',
        ),
      ],
      deadlineLabel: 'Custom reminder',
      isBookmarked: true,
      isCustom: true,
    );
    _schemes.insert(0, scheme);
    notifyListeners();
    await _persistState();
  }

  void _recordActivity({
    required String type,
    required String schemeId,
    required String summary,
  }) {
    _activityEvents.insert(
      0,
      ActivityRecord(
        id: 'act-${DateTime.now().microsecondsSinceEpoch}',
        type: type,
        schemeId: schemeId,
        summary: summary,
        timestampIso: DateTime.now().toIso8601String(),
      ),
    );
    if (_activityEvents.length > 50) {
      _activityEvents.removeRange(50, _activityEvents.length);
    }
  }

  Future<void> _persistPreferences() async {
    try {
      await _db.writePreferences(
        DatabasePreferencesSnapshot(
          language: _selectedLanguage,
          onboardingCompleted: _hasCompletedOnboarding,
          notificationSettings: _notificationSettings,
        ),
      );
    } catch (_) {
      // Ignore persistence failures in restricted test environments.
    }
  }

  Future<void> _persistState() async {
    try {
      final bookmarkedIds = _schemes
          .where((scheme) => scheme.isBookmarked)
          .map((scheme) => scheme.id)
          .toList();
      final completedKeys = <String>[];
      for (final scheme in _schemes) {
        for (final step in scheme.checklist) {
          if (step.isCompleted) {
            completedKeys.add('${scheme.id}::${step.id}');
          }
        }
      }
      final customEncoded = _schemes
          .where((scheme) => scheme.isCustom)
          .map(_customToJson)
          .toList();

      await _db.writeBookmarkedIds(bookmarkedIds);
      await _db.writeChecklist(
        DatabaseChecklistSnapshot(
          completedSteps: completedKeys,
          readyDocuments: _readyDocuments.toList(),
          guideDocuments: _readyGuideDocuments.toList(),
        ),
      );
      await _db.writeCustomSchemes(customEncoded);
      await _db.writeActivityHistory(
        DatabaseActivitySnapshot(
          recentSchemeIds: List<String>.from(_recentSchemeIds),
          applicationStages: _applicationStages.map(
            (key, value) => MapEntry(key, value.name),
          ),
          notifications: List<SchemeNotification>.from(_notifications),
          events: List<ActivityRecord>.from(_activityEvents),
        ),
      );
      await _persistPreferences();
    } catch (_) {
      // Ignore persistence failures in restricted test environments.
    }
  }

  Map<String, dynamic> _customToJson(SchemeBookmark scheme) => {
        'id': scheme.id,
        'title': scheme.title,
        'department': scheme.department,
        'category': scheme.category.name,
        'summary': scheme.summary,
        'requirement':
            scheme.eligibility.isEmpty ? '' : scheme.eligibility.first,
        'nextStep': scheme.nextSteps.isEmpty ? '' : scheme.nextSteps.first,
      };

  SchemeBookmark _customFromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? '';
    final category = SchemeCategory.values.firstWhere(
      (item) => item.name == categoryName,
      orElse: () => SchemeCategory.education,
    );
    final id = json['id'] as String;
    final requirement = json['requirement'] as String? ?? '';
    final nextStep = json['nextStep'] as String? ?? '';
    return SchemeBookmark(
      id: id,
      title: json['title'] as String? ?? 'Custom Scheme',
      department: json['department'] as String? ?? 'Citizen Custom Bookmark',
      category: category,
      summary: json['summary'] as String? ?? '',
      benefitHighlight: 'Custom Citizen Bookmark',
      exampleUseCase:
          'Example: Saved personally so requirements and next actions stay organized in one place.',
      eligibility: [
        requirement.isEmpty
            ? 'Check local eligibility criteria before applying'
            : requirement,
      ],
      documentsRequired: [
        'Government photo ID',
        'Address / income proof (if applicable)',
      ],
      nextSteps: [
        nextStep.isEmpty
            ? 'Confirm office deadline and submit verification documents'
            : nextStep,
      ],
      checklist: [
        ChecklistStep(
          id: '$id-step-1',
          title: nextStep.isEmpty
              ? 'Verify official scheme requirements'
              : nextStep,
          detail: 'Saved from your custom scheme bookmark entry.',
        ),
      ],
      deadlineLabel: 'Custom reminder',
      isBookmarked: true,
      isCustom: true,
    );
  }
}
