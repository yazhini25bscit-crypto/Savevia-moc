import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/scheme_bookmark.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/official_link_tile.dart';

class SchemeDetailScreen extends StatefulWidget {
  const SchemeDetailScreen({
    super.key,
    required this.store,
    required this.schemeId,
  });

  final BookmarkStore store;
  final String schemeId;

  @override
  State<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends State<SchemeDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.store.recordSchemeView(widget.schemeId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final s = AppStrings.of(widget.store.selectedLanguage);
        final scheme = widget.store.schemes.firstWhere(
          (item) => item.id == widget.schemeId,
          orElse: () => widget.store.schemes.first,
        );
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final benefitItems = scheme.benefits.isEmpty
            ? [scheme.benefitHighlight]
            : scheme.benefits;
        final stage = widget.store.applicationStageFor(scheme.id);
        final combinedProgress = widget.store.schemeCombinedProgress(scheme);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.categoryLabel(scheme.category),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              IconButton(
                tooltip: scheme.isBookmarked
                    ? 'Remove bookmark'
                    : 'Bookmark scheme',
                onPressed: () => widget.store.toggleBookmark(scheme.id),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    scheme.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    key: ValueKey(scheme.isBookmarked),
                    color: scheme.isBookmarked
                        ? AppColors.primaryGreen
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              FadeSlideIn(
                index: 0,
                child: _HeaderGradientCard(
                  scheme: scheme,
                  s: s,
                  onToggleBookmark: () =>
                      widget.store.toggleBookmark(scheme.id),
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 1,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.insights_rounded,
                              color: AppColors.vibrantBlue,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.applicationProgress,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '${(combinedProgress * 100).round()}%',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.primaryGreen,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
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
                              onSelected: (_) => widget.store
                                  .setApplicationStage(scheme.id, option),
                              label: Text(
                                s.stageLabel(option),
                                style: TextStyle(
                                  fontSize: 12,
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
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 1,
                child: _InfoListCard(
                  title: s.benefitsTitle,
                  icon: Icons.card_giftcard_rounded,
                  accentColor: AppColors.primaryGreen,
                  items: benefitItems,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 2,
                child: _ExampleCard(
                  title: s.clearExampleTitle,
                  exampleText: scheme.exampleUseCase,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 3,
                child: _InfoListCard(
                  title: s.eligibilityLabel,
                  icon: Icons.verified_rounded,
                  accentColor: AppColors.vibrantBlue,
                  items: scheme.eligibility,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 4,
                child: _DocumentChecklistCard(
                  scheme: scheme,
                  store: widget.store,
                  s: s,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 5,
                child: _InfoListCard(
                  title: s.applicationSteps,
                  icon: Icons.route_rounded,
                  accentColor: AppColors.primaryBlue,
                  items: scheme.nextSteps,
                  numbered: true,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 6,
                child: _OfficialLinksCard(
                  title: s.officialLinks,
                  links: scheme.officialLinks,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 7,
                child: _VerificationDatesCard(
                  title: s.verificationDates,
                  schedules: scheme.verificationDates,
                  deadlineLabel: scheme.deadlineLabel,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 8,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.primaryGreen.withValues(alpha: 0.2)
                                    : AppColors.mintGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.checklist_rtl_rounded,
                                color: AppColors.primaryGreen,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.actionableChecklist,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${scheme.completedStepsCount} / ${scheme.checklist.length} ${s.completePill}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ...scheme.checklist.map(
                          (step) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: step.isCompleted
                                    ? (isDark
                                        ? AppColors.primaryGreen
                                            .withValues(alpha: 0.16)
                                        : AppColors.mintGreen)
                                    : (isDark
                                        ? AppColors.darkCanvas
                                        : AppColors.lightCanvas),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: step.isCompleted
                                      ? AppColors.primaryGreen
                                          .withValues(alpha: 0.5)
                                      : (isDark
                                          ? AppColors.darkBorder
                                          : AppColors.lightBorder),
                                ),
                              ),
                              child: Material(
                                type: MaterialType.transparency,
                                child: CheckboxListTile(
                                  value: step.isCompleted,
                                  activeColor: AppColors.primaryGreen,
                                  checkboxShape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  onChanged: (_) => widget.store
                                      .toggleChecklistStep(
                                        scheme.id,
                                        step.id,
                                      ),
                                  title: Text(
                                    step.title,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      decoration: step.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  subtitle: Text(
                                    step.detail,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderGradientCard extends StatelessWidget {
  const _HeaderGradientCard({
    required this.scheme,
    required this.s,
    required this.onToggleBookmark,
  });

  final SchemeBookmark scheme;
  final AppStrings s;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppGradients.softHeader,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  scheme.category.icon,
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
                      scheme.department,
                      style: TextStyle(
                        color: AppColors.pureWhite.withValues(alpha: 0.88),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      scheme.deadlineLabel,
                      style: TextStyle(
                        color: AppColors.pureWhite.withValues(alpha: 0.95),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            scheme.title,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            scheme.summary,
            style: TextStyle(
              color: AppColors.pureWhite.withValues(alpha: 0.9),
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  scheme.benefitHighlight,
                  style: const TextStyle(
                    color: AppColors.pureWhite,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: onToggleBookmark,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.pureWhite,
                  backgroundColor: scheme.isBookmarked
                      ? AppColors.primaryGreen.withValues(alpha: 0.35)
                      : Colors.transparent,
                  side: BorderSide(
                    color: AppColors.pureWhite.withValues(alpha: 0.72),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: Icon(
                  scheme.isBookmarked
                      ? Icons.bookmark_remove_outlined
                      : Icons.bookmark_add_outlined,
                  size: 17,
                ),
                label: Text(
                  scheme.isBookmarked ? s.removeBookmark : s.saveBookmark,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({
    required this.title,
    required this.exampleText,
    required this.isDark,
  });

  final String title;
  final String exampleText;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: isDark ? const Color(0xFF102A2B) : AppColors.mintGreen,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.lightbulb_rounded,
                color: AppColors.pureWhite,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? const Color(0xFF6EE7B7)
                          : AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    exampleText,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfficialLinksCard extends StatelessWidget {
  const _OfficialLinksCard({required this.title, required this.links});

  final String title;
  final List<OfficialLink> links;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.vibrantBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.public_rounded,
                    color: AppColors.vibrantBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (links.isEmpty)
              Text(
                'Check your municipal or state government portal for official notifications.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              ...links.map(
                (link) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OfficialLinkTile(link: link),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VerificationDatesCard extends StatelessWidget {
  const _VerificationDatesCard({
    required this.title,
    required this.schedules,
    required this.deadlineLabel,
    required this.isDark,
  });

  final String title;
  final List<VerificationSchedule> schedules;
  final String deadlineLabel;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.event_available_rounded,
                    color: AppColors.primaryGreen,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        deadlineLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (schedules.isEmpty)
              Text(
                'Confirm local office verification dates upon submission.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              ...schedules.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCanvas
                          : AppColors.lightCanvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                          color: AppColors.primaryBlue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.phase,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                entry.dateLabel,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DocumentChecklistCard extends StatelessWidget {
  const _DocumentChecklistCard({
    required this.scheme,
    required this.store,
    required this.s,
    required this.isDark,
  });

  final SchemeBookmark scheme;
  final BookmarkStore store;
  final AppStrings s;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = scheme.documentsRequired.length;
    final readyCount = store.readyDocumentCount(scheme);
    final progress = store.documentProgress(scheme);
    final allReady = total > 0 && readyCount == total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.folder_copy_rounded,
                    color: AppColors.primaryGreen,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.requiredDocuments,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        allReady
                            ? 'All $total documents ready (auto-saved)'
                            : '$readyCount of $total documents ready (auto-saved)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: allReady
                              ? AppColors.primaryGreen
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: allReady
                        ? (isDark
                            ? AppColors.primaryGreen.withValues(alpha: 0.24)
                            : AppColors.mintGreen)
                        : (isDark ? AppColors.darkCanvas : AppColors.skyBlue),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    allReady ? s.completePill : '$readyCount/$total',
                    style: TextStyle(
                      color: allReady
                          ? (isDark
                              ? const Color(0xFF6EE7B7)
                              : AppColors.primaryGreen)
                          : (isDark
                              ? const Color(0xFF93C5FD)
                              : AppColors.primaryBlue),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 7,
                    backgroundColor:
                        isDark ? AppColors.darkBorder : AppColors.skyBlue,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      allReady ? AppColors.primaryGreen : AppColors.vibrantBlue,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            ...scheme.documentsRequired.map((doc) {
              final ready = store.isDocumentReady(scheme.id, doc);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: ready
                        ? (isDark
                            ? AppColors.primaryGreen.withValues(alpha: 0.16)
                            : AppColors.mintGreen)
                        : (isDark
                            ? AppColors.darkCanvas
                            : AppColors.lightCanvas),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: ready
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
                      value: ready,
                      activeColor: AppColors.primaryGreen,
                      checkboxShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      onChanged: (_) =>
                          store.toggleDocumentReady(scheme.id, doc),
                      title: Text(
                        doc,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: ready ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(
                        ready ? 'Ready' : 'Tap to mark document ready',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: ready
                              ? AppColors.primaryGreen
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _InfoListCard extends StatelessWidget {
  const _InfoListCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.items,
    this.numbered = false,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final List<String> items;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...List.generate(items.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == items.length - 1 ? 0 : 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (numbered)
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    else
                      Icon(
                        Icons.check_circle_rounded,
                        size: 19,
                        color: accentColor,
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        items[index],
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
