import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/app_language.dart';
import '../models/scheme_bookmark.dart';
import '../services/auth_store.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/gradient_hero_banner.dart';
import '../widgets/notifications_sheet.dart';
import '../widgets/scheme_card.dart';
import 'activity_tracker_screen.dart';
import 'eligibility_checker_screen.dart';
import 'notifications_screen.dart';
import 'profile_settings_screen.dart';
import 'scheme_comparison_screen.dart';
import 'scheme_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    this.authStore,
    required this.onExplore,
    required this.onOpenBookmarks,
    required this.onSelectCategory,
  });

  final BookmarkStore store;
  final AuthStore? authStore;
  final VoidCallback onExplore;
  final VoidCallback onOpenBookmarks;
  final ValueChanged<SchemeCategory> onSelectCategory;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _homeQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSchemeDetail(String schemeId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeDetailScreen(
          store: widget.store,
          schemeId: schemeId,
        ),
      ),
    );
  }

  void _openEligibilityChecker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EligibilityCheckerScreen(store: widget.store),
      ),
    );
  }

  void _openActivityTracker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityTrackerScreen(store: widget.store),
      ),
    );
  }

  void _openSchemeComparison() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeComparisonScreen(store: widget.store),
      ),
    );
  }

  void _openNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => NotificationsSheet(
        store: widget.store,
        onSelectScheme: _openSchemeDetail,
        onOpenFullCenter: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NotificationsScreen(store: widget.store),
            ),
          );
        },
      ),
    );
  }

  void _submitSearchToDirectory(String value) {
    widget.store.setBookmarkedOnly(false);
    widget.store.setSearchQuery(value);
    widget.onExplore();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final lang = widget.store.selectedLanguage;
        final s = AppStrings.of(lang);
        final query = _homeQuery.trim().toLowerCase();
        final savedSchemes = widget.store.bookmarkedSchemes;
        final popularSchemes = query.isEmpty
            ? widget.store.schemes.take(3).toList()
            : widget.store.searchSchemes(_homeQuery);
        final unreadCount = widget.store.unreadNotificationCount;
        final latestNotice = widget.store.notifications.isEmpty
            ? null
            : widget.store.notifications.first;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            children: [
              FadeSlideIn(
                index: 0,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppGradients.blueGreenButton,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.pureWhite,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.appName,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            s.appSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ActionChip(
                      key: const ValueKey('home-language-toggle'),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => widget.store.setLanguage(
                        lang == AppLanguage.tamil
                            ? AppLanguage.english
                            : AppLanguage.tamil,
                      ),
                      label: Text(
                        lang == AppLanguage.tamil ? 'EN' : 'தமிழ்',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _NotificationBellButton(
                      unreadCount: unreadCount,
                      isDark: isDark,
                      onTap: _openNotificationsSheet,
                    ),
                    if (widget.authStore?.currentUser != null) ...[
                      const SizedBox(width: 6),
                      ActionChip(
                        avatar: Icon(
                          widget.authStore!.currentUser!.isGuest
                              ? Icons.person_outline_rounded
                              : Icons.verified_user_rounded,
                          size: 16,
                          color: AppColors.primaryGreen,
                        ),
                        label: Text(
                          widget.authStore!.currentUser!.isGuest
                              ? s.guestLabel
                              : widget.authStore!.currentUser!.name
                                  .split(' ')
                                  .first,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        tooltip: s.profileSettingsTitle,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProfileSettingsScreen(
                              store: widget.store,
                              authStore: widget.authStore,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 1,
                child: TextField(
                  key: const ValueKey('home-search-field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _homeQuery = value),
                  onSubmitted: _submitSearchToDirectory,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: s.searchPlaceholder,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.vibrantBlue,
                    ),
                    suffixIcon: _homeQuery.isEmpty
                        ? IconButton(
                            tooltip: s.exploreDirectory,
                            onPressed: widget.onExplore,
                            icon: const Icon(
                              Icons.tune_rounded,
                              color: AppColors.primaryGreen,
                            ),
                          )
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _homeQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (query.isEmpty) ...[
                FadeSlideIn(
                  index: 2,
                  child: GradientHeroBanner(
                    bookmarkedCount: savedSchemes.length,
                    completedSteps:
                        widget.store.completedBookmarkedChecklistSteps,
                    totalSteps: widget.store.totalBookmarkedChecklistSteps,
                    onExplore: widget.onExplore,
                    onOpenBookmarks: widget.onOpenBookmarks,
                    language: lang,
                  ),
                ),
                const SizedBox(height: 14),
                if (latestNotice != null)
                  FadeSlideIn(
                    index: 3,
                    child: _HomeNotificationStrip(
                      title: latestNotice.localizedTitle(lang),
                      message: latestNotice.localizedMessage(lang),
                      unreadCount: unreadCount,
                      isDark: isDark,
                      onTap: _openNotificationsSheet,
                    ),
                  ),
                const SizedBox(height: 12),
                FadeSlideIn(
                  index: 3,
                  child: Row(
                    children: [
                      Expanded(
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const ValueKey('home-eligibility-card'),
                            onTap: _openEligibilityChecker,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      gradient: AppGradients.blueGreenButton,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: const Icon(
                                      Icons.fact_check_rounded,
                                      color: AppColors.pureWhite,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    s.checkEligibility,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    s.checkEligibilitySub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const ValueKey('home-activity-card'),
                            onTap: _openActivityTracker,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryGreen,
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: const Icon(
                                      Icons.insights_rounded,
                                      color: AppColors.pureWhite,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    s.activityTracker,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${(widget.store.overallApplicationProgress * 100).round()}% • ${widget.store.recentlyViewedSchemes.length} viewed',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                FadeSlideIn(
                  index: 3,
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const ValueKey('home-compare-card'),
                      onTap: _openSchemeComparison,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.compare_arrows_rounded,
                                color: AppColors.pureWhite,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.compareSchemes,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    s.compareSchemesSub,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: AppColors.primaryBlue,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FadeSlideIn(
                  index: 4,
                  child: Row(
                    children: [
                      Text(
                        s.categoriesTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: widget.onExplore,
                        child: Text(s.seeAll),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                FadeSlideIn(
                  index: 4,
                  child: SizedBox(
                    height: 98,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: SchemeCategory.values.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final category = SchemeCategory.values[index];
                        final count = widget.store.schemes
                            .where((item) => item.category == category)
                            .length;
                        return _CategoryQuickCard(
                          category: category,
                          label: s.categoryLabel(category),
                          schemeCount: count,
                          isDark: isDark,
                          onTap: () => widget.onSelectCategory(category),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      s.savedSchemesTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.primaryGreen.withValues(alpha: 0.2)
                            : AppColors.mintGreen,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${savedSchemes.length}',
                        style: TextStyle(
                          color: isDark
                              ? const Color(0xFF6EE7B7)
                              : AppColors.primaryGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: widget.onOpenBookmarks,
                      child: Text(s.manage),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (savedSchemes.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bookmark_border_rounded,
                            color: AppColors.vibrantBlue,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(s.heroSubtitle),
                          ),
                          TextButton(
                            onPressed: widget.onExplore,
                            child: Text(s.seeAll),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 126,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: savedSchemes.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final scheme = savedSchemes[index];
                        return _SavedMiniCard(
                          scheme: scheme,
                          categoryLabel: s.categoryLabel(scheme.category),
                          isDark: isDark,
                          onTap: () => _openSchemeDetail(scheme.id),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 22),
              ],
              Row(
                children: [
                  Text(
                    query.isEmpty ? s.popularSchemesTitle : s.searchResultsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      if (query.isNotEmpty) {
                        _submitSearchToDirectory(_homeQuery);
                      } else {
                        widget.onExplore();
                      }
                    },
                    child: Text(
                      query.isEmpty ? s.exploreDirectory : s.allResults,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (popularSchemes.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_off_rounded,
                          color: AppColors.vibrantBlue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No schemes matched "$_homeQuery".',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _homeQuery = '');
                          },
                          child: Text(s.reset),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...List.generate(popularSchemes.length, (index) {
                  final scheme = popularSchemes[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: FadeSlideIn(
                      index: index + 2,
                      child: SchemeCard(
                        scheme: scheme,
                        language: lang,
                        onToggleBookmark: () =>
                            widget.store.toggleBookmark(scheme.id),
                        onTap: () => _openSchemeDetail(scheme.id),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    required this.unreadCount,
    required this.isDark,
    required this.onTap,
  });

  final int unreadCount;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton.filledTonal(
          key: const ValueKey('home-notifications-btn'),
          tooltip: 'Notifications',
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: isDark ? AppColors.darkSurface : AppColors.skyBlue,
            foregroundColor:
                isDark ? const Color(0xFF93C5FD) : AppColors.primaryBlue,
          ),
          icon: const Icon(Icons.notifications_outlined),
        ),
        if (unreadCount > 0)
          Positioned(
            top: 2,
            right: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isDark ? AppColors.darkCanvas : AppColors.pureWhite,
                  width: 1.5,
                ),
              ),
              child: Text(
                '$unreadCount',
                style: const TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HomeNotificationStrip extends StatelessWidget {
  const _HomeNotificationStrip({
    required this.title,
    required this.message,
    required this.unreadCount,
    required this.isDark,
    required this.onTap,
  });

  final String title;
  final String message;
  final int unreadCount;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: isDark ? const Color(0xFF102438) : AppColors.skyBlue,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: AppColors.pureWhite,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color:
                            isDark ? AppColors.pureWhite : AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (unreadCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$unreadCount new',
                    style: const TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.inkMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryQuickCard extends StatelessWidget {
  const _CategoryQuickCard({
    required this.category,
    required this.label,
    required this.schemeCount,
    required this.isDark,
    required this.onTap,
  });

  final SchemeCategory category;
  final String label;
  final int schemeCount;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 124,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: category.accentColor.withValues(
                      alpha: isDark ? 0.22 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    category.icon,
                    size: 19,
                    color: category.accentColor,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '$schemeCount ${schemeCount == 1 ? 'scheme' : 'schemes'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedMiniCard extends StatelessWidget {
  const _SavedMiniCard({
    required this.scheme,
    required this.categoryLabel,
    required this.isDark,
    required this.onTap,
  });

  final SchemeBookmark scheme;
  final String categoryLabel;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 224,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: scheme.category.accentColor.withValues(
                          alpha: isDark ? 0.22 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        scheme.category.icon,
                        size: 17,
                        color: scheme.category.accentColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        categoryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.bookmark_rounded,
                      size: 17,
                      color: AppColors.primaryGreen,
                    ),
                  ],
                ),
                Text(
                  scheme.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: scheme.progress,
                          minHeight: 5,
                          backgroundColor: isDark
                              ? AppColors.darkBorder
                              : AppColors.skyBlue,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryGreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${scheme.completedStepsCount}/${scheme.checklist.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
