import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/scheme_notification.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';

class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({
    super.key,
    required this.store,
    required this.onSelectScheme,
    required this.onOpenFullCenter,
  });

  final BookmarkStore store;
  final ValueChanged<String> onSelectScheme;
  final VoidCallback onOpenFullCenter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final lang = store.selectedLanguage;
        final s = AppStrings.of(lang);
        final items = store.notifications;
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      gradient: AppGradients.blueGreenButton,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.notifications_rounded,
                      color: AppColors.pureWhite,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.schemeNotifications,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          s.unreadRemindersLabel(store.unreadNotificationCount),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (store.unreadNotificationCount > 0)
                    TextButton(
                      onPressed: store.markAllNotificationsRead,
                      child: Text(s.markAllRead),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              ...items.take(3).map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _NotificationTile(
                    item: item,
                    title: item.localizedTitle(lang),
                    message: item.localizedMessage(lang),
                    isDark: isDark,
                    onTap: () {
                      store.markNotificationRead(item.id);
                      Navigator.of(context).pop();
                      onSelectScheme(item.schemeId);
                    },
                  ),
                );
              }),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onOpenFullCenter();
                  },
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: Text(s.settingsHistoryButton),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.title,
    required this.message,
    required this.isDark,
    required this.onTap,
  });

  final SchemeNotification item;
  final String title;
  final String message;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: item.isRead
          ? null
          : (isDark ? const Color(0xFF13293D) : AppColors.skyBlue),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.accentColor.withValues(
                    alpha: isDark ? 0.24 : 0.14,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: item.accentColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.timeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: item.accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
