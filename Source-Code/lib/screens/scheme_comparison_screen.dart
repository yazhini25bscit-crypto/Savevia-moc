import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';
import 'scheme_detail_screen.dart';

class SchemeComparisonScreen extends StatefulWidget {
  const SchemeComparisonScreen({
    super.key,
    required this.store,
    this.initialFirstSchemeId,
  });

  final BookmarkStore store;
  final String? initialFirstSchemeId;

  @override
  State<SchemeComparisonScreen> createState() => _SchemeComparisonScreenState();
}

class _SchemeComparisonScreenState extends State<SchemeComparisonScreen> {
  late String _firstId;
  late String _secondId;

  @override
  void initState() {
    super.initState();
    final schemes = widget.store.schemes;
    _firstId = widget.initialFirstSchemeId ??
        (schemes.isNotEmpty ? schemes.first.id : '');
    _secondId = schemes.length > 1
        ? schemes.firstWhere(
            (s) => s.id != _firstId,
            orElse: () => schemes.last,
          ).id
        : _firstId;
  }

  void _swapSchemes() {
    setState(() {
      final temp = _firstId;
      _firstId = _secondId;
      _secondId = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final s = AppStrings.of(widget.store.selectedLanguage);
        final schemes = widget.store.schemes;
        final schemeA = schemes.firstWhere(
          (item) => item.id == _firstId,
          orElse: () => schemes.first,
        );
        final schemeB = schemes.firstWhere(
          (item) => item.id == _secondId,
          orElse: () => schemes.length > 1 ? schemes[1] : schemes.first,
        );

        final benefitsA = schemeA.benefits.isEmpty
            ? [schemeA.benefitHighlight]
            : schemeA.benefits;
        final benefitsB = schemeB.benefits.isEmpty
            ? [schemeB.benefitHighlight]
            : schemeB.benefits;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.compareSchemes,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              TextButton.icon(
                onPressed: _swapSchemes,
                icon: const Icon(Icons.swap_horiz_rounded, size: 19),
                label: Text(s.swapSchemes),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              FadeSlideIn(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppGradients.hero,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.compare_arrows_rounded,
                            color: AppColors.pureWhite,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s.compareSchemes,
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.compareSchemesSub,
                        style: TextStyle(
                          color: AppColors.pureWhite.withValues(alpha: 0.9),
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 1,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          key: const ValueKey('compare-scheme-a-dropdown'),
                          initialValue: schemeA.id,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: s.schemeALabel,
                            prefixIcon: const Icon(
                              Icons.looks_one_rounded,
                              color: AppColors.vibrantBlue,
                            ),
                          ),
                          items: schemes
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.id,
                                  child: Text(
                                    item.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _firstId = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          key: const ValueKey('compare-scheme-b-dropdown'),
                          initialValue: schemeB.id,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: s.schemeBLabel,
                            prefixIcon: const Icon(
                              Icons.looks_two_rounded,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          items: schemes
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.id,
                                  child: Text(
                                    item.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _secondId = value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                index: 2,
                child: _ComparisonSectionCard(
                  title: s.benefitsTitle,
                  icon: Icons.card_giftcard_rounded,
                  accentColor: AppColors.primaryGreen,
                  leftTitle: schemeA.title,
                  rightTitle: schemeB.title,
                  leftSubtitle: schemeA.benefitHighlight,
                  rightSubtitle: schemeB.benefitHighlight,
                  leftItems: benefitsA,
                  rightItems: benefitsB,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 3,
                child: _ComparisonSectionCard(
                  title: s.eligibilityLabel,
                  icon: Icons.verified_rounded,
                  accentColor: AppColors.vibrantBlue,
                  leftTitle: schemeA.title,
                  rightTitle: schemeB.title,
                  leftSubtitle: s.categoryLabel(schemeA.category),
                  rightSubtitle: s.categoryLabel(schemeB.category),
                  leftItems: schemeA.eligibility,
                  rightItems: schemeB.eligibility,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 4,
                child: _ComparisonSectionCard(
                  title: s.documentsTitle,
                  icon: Icons.folder_copy_rounded,
                  accentColor: const Color(0xFF0284C7),
                  leftTitle: schemeA.title,
                  rightTitle: schemeB.title,
                  leftSubtitle:
                      '${schemeA.documentsRequired.length} ${s.documentsTitle}',
                  rightSubtitle:
                      '${schemeB.documentsRequired.length} ${s.documentsTitle}',
                  leftItems: schemeA.documentsRequired,
                  rightItems: schemeB.documentsRequired,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 5,
                child: _ComparisonSectionCard(
                  title: s.applicationProcessTitle,
                  icon: Icons.route_rounded,
                  accentColor: AppColors.primaryBlue,
                  leftTitle: schemeA.title,
                  rightTitle: schemeB.title,
                  leftSubtitle: schemeA.deadlineLabel,
                  rightSubtitle: schemeB.deadlineLabel,
                  leftItems: schemeA.nextSteps,
                  rightItems: schemeB.nextSteps,
                  numbered: true,
                  isDark: isDark,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SchemeDetailScreen(
                            store: widget.store,
                            schemeId: schemeA.id,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: Text(
                        schemeA.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SchemeDetailScreen(
                            store: widget.store,
                            schemeId: schemeB.id,
                          ),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                      ),
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: Text(
                        schemeB.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ComparisonSectionCard extends StatelessWidget {
  const _ComparisonSectionCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.leftTitle,
    required this.rightTitle,
    required this.leftSubtitle,
    required this.rightSubtitle,
    required this.leftItems,
    required this.rightItems,
    required this.isDark,
    this.numbered = false,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final String leftTitle;
  final String rightTitle;
  final String leftSubtitle;
  final String rightSubtitle;
  final List<String> leftItems;
  final List<String> rightItems;
  final bool isDark;
  final bool numbered;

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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: accentColor, size: 19),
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
            const SizedBox(height: 14),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _ComparisonColumn(
                      header: leftTitle,
                      badge: leftSubtitle,
                      items: leftItems,
                      accentColor: AppColors.vibrantBlue,
                      isDark: isDark,
                      numbered: numbered,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ComparisonColumn(
                      header: rightTitle,
                      badge: rightSubtitle,
                      items: rightItems,
                      accentColor: AppColors.primaryGreen,
                      isDark: isDark,
                      numbered: numbered,
                    ),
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

class _ComparisonColumn extends StatelessWidget {
  const _ComparisonColumn({
    required this.header,
    required this.badge,
    required this.items,
    required this.accentColor,
    required this.isDark,
    required this.numbered,
  });

  final String header;
  final String badge;
  final List<String> items;
  final Color accentColor;
  final bool isDark;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCanvas : AppColors.lightCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            header,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.pureWhite : AppColors.inkDark,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDark ? AppColors.pureWhite : accentColor,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(items.length, (index) {
            return Padding(
              padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    numbered ? '${index + 1}. ' : '• ',
                    style: TextStyle(
                      color: accentColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      items[index],
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
