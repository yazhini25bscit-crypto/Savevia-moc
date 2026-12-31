import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/app_language.dart';
import '../services/auth_store.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../utils/auth_validators.dart';
import '../widgets/fade_slide_in.dart';

enum _AuthMode { login, register, forgotPassword }

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authStore,
    this.bookmarkStore,
  });

  final AuthStore authStore;
  final BookmarkStore? bookmarkStore;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  _AuthMode _mode = _AuthMode.login;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitting = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _switchMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
      _errorMessage = null;
      _successMessage = null;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      switch (_mode) {
        case _AuthMode.login:
          final error = await widget.authStore.login(
            email: _emailController.text,
            password: _passwordController.text,
          );
          if (error != null && mounted) {
            setState(() => _errorMessage = error);
          }
        case _AuthMode.register:
          final error = await widget.authStore.register(
            fullName: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          );
          if (error != null && mounted) {
            setState(() => _errorMessage = error);
          }
        case _AuthMode.forgotPassword:
          final error = await widget.authStore.resetPassword(
            email: _emailController.text,
            newPassword: _passwordController.text,
          );
          if (mounted) {
            if (error != null) {
              setState(() => _errorMessage = error);
            } else {
              _passwordController.clear();
              _confirmController.clear();
              setState(() {
                _mode = _AuthMode.login;
                _successMessage =
                    'Password updated. Sign in with your new password.';
              });
            }
          }
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final listenable = widget.bookmarkStore ?? Listenable.merge(const []);

    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        final language =
            widget.bookmarkStore?.selectedLanguage ?? AppLanguage.english;
        final s = AppStrings.of(language);

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
              children: [
                FadeSlideIn(
                  index: 0,
                  child: _AuthHeaderCard(
                    mode: _mode,
                    s: s,
                    language: language,
                    onToggleLanguage: widget.bookmarkStore == null
                        ? null
                        : () => widget.bookmarkStore!.setLanguage(
                              language == AppLanguage.tamil
                                  ? AppLanguage.english
                                  : AppLanguage.tamil,
                            ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  index: 1,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            key: ValueKey('${_mode.name}-${language.code}'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ModeTabs(
                                mode: _mode,
                                s: s,
                                onSelect: _switchMode,
                                isDark: isDark,
                              ),
                              const SizedBox(height: 18),
                              if (_errorMessage != null) ...[
                                _FeedbackBanner(
                                  message: _errorMessage!,
                                  isSuccess: false,
                                ),
                                const SizedBox(height: 14),
                              ],
                              if (_successMessage != null) ...[
                                _FeedbackBanner(
                                  message: _successMessage!,
                                  isSuccess: true,
                                ),
                                const SizedBox(height: 14),
                              ],
                              if (_mode == _AuthMode.register) ...[
                                TextFormField(
                                  key: const ValueKey('auth-name-field'),
                                  controller: _nameController,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: s.fullNameLabel,
                                    hintText: 'Enter your full name',
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                  validator: AuthValidators.validateName,
                                ),
                                const SizedBox(height: 12),
                              ],
                              TextFormField(
                                key: const ValueKey('auth-email-field'),
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: s.emailLabel,
                                  hintText: 'citizen@savevia.gov',
                                  prefixIcon: const Icon(Icons.email_outlined),
                                ),
                                validator: AuthValidators.validateEmail,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                key: const ValueKey('auth-password-field'),
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: _mode == _AuthMode.login
                                    ? TextInputAction.done
                                    : TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: _mode == _AuthMode.forgotPassword
                                      ? s.newPasswordLabel
                                      : s.passwordLabel,
                                  hintText:
                                      'Minimum 6 chars (letters + number)',
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                  ),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? 'Show password'
                                        : 'Hide password',
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: AuthValidators.validatePassword,
                              ),
                              if (_mode != _AuthMode.login) ...[
                                const SizedBox(height: 12),
                                TextFormField(
                                  key: const ValueKey('auth-confirm-field'),
                                  controller: _confirmController,
                                  obscureText: _obscureConfirm,
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                    labelText: s.confirmPasswordLabel,
                                    hintText: 'Re-enter your password',
                                    prefixIcon: const Icon(
                                      Icons.lock_reset_rounded,
                                    ),
                                    suffixIcon: IconButton(
                                      tooltip: _obscureConfirm
                                          ? 'Show password'
                                          : 'Hide password',
                                      onPressed: () => setState(
                                        () =>
                                            _obscureConfirm = !_obscureConfirm,
                                      ),
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) =>
                                      AuthValidators.validateConfirmPassword(
                                    value,
                                    _passwordController.text,
                                  ),
                                ),
                              ],
                              if (_mode == _AuthMode.login)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () =>
                                        _switchMode(_AuthMode.forgotPassword),
                                    child: Text(
                                      s.forgotPassword,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _submitting ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _mode == _AuthMode.register
                                      ? AppColors.primaryGreen
                                      : AppColors.primaryBlue,
                                ),
                                icon: Icon(
                                  switch (_mode) {
                                    _AuthMode.login => Icons.login_rounded,
                                    _AuthMode.register =>
                                      Icons.person_add_rounded,
                                    _AuthMode.forgotPassword =>
                                      Icons.restart_alt_rounded,
                                  },
                                  size: 18,
                                ),
                                label: Text(
                                  switch (_mode) {
                                    _AuthMode.login => s.signInButton,
                                    _AuthMode.register => s.createAccountButton,
                                    _AuthMode.forgotPassword =>
                                      s.resetPasswordButton,
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (_mode == _AuthMode.forgotPassword)
                                TextButton(
                                  onPressed: () => _switchMode(_AuthMode.login),
                                  child: Text(s.loginTab),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  index: 2,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryGreen
                                          .withValues(alpha: 0.2)
                                      : AppColors.mintGreen,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.explore_outlined,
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
                                      s.continueAsGuest,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      s.heroSubtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _submitting
                                ? null
                                : () => widget.authStore.continueAsGuest(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark
                                  ? const Color(0xFF6EE7B7)
                                  : AppColors.primaryGreen,
                              side: const BorderSide(
                                color: AppColors.primaryGreen,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            icon: const Icon(
                              Icons.person_outline_rounded,
                              size: 18,
                            ),
                            label: Text(
                              s.continueAsGuest,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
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
          ),
        );
      },
    );
  }
}

class _AuthHeaderCard extends StatelessWidget {
  const _AuthHeaderCard({
    required this.mode,
    required this.s,
    required this.language,
    this.onToggleLanguage,
  });

  final _AuthMode mode;
  final AppStrings s;
  final AppLanguage language;
  final VoidCallback? onToggleLanguage;

  @override
  Widget build(BuildContext context) {
    final title = switch (mode) {
      _AuthMode.login => s.welcomeSavevia,
      _AuthMode.register => s.createProfileTitle,
      _AuthMode.forgotPassword => s.recoverAccessTitle,
    };
    final subtitle = s.tagline;

    return Container(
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  color: AppColors.pureWhite,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Savevia',
                style: TextStyle(
                  color: AppColors.pureWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              if (onToggleLanguage != null)
                ActionChip(
                  onPressed: onToggleLanguage,
                  backgroundColor: AppColors.pureWhite.withValues(alpha: 0.2),
                  side: BorderSide(
                    color: AppColors.pureWhite.withValues(alpha: 0.4),
                  ),
                  label: Text(
                    language == AppLanguage.tamil ? 'English' : 'தமிழ்',
                    style: const TextStyle(
                      color: AppColors.pureWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: AppColors.pureWhite.withValues(alpha: 0.9),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({
    required this.mode,
    required this.s,
    required this.onSelect,
    required this.isDark,
  });

  final _AuthMode mode;
  final AppStrings s;
  final ValueChanged<_AuthMode> onSelect;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCanvas : AppColors.lightCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabPill(
              label: s.loginTab,
              selected: mode == _AuthMode.login,
              onTap: () => onSelect(_AuthMode.login),
            ),
          ),
          Expanded(
            child: _TabPill(
              label: s.registerTab,
              selected: mode == _AuthMode.register,
              onTap: () => onSelect(_AuthMode.register),
            ),
          ),
          Expanded(
            child: _TabPill(
              label: s.resetTab,
              selected: mode == _AuthMode.forgotPassword,
              onTap: () => onSelect(_AuthMode.forgotPassword),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: selected
                ? AppColors.pureWhite
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.message,
    required this.isSuccess,
  });

  final String message;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final bg = isSuccess
        ? AppColors.mintGreen
        : const Color(0xFFFEE2E2);
    final fg = isSuccess
        ? AppColors.primaryGreen
        : const Color(0xFFB91C1C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            color: fg,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: fg,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
