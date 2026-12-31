import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_language.dart';

enum NotificationCategory {
  reminder('Reminders', Icons.alarm_rounded, AppColors.vibrantBlue),
  schemeUpdate(
    'Scheme Updates',
    Icons.campaign_rounded,
    AppColors.primaryGreen,
  ),
  pendingDocument(
    'Pending Documents',
    Icons.folder_open_rounded,
    Color(0xFF0284C7),
  ),
  deadline('Deadlines', Icons.event_available_rounded, AppColors.primaryBlue);

  const NotificationCategory(this.label, this.icon, this.accentColor);

  final String label;
  final IconData icon;
  final Color accentColor;
}

class NotificationSettings {
  const NotificationSettings({
    this.remindersEnabled = true,
    this.schemeUpdatesEnabled = true,
    this.pendingDocumentsEnabled = true,
    this.deadlinesEnabled = true,
    this.reminderLeadDays = 7,
  });

  final bool remindersEnabled;
  final bool schemeUpdatesEnabled;
  final bool pendingDocumentsEnabled;
  final bool deadlinesEnabled;
  final int reminderLeadDays;

  bool isCategoryEnabled(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.reminder => remindersEnabled,
      NotificationCategory.schemeUpdate => schemeUpdatesEnabled,
      NotificationCategory.pendingDocument => pendingDocumentsEnabled,
      NotificationCategory.deadline => deadlinesEnabled,
    };
  }

  NotificationSettings copyWith({
    bool? remindersEnabled,
    bool? schemeUpdatesEnabled,
    bool? pendingDocumentsEnabled,
    bool? deadlinesEnabled,
    int? reminderLeadDays,
  }) {
    return NotificationSettings(
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      schemeUpdatesEnabled: schemeUpdatesEnabled ?? this.schemeUpdatesEnabled,
      pendingDocumentsEnabled:
          pendingDocumentsEnabled ?? this.pendingDocumentsEnabled,
      deadlinesEnabled: deadlinesEnabled ?? this.deadlinesEnabled,
      reminderLeadDays: reminderLeadDays ?? this.reminderLeadDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'remindersEnabled': remindersEnabled,
        'schemeUpdatesEnabled': schemeUpdatesEnabled,
        'pendingDocumentsEnabled': pendingDocumentsEnabled,
        'deadlinesEnabled': deadlinesEnabled,
        'reminderLeadDays': reminderLeadDays,
      };

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      remindersEnabled: json['remindersEnabled'] as bool? ?? true,
      schemeUpdatesEnabled: json['schemeUpdatesEnabled'] as bool? ?? true,
      pendingDocumentsEnabled:
          json['pendingDocumentsEnabled'] as bool? ?? true,
      deadlinesEnabled: json['deadlinesEnabled'] as bool? ?? true,
      reminderLeadDays: json['reminderLeadDays'] as int? ?? 7,
    );
  }
}

class SchemeNotification {
  const SchemeNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.schemeId,
    this.category = NotificationCategory.reminder,
    this.isRead = false,
    this.isArchived = false,
    this.isUrgent = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final String schemeId;
  final NotificationCategory category;
  final bool isRead;
  final bool isArchived;
  final bool isUrgent;

  Color get accentColor => category.accentColor;

  IconData get icon => category.icon;

  String localizedTitle(AppLanguage language) {
    if (language != AppLanguage.tamil) return title;
    return switch (id) {
      'notif-1' => 'கல்வி உதவித்தொகை கடைசி நாள்',
      'notif-2' => 'நிலுவை ஆவணங்கள் எச்சரிக்கை',
      'notif-3' => 'மருத்துவக் காப்பீடு இணையதள புதுப்பிப்பு',
      'notif-4' => 'வாராந்திர விண்ணப்ப நினைவூட்டல்',
      _ => title,
    };
  }

  String localizedMessage(AppLanguage language) {
    if (language != AppLanguage.tamil) return message;
    return switch (id) {
      'notif-1' =>
          'மெட்ரிக் பிந்தைய கல்வி உதவித்தொகை விண்ணப்பம் 21 நாட்களில் முடிவடைகிறது.',
      'notif-2' =>
          'விண்ணப்பத்திற்கு முன் தேவையான 4 ஆவணங்களைத் தயாராக வைக்கவும்.',
      'notif-3' =>
          'குடும்ப e-KYC முடிந்தவுடன் டிஜிட்டல் மருத்துவ அட்டை உடனடியாகப் பெறலாம்.',
      'notif-4' =>
          'நுண்ணீர் பாசன மானிய விண்ணப்பம் திறந்துள்ளது; நில ஆய்வைப் பதிவு செய்யவும்.',
      _ => message,
    };
  }

  SchemeNotification copyWith({
    bool? isRead,
    bool? isArchived,
    String? message,
    String? timeLabel,
  }) {
    return SchemeNotification(
      id: id,
      title: title,
      message: message ?? this.message,
      timeLabel: timeLabel ?? this.timeLabel,
      schemeId: schemeId,
      category: category,
      isRead: isRead ?? this.isRead,
      isArchived: isArchived ?? this.isArchived,
      isUrgent: isUrgent,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'timeLabel': timeLabel,
        'schemeId': schemeId,
        'category': category.name,
        'isRead': isRead,
        'isArchived': isArchived,
        'isUrgent': isUrgent,
      };

  factory SchemeNotification.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String? ?? '';
    final category = NotificationCategory.values.firstWhere(
      (item) => item.name == catName,
      orElse: () => NotificationCategory.reminder,
    );
    return SchemeNotification(
      id: json['id'] as String? ?? 'notif',
      title: json['title'] as String? ?? 'Notification',
      message: json['message'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? 'Just now',
      schemeId: json['schemeId'] as String? ?? 'merit-scholarship',
      category: category,
      isRead: json['isRead'] as bool? ?? false,
      isArchived: json['isArchived'] as bool? ?? false,
      isUrgent: json['isUrgent'] as bool? ?? false,
    );
  }
}

const List<SchemeNotification> kDefaultNotifications = [
  SchemeNotification(
    id: 'notif-1',
    title: 'Scholarship Submission Deadline',
    message:
        'NSP 2026–27 portal open Jun 1 – Dec 31, 2026. Complete 14-digit OTR & Aadhaar bank seeding.',
    timeLabel: '2h ago',
    schemeId: 'merit-scholarship',
    category: NotificationCategory.deadline,
    isUrgent: true,
  ),
  SchemeNotification(
    id: 'notif-2',
    title: 'Pending Documents Alert',
    message:
        '4 required documents remaining for Post-Matric Merit Scholarship before portal upload.',
    timeLabel: '5h ago',
    schemeId: 'merit-scholarship',
    category: NotificationCategory.pendingDocument,
  ),
  SchemeNotification(
    id: 'notif-3',
    title: 'Ayushman Vay Vandana Update',
    message:
        'Senior citizens aged 70+ can complete Aadhaar e-KYC on beneficiary.nha.gov.in for ₹5L cover.',
    timeLabel: 'Yesterday',
    schemeId: 'citizen-health-shield',
    category: NotificationCategory.schemeUpdate,
  ),
  SchemeNotification(
    id: 'notif-4',
    title: 'Weekly Application Reminder',
    message:
        'PMKSY Per Drop More Crop (55%/45% subsidy) is open. Prepare land ROR extract.',
    timeLabel: '2d ago',
    schemeId: 'agri-drip-support',
    category: NotificationCategory.reminder,
  ),
];
