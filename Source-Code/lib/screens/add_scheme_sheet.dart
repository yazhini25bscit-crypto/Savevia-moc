import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/scheme_bookmark.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';

class AddSchemeSheet extends StatefulWidget {
  const AddSchemeSheet({super.key, required this.store});

  final BookmarkStore store;

  @override
  State<AddSchemeSheet> createState() => _AddSchemeSheetState();
}

class _AddSchemeSheetState extends State<AddSchemeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _departmentController = TextEditingController();
  final _summaryController = TextEditingController();
  final _requirementController = TextEditingController();
  final _nextStepController = TextEditingController();
  SchemeCategory _selectedCategory = SchemeCategory.education;

  @override
  void dispose() {
    _titleController.dispose();
    _departmentController.dispose();
    _summaryController.dispose();
    _requirementController.dispose();
    _nextStepController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.store.addCustomScheme(
      title: _titleController.text,
      department: _departmentController.text,
      category: _selectedCategory,
      summary: _summaryController.text,
      requirement: _requirementController.text,
      nextStep: _nextStepController.text,
    );
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(widget.store.selectedLanguage);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 16, 18, bottomInset + 22),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppGradients.blueGreenButton,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.bookmark_add_rounded,
                      color: AppColors.pureWhite,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.addBookmark,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Save a government service with requirements & next step',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Scheme name',
                  hintText: 'e.g. State Solar Rooftop Subsidy',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a scheme name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _departmentController,
                decoration: const InputDecoration(
                  labelText: 'Department / Office',
                  hintText: 'e.g. Renewable Energy Agency',
                  prefixIcon: Icon(Icons.account_balance_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Category',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SchemeCategory.values.map((category) {
                  final selected = category == _selectedCategory;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: selected
                          ? AppColors.primaryBlue
                          : category.accentColor,
                    ),
                    label: Text(s.categoryLabel(category)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _summaryController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Short summary',
                  hintText: 'What benefit does this scheme offer?',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a short summary';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _requirementController,
                decoration: const InputDecoration(
                  labelText: 'Key eligibility requirement',
                  hintText: 'e.g. Residential electricity meter proof',
                  prefixIcon: Icon(Icons.verified_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nextStepController,
                decoration: const InputDecoration(
                  labelText: 'First checklist action',
                  hintText: 'e.g. Collect latest utility bill copy',
                  prefixIcon: Icon(Icons.check_circle_outline_rounded),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(s.saveBookmark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
