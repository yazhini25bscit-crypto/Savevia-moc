import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/scheme_notification.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_card.dart';
import 'scheme_detail_screen.dart';

enum _NotifTab { inbox, history, settings }

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.store,
  });

  final BookmarkStore store;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  _NotifTab _tab = _NotifTab.inbox;
  NotificationCategory? _selectedCategory;

  void _openScheme(String schemeId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeDetailScreen(
          store: widget.store,
          schemeId: schemeId,
        ),
      ),
    );
  }

  Future<void> _syncPendingDocs() async {
    final added = await widget.store.syncPendingDocumentAlerts();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added > 0
                ? 'Added $added pending document alert(s).'
                : 'All pending document alerts are already up to date.',
          ),
        ),
      );
  }

  Future<void> _sendSampleReminder() async {
    final target = widget.store.bookmarkedSchemes.isNotEmpty
        ? widget.store.bookmarkedSchemes.first
        : widget.store.schemes.first;
    await widget.store.triggerLocalReminder(
      scheme: target,
      category: NotificationCategory.reminder,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Local reminder scheduled for ${target.title}.'),
        ),
      );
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
        final settings = widget.store.notificationSettings;
        final active = widget.store.notifications.where((item) {
          if (_selectedCategory != null && item.category != _selectedCategory) {
            return false;
          }
          return true;
        }).toList();
        final history = widget.store.notificationHistory;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.notificationsTitle,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (_tab == _NotifTab.inbox &&
                  widget.store.unreadNotificationCount > 0)
                TextButton(
                  onPressed: widget.store.markAllNotificationsRead,
                  child: Text(s.markAllRead),
                )
              else if (_tab == _NotifTab.history && history.isNotEmpty)
                TextButton(
                  onPressed: widget.store.clearNotificationHistory,
                  child: Text(s.clearHistory),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              _TabSwitchBar(
                activeTab: _tab,
                inboxLabel:
                    s.inboxTabLabel(widget.store.unreadNotificationCount),
                historyLabel: s.historyTabLabel(history.length),
                settingsLabel: s.settingsTabLabel,
                isDark: isDark,
                onSelect: (tab) => setState(() => _tab = tab),
              ),
              const SizedBox(height: 16),
              if (_tab == _NotifTab.inbox) ...[
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                          label: Text(s.allChip),
                        ),
                      ),
                      ...NotificationCategory.values.map((category) {
                        final selected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: selected,
                            onSelected: (_) => setState(() {
                              _selectedCategory = selected ? null : category;
                            }),
                            avatar: Icon(
                              category.icon,
                              size: 16,
                              color: selected
                                  ? AppColors.primaryBlue
                                  : category.accentColor,
                            ),
                            label: Text(s.notificationCategoryLabel(category)),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _syncPendingDocs,
                      icon: const Icon(Icons.folder_open_rounded, size: 17),
                      label: Text(s.checkPendingDocs),
                    ),
                    FilledButton.icon(
                      onPressed: _sendSampleReminder,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                      ),
                      icon: const Icon(Icons.add_alert_rounded, size: 17),
                      label: Text(s.triggerReminder),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (active.isEmpty)
                  EmptyStateCard(
                    icon: Icons.notifications_off_outlined,
                    title: 'No active notifications',
                    subtitle:
                        'Trigger a reminder, check pending documents, or adjust your Notification Settings.',
                    actionLabel: s.settingsTabLabel,
                    onAction: () => setState(() => _tab = _NotifTab.settings),
                  )
                else
                  ...active.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NotificationCard(
                        item: item,
                        title: item.localizedTitle(lang),
                        message: item.localizedMessage(lang),
                        categoryLabel:
                            s.notificationCategoryLabel(item.category),
                        isDark: isDark,
                        onTap: () {
                          widget.store.markNotificationRead(item.id);
                          _openScheme(item.schemeId);
                        },
                        onArchive: () =>
                            widget.store.archiveNotification(item.id),
                      ),
                    ),
                  ),
              ] else if (_tab == _NotifTab.history) ...[
                if (history.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.history_rounded,
                    title: 'Notification history is empty',
                    subtitle:
                        'Delivered reminders, deadline alerts, and scheme updates will appear here.',
                  )
                else
                  ...history.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NotificationCard(
                        item: item,
                        title: item.localizedTitle(lang),
                        message: item.localizedMessage(lang),
                        categoryLabel:
                            s.notificationCategoryLabel(item.category),
                        isDark: isDark,
                        isHistoryView: true,
                        onTap: () => _openScheme(item.schemeId),
                      ),
                    ),
                  ),
              ] else ...[
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: settings.remindersEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        secondary: const Icon(
                          Icons.alarm_rounded,
                          color: AppColors.vibrantBlue,
                        ),
                        title: Text(
                          s.appRemindersSetting,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Local reminders for unfinished scheme checklists',
                        ),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(remindersEnabled: value),
                            ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.schemeUpdatesEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        secondary: const Icon(
                          Icons.campaign_rounded,
                          color: AppColors.primaryGreen,
                        ),
                        title: Text(
                          s.schemeUpdatesSetting,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Portal guideline & eligibility rule updates',
                        ),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(schemeUpdatesEnabled: value),
                            ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.pendingDocumentsEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        secondary: const Icon(
                          Icons.folder_open_rounded,
                          color: Color(0xFF0284C7),
                        ),
                        title: Text(
                          s.pendingDocAlertsSetting,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Alerts when bookmarked schemes have missing documents',
                        ),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(
                                pendingDocumentsEnabled: value,
                              ),
                            ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: settings.deadlinesEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        secondary: const Icon(
                          Icons.event_available_rounded,
                          color: AppColors.primaryBlue,
                        ),
                        title: Text(
                          s.deadlinesSetting,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'Warnings before verification & submission cutoffs',
                        ),
                        onChanged: (value) =>
                            widget.store.updateNotificationSettings(
                              settings.copyWith(deadlinesEnabled: value),
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.deadlineLeadTime,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choose how many days before a deadline to alert you.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [3, 7, 14].map((days) {
                            final selected = settings.reminderLeadDays == days;
                            return ChoiceChip(
                              selected: selected,
                              onSelected: (_) =>
                                  widget.store.updateNotificationSettings(
                                    settings.copyWith(reminderLeadDays: days),
                                  ),
                              label: Text('$days days before'),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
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

class _TabSwitchBar extends StatelessWidget {
  const _TabSwitchBar({
    required this.activeTab,
    required this.inboxLabel,
    required this.historyLabel,
    required this.settingsLabel,
    required this.isDark,
    required this.onSelect,
  });

  final _NotifTab activeTab;
  final String inboxLabel;
  final String historyLabel;
  final String settingsLabel;
  final bool isDark;
  final ValueChanged<_NotifTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          _buildSegment(inboxLabel, _NotifTab.inbox),
          _buildSegment(historyLabel, _NotifTab.history),
          _buildSegment(settingsLabel, _NotifTab.settings),
        ],
      ),
    );
  }

  Widget _buildSegment(String label, _NotifTab tab) {
    final selected = activeTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSelect(tab),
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
              fontSize: 12.5,
              color: selected ? AppColors.pureWhite : AppColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.title,
    required this.message,
    required this.categoryLabel,
    required this.isDark,
    required this.onTap,
    this.onArchive,
    this.isHistoryView = false,
  });

  final SchemeNotification item;
  final String title;
  final String message;
  final String categoryLabel;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback? onArchive;
  final bool isHistoryView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: (!isHistoryView && !item.isRead)
          ? (isDark ? const Color(0xFF13293D) : AppColors.skyBlue)
          : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: item.accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            categoryLabel,
                            style: TextStyle(
                              color: item.accentColor,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          item.timeLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      message,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (onArchive != null)
                IconButton(
                  tooltip: 'Archive notification',
                  onPressed: onArchive,
                  icon: const Icon(
                    Icons.archive_outlined,
                    size: 18,
                    color: AppColors.inkMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
