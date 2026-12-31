import 'package:material_ui/material_ui.dart';

import 'l10n/app_strings.dart';
import 'models/scheme_bookmark.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/schemes_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_store.dart';
import 'services/bookmark_store.dart';
import 'theme/app_theme.dart';

class SaveviaApp extends StatefulWidget {
  const SaveviaApp({
    super.key,
    this.store,
    this.authStore,
    this.showSplash = true,
    this.showOnboarding = true,
    this.showAuth = true,
  });

  final BookmarkStore? store;
  final AuthStore? authStore;
  final bool showSplash;
  final bool showOnboarding;
  final bool showAuth;

  @override
  State<SaveviaApp> createState() => _SaveviaAppState();
}

class _SaveviaAppState extends State<SaveviaApp> {
  late final BookmarkStore _store;
  late final AuthStore _authStore;
  late final bool _ownsStore;
  late final bool _ownsAuthStore;
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;
  late bool _showingSplash;
  late bool _onboardingDismissed;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
    _onboardingDismissed = !widget.showOnboarding;
    _ownsStore = widget.store == null;
    _ownsAuthStore = widget.authStore == null;
    _store = widget.store ?? BookmarkStore();
    _authStore = widget.authStore ?? AuthStore();
    if (!_store.isLoaded) {
      _store.loadFromDisk();
    }
    if (!_authStore.isLoaded) {
      _authStore.loadFromDisk();
    }
  }

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    if (_ownsAuthStore) {
      _authStore.dispose();
    }
    super.dispose();
  }

  void _openCategoryDirectory(SchemeCategory category) {
    _store.setBookmarkedOnly(false);
    _store.setSelectedCategory(category);
    setState(() => _selectedIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        store: _store,
        authStore: widget.showAuth ? _authStore : null,
        onExplore: () => setState(() => _selectedIndex = 1),
        onOpenBookmarks: () => setState(() => _selectedIndex = 2),
        onSelectCategory: _openCategoryDirectory,
      ),
      SchemesScreen(store: _store),
      HistoryScreen(
        store: _store,
        onExploreSchemes: () => setState(() => _selectedIndex = 1),
      ),
      GuideScreen(
        store: _store,
        authStore: widget.showAuth ? _authStore : null,
      ),
    ];

    return AnimatedBuilder(
      animation: Listenable.merge([_store, _authStore]),
      builder: (context, _) {
        final s = AppStrings.of(_store.selectedLanguage);
        final showOnboardingNow =
            !_showingSplash &&
            !_onboardingDismissed &&
            !_store.hasCompletedOnboarding;
        final showAuthNow =
            !_showingSplash &&
            !showOnboardingNow &&
            widget.showAuth &&
            !_authStore.isAuthenticated;

        final Widget activeHome;
        if (_showingSplash) {
          activeHome = SplashScreen(
            key: const ValueKey('splash'),
            language: _store.selectedLanguage,
            onFinished: () {
              if (mounted) {
                setState(() => _showingSplash = false);
              }
            },
          );
        } else if (showOnboardingNow) {
          activeHome = OnboardingScreen(
            key: const ValueKey('onboarding'),
            store: _store,
            onCompleted: () {
              _store.completeOnboarding();
              if (mounted) {
                setState(() => _onboardingDismissed = true);
              }
            },
          );
        } else if (showAuthNow) {
          activeHome = AuthScreen(
            key: const ValueKey('auth'),
            authStore: _authStore,
            bookmarkStore: _store,
          );
        } else {
          activeHome = Scaffold(
            key: const ValueKey('shell'),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey(_selectedIndex),
                child: destinations[_selectedIndex],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: s.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.explore_outlined),
                  selectedIcon: const Icon(Icons.explore_rounded),
                  label: s.navSchemes,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bookmarks_outlined),
                  selectedIcon: const Icon(Icons.bookmarks_rounded),
                  label: s.navSaved,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book_rounded),
                  label: s.navGuide,
                ),
              ],
            ),
          );
        }

        return MaterialApp(
          title: 'Savevia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: activeHome,
          ),
        );
      },
    );
  }
}
