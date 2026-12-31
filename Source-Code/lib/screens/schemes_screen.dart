import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/scheme_bookmark.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/scheme_card.dart';
import 'add_scheme_sheet.dart';
import 'eligibility_checker_screen.dart';
import 'scheme_comparison_screen.dart';
import 'scheme_detail_screen.dart';

class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key, required this.store});

  final BookmarkStore store;

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  late final TextEditingController _searchController;

  static const _quickKeywords = [
    'Tuition',
    'Hospital',
    'Women',
    'Home loan',
    'Farmer',
    'Solar',
    'Pension',
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.store.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddSheet() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => AddSchemeSheet(store: widget.store),
    );
    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Scheme bookmark added and saved offline.'),
        ),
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
        final lang = widget.store.selectedLanguage;
        final s = AppStrings.of(lang);
        final results = widget.store.filteredSchemes;
        if (_searchController.text != widget.store.searchQuery) {
          _searchController.value = TextEditingValue(
            text: widget.store.searchQuery,
            selection: TextSelection.collapsed(
              offset: widget.store.searchQuery.length,
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.schemeDirectory,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: s.compareSchemes,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        SchemeComparisonScreen(store: widget.store),
                  ),
                ),
                icon: const Icon(
                  Icons.compare_arrows_rounded,
                  color: AppColors.primaryGreen,
                ),
              ),
              IconButton(
                tooltip: s.checkEligibility,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        EligibilityCheckerScreen(store: widget.store),
                  ),
                ),
                icon: const Icon(
                  Icons.fact_check_outlined,
                  color: AppColors.primaryBlue,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: FilterChip(
                  selected: widget.store.bookmarkedOnly,
                  onSelected: widget.store.setBookmarkedOnly,
                  avatar: Icon(
                    widget.store.bookmarkedOnly
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 16,
                    color: AppColors.primaryGreen,
                  ),
                  label: Text(s.savedFilter),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddSheet,
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: AppColors.pureWhite,
            icon: const Icon(Icons.add_rounded),
            label: Text(
              s.addBookmark,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 92),
            children: [
              TextField(
                key: const ValueKey('directory-search-field'),
                controller: _searchController,
                onChanged: widget.store.setSearchQuery,
                decoration: InputDecoration(
                  hintText: s.searchPlaceholder,
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.vibrantBlue,
                  ),
                  suffixIcon: widget.store.searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            widget.store.setSearchQuery('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickKeywords.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final keyword = _quickKeywords[index];
                    final active = widget.store.searchQuery.toLowerCase() ==
                        keyword.toLowerCase();
                    return ActionChip(
                      backgroundColor: active
                          ? AppColors.mintGreen
                          : (isDark
                              ? AppColors.darkSurface
                              : AppColors.pureWhite),
                      avatar: Icon(
                        Icons.tag_rounded,
                        size: 15,
                        color: active
                            ? AppColors.primaryGreen
                            : AppColors.vibrantBlue,
                      ),
                      label: Text(
                        keyword,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? AppColors.primaryGreen : null,
                        ),
                      ),
                      onPressed: () {
                        final nextQuery = active ? '' : keyword;
                        _searchController.text = nextQuery;
                        widget.store.setSearchQuery(nextQuery);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: widget.store.selectedCategory == null,
                        onSelected: (_) =>
                            widget.store.setSelectedCategory(null),
                        label: Text(s.allChip),
                      ),
                    ),
                    ...SchemeCategory.values.map((category) {
                      final isSelected =
                          widget.store.selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: isSelected,
                          onSelected: (_) =>
                              widget.store.setSelectedCategory(category),
                          avatar: Icon(
                            category.icon,
                            size: 16,
                            color: isSelected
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.skyBlue,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      s.schemesShownCount(results.length),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isDark
                            ? const Color(0xFF93C5FD)
                            : AppColors.primaryBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (widget.store.searchQuery.isNotEmpty ||
                      widget.store.selectedCategory != null ||
                      widget.store.bookmarkedOnly)
                    TextButton.icon(
                      onPressed: widget.store.resetFilters,
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
                      label: Text(s.resetFilters),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (results.isEmpty)
                EmptyStateCard(
                  icon: Icons.search_off_rounded,
                  title: 'No matching scheme bookmarks',
                  subtitle:
                      'Try another keyword, clear your category filter, or add your own custom scheme bookmark.',
                  actionLabel: s.resetFilters,
                  onAction: widget.store.resetFilters,
                )
              else
                ...List.generate(results.length, (index) {
                  final scheme = results[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: FadeSlideIn(
                      key: ValueKey('scheme-${scheme.id}'),
                      index: index,
                      child: SchemeCard(
                        scheme: scheme,
                        language: lang,
                        onToggleBookmark: () =>
                            widget.store.toggleBookmark(scheme.id),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SchemeDetailScreen(
                              store: widget.store,
                              schemeId: scheme.id,
                            ),
                          ),
                        ),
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
