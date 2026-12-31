import 'package:material_ui/material_ui.dart';

import '../models/app_language.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.store,
    required this.onCompleted,
  });

  final BookmarkStore store;
  final VoidCallback onCompleted;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _slideIcons = [
    (Icons.search_rounded, Icons.bookmark_added_rounded),
    (Icons.verified_user_rounded, Icons.lightbulb_rounded),
    (Icons.checklist_rtl_rounded, Icons.folder_copy_rounded),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onCompleted();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final copy = OnboardingLocalizedText.forLanguage(
          widget.store.selectedLanguage,
        );

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 14, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: AppGradients.blueGreenButton,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          color: AppColors.pureWhite,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Savevia',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: widget.onCompleted,
                        child: Text(
                          copy.skipLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                  child: _LanguageSelectorCard(
                    label: copy.languageLabel,
                    selected: widget.store.selectedLanguage,
                    onSelect: widget.store.setLanguage,
                    isDark: isDark,
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: copy.slides.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      final slide = copy.slides[index];
                      final icons = _slideIcons[index];
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                        child: FadeSlideIn(
                          key: ValueKey('${widget.store.selectedLanguage.code}-$index'),
                          index: 0,
                          child: _OnboardingSlideCard(
                            slide: slide,
                            primaryIcon: icons.$1,
                            secondaryIcon: icons.$2,
                            stepIndex: index,
                            isDark: isDark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                  child: Row(
                    children: [
                      if (_currentPage > 0)
                        OutlinedButton.icon(
                          onPressed: _previousPage,
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: Text(copy.backLabel),
                        )
                      else
                        const SizedBox(width: 12),
                      const Spacer(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (index) {
                          final active = index == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primaryGreen
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _nextPage,
                        style: FilledButton.styleFrom(
                          backgroundColor: _currentPage == 2
                              ? AppColors.primaryGreen
                              : AppColors.primaryBlue,
                        ),
                        icon: Icon(
                          _currentPage == 2
                              ? Icons.check_circle_rounded
                              : Icons.arrow_forward_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _currentPage == 2
                              ? copy.getStartedLabel
                              : copy.nextLabel,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageSelectorCard extends StatelessWidget {
  const _LanguageSelectorCard({
    required this.label,
    required this.selected,
    required this.onSelect,
    required this.isDark,
  });

  final String label;
  final AppLanguage selected;
  final ValueChanged<AppLanguage> onSelect;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.translate_rounded,
              size: 18,
              color: isDark ? const Color(0xFF60A5FA) : AppColors.vibrantBlue,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Wrap(
              spacing: 6,
              children: AppLanguage.values.map((language) {
                final isSelected = language == selected;
                return ChoiceChip(
                  selected: isSelected,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  selectedColor: AppColors.mintGreen,
                  onSelected: (_) => onSelect(language),
                  label: Text(
                    language.nativeName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? AppColors.primaryGreen
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlideCard extends StatelessWidget {
  const _OnboardingSlideCard({
    required this.slide,
    required this.primaryIcon,
    required this.secondaryIcon,
    required this.stepIndex,
    required this.isDark,
  });

  final OnboardingSlideContent slide;
  final IconData primaryIcon;
  final IconData secondaryIcon;
  final int stepIndex;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: AppGradients.hero,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryBlue.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  slide.badge,
                  style: const TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 98,
                      height: 98,
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Icon(
                        primaryIcon,
                        size: 48,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    Positioned(
                      right: -10,
                      bottom: -8,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.pureWhite,
                            width: 3,
                          ),
                        ),
                        child: Icon(
                          secondaryIcon,
                          size: 20,
                          color: AppColors.pureWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                slide.title,
                style: const TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.22,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                slide.description,
                style: TextStyle(
                  color: AppColors.pureWhite.withValues(alpha: 0.9),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(slide.highlights.length, (i) {
                final accent = i.isEven
                    ? AppColors.vibrantBlue
                    : AppColors.primaryGreen;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: i == slide.highlights.length - 1 ? 0 : 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: accent.withValues(
                            alpha: isDark ? 0.22 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          stepIndex == 2
                              ? Icons.check_box_rounded
                              : Icons.check_circle_rounded,
                          size: 18,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          slide.highlights[i],
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}
