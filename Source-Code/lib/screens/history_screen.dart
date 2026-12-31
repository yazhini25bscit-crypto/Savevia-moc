import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/scheme_bookmark.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/fade_slide_in.dart';
import 'activity_tracker_screen.dart';
import 'scheme_detail_screen.dart';

enum _ReadinessFilter { all, inProgress, ready }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.store,
    required this.onExploreSchemes,
  });

  final BookmarkStore store;
  final VoidCallback onExploreSchemes;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  SchemeCategory? _selectedCategory;
  _ReadinessFilter _readinessFilter = _ReadinessFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _readinessFilter = _ReadinessFilter.all;
    });
  }

  void _removeSingle(SchemeBookmark scheme) {
    widget.store.removeBookmark(scheme.id);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${scheme.title}" from bookmarks'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.store.addBookmark(scheme.id),
          ),
        ),
      );
  }

  Future<void> _confirmClearAll(AppStrings s) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.clearAllTitle),
        content: const Text(
          'This removes all bookmarked schemes from your Saved list. You can bookmark them again anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            child: Text(s.removeAll),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.store.clearAllBookmarks();
      if (mounted) {
        _resetFilters();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final s = AppStrings.of(widget.store.selectedLanguage);
        final saved = widget.store.bookmarkedSchemes;
        final totalSteps = widget.store.totalBookmarkedChecklistSteps;
        final doneSteps = widget.store.completedBookmarkedChecklistSteps;
        final progress = widget.store.overallChecklistProgress;

        final filteredSaved = saved.where((scheme) {
          if (_selectedCategory != null &&
              scheme.category != _selectedCategory) {
            return false;
          }
          if (_readinessFilter == _ReadinessFilter.ready &&
              scheme.progress < 1.0) {
            return false;
          }
          if (_readinessFilter == _ReadinessFilter.inProgress &&
              scheme.progress >= 1.0) {
            return false;
          }
          return scheme.matchesQuery(_searchQuery);
        }).toList();

        final hasActiveFilter = _searchQuery.isNotEmpty ||
            _selectedCategory != null ||
            _readinessFilter != _ReadinessFilter.all;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.savedAndChecklist,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: s.activityTracker,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ActivityTrackerScreen(store: widget.store),
                  ),
                ),
                icon: const Icon(
                  Icons.insights_rounded,
                  color: AppColors.primaryBlue,
                ),
              ),
              if (saved.isNotEmpty)
                TextButton.icon(
                  onPressed: () => _confirmClearAll(s),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: Text(s.clearAll),
                ),
              const SizedBox(width: 6),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
            children: [
              FadeSlideIn(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppGradients.softHeader,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.bookmarks_rounded,
                            color: AppColors.pureWhite,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s.applicationReadiness,
                            style: const TextStyle(
                              color: AppColors.pureWhite,
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${s.savedSchemesCountLabel(saved.length)} • ${s.checklistStepsCountLabel(doneSteps, totalSteps)}',
                        style: TextStyle(
                          color: AppColors.pureWhite.withValues(alpha: 0.9),
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (saved.isNotEmpty) ...[
                TextField(
                  key: const ValueKey('saved-search-field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: s.searchPlaceholder,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.vibrantBlue,
                    ),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      selected: _readinessFilter == _ReadinessFilter.all,
                      onSelected: (_) => setState(
                        () => _readinessFilter = _ReadinessFilter.all,
                      ),
                      label: Text(s.allChip),
                    ),
                    ChoiceChip(
                      selected: _readinessFilter == _ReadinessFilter.inProgress,
                      onSelected: (_) => setState(
                        () => _readinessFilter = _ReadinessFilter.inProgress,
                      ),
                      label: Text(s.inProgressChip),
                    ),
                    ChoiceChip(
                      selected: _readinessFilter == _ReadinessFilter.ready,
                      onSelected: (_) => setState(
                        () => _readinessFilter = _ReadinessFilter.ready,
                      ),
                      label: Text(s.readyChip),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                          label: Text(s.allCategoriesChip),
                        ),
                      ),
                      ...SchemeCategory.values.map((category) {
                        final selected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: selected,
                            onSelected: (_) => setState(() {
                              _selectedCategory = selected ? null : category;
                            }),
                            avatar: Icon(
                              category.icon,
                              size: 16,
                              color: selected
                                  ? AppColors.primaryBlue
                                  : category.accentColor,
                            ),
                            label: Text(s.categoryLabel(category)),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      s.savedSchemesCountLabel(filteredSaved.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    if (hasActiveFilter)
                      TextButton.icon(
                        onPressed: _resetFilters,
                        icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
                        label: Text(s.resetFilters),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (saved.isEmpty)
                EmptyStateCard(
                  icon: Icons.bookmark_border_rounded,
                  title: 'No schemes bookmarked yet',
                  subtitle:
                      'Bookmark a government scheme from the Directory to track its requirements and next-step checklist here.',
                  actionLabel: 'Browse Schemes',
                  onAction: widget.onExploreSchemes,
                )
              else if (filteredSaved.isEmpty)
                EmptyStateCard(
                  icon: Icons.filter_list_off_rounded,
                  title: 'No saved schemes match filters',
                  subtitle:
                      'Clear your search query or category filter to view your bookmarked schemes.',
                  actionLabel: s.resetFilters,
                  onAction: _resetFilters,
                )
              else
                ...List.generate(filteredSaved.length, (index) {
                  final scheme = filteredSaved[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: FadeSlideIn(
                      key: ValueKey('saved-${scheme.id}'),
                      index: index + 1,
                      child: _BookmarkedChecklistCard(
                        scheme: scheme,
                        s: s,
                        readyDocCount: widget.store.readyDocumentCount(scheme),
                        isDark: isDark,
                        onOpenDetail: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SchemeDetailScreen(
                              store: widget.store,
                              schemeId: scheme.id,
                            ),
                          ),
                        ),
                        onRemove: () => _removeSingle(scheme),
                        onToggleStep: (stepId) =>
                            widget.store.toggleChecklistStep(scheme.id, stepId),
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

class _BookmarkedChecklistCard extends StatelessWidget {
  const _BookmarkedChecklistCard({
    required this.scheme,
    required this.s,
    required this.readyDocCount,
    required this.isDark,
    required this.onOpenDetail,
    required this.onRemove,
    required this.onToggleStep,
  });

  final SchemeBookmark scheme;
  final AppStrings s;
  final int readyDocCount;
  final bool isDark;
  final VoidCallback onOpenDetail;
  final VoidCallback onRemove;
  final ValueChanged<String> onToggleStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.category.accentColor.withValues(
                      alpha: isDark ? 0.22 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    scheme.category.icon,
                    color: scheme.category.accentColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: onOpenDetail,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scheme.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${s.categoryLabel(scheme.category)} • $readyDocCount/${scheme.documentsRequired.length} docs • ${scheme.completedStepsCount}/${scheme.checklist.length} ${s.stepsShort}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove bookmark',
                  onPressed: onRemove,
                  icon: const Icon(
                    Icons.bookmark_remove_outlined,
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...scheme.checklist.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: step.isCompleted
                        ? (isDark
                            ? AppColors.primaryGreen.withValues(alpha: 0.16)
                            : AppColors.mintGreen)
                        : (isDark
                            ? AppColors.darkCanvas
                            : AppColors.lightCanvas),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: step.isCompleted
                          ? AppColors.primaryGreen.withValues(alpha: 0.45)
                          : (isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder),
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: CheckboxListTile(
                      dense: true,
                      value: step.isCompleted,
                      activeColor: AppColors.primaryGreen,
                      onChanged: (_) => onToggleStep(step.id),
                      title: Text(
                        step.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: step.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFB91C1C),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 17),
                  label: Text(s.remove),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onOpenDetail,
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: Text(s.details),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
