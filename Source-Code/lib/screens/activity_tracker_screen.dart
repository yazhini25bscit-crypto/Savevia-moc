import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/scheme_bookmark.dart';
import '../services/bookmark_store.dart';
import '../services/savevia_database.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/fade_slide_in.dart';
import 'scheme_detail_screen.dart';

class ActivityTrackerScreen extends StatelessWidget {
  const ActivityTrackerScreen({
    super.key,
    required this.store,
  });

  final BookmarkStore store;

  void _openDetail(BuildContext context, String schemeId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeDetailScreen(store: store, schemeId: schemeId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final s = AppStrings.of(store.selectedLanguage);
        final bookmarked = store.bookmarkedSchemes;
        final completedChecklists = store.completedChecklistSchemes;
        final recentlyViewed = store.recentlyViewedSchemes;
        final overallProgress = store.overallApplicationProgress;
        final percent = (overallProgress * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.activityTracker,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              FadeSlideIn(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: AppGradients.hero,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.insights_rounded,
                            color: AppColors.pureWhite,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.citizenProgressOverview,
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.pureWhite.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '$percent%',
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: overallProgress),
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return LinearProgressIndicator(
                              value: value,
                              minHeight: 8,
                              backgroundColor:
                                  AppColors.pureWhite.withValues(alpha: 0.24),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.pureWhite,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _HeroStat(
                            value: '${bookmarked.length}',
                            label: s.bookmarked,
                          ),
                          _HeroStat(
                            value: '${completedChecklists.length}',
                            label: s.completedChecklists,
                          ),
                          _HeroStat(
                            value: '${recentlyViewed.length}',
                            label: s.recentlyViewedSchemes,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                s.applicationProgress,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              if (bookmarked.isEmpty)
                const EmptyStateCard(
                  icon: Icons.timeline_rounded,
                  title: 'No bookmarked applications tracked yet',
                  subtitle:
                      'Bookmark any scheme to track its application stage, documents, and readiness progress.',
                )
              else
                ...List.generate(bookmarked.length, (index) {
                  final scheme = bookmarked[index];
                  final stage = store.applicationStageFor(scheme.id);
                  final progress = store.schemeCombinedProgress(scheme);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () =>
                                        _openDetail(context, scheme.id),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          scheme.title,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${(progress * 100).round()}% • ${store.readyDocumentCount(scheme)}/${scheme.documentsRequired.length} docs • ${scheme.completedStepsCount}/${scheme.checklist.length} steps',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: AppColors.primaryGreen,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Open scheme',
                                  onPressed: () =>
                                      _openDetail(context, scheme.id),
                                  icon: const Icon(
                                    Icons.open_in_new_rounded,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.skyBlue,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryGreen,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: ApplicationStage.values.map((option) {
                                final selected = option == stage;
                                return ChoiceChip(
                                  selected: selected,
                                  visualDensity: VisualDensity.compact,
                                  selectedColor: AppColors.mintGreen,
                                  onSelected: (_) => store.setApplicationStage(
                                    scheme.id,
                                    option,
                                  ),
                                  avatar: Icon(
                                    option.icon,
                                    size: 14,
                                    color: selected
                                        ? AppColors.primaryGreen
                                        : AppColors.inkMuted,
                                  ),
                                  label: Text(
                                    s.stageLabel(option),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? AppColors.primaryGreen
                                          : null,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 14),
              Text(
                s.completedChecklists,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              if (completedChecklists.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.checklist_rounded,
                          color: AppColors.vibrantBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Complete all action steps on any scheme to see it highlighted here.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...completedChecklists.map(
                  (scheme) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      color: isDark
                          ? const Color(0xFF102A2B)
                          : AppColors.mintGreen,
                      child: ListTile(
                        onTap: () => _openDetail(context, scheme.id),
                        leading: const Icon(
                          Icons.task_alt_rounded,
                          color: AppColors.primaryGreen,
                        ),
                        title: Text(
                          scheme.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${scheme.checklist.length}/${scheme.checklist.length} action steps completed',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                s.recentlyViewedSchemes,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              if (recentlyViewed.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          color: AppColors.vibrantBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Schemes you open will appear here for quick offline return.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...recentlyViewed.map(
                  (scheme) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        onTap: () => _openDetail(context, scheme.id),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: scheme.category.accentColor.withValues(
                              alpha: isDark ? 0.22 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            scheme.category.icon,
                            color: scheme.category.accentColor,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          scheme.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${scheme.category.label} • ${scheme.department}',
                        ),
                        trailing: Icon(
                          scheme.isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.chevron_right_rounded,
                          color: scheme.isBookmarked
                              ? AppColors.primaryGreen
                              : AppColors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              FutureBuilder<DatabaseStats>(
                future: SaveviaDatabase.instance.readStats(
                  defaultSchemesCount: store.schemes.length,
                ),
                builder: (context, snapshot) {
                  final stats = snapshot.data;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.lock_rounded,
                                color: AppColors.primaryGreen,
                                size: 19,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Encrypted Local Database (v${SaveviaDatabase.schemaVersion})',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            stats == null
                                ? 'Loading database tables...'
                                : 'Users: ${stats.usersCount} • Schemes: ${stats.schemesCount} • Bookmarks: ${stats.bookmarksCount} • Checklist: ${stats.checklistItemsCount} • Events: ${stats.activityEventsCount}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.pureWhite.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: AppColors.pureWhite,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.pureWhite.withValues(alpha: 0.88),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
