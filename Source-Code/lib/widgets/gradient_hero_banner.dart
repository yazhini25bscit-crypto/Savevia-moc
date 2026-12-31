import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/app_language.dart';
import '../theme/app_theme.dart';

class GradientHeroBanner extends StatelessWidget {
  const GradientHeroBanner({
    super.key,
    required this.bookmarkedCount,
    required this.completedSteps,
    required this.totalSteps,
    required this.onExplore,
    required this.onOpenBookmarks,
    this.language = AppLanguage.english,
  });

  final int bookmarkedCount;
  final int completedSteps;
  final int totalSteps;
  final VoidCallback onExplore;
  final VoidCallback onOpenBookmarks;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(language);
    final progress = totalSteps == 0 ? 0.0 : completedSteps / totalSteps;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 15,
                      color: AppColors.pureWhite,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s.heroBadge,
                      style: const TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bookmarks_rounded,
                  color: AppColors.pureWhite,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            s.heroTitle,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 22,
              height: 1.22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.heroSubtitle,
            style: TextStyle(
              color: AppColors.pureWhite.withValues(alpha: 0.88),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.pureWhite.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.pureWhite.withValues(alpha: 0.22),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.savedSchemesCountLabel(bookmarkedCount),
                      style: const TextStyle(
                        color: AppColors.pureWhite,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      s.checklistStepsCountLabel(completedSteps, totalSteps),
                      style: TextStyle(
                        color: AppColors.pureWhite.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, animatedValue, _) {
                      return LinearProgressIndicator(
                        value: animatedValue,
                        minHeight: 8,
                        backgroundColor: AppColors.pureWhite.withValues(alpha: 0.22),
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
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: onExplore,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.pureWhite,
                  foregroundColor: AppColors.primaryBlue,
                ),
                icon: const Icon(Icons.search_rounded, size: 18),
                label: Text(s.exploreSchemes),
              ),
              OutlinedButton.icon(
                onPressed: onOpenBookmarks,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.pureWhite,
                  side: BorderSide(
                    color: AppColors.pureWhite.withValues(alpha: 0.65),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                ),
                icon: const Icon(Icons.checklist_rounded, size: 18),
                label: Text(s.myChecklist),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
