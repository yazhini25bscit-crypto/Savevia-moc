import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/eligibility_profile.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';
import 'scheme_detail_screen.dart';

class EligibilityCheckerScreen extends StatefulWidget {
  const EligibilityCheckerScreen({
    super.key,
    required this.store,
  });

  final BookmarkStore store;

  @override
  State<EligibilityCheckerScreen> createState() =>
      _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController(text: '21');
  final _incomeController = TextEditingController(text: '220000');

  String _selectedOccupation = EligibilityOptions.occupations.first;
  String _selectedState = EligibilityOptions.states[1];
  List<EligibilityEvaluation>? _results;

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _checkEligibility() {
    if (!_formKey.currentState!.validate()) return;
    final age = int.parse(_ageController.text.trim());
    final income = int.parse(_incomeController.text.trim());

    final profile = CitizenProfile(
      age: age,
      annualIncome: income,
      occupation: _selectedOccupation,
      state: _selectedState,
    );

    setState(() {
      _results = EligibilityEvaluator.evaluateAll(
        widget.store.schemes,
        profile,
      );
    });
  }

  void _reset() {
    _ageController.clear();
    _incomeController.clear();
    setState(() {
      _selectedOccupation = EligibilityOptions.occupations.first;
      _selectedState = EligibilityOptions.states.first;
      _results = null;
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
        final results = _results;
        final eligibleCount =
            results?.where((entry) => entry.isEligible).length ?? 0;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.eligibilityChecker,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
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
                            Icons.fact_check_rounded,
                            color: AppColors.pureWhite,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s.quickEligibilityCheck,
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter your age, annual household income, occupation, and state to see matching government schemes.',
                        style: TextStyle(
                          color: AppColors.pureWhite.withValues(alpha: 0.9),
                          fontSize: 13.5,
                          height: 1.4,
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
                    padding: const EdgeInsets.all(18),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  key: const ValueKey('eligibility-age-field'),
                                  controller: _ageController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: s.ageYearsLabel,
                                    hintText: 'e.g. 21',
                                    prefixIcon: const Icon(Icons.cake_outlined),
                                  ),
                                  validator: (value) {
                                    final parsed = int.tryParse(
                                      value?.trim() ?? '',
                                    );
                                    if (parsed == null ||
                                        parsed < 0 ||
                                        parsed > 120) {
                                      return 'Enter age 0–120';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  key: const ValueKey(
                                    'eligibility-income-field',
                                  ),
                                  controller: _incomeController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: s.annualIncomeLabel,
                                    hintText: 'e.g. 250000',
                                    prefixIcon: const Icon(
                                      Icons.currency_rupee_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    final parsed = int.tryParse(
                                      value?.trim() ?? '',
                                    );
                                    if (parsed == null || parsed < 0) {
                                      return 'Enter valid amount';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            key: const ValueKey(
                              'eligibility-occupation-dropdown',
                            ),
                            initialValue: _selectedOccupation,
                            decoration: InputDecoration(
                              labelText: s.occupationLabel,
                              prefixIcon: const Icon(Icons.work_outline_rounded),
                            ),
                            items: EligibilityOptions.occupations
                                .map(
                                  (occ) => DropdownMenuItem(
                                    value: occ,
                                    child: Text(occ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedOccupation = value);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            key: const ValueKey('eligibility-state-dropdown'),
                            initialValue: _selectedState,
                            decoration: InputDecoration(
                              labelText: s.stateLabel,
                              prefixIcon:
                                  const Icon(Icons.location_on_outlined),
                            ),
                            items: EligibilityOptions.states
                                .map(
                                  (state) => DropdownMenuItem(
                                    value: state,
                                    child: Text(state),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedState = value);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              OutlinedButton(
                                onPressed: _reset,
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 13,
                                  ),
                                ),
                                child: Text(s.reset),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton.icon(
                                  key: const ValueKey(
                                    'run-eligibility-check-btn',
                                  ),
                                  onPressed: _checkEligibility,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primaryGreen,
                                  ),
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: Text(s.checkEligibility),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (results != null) ...[
                const SizedBox(height: 20),
                FadeSlideIn(
                  index: 2,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF102A2B)
                          : AppColors.mintGreen,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          color: AppColors.primaryGreen,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$eligibleCount of ${results.length} schemes match your profile',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? const Color(0xFF6EE7B7)
                                  : AppColors.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...List.generate(results.length, (index) {
                  final evaluation = results[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FadeSlideIn(
                      index: index + 2,
                      child: _EvaluationResultCard(
                        evaluation: evaluation,
                        s: s,
                        isDark: isDark,
                        onToggleBookmark: () =>
                            widget.store.toggleBookmark(evaluation.scheme.id),
                        onOpenDetail: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SchemeDetailScreen(
                              store: widget.store,
                              schemeId: evaluation.scheme.id,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _EvaluationResultCard extends StatelessWidget {
  const _EvaluationResultCard({
    required this.evaluation,
    required this.s,
    required this.isDark,
    required this.onToggleBookmark,
    required this.onOpenDetail,
  });

  final EligibilityEvaluation evaluation;
  final AppStrings s;
  final bool isDark;
  final VoidCallback onToggleBookmark;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = evaluation.scheme;
    final statusColor = evaluation.isEligible
        ? AppColors.primaryGreen
        : AppColors.inkMuted;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenDetail,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: evaluation.isEligible
                          ? (isDark
                              ? AppColors.primaryGreen.withValues(alpha: 0.22)
                              : AppColors.mintGreen)
                          : (isDark
                              ? AppColors.darkCanvas
                              : AppColors.lightCanvas),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      evaluation.isEligible
                          ? s.eligibleBadge
                          : s.notMatchedBadge,
                      style: TextStyle(
                        color: evaluation.isEligible
                            ? (isDark
                                ? const Color(0xFF6EE7B7)
                                : AppColors.primaryGreen)
                            : statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.categoryLabel(scheme.category),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: scheme.isBookmarked
                        ? 'Remove bookmark'
                        : 'Save bookmark',
                    onPressed: onToggleBookmark,
                    icon: Icon(
                      scheme.isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: scheme.isBookmarked
                          ? AppColors.primaryGreen
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                scheme.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              ...evaluation.matchedReasons.map(
                (reason) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 15,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          reason,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ...evaluation.unmetReasons.map(
                (reason) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 15,
                        color: Color(0xFFB45309),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          reason,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
