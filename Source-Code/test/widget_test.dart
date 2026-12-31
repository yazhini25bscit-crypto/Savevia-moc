import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/app_language.dart';
import 'package:rainwater_calculator/models/scheme_bookmark.dart';
import 'package:rainwater_calculator/screens/scheme_detail_screen.dart';
import 'package:rainwater_calculator/services/auth_store.dart';
import 'package:rainwater_calculator/services/bookmark_store.dart';
import 'package:rainwater_calculator/services/savevia_database.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> scrollTo(
    WidgetTester tester,
    Finder finder, {
    Finder? scrollable,
    double delta = 250,
  }) async {
    await tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: scrollable ?? find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Animated Savevia splash screen shows tagline and enters onboarding',
    (tester) async {
      final store = BookmarkStore();
      await tester.pumpWidget(SaveviaApp(store: store));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Savevia'), findsOneWidget);
      expect(find.text('Government schemes made simple'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(
        find.text('Search & Bookmark Government Schemes'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Three onboarding slides support language selection and transition to auth',
    (tester) async {
      final store = BookmarkStore();
      final authStore = AuthStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          authStore: authStore,
          showSplash: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Search & Bookmark Government Schemes'),
        findsOneWidget,
      );
      expect(find.text('Choose Language'), findsOneWidget);

      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('மொழியைத் தேர்ந்தெடுக்கவும்'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.text('Choose Language'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(
        find.text('Understand Eligibility with Clear Examples'),
        findsOneWidget,
      );

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(
        find.text('Track Documents & Next Steps Effortlessly'),
        findsOneWidget,
      );

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Savevia'), findsOneWidget);
    },
  );

  testWidgets(
    'Authentication validates fields, supports registration, password reset, and guest login',
    (tester) async {
      final store = BookmarkStore();
      final authStore = AuthStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          authStore: authStore,
          showSplash: false,
          showOnboarding: false,
        ),
      );
      await tester.pumpAndSettle();

      // Validation check on empty Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);

      // Register a new account
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth-name-field')),
        'Asha Devi',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-email-field')),
        'asha@savevia.org',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password-field')),
        'Guide2026',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-confirm-field')),
        'Guide2026',
      );
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Explore Schemes'), findsOneWidget);
      expect(find.text('Asha'), findsOneWidget);

      // Open Profile & Settings, verify settings/privacy, and sign out
      await tester.tap(find.text('Asha'));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Settings'), findsOneWidget);
      await scrollTo(
        tester,
        find.byKey(const ValueKey('profile-logout-btn')),
      );
      await tester.tap(find.byKey(const ValueKey('profile-logout-btn')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Savevia'), findsOneWidget);

      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth-email-field')),
        'asha@savevia.org',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-password-field')),
        'Updated99',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth-confirm-field')),
        'Updated99',
      );
      await tester.tap(find.text('Reset Password'));
      await tester.pumpAndSettle();
      expect(
        find.text('Password updated. Sign in with your new password.'),
        findsOneWidget,
      );

      // Guest login
      final guestBtn = find.widgetWithText(OutlinedButton, 'Continue as Guest');
      await scrollTo(tester, guestBtn);
      await tester.tap(guestBtn);
      await tester.pumpAndSettle();
      expect(find.text('Explore Schemes'), findsOneWidget);
      expect(find.text('Guest'), findsOneWidget);
    },
  );

  testWidgets(
    'Home dashboard displays search, categories, saved, popular schemes, and notifications',
    (tester) async {
      final store = BookmarkStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('home-search-field')), findsOneWidget);

      // Open notifications sheet and mark all read
      await tester.tap(find.byKey(const ValueKey('home-notifications-btn')));
      await tester.pumpAndSettle();
      expect(find.text('Scheme Notifications'), findsOneWidget);
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text('0 unread reminders'), findsOneWidget);

      // Dismiss sheet and filter from Home search bar
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('home-search-field')),
        'Drip',
      );
      await tester.pumpAndSettle();
      expect(find.text('Search Results'), findsOneWidget);
      expect(find.text('Micro-Irrigation & Drip Subsidy'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();

      await scrollTo(tester, find.text('Categories'));
      expect(find.text('Categories'), findsOneWidget);
      await scrollTo(tester, find.text('Saved Schemes'));
      expect(find.text('Saved Schemes'), findsOneWidget);
      await scrollTo(tester, find.text('Popular Schemes'));
      expect(find.text('Popular Schemes'), findsOneWidget);
    },
  );

  testWidgets('Savevia shell renders navigation and blue-green home banner', (
    tester,
  ) async {
    final store = BookmarkStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Savevia'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Schemes'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Explore Schemes'), findsOneWidget);
  });

  testWidgets('Scheme search filters by name, category, department, and keywords', (
    tester,
  ) async {
    final store = BookmarkStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schemes'));
    await tester.pumpAndSettle();

    expect(find.text('Scheme Directory'), findsOneWidget);
    final searchField = find.byKey(const ValueKey('directory-search-field'));

    // Search by scheme name
    await tester.enterText(searchField, 'Scholarship');
    await tester.pumpAndSettle();
    expect(find.text('Post-Matric Merit Scholarship'), findsOneWidget);
    expect(find.text('Citizen Health Shield Cover'), findsNothing);

    // Search by category
    await tester.enterText(searchField, 'Healthcare');
    await tester.pumpAndSettle();
    expect(find.text('Citizen Health Shield Cover'), findsOneWidget);
    expect(find.text('Post-Matric Merit Scholarship'), findsNothing);

    // Search by department
    await tester.enterText(searchField, 'Social Welfare');
    await tester.pumpAndSettle();
    expect(find.text('Senior Citizen Monthly Support'), findsOneWidget);
    expect(find.text('Citizen Health Shield Cover'), findsNothing);

    // Search by multi-word keywords
    await tester.enterText(searchField, 'farmer borewell');
    await tester.pumpAndSettle();
    expect(find.text('Micro-Irrigation & Drip Subsidy'), findsOneWidget);
    expect(find.text('Senior Citizen Monthly Support'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Saved'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved & Checklist'), findsOneWidget);
    expect(find.text('Application Readiness'), findsOneWidget);
  });

  testWidgets('All seven citizen categories exist and filter schemes', (
    tester,
  ) async {
    final store = BookmarkStore();
    await tester.pumpWidget(
      SaveviaApp(
        store: store,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Schemes'));
    await tester.pumpAndSettle();

    // Verify all 7 categories are visible on Home/Directory or present in SchemeCategory
    final categoryLabels = store.schemes.map((s) => s.category.label).toSet();
    expect(
      categoryLabels,
      containsAll(const [
        'Education',
        'Agriculture',
        'Healthcare',
        'Women',
        'Employment',
        'Housing',
        'Senior Citizen',
      ]),
    );

    final womenChip = find.widgetWithText(FilterChip, 'Women');
    await tester.ensureVisible(womenChip);
    await tester.tap(womenChip);
    await tester.pumpAndSettle();
    expect(find.text('Women Self-Help & Enterprise Grant'), findsOneWidget);

    // Verify listing card displays department, description, eligibility, and bookmark toggle
    expect(
      find.text('DAY-NRLM & Lakhpati Didi • Ministry of Rural Development'),
      findsOneWidget,
    );
    expect(find.text('Eligibility'), findsOneWidget);
    expect(
      find.text('Woman residing in a rural household in India'),
      findsOneWidget,
    );
    expect(find.text('Bookmark'), findsOneWidget);
    await tester.tap(find.text('Bookmark'));
    await tester.pumpAndSettle();
    expect(find.text('Bookmarked'), findsOneWidget);

    // Open Scheme Details and verify all required sections
    await tester.ensureVisible(find.text('Women Self-Help & Enterprise Grant'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Women Self-Help & Enterprise Grant'));
    await tester.pumpAndSettle();
    final detailScrollable = find.descendant(
      of: find.byType(SchemeDetailScreen),
      matching: find.byType(Scrollable),
    );
    expect(find.text('Benefits'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('Eligibility'),
      scrollable: detailScrollable.first,
    );
    expect(find.text('Eligibility'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('Required Documents'),
      scrollable: detailScrollable.first,
    );
    expect(find.text('Required Documents'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('Application Steps'),
      scrollable: detailScrollable.first,
    );
    expect(find.text('Application Steps'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('Official Links'),
      scrollable: detailScrollable.first,
    );
    expect(find.text('Official Links'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('https://aajeevika.gov.in'),
      scrollable: detailScrollable.first,
    );
    expect(find.text('https://aajeevika.gov.in'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('Verification Dates'),
      scrollable: detailScrollable.first,
    );
    expect(find.text('Verification Dates'), findsOneWidget);
    await scrollTo(
      tester,
      find.text('BMMU & CLF SHG Grading Review'),
      scrollable: detailScrollable.first,
    );
    expect(find.text('BMMU & CLF SHG Grading Review'), findsOneWidget);
  });

  testWidgets(
    'Bookmark add and remove persist across BookmarkStore reloads',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = BookmarkStore();
      await store.loadFromDisk();

      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      // Add bookmark for Women Self-Help & Enterprise Grant
      await store.addBookmark('women-enterprise-grant');
      await tester.pumpAndSettle();

      final reloadedAfterAdd = BookmarkStore();
      await reloadedAfterAdd.loadFromDisk();
      expect(
        reloadedAfterAdd.bookmarkedSchemes.any(
          (s) => s.id == 'women-enterprise-grant',
        ),
        isTrue,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Saved'),
        ),
      );
      await tester.pumpAndSettle();
      await scrollTo(
        tester,
        find.text('Women Self-Help & Enterprise Grant'),
      );
      expect(find.text('Women Self-Help & Enterprise Grant'), findsOneWidget);

      final removeWomenBtn = find.descendant(
        of: find.byKey(const ValueKey('saved-women-enterprise-grant')),
        matching: find.byTooltip('Remove bookmark'),
      );
      await scrollTo(tester, removeWomenBtn);
      await tester.tap(removeWomenBtn);
      await tester.pumpAndSettle();

      final reloadedAfterRemove = BookmarkStore();
      await reloadedAfterRemove.loadFromDisk();
      expect(
        reloadedAfterRemove.bookmarkedSchemes.any(
          (s) => s.id == 'women-enterprise-grant',
        ),
        isFalse,
      );
    },
  );

  testWidgets(
    'Saved schemes page supports search, category/readiness filters, and clear all',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = BookmarkStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Saved'),
        ),
      );
      await tester.pumpAndSettle();

      // Search within saved schemes
      await tester.enterText(
        find.byKey(const ValueKey('saved-search-field')),
        'Health',
      );
      await tester.pumpAndSettle();
      expect(find.text('Citizen Health Shield Cover'), findsOneWidget);
      expect(find.text('Post-Matric Merit Scholarship'), findsNothing);

      await tester.tap(find.text('Reset filters').first);
      await tester.pumpAndSettle();
      expect(find.text('Post-Matric Merit Scholarship'), findsOneWidget);

      // Filter by Ready (none complete yet -> empty filter state)
      await tester.tap(find.widgetWithText(ChoiceChip, 'Ready'));
      await tester.pumpAndSettle();
      expect(find.text('No saved schemes match filters'), findsOneWidget);

      await tester.tap(find.text('Reset filters').first);
      await tester.pumpAndSettle();

      // Clear all saved schemes via confirmation dialog
      await tester.tap(find.text('Clear all'));
      await tester.pumpAndSettle();
      expect(find.text('Clear all saved schemes?'), findsOneWidget);
      await tester.tap(find.text('Remove All'));
      await tester.pumpAndSettle();
      expect(find.text('No schemes bookmarked yet'), findsOneWidget);
    },
  );

  testWidgets(
    'Eligibility checker evaluates age, income, occupation, and state',
    (tester) async {
      final store = BookmarkStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      await scrollTo(
        tester,
        find.byKey(const ValueKey('home-eligibility-card')),
      );
      await tester.tap(find.byKey(const ValueKey('home-eligibility-card')));
      await tester.pumpAndSettle();
      expect(find.text('Quick Citizen Eligibility Check'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('eligibility-age-field')),
        '20',
      );
      await tester.enterText(
        find.byKey(const ValueKey('eligibility-income-field')),
        '180000',
      );
      final runCheckBtn = find.byKey(
        const ValueKey('run-eligibility-check-btn'),
      );
      await tester.ensureVisible(runCheckBtn);
      await tester.pumpAndSettle();
      await tester.tap(runCheckBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('schemes match your profile'), findsOneWidget);
      expect(find.text('Eligible'), findsWidgets);
      expect(find.text('Post-Matric Merit Scholarship'), findsOneWidget);
    },
  );

  testWidgets(
    'Document checklists update completion status and auto-save across reloads',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = BookmarkStore();
      await store.loadFromDisk();

      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      // Open Post-Matric Merit Scholarship detail page
      await scrollTo(tester, find.text('Popular Schemes'));
      final meritCard = find.text('Post-Matric Merit Scholarship').last;
      await tester.ensureVisible(meritCard);
      await tester.pumpAndSettle();
      await tester.tap(meritCard);
      await tester.pumpAndSettle();

      final detailScrollable = find
          .descendant(
            of: find.byType(SchemeDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await scrollTo(
        tester,
        find.text('Required Documents'),
        scrollable: detailScrollable,
      );
      expect(find.text('0/4'), findsOneWidget);
      final firstDoc = find.text('Aadhaar Card (for OTR & face/biometric auth)');
      await scrollTo(
        tester,
        firstDoc,
        scrollable: detailScrollable,
      );
      await tester.tap(firstDoc);
      await tester.pumpAndSettle();
      await scrollTo(
        tester,
        find.text('Required Documents'),
        scrollable: detailScrollable,
        delta: -250,
      );
      expect(find.text('1/4'), findsOneWidget);

      // Verify automatic progress saving persists across a fresh store load
      final reloaded = BookmarkStore();
      await reloaded.loadFromDisk();
      final merit = reloaded.schemes.firstWhere(
        (s) => s.id == 'merit-scholarship',
      );
      expect(reloaded.readyDocumentCount(merit), 1);
      expect(
        reloaded.isDocumentReady(
          'merit-scholarship',
          'Aadhaar Card (for OTR & face/biometric auth)',
        ),
        isTrue,
      );
    },
  );

  testWidgets(
    'Citizen Guide shows step-by-step application instructions and official portal links',
    (tester) async {
      final store = BookmarkStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guide'));
      await tester.pumpAndSettle();

      final guideScrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Step-by-Step Application Instructions'),
        300,
        scrollable: guideScrollable,
      );
      expect(
        find.text('Step-by-Step Application Instructions'),
        findsOneWidget,
      );
      expect(find.text('Check Eligibility & Scheme Rules'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Official Government Portals'),
        300,
        scrollable: guideScrollable,
      );
      expect(find.text('Official Government Portals'), findsOneWidget);
      expect(find.text('https://www.myscheme.gov.in'), findsOneWidget);
    },
  );

  testWidgets(
    'Activity Tracker records recently viewed schemes, completed checklists, and application progress',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = BookmarkStore();
      await store.loadFromDisk();

      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      // Open a scheme to record it as recently viewed and complete its steps
      await scrollTo(tester, find.text('Popular Schemes'));
      final meritCard = find.text('Post-Matric Merit Scholarship').last;
      await tester.ensureVisible(meritCard);
      await tester.pumpAndSettle();
      await tester.tap(meritCard);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Submitted'));
      await tester.pumpAndSettle();

      // Complete all 3 checklist steps
      await store.toggleChecklistStep('merit-scholarship', 'ms-1');
      await store.toggleChecklistStep('merit-scholarship', 'ms-2');
      await store.toggleChecklistStep('merit-scholarship', 'ms-3');
      await tester.pumpAndSettle();

      // Return Home and open Activity Tracker
      await tester.pageBack();
      await tester.pumpAndSettle();

      await scrollTo(
        tester,
        find.byKey(const ValueKey('home-activity-card')),
        delta: -250,
      );
      await tester.tap(find.byKey(const ValueKey('home-activity-card')));
      await tester.pumpAndSettle();

      expect(find.text('Citizen Progress Overview'), findsOneWidget);
      expect(find.text('Application Progress'), findsOneWidget);
      expect(find.text('Completed Checklists'), findsOneWidget);
      expect(find.text('Recently Viewed Schemes'), findsOneWidget);
      expect(find.text('Post-Matric Merit Scholarship'), findsWidgets);

      // Verify persistence across store reload
      final reloaded = BookmarkStore();
      await reloaded.loadFromDisk();
      expect(
        reloaded.recentlyViewedSchemes.any((s) => s.id == 'merit-scholarship'),
        isTrue,
      );
      expect(
        reloaded.applicationStageFor('merit-scholarship').label,
        'Submitted',
      );
    },
  );

  testWidgets(
    'Notifications center supports reminders, settings toggles, and history persistence',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = BookmarkStore();
      await store.loadFromDisk();

      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home-notifications-btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings, History & All Alerts'));
      await tester.pumpAndSettle();

      expect(find.text('Trigger Reminder'), findsOneWidget);
      await tester.tap(find.text('Trigger Reminder'));
      await tester.pumpAndSettle();

      // Open Settings tab and toggle Deadlines off
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Submission Deadlines'), findsOneWidget);
      await tester.tap(find.text('Submission Deadlines'));
      await tester.pumpAndSettle();

      // Open History tab
      await tester.tap(find.textContaining('History ('));
      await tester.pumpAndSettle();
      expect(find.text('Scholarship Submission Deadline'), findsOneWidget);

      final reloaded = BookmarkStore();
      await reloaded.loadFromDisk();
      expect(reloaded.notificationSettings.deadlinesEnabled, isFalse);
      expect(reloaded.notificationHistory.length, greaterThanOrEqualTo(5));
    },
  );

  testWidgets(
    'Tamil and English localization updates screens, menus, buttons, notifications, and saves preference',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = BookmarkStore();
      await store.loadFromDisk();

      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Tamil from Home header
      await tester.tap(find.byKey(const ValueKey('home-language-toggle')));
      await tester.pumpAndSettle();

      // Bottom navigation menus & dashboard buttons/headings switch to Tamil
      expect(find.text('முகப்பு'), findsOneWidget);
      expect(find.text('திட்டங்கள்'), findsOneWidget);
      expect(find.text('சேமித்தவை'), findsOneWidget);
      expect(find.text('வழிகாட்டி'), findsOneWidget);
      expect(find.text('திட்டங்களைப் பார்'), findsOneWidget);

      // Notifications sheet switches to Tamil
      await tester.tap(find.byKey(const ValueKey('home-notifications-btn')));
      await tester.pumpAndSettle();
      expect(find.text('திட்ட அறிவிப்புகள்'), findsOneWidget);
      expect(find.text('கல்வி உதவித்தொகை கடைசி நாள்'), findsWidgets);

      // Verify language preference persisted in SharedPreferences
      final reloaded = BookmarkStore();
      await reloaded.loadFromDisk();
      expect(reloaded.selectedLanguage, AppLanguage.tamil);

      // Close sheet, verify Tamil popular schemes heading, then switch back to English via Citizen Guide
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.text('பிரபல திட்டங்கள்'));
      expect(find.text('பிரபல திட்டங்கள்'), findsOneWidget);
      await tester.tap(find.text('வழிகாட்டி'));
      await tester.pumpAndSettle();
      expect(find.text('மொழி விருப்பம்'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('guide-lang-en')));
      await tester.pumpAndSettle();
      expect(find.text('Citizen Guide'), findsOneWidget);
      expect(find.text('Language Preference'), findsOneWidget);
    },
  );

  testWidgets(
    'Scheme Comparison compares benefits, eligibility, documents, and application process',
    (tester) async {
      final store = BookmarkStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      await scrollTo(
        tester,
        find.byKey(const ValueKey('home-compare-card')),
      );
      await tester.tap(find.byKey(const ValueKey('home-compare-card')));
      await tester.pumpAndSettle();

      expect(find.text('Compare Schemes'), findsWidgets);
      expect(find.text('Benefits'), findsOneWidget);
      expect(find.text('Post-Matric Merit Scholarship'), findsWidgets);
      expect(find.text('Citizen Health Shield Cover'), findsWidgets);

      // Swap compared schemes cleanly
      await tester.tap(find.text('Swap'));
      await tester.pumpAndSettle();

      await scrollTo(tester, find.text('Eligibility'));
      expect(find.text('Eligibility'), findsOneWidget);
      await scrollTo(tester, find.text('Documents'));
      expect(find.text('Documents'), findsOneWidget);
      await scrollTo(tester, find.text('Application Process'));
      expect(find.text('Application Process'), findsOneWidget);
    },
  );

  testWidgets(
    'Help and FAQ section displays searchable bilingual Q&A in English and Tamil',
    (tester) async {
      final store = BookmarkStore();
      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          showSplash: false,
          showOnboarding: false,
          showAuth: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guide'));
      await tester.pumpAndSettle();

      final guideScrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Help & FAQ'),
        350,
        scrollable: guideScrollable,
      );
      expect(find.text('Help & FAQ'), findsOneWidget);
      expect(find.text('Citizen Support & e-Sevai Help'), findsOneWidget);

      final firstEnglishFaq = find.text(
        'Does Savevia store my bookmarks and checklists offline?',
      );
      await scrollTo(
        tester,
        firstEnglishFaq,
        scrollable: guideScrollable,
      );
      await tester.tap(firstEnglishFaq);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('saved locally on your device for offline access'),
        findsOneWidget,
      );

      // Switch to Tamil and verify Help & FAQ switches to Tamil
      await store.setLanguage(AppLanguage.tamil);
      await tester.pumpAndSettle();
      expect(
        find.text('உதவி & அடிக்கடி கேட்கப்படும் கேள்விகள்'),
        findsOneWidget,
      );
      expect(find.text('குடிமக்கள் சேவை & இ-சேவை உதவி'), findsOneWidget);
    },
  );

  test(
    'SaveviaDatabase seals records against tampering and persists all 6 tables',
    () async {
      SharedPreferences.setMockInitialValues({});
      final sealed = SecurityCodec.seal('{"secret":"savevia"}');
      expect(sealed.startsWith('sv1.'), isTrue);
      expect(SecurityCodec.open(sealed), '{"secret":"savevia"}');
      expect(SecurityCodec.open('${sealed}tamper'), isNull);

      final auth = AuthStore();
      await auth.loadFromDisk();
      final regErr = await auth.register(
        fullName: 'Kaviya',
        email: 'kaviya@savevia.in',
        password: 'Vault2026',
      );
      expect(regErr, isNull);

      final store = BookmarkStore();
      await store.loadFromDisk();
      await store.addCustomScheme(
        title: 'Clean Solar Grant',
        department: 'Energy Dept',
        category: SchemeCategory.housing,
        summary: 'Rooftop solar subsidy',
        requirement: 'Residential meter',
        nextStep: 'Submit utility bill',
      );
      await store.toggleDocumentReady(
        'merit-scholarship',
        'Aadhaar Card (for OTR & face/biometric auth)',
      );
      await store.setLanguage(AppLanguage.tamil);
      await store.recordSchemeView('merit-scholarship');

      final authReloaded = AuthStore();
      await authReloaded.loadFromDisk();
      expect(authReloaded.currentUser?.email, 'kaviya@savevia.in');

      final storeReloaded = BookmarkStore();
      await storeReloaded.loadFromDisk();
      expect(
        storeReloaded.schemes.any((s) => s.title == 'Clean Solar Grant'),
        isTrue,
      );
      expect(
        storeReloaded.bookmarkedSchemes.any(
          (s) => s.title == 'Clean Solar Grant',
        ),
        isTrue,
      );
      expect(
        storeReloaded.isDocumentReady(
          'merit-scholarship',
          'Aadhaar Card (for OTR & face/biometric auth)',
        ),
        isTrue,
      );
      expect(storeReloaded.selectedLanguage, AppLanguage.tamil);
      expect(storeReloaded.activityEvents, isNotEmpty);

      final stats = await SaveviaDatabase.instance.readStats();
      expect(stats.usersCount, greaterThanOrEqualTo(2));
      expect(stats.bookmarksCount, greaterThanOrEqualTo(1));
      expect(stats.checklistItemsCount, greaterThanOrEqualTo(1));
      expect(stats.activityEventsCount, greaterThanOrEqualTo(1));
    },
  );

  testWidgets(
    'Profile & Settings supports profile editing, language selection, notifications, privacy policy, and logout',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final authStore = AuthStore();
      await authStore.loadFromDisk();
      await authStore.register(
        fullName: 'Meena',
        email: 'meena@savevia.in',
        password: 'Savevia99',
      );
      final store = BookmarkStore();
      await store.loadFromDisk();

      await tester.pumpWidget(
        SaveviaApp(
          store: store,
          authStore: authStore,
          showSplash: false,
          showOnboarding: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Meena'));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Settings'), findsOneWidget);

      // Edit profile name
      await tester.enterText(
        find.byKey(const ValueKey('profile-name-field')),
        'Meena Sundar',
      );
      await tester.tap(find.byKey(const ValueKey('save-profile-btn')));
      await tester.pumpAndSettle();
      expect(find.text('Profile updated and saved.'), findsOneWidget);
      expect(authStore.currentUser?.name, 'Meena Sundar');

      // Switch language to Tamil in Profile & Settings
      await scrollTo(
        tester,
        find.byKey(const ValueKey('profile-lang-ta')),
      );
      await tester.tap(find.byKey(const ValueKey('profile-lang-ta')));
      await tester.pumpAndSettle();
      expect(find.text('சுயவிவரம் & அமைப்புகள்'), findsOneWidget);

      // Open Privacy Policy dialog
      await scrollTo(
        tester,
        find.byKey(const ValueKey('privacy-policy-tile')),
      );
      await tester.tap(find.byKey(const ValueKey('privacy-policy-tile')));
      await tester.pumpAndSettle();
      expect(find.text('தனியுரிமைக் கொள்கை'), findsWidgets);
      await tester.tap(find.text('மூடு'));
      await tester.pumpAndSettle();

      // Logout returns to Auth screen
      await scrollTo(
        tester,
        find.byKey(const ValueKey('profile-logout-btn')),
      );
      await tester.tap(find.byKey(const ValueKey('profile-logout-btn')));
      await tester.pumpAndSettle();
      expect(authStore.isAuthenticated, isFalse);
    },
  );
}
