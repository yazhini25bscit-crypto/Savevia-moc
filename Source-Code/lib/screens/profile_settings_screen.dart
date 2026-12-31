import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/app_language.dart';
import '../services/auth_store.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../utils/auth_validators.dart';
import '../widgets/fade_slide_in.dart';
import 'notifications_screen.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({
    super.key,
    required this.store,
    this.authStore,
  });

  final BookmarkStore store;
  final AuthStore? authStore;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    final user = widget.authStore?.currentUser;
    _nameController = TextEditingController(text: user?.name ?? 'Citizen');
    _emailController = TextEditingController(
      text: user?.email ?? 'citizen@savevia.gov',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(AppStrings s) async {
    if (!_formKey.currentState!.validate()) return;
    final auth = widget.authStore;
    if (auth == null) return;
    final error = await auth.updateProfile(
      fullName: _nameController.text,
      email: auth.currentUser?.isGuest == true ? null : _emailController.text,
    );
    if (!mounted) return;
    setState(() {
      _isError = error != null;
      _statusMessage = error ?? s.profileSavedMsg;
    });
  }

  void _showPrivacyPolicy(AppStrings s) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(
              Icons.privacy_tip_rounded,
              color: AppColors.primaryGreen,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(s.privacyPolicyTitle)),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            s.privacyPolicyBody,
            style: const TextStyle(height: 1.45),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.closeLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final auth = widget.authStore;
    if (auth == null) return;
    await auth.logout();
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final listenable = widget.authStore == null
        ? widget.store
        : Listenable.merge([widget.store, widget.authStore!]);

    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        final lang = widget.store.selectedLanguage;
        final s = AppStrings.of(lang);
        final user = widget.authStore?.currentUser;
        final settings = widget.store.notificationSettings;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.profileSettingsTitle,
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
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          user?.isGuest == true
                              ? Icons.person_outline_rounded
                              : Icons.verified_user_rounded,
                          color: AppColors.pureWhite,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? 'Citizen User',
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.email ?? 'Offline profile',
                              style: TextStyle(
                                color: AppColors.pureWhite.withValues(
                                  alpha: 0.88,
                                ),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.authStore != null) ...[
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
                                const Icon(
                                  Icons.edit_rounded,
                                  color: AppColors.vibrantBlue,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  s.editProfileTitle,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (_statusMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: _isError
                                      ? const Color(0xFFFEE2E2)
                                      : AppColors.mintGreen,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _statusMessage!,
                                  style: TextStyle(
                                    color: _isError
                                        ? const Color(0xFFB91C1C)
                                        : AppColors.primaryGreen,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              key: const ValueKey('profile-name-field'),
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: s.fullNameLabel,
                                prefixIcon:
                                    const Icon(Icons.person_outline_rounded),
                              ),
                              validator: AuthValidators.validateName,
                            ),
                            if (user?.isGuest != true) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const ValueKey('profile-email-field'),
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: s.emailLabel,
                                  prefixIcon: const Icon(Icons.email_outlined),
                                ),
                                validator: AuthValidators.validateEmail,
                              ),
                            ],
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              key: const ValueKey('save-profile-btn'),
                              onPressed: () => _saveProfile(s),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primaryGreen,
                              ),
                              icon: const Icon(Icons.save_rounded, size: 18),
                              label: Text(s.saveProfileButton),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              FadeSlideIn(
                index: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.translate_rounded,
                              color: AppColors.vibrantBlue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s.languagePreference,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.languagePreferenceSub,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [AppLanguage.english, AppLanguage.tamil]
                              .map((option) {
                            final selected = option == lang;
                            return ChoiceChip(
                              key: ValueKey('profile-lang-${option.code}'),
                              selected: selected,
                              selectedColor: AppColors.mintGreen,
                              onSelected: (_) =>
                                  widget.store.setLanguage(option),
                              label: Text(option.nativeName),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 3,
                child: Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.notifications_active_rounded,
                              color: AppColors.primaryBlue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.notificationsTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => NotificationsScreen(
                                    store: widget.store,
                                  ),
                                ),
                              ),
                              child: Text(s.manage),
                            ),
                          ],
                        ),
                      ),
                      SwitchListTile(
                        value: settings.remindersEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        title: Text(s.appRemindersSetting),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(remindersEnabled: value),
                            ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.schemeUpdatesEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        title: Text(s.schemeUpdatesSetting),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(schemeUpdatesEnabled: value),
                            ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.pendingDocumentsEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        title: Text(s.pendingDocAlertsSetting),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(pendingDocumentsEnabled: value),
                            ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.deadlinesEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        title: Text(s.deadlinesSetting),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(deadlinesEnabled: value),
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 4,
                child: Card(
                  child: ListTile(
                    key: const ValueKey('privacy-policy-tile'),
                    leading: const Icon(
                      Icons.privacy_tip_rounded,
                      color: AppColors.primaryGreen,
                    ),
                    title: Text(
                      s.privacyPolicyTitle,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(s.privacyPolicySummary),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showPrivacyPolicy(s),
                  ),
                ),
              ),
              if (widget.authStore != null) ...[
                const SizedBox(height: 18),
                FadeSlideIn(
                  index: 5,
                  child: FilledButton.icon(
                    key: const ValueKey('profile-logout-btn'),
                    onPressed: _logout,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB91C1C),
                      foregroundColor: AppColors.pureWhite,
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(s.logoutButton),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
