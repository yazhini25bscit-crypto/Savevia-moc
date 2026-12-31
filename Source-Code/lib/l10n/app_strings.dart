import '../models/app_language.dart';
import '../models/scheme_bookmark.dart';
import '../models/scheme_notification.dart';

class FaqEntry {
  const FaqEntry({
    required this.topic,
    required this.question,
    required this.answer,
  });

  final String topic;
  final String question;
  final String answer;
}

class AppStrings {
  const AppStrings._(this.isTamil);

  final bool isTamil;

  static AppStrings of(AppLanguage language) =>
      AppStrings._(language == AppLanguage.tamil);

  // Brand & Navigation
  String get appName => 'Savevia';
  String get tagline =>
      isTamil
          ? 'அரசு திட்டங்கள் எளிமையாக்கப்பட்டுள்ளன'
          : 'Government schemes made simple';
  String get splashFooter =>
      isTamil
          ? 'ஆஃப்லைன் குடிமக்கள் வழிகாட்டி & புக்மார்க்குகள்'
          : 'Offline Citizen Guide & Bookmarks';
  String get appSubtitle =>
      isTamil
          ? 'அரசு சேவைகள் & திட்ட புக்மார்க்குகள்'
          : 'Government Services & Scheme Bookmarks';

  String get navHome => isTamil ? 'முகப்பு' : 'Home';
  String get navSchemes => isTamil ? 'திட்டங்கள்' : 'Schemes';
  String get navSaved => isTamil ? 'சேமித்தவை' : 'Saved';
  String get navGuide => isTamil ? 'வழிகாட்டி' : 'Guide';

  // Common Actions
  String get seeAll => isTamil ? 'அனைத்தும்' : 'See all';
  String get manage => isTamil ? 'நிர்வகி' : 'Manage';
  String get details => isTamil ? 'விவரங்கள்' : 'Details';
  String get bookmark => isTamil ? 'சேமி' : 'Bookmark';
  String get bookmarked => isTamil ? 'சேமிக்கப்பட்டது' : 'Bookmarked';
  String get remove => isTamil ? 'நீக்கு' : 'Remove';
  String get cancel => isTamil ? 'ரத்து செய்' : 'Cancel';
  String get reset => isTamil ? 'மீட்டமை' : 'Reset';
  String get resetFilters => isTamil ? 'வடிகட்டிகளை மீட்டமை' : 'Reset filters';
  String get clearAll => isTamil ? 'அனைத்தும் நீக்கு' : 'Clear all';
  String get saveBookmark => isTamil ? 'புக்மார்க் சேமி' : 'Save Bookmark';
  String get removeBookmark => isTamil ? 'புக்மார்க் நீக்கு' : 'Remove Bookmark';
  String get markAllRead =>
      isTamil ? 'அனைத்தும் படித்ததாக குறி' : 'Mark all read';
  String get clearHistory => isTamil ? 'வரலாற்றை அழி' : 'Clear history';
  String get languageLabel => isTamil ? 'மொழி' : 'Language';
  String get languagePreference =>
      isTamil ? 'மொழி விருப்பம்' : 'Language Preference';
  String get languagePreferenceSub =>
      isTamil
          ? 'திரைகள், மெனுக்கள் மற்றும் அறிவிப்புகளுக்கான மொழியைத் தேர்ந்தெடுக்கவும்.'
          : 'Choose your preferred language across all screens, menus, and alerts.';

  // Categories & Stages
  String categoryLabel(SchemeCategory category) {
    if (!isTamil) return category.label;
    return switch (category) {
      SchemeCategory.education => 'கல்வி',
      SchemeCategory.agriculture => 'விவசாயம்',
      SchemeCategory.healthcare => 'மருத்துவம்',
      SchemeCategory.women => 'பெண்கள்',
      SchemeCategory.employment => 'வேலைவாய்ப்பு',
      SchemeCategory.housing => 'வீட்டுவசதி',
      SchemeCategory.seniorCitizen => 'மூத்த குடிமக்கள்',
    };
  }

  String stageLabel(ApplicationStage stage) {
    if (!isTamil) return stage.label;
    return switch (stage) {
      ApplicationStage.saved => 'சேமிக்கப்பட்டது',
      ApplicationStage.preparing => 'ஆவணத் தயாரிப்பு',
      ApplicationStage.submitted => 'சமர்ப்பிக்கப்பட்டது',
      ApplicationStage.verified => 'சரிபார்ப்பில்',
      ApplicationStage.approved => 'அங்கீகரிக்கப்பட்டது',
    };
  }

  String notificationCategoryLabel(NotificationCategory category) {
    if (!isTamil) return category.label;
    return switch (category) {
      NotificationCategory.reminder => 'நினைவூட்டல்கள்',
      NotificationCategory.schemeUpdate => 'திட்ட புதுப்பிப்புகள்',
      NotificationCategory.pendingDocument => 'நிலுவை ஆவணங்கள்',
      NotificationCategory.deadline => 'கடைசி நாட்கள்',
    };
  }

  // Hero & Dashboard
  String get heroBadge =>
      isTamil ? 'குடிமக்கள் திட்ட வழிகாட்டி' : 'CITIZEN SCHEME GUIDE';
  String get heroTitle =>
      isTamil
          ? 'அரசு திட்டங்களைத் தெளிவுடன் ஒழுங்கமையுங்கள்'
          : 'Organize public schemes with clarity & next steps';
  String get heroSubtitle =>
      isTamil
          ? 'திட்டங்களைச் சேமித்து, ஆவணங்களைச் சரிபார்த்து, ஒவ்வொரு படியையும் ஆஃப்லைனில் கண்காணியுங்கள்.'
          : 'Save schemes, verify required documents, and track every readiness step offline.';
  String savedSchemesCountLabel(int count) =>
      isTamil ? '$count சேமித்த திட்டங்கள்' : '$count saved schemes';
  String checklistStepsCountLabel(int done, int total) =>
      isTamil ? '$done / $total படிகள்' : '$done / $total checklist steps';
  String get exploreSchemes =>
      isTamil ? 'திட்டங்களைப் பார்' : 'Explore Schemes';
  String get myChecklist => isTamil ? 'என் பட்டியல்' : 'My Checklist';
  String get searchPlaceholder =>
      isTamil
          ? 'பெயர், பிரிவு, துறை அல்லது குறிச்சொல் தேடுங்கள்...'
          : 'Search by name, category, department, or keyword...';
  String get checkEligibility =>
      isTamil ? 'தகுதி சரிபார்ப்பு' : 'Check Eligibility';
  String get checkEligibilitySub =>
      isTamil ? 'வயது, வருமானம் & மாநிலம்' : 'Age, income & state';
  String get activityTracker =>
      isTamil ? 'செயல்பாட்டு கண்காணிப்பு' : 'Activity Tracker';
  String get categoriesTitle => isTamil ? 'பிரிவுகள்' : 'Categories';
  String get savedSchemesTitle =>
      isTamil ? 'சேமித்த திட்டங்கள்' : 'Saved Schemes';
  String get popularSchemesTitle =>
      isTamil ? 'பிரபல திட்டங்கள்' : 'Popular Schemes';
  String get searchResultsTitle =>
      isTamil ? 'தேடல் முடிவுகள்' : 'Search Results';
  String get exploreDirectory =>
      isTamil ? 'அனைத்தையும் பார்' : 'Explore directory';
  String get allResults => isTamil ? 'அனைத்து முடிவுகள்' : 'All results';
  String get guestLabel => isTamil ? 'விருந்தினர்' : 'Guest';

  // Scheme Directory & Cards
  String get schemeDirectory =>
      isTamil ? 'திட்டங்களின் பட்டியல்' : 'Scheme Directory';
  String get savedFilter => isTamil ? 'சேமித்தவை' : 'Saved';
  String get addBookmark => isTamil ? 'புதிய புக்மார்க்' : 'Add Bookmark';
  String get allChip => isTamil ? 'அனைத்தும்' : 'All';
  String get eligibilityLabel => isTamil ? 'தகுதி' : 'Eligibility';
  String get stepsShort => isTamil ? 'படிகள்' : 'steps';
  String schemesShownCount(int count) =>
      isTamil
          ? '$count திட்டங்கள் காட்டப்படுகின்றன'
          : '$count ${count == 1 ? 'scheme' : 'schemes'} shown';

  // Scheme Details
  String get applicationProgress =>
      isTamil ? 'விண்ணப்ப முன்னேற்றம்' : 'Application Progress';
  String get benefitsTitle => isTamil ? 'நன்மைகள்' : 'Benefits';
  String get clearExampleTitle =>
      isTamil ? 'தெளிவான குடிமக்கள் உதாரணம்' : 'Clear Citizen Example';
  String get requiredDocuments =>
      isTamil ? 'தேவையான ஆவணங்கள்' : 'Required Documents';
  String get applicationSteps =>
      isTamil ? 'விண்ணப்பிக்கும் படிகள்' : 'Application Steps';
  String get officialLinks =>
      isTamil ? 'அதிகாரப்பூர்வ இணையதளங்கள்' : 'Official Links';
  String get verificationDates =>
      isTamil ? 'சரிபார்ப்பு தேதிகள்' : 'Verification Dates';
  String get actionableChecklist =>
      isTamil ? 'செயல்பாட்டு சரிபார்ப்புப் பட்டியல்' : 'Actionable Checklist';
  String get completePill => isTamil ? 'முடிந்தது' : 'Complete';

  // Saved & Checklist Page
  String get savedAndChecklist =>
      isTamil ? 'சேமித்தவை & சரிபார்ப்பு' : 'Saved & Checklist';
  String get applicationReadiness =>
      isTamil ? 'விண்ணப்பத் தயார்நிலை' : 'Application Readiness';
  String get inProgressChip => isTamil ? 'நடைபெறுகிறது' : 'In Progress';
  String get readyChip => isTamil ? 'தயார்' : 'Ready';
  String get allCategoriesChip =>
      isTamil ? 'அனைத்து பிரிவுகளும்' : 'All categories';
  String get clearAllTitle =>
      isTamil
          ? 'சேமித்த அனைத்து திட்டங்களையும் நீக்கவா?'
          : 'Clear all saved schemes?';
  String get removeAll => isTamil ? 'அனைத்தும் நீக்கு' : 'Remove All';

  // Auth Screen
  String get welcomeSavevia =>
      isTamil ? 'சேவியாவிற்கு வரவேற்கிறோம்' : 'Welcome to Savevia';
  String get createProfileTitle =>
      isTamil ? 'குடிமக்கள் கணக்கை உருவாக்குங்கள்' : 'Create Your Citizen Profile';
  String get recoverAccessTitle =>
      isTamil ? 'கணக்கை மீட்டெடுக்கவும்' : 'Recover Account Access';
  String get loginTab => isTamil ? 'உள்நுழைக' : 'Login';
  String get registerTab => isTamil ? 'பதிவு செய்க' : 'Register';
  String get resetTab => isTamil ? 'மீட்டமை' : 'Reset';
  String get fullNameLabel => isTamil ? 'முழுப் பெயர்' : 'Full Name';
  String get emailLabel => isTamil ? 'மின்னஞ்சல் முகவரி' : 'Email Address';
  String get passwordLabel => isTamil ? 'கடவுச்சொல்' : 'Password';
  String get newPasswordLabel =>
      isTamil ? 'புதிய கடவுச்சொல்' : 'New Password';
  String get confirmPasswordLabel =>
      isTamil ? 'கடவுச்சொல்லை உறுதி செய்க' : 'Confirm Password';
  String get forgotPassword =>
      isTamil ? 'கடவுச்சொல் மறந்துவிட்டதா?' : 'Forgot Password?';
  String get signInButton => isTamil ? 'உள்நுழைக' : 'Sign In';
  String get createAccountButton =>
      isTamil ? 'கணக்கை உருவாக்கு' : 'Create Account';
  String get resetPasswordButton =>
      isTamil ? 'கடவுச்சொல்லை மாற்று' : 'Reset Password';
  String get continueAsGuest =>
      isTamil ? 'விருந்தினராகத் தொடரவும்' : 'Continue as Guest';

  // Citizen Guide
  String get citizenGuide =>
      isTamil ? 'குடிமக்கள் வழிகாட்டி' : 'Citizen Guide';
  String get stepByStepReadiness =>
      isTamil
          ? 'படிப்படியான திட்டத் தயார்நிலை'
          : 'Step-by-Step Scheme Readiness';
  String get docReadinessQuickCheck =>
      isTamil
          ? 'ஆவணத் தயார்நிலை விரைவு சரிபார்ப்பு'
          : 'Document Readiness Quick Check';
  String get stepByStepAppInstructions =>
      isTamil
          ? 'படிப்படியான விண்ணப்ப வழிமுறைகள்'
          : 'Step-by-Step Application Instructions';
  String get officialGovPortals =>
      isTamil ? 'அதிகாரப்பூர்வ அரசு இணையதளங்கள்' : 'Official Government Portals';

  // Eligibility Checker
  String get eligibilityChecker =>
      isTamil ? 'தகுதி சரிபார்ப்பான்' : 'Eligibility Checker';
  String get quickEligibilityCheck =>
      isTamil
          ? 'விரைவான குடிமக்கள் தகுதி சரிபார்ப்பு'
          : 'Quick Citizen Eligibility Check';
  String get ageYearsLabel => isTamil ? 'வயது (ஆண்டுகள்)' : 'Age (years)';
  String get annualIncomeLabel =>
      isTamil ? 'ஆண்டு வருமானம் (₹)' : 'Annual Income (₹)';
  String get occupationLabel => isTamil ? 'தொழில்' : 'Occupation';
  String get stateLabel => isTamil ? 'மாநிலம் / யூனியன் பிரதேசம்' : 'State / UT';
  String get eligibleBadge => isTamil ? 'தகுதியுடையது' : 'Eligible';
  String get notMatchedBadge =>
      isTamil ? 'பொருந்தவில்லை' : 'Not Matched';

  // Activity Tracker
  String get citizenProgressOverview =>
      isTamil
          ? 'குடிமக்கள் முன்னேற்ற சுருக்கம்'
          : 'Citizen Progress Overview';
  String get completedChecklists =>
      isTamil ? 'முடிக்கப்பட்ட பட்டியல்கள்' : 'Completed Checklists';
  String get recentlyViewedSchemes =>
      isTamil ? 'சமீபத்தில் பார்த்த திட்டங்கள்' : 'Recently Viewed Schemes';

  // Notifications
  String get schemeNotifications =>
      isTamil ? 'திட்ட அறிவிப்புகள்' : 'Scheme Notifications';
  String get notificationsTitle => isTamil ? 'அறிவிப்புகள்' : 'Notifications';
  String unreadRemindersLabel(int count) =>
      isTamil
          ? '$count படிக்காத நினைவூட்டல்கள்'
          : '$count unread reminders';
  String get settingsHistoryButton =>
      isTamil
          ? 'அமைப்புகள், வரலாறு & அனைத்து எச்சரிக்கைகள்'
          : 'Settings, History & All Alerts';
  String inboxTabLabel(int count) =>
      isTamil ? 'அஞ்சல் ($count)' : 'Inbox ($count)';
  String historyTabLabel(int count) =>
      isTamil ? 'வரலாறு ($count)' : 'History ($count)';
  String get settingsTabLabel => isTamil ? 'அமைப்புகள்' : 'Settings';
  String get checkPendingDocs =>
      isTamil ? 'நிலுவை ஆவணங்கள்' : 'Check Pending Docs';
  String get triggerReminder =>
      isTamil ? 'நினைவூட்டல் அனுப்பு' : 'Trigger Reminder';
  String get appRemindersSetting =>
      isTamil ? 'விண்ணப்ப நினைவூட்டல்கள்' : 'Application Reminders';
  String get schemeUpdatesSetting =>
      isTamil ? 'திட்ட புதுப்பிப்புகள்' : 'Scheme Updates';
  String get pendingDocAlertsSetting =>
      isTamil ? 'நிலுவை ஆவண எச்சரிக்கைகள்' : 'Pending Document Alerts';
  String get deadlinesSetting =>
      isTamil ? 'சமர்ப்பிப்பு கடைசி நாட்கள்' : 'Submission Deadlines';
  String get deadlineLeadTime =>
      isTamil ? 'முன்கூட்டிய எச்சரிக்கை நேரம்' : 'Deadline Lead Time';

  // Scheme Comparison
  String get compareSchemes =>
      isTamil ? 'திட்டங்களை ஒப்பிடு' : 'Compare Schemes';
  String get compareSchemesSub =>
      isTamil
          ? 'நன்மைகள், தகுதி, ஆவணங்கள் & செயல்முறையை ஒப்பிடுக'
          : 'Compare benefits, eligibility, documents & process';
  String get schemeALabel => isTamil ? 'திட்டம் 1' : 'Scheme A';
  String get schemeBLabel => isTamil ? 'திட்டம் 2' : 'Scheme B';
  String get documentsTitle => isTamil ? 'ஆவணங்கள்' : 'Documents';
  String get applicationProcessTitle =>
      isTamil ? 'விண்ணப்ப செயல்முறை' : 'Application Process';
  String get swapSchemes => isTamil ? 'இடமாற்று' : 'Swap';

  // Help & FAQ
  String get helpAndFaqTitle =>
      isTamil ? 'உதவி & அடிக்கடி கேட்கப்படும் கேள்விகள்' : 'Help & FAQ';
  String get helpAndFaqSubtitle =>
      isTamil
          ? 'புக்மார்க், தகுதி, ஆவணங்கள் மற்றும் விண்ணப்ப உதவி'
          : 'Answers for bookmarks, eligibility, checklists, and portals';
  String get faqSearchHint =>
      isTamil ? 'உதவி கேள்விகளைத் தேடுங்கள்...' : 'Search help & FAQs...';
  String get citizenHelplineTitle =>
      isTamil ? 'குடிமக்கள் சேவை & இ-சேவை உதவி' : 'Citizen Support & e-Sevai Help';
  String get citizenHelplineDesc =>
      isTamil
          ? 'ஆவண சரிபார்ப்பிற்கு அருகிலுள்ள இ-சேவை / பொது சேவை மையத்தை அணுகவும் அல்லது போர்டல் கட்டணமில்லா எண்ணை அழைக்கவும்.'
          : 'Visit your nearest e-Sevai / Common Service Center for biometric e-KYC or use the toll-free portal helpline.';

  // Profile & Settings
  String get profileSettingsTitle =>
      isTamil ? 'சுயவிவரம் & அமைப்புகள்' : 'Profile & Settings';
  String get editProfileTitle =>
      isTamil ? 'சுயவிவரத்தைத் திருத்து' : 'Edit Profile';
  String get saveProfileButton =>
      isTamil ? 'சுயவிவரத்தைச் சேமி' : 'Save Profile';
  String get profileSavedMsg =>
      isTamil ? 'சுயவிவரம் சேமிக்கப்பட்டது.' : 'Profile updated and saved.';
  String get privacyPolicyTitle =>
      isTamil ? 'தனியுரிமைக் கொள்கை' : 'Privacy Policy';
  String get privacyPolicySummary =>
      isTamil
          ? 'சேவியா உங்கள் தரவை முழுமையாக உங்கள் சாதனத்தில் பாதுகாப்பாகச் சேமிக்கிறது.'
          : 'Savevia stores your data locally in an encrypted vault on your device.';
  String get privacyPolicyBody =>
      isTamil
          ? '1. ஆஃப்லைன் சேமிப்பு: உங்கள் சுயவிவரம், புக்மார்க்குகள், ஆவணப் பட்டியல் மற்றும் முன்னேற்றம் அனைத்தும் உங்கள் சாதனத்தில் மட்டுமே சேமிக்கப்படுகின்றன.\n\n2. மூன்றாம் தரப்பு பகிர்வு இல்லை: எந்த விளம்பர நிறுவனங்களுடனும் தரவு பகிரப்படுவதில்லை.\n\n3. அதிகாரப்பூர்வ இணைப்புகள்: விண்ணப்பிக்க .gov.in / .nic.in அரசு இணையதளங்களை மட்டுமே பயன்படுத்துமாறு வழிகாட்டப்படுகிறது.'
          : '1. Offline-First Storage: Your profile, scheme bookmarks, document checklists, and activity history are stored locally on your device inside SaveviaDatabase.\n\n2. Zero Third-Party Tracking: Savevia does not sell or share personal citizen information with ad networks or trackers.\n\n3. Official Portal Guidance: Application links direct you only to verified .gov.in and .nic.in government portals.';
  String get logoutButton => isTamil ? 'வெளியேறு' : 'Logout';
  String get closeLabel => isTamil ? 'மூடு' : 'Close';

  List<FaqEntry> get faqEntries => isTamil
      ? const [
          FaqEntry(
            topic: 'ஆஃப்லைன்',
            question: 'சேவியா எனது புக்மார்க்குகளையும் பட்டியல்களையும் ஆஃப்லைனில் சேமிக்குமா?',
            answer:
                'ஆம். நீங்கள் சேமித்த திட்டங்கள், தனிப்பட்ட குறிப்புகள், ஆவணத் தயார்நிலை மற்றும் செயல்பாட்டு முன்னேற்றம் அனைத்தும் உங்கள் சாதனத்தில் பாதுகாப்பாகச் சேமிக்கப்படும்.',
          ),
          FaqEntry(
            topic: 'தகுதி',
            question: 'விண்ணப்பிக்கும் முன் எனது தகுதியை எவ்வாறு சரிபார்ப்பது?',
            answer:
                'முகப்பு அல்லது திட்டங்கள் பக்கத்தில் உள்ள "தகுதி சரிபார்ப்பு" வசதியில் உங்கள் வயது, ஆண்டு வருமானம், தொழில் மற்றும் மாநிலத்தை உள்ளிட்டு பொருத்தமான திட்டங்களை உடனே காணலாம்.',
          ),
          FaqEntry(
            topic: 'ஆவணங்கள்',
            question: 'ஆவணச் சரிபார்ப்புப் பட்டியல் எவ்வாறு தானாகச் சேமிக்கப்படுகிறது?',
            answer:
                'எந்தவொரு திட்ட விவரப் பக்கத்திலும் உள்ள "தேவையான ஆவணங்கள்" பட்டியலில் ஒவ்வொரு ஆவணத்தையும் தட்டும்போது அதன் நிலை உடனடியாகச் சேமிக்கப்படும்.',
          ),
          FaqEntry(
            topic: 'ஒப்பீடு',
            question: 'இரண்டு அரசு திட்டங்களை எவ்வாறு ஒப்பிடுவது?',
            answer:
                '"திட்டங்களை ஒப்பிடு" பக்கத்தைத் திறந்து திட்டம் 1 மற்றும் திட்டம் 2-ஐத் தேர்ந்தெடுத்தால் நன்மைகள், தகுதி, ஆவணங்கள் மற்றும் விண்ணப்ப செயல்முறையை அருகருகே ஒப்பிடலாம்.',
          ),
          FaqEntry(
            topic: 'சரிபார்ப்பு',
            question: 'வார்டு, கல்லூரி அல்லது இ-சேவை மையத்திற்குச் செல்லும் முன் என்ன செய்ய வேண்டும்?',
            answer:
                'திட்ட விவரப் பக்கத்தில் உள்ள எண்ணிடப்பட்ட விண்ணப்ப படிகளைப் படித்து, அசல் சான்றிதழ்கள் மற்றும் வங்கி பாஸ்புக் நகல்களைத் தயாராக எடுத்துச் செல்லுங்கள்.',
          ),
          FaqEntry(
            topic: 'மொழி & எச்சரிக்கை',
            question: 'நினைவூட்டல்கள் மற்றும் தமிழ் / ஆங்கில மொழி அமைப்புகள் எவ்வாறு வேலை செய்கின்றன?',
            answer:
                'அறிவிப்புகள் அமைப்புகளில் நினைவூட்டல்கள், நிலுவை ஆவண எச்சரிக்கைகள் மற்றும் கடைசி நாள் அறிவிப்புகளை இயக்கலாம். நீங்கள் தேர்ந்தெடுக்கும் மொழி உடனடியாகச் சேமிக்கப்படும்.',
          ),
        ]
      : const [
          FaqEntry(
            topic: 'Offline',
            question: 'Does Savevia store my bookmarks and checklists offline?',
            answer:
                'Yes. All bookmarked schemes, custom entries, document readiness, application stages, and checklist completions are saved locally on your device for offline access.',
          ),
          FaqEntry(
            topic: 'Eligibility',
            question: 'How do I check eligibility before applying?',
            answer:
                'Open the Eligibility Checker from Home or Schemes, enter your age, annual household income, occupation, and state, and review every matched and unmatched rule clearly.',
          ),
          FaqEntry(
            topic: 'Documents',
            question: 'How do document checklists save progress automatically?',
            answer:
                'In any scheme detail page, tapping a required document checkbox immediately updates the completion pill and saves your progress to local storage.',
          ),
          FaqEntry(
            topic: 'Comparison',
            question: 'Can I compare two government schemes side by side?',
            answer:
                'Yes. Open Compare Schemes from Home or Schemes to compare any two schemes across Benefits, Eligibility, Documents, and Application Process.',
          ),
          FaqEntry(
            topic: 'Verification',
            question: 'What if a scheme requires ward, college, or e-Sevai verification?',
            answer:
                'Review the numbered Application Steps and Verification Dates in the scheme detail page first so institutional or ward stamps are ready before portal upload.',
          ),
          FaqEntry(
            topic: 'Language & Alerts',
            question: 'How do local notifications and Tamil/English preferences work?',
            answer:
                'Use Notifications Settings to manage reminders, scheme updates, pending document alerts, and deadlines. Your Tamil or English choice is saved automatically across restarts.',
          ),
        ];
}
