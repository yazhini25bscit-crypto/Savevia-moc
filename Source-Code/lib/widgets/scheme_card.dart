import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/app_language.dart';
import '../models/scheme_bookmark.dart';
import '../theme/app_theme.dart';

class SchemeCard extends StatelessWidget {
  const SchemeCard({
    super.key,
    required this.scheme,
    required this.onTap,
    required this.onToggleBookmark,
    this.language = AppLanguage.english,
  });

  final SchemeBookmark scheme;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(language);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categoryColor = scheme.category.accentColor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryBlue,
                          categoryColor,
                        ],
                      ),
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
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _CategoryBadge(
                              label: s.categoryLabel(scheme.category),
                              color: categoryColor,
                              isDark: isDark,
                            ),
                            _BenefitBadge(
                              label: scheme.benefitHighlight,
                              isDark: isDark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          scheme.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_outlined,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                scheme.department,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: scheme.isBookmarked
                        ? 'Remove bookmark'
                        : 'Save bookmark',
                    onPressed: onToggleBookmark,
                    icon: AnimatedScale(
                      scale: scheme.isBookmarked ? 1.12 : 1.0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutBack,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          scheme.isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          key: ValueKey(scheme.isBookmarked),
                          color: scheme.isBookmarked
                              ? AppColors.primaryGreen
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                scheme.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (scheme.eligibility.isNotEmpty) ...[
                const SizedBox(height: 12),
                _EligibilityPreviewBox(
                  title: s.eligibilityLabel,
                  eligibility: scheme.eligibility,
                  isDark: isDark,
                ),
              ],
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkCanvas.withValues(alpha: 0.7)
                      : AppColors.lightCanvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 17,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        scheme.exampleUseCase,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    size: 16,
                    color: scheme.completedStepsCount == scheme.checklist.length &&
                            scheme.checklist.isNotEmpty
                        ? AppColors.primaryGreen
                        : AppColors.vibrantBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${scheme.completedStepsCount}/${scheme.checklist.length} ${s.stepsShort}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: scheme.progress,
                        minHeight: 6,
                        backgroundColor: isDark
                            ? AppColors.darkBorder
                            : AppColors.skyBlue,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          scheme.progress == 1
                              ? AppColors.primaryGreen
                              : AppColors.vibrantBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: onToggleBookmark,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.isBookmarked
                            ? (isDark
                                ? AppColors.primaryGreen.withValues(alpha: 0.22)
                                : AppColors.mintGreen)
                            : (isDark
                                ? AppColors.darkCanvas
                                : AppColors.skyBlue),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        scheme.isBookmarked ? s.bookmarked : s.bookmark,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.isBookmarked
                              ? (isDark
                                  ? const Color(0xFF6EE7B7)
                                  : AppColors.primaryGreen)
                              : (isDark
                                  ? const Color(0xFF93C5FD)
                                  : AppColors.primaryBlue),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s.details,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EligibilityPreviewBox extends StatelessWidget {
  const _EligibilityPreviewBox({
    required this.title,
    required this.eligibility,
    required this.isDark,
  });

  final String title;
  final List<String> eligibility;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = eligibility.take(2).toList();
    final remaining = eligibility.length - preview.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF102438) : AppColors.skyBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_outlined,
                size: 15,
                color: AppColors.vibrantBlue,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isDark
                      ? const Color(0xFF93C5FD)
                      : AppColors.primaryBlue,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (remaining > 0)
                Text(
                  '+$remaining more',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          ...preview.map(
            (rule) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      rule,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({
    required this.label,
    required this.color,
    required this.isDark,
  });

  final String label;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.11),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isDark ? AppColors.pureWhite : color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BenefitBadge extends StatelessWidget {
  const _BenefitBadge({
    required this.label,
    required this.isDark,
  });

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.primaryGreen.withValues(alpha: 0.2)
            : AppColors.mintGreen,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isDark ? const Color(0xFF6EE7B7) : AppColors.primaryGreen,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
