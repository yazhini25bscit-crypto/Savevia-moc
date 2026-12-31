import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../models/app_language.dart';
import '../models/scheme_bookmark.dart';
import '../services/auth_store.dart';
import '../services/bookmark_store.dart';
import '../theme/app_theme.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/official_link_tile.dart';
import 'profile_settings_screen.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key, this.store, this.authStore});

  final BookmarkStore? store;
  final AuthStore? authStore;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final Set<String> _fallbackCheckedDocs = {'id-proof'};
  final TextEditingController _faqSearchController = TextEditingController();
  String _faqQuery = '';

  @override
  void dispose() {
    _faqSearchController.dispose();
    super.dispose();
  }

  bool _isDocChecked(String id) =>
      widget.store?.isGuideDocumentReady(id) ??
      _fallbackCheckedDocs.contains(id);

  void _toggleDoc(String id) {
    if (widget.store != null) {
      widget.store!.toggleGuideDocument(id);
    } else {
      setState(() {
        if (_fallbackCheckedDocs.contains(id)) {
          _fallbackCheckedDocs.remove(id);
        } else {
          _fallbackCheckedDocs.add(id);
        }
      });
    }
  }

  static const _commonDocumentsEn = [
    ('id-proof', 'Government Photo ID (Aadhaar / Voter ID)'),
    ('income-cert', 'Income or Household Category Certificate'),
    ('bank-passbook', 'Active DBT-Linked Bank Passbook Copy'),
    ('address-proof', 'Current Address or Ward Residency Proof'),
  ];

  static const _commonDocumentsTa = [
    ('id-proof', 'அரசு புகைப்பட அடையாள அட்டை (ஆதார் / வாக்காளர் அட்டை)'),
    ('income-cert', 'வருமானம் அல்லது சமூகச் சான்றிதழ்'),
    ('bank-passbook', 'DBT இணைக்கப்பட்ட வங்கி பாஸ்புக் நகல்'),
    ('address-proof', 'தற்போதைய முகவரி / வார்டு வசிப்பிடச் சான்று'),
  ];

  static const _guidancePhasesEn = [
    (
      '1. Verify Official Eligibility First',
      'Check age limits, income ceiling, and prior-claim rules before gathering notarized paperwork.',
      Icons.verified_user_rounded,
      AppColors.vibrantBlue,
    ),
    (
      '2. Match Name & Account Details',
      'Ensure your name, date of birth, and bank IFSC match across your ID card and application form.',
      Icons.badge_rounded,
      AppColors.primaryGreen,
    ),
    (
      '3. Save Reference & Follow-Up Dates',
      'Always keep the portal acknowledgment number and verify local office inspection dates.',
      Icons.event_available_rounded,
      AppColors.primaryBlue,
    ),
  ];

  static const _guidancePhasesTa = [
    (
      '1. முதலில் அதிகாரப்பூர்வ தகுதியைச் சரிபார்க்கவும்',
      'ஆவணங்களைச் சேகரிப்பதற்கு முன் வயது, வருமான உச்சவரம்பு மற்றும் விதிகளை உறுதி செய்யுங்கள்.',
      Icons.verified_user_rounded,
      AppColors.vibrantBlue,
    ),
    (
      '2. பெயர் & வங்கி விவரங்களைப் பொருத்தவும்',
      'ஆதார் மற்றும் விண்ணப்பத்தில் பெயர், பிறந்த தேதி, வங்கி IFSC சரியாக உள்ளதா எனச் சரிபார்க்கவும்.',
      Icons.badge_rounded,
      AppColors.primaryGreen,
    ),
    (
      '3. ஒப்புகை எண் & சரிபார்ப்பு தேதிகளைச் சேமிக்கவும்',
      'விண்ணப்ப ஒப்புகை எண்ணையும் அலுவலக சரிபார்ப்பு தேதியையும் பாதுகாப்பாக வைத்திருங்கள்.',
      Icons.event_available_rounded,
      AppColors.primaryBlue,
    ),
  ];

  static const _applicationStepsEn = [
    (
      'Check Eligibility & Scheme Rules',
      'Use the Eligibility Checker to confirm age, income, occupation, and state requirements before starting.',
    ),
    (
      'Prepare & Scan Required Documents',
      'Tick off every required certificate in your Document Checklist and scan clear PDFs or photos under portal size limits.',
    ),
    (
      'Open the Official Government Portal',
      'Verify the domain ends with .gov.in or .nic.in, then sign in via citizen registration or mobile OTP.',
    ),
    (
      'Complete Form & Review Preview',
      'Enter bank IFSC, Aadhaar/ID, and address exactly as printed on official records before final submission.',
    ),
    (
      'Download Receipt & Track Verification',
      'Save your application reference ID and follow the scheduled verification dates on the portal.',
    ),
  ];

  static const _applicationStepsTa = [
    (
      'தகுதி & திட்ட விதிகளைச் சரிபார்க்கவும்',
      'தொடங்குவதற்கு முன் தகுதி சரிபார்ப்பானில் வயது, வருமானம், தொழில் மற்றும் மாநிலத்தைச் சரிபார்க்கவும்.',
    ),
    (
      'தேவையான ஆவணங்களைத் தயாராக்கி ஸ்கேன் செய்யவும்',
      'ஆவணப் பட்டியலில் ஒவ்வொரு சான்றிதழையும் குறித்து தெளிவான PDF/படமாக ஸ்கேன் செய்யவும்.',
    ),
    (
      'அதிகாரப்பூர்வ அரசு இணையதளத்தைத் திறக்கவும்',
      'முகவரி .gov.in அல்லது .nic.in என முடிவதை உறுதி செய்து OTP மூலம் உள்நுழையவும்.',
    ),
    (
      'படிவத்தை நிரப்பி முன்னோட்டத்தைச் சரிபார்க்கவும்',
      'வங்கி IFSC, ஆதார் மற்றும் முகவரியை ஆவணங்களில் உள்ளபடி துல்லியமாக உள்ளிடவும்.',
    ),
    (
      'ஒப்புகைச் சீட்டைப் பதிவிறக்கி நிலையைக் கண்காணிக்கவும்',
      'விண்ணப்ப எண்ணைச் சேமித்து சரிபார்ப்பு தேதிகளைப் பின்தொடரவும்.',
    ),
  ];

  static const _officialPortals = [
    (
      OfficialLink(
        label: 'MyScheme Unified National Portal',
        url: 'https://www.myscheme.gov.in',
      ),
      'Central & state citizen scheme discovery',
    ),
    (
      OfficialLink(
        label: 'National Scholarship Portal',
        url: 'https://scholarships.gov.in',
      ),
      'Education scholarships & DBT tracking',
    ),
    (
      OfficialLink(
        label: 'PM-JAY Beneficiary e-KYC Portal',
        url: 'https://beneficiary.nha.gov.in',
      ),
      'Healthcare coverage & card download',
    ),
    (
      OfficialLink(
        label: 'PMAY-U 2.0 Official Portal',
        url: 'https://pmay-urban.gov.in',
      ),
      'First-home interest subsidy (ISS)',
    ),
    (
      OfficialLink(
        label: 'PMKSY Micro-Irrigation Portal',
        url: 'https://pmksy.gov.in',
      ),
      'Per Drop More Crop drip & sprinkler subsidy',
    ),
    (
      OfficialLink(
        label: 'Skill India Digital Hub (SIDH)',
        url: 'https://www.skillindiadigital.gov.in',
      ),
      'PMKVY 4.0 training & employment',
    ),
    (
      OfficialLink(
        label: 'DAY-NRLM & Lakhpati Didi',
        url: 'https://lakhpatididi.gov.in',
      ),
      'Women SHG & enterprise support',
    ),
    (
      OfficialLink(
        label: 'National Social Assistance Portal',
        url: 'https://nsap.nic.in',
      ),
      'Senior citizen welfare & pensions',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final listenable = widget.store ?? Listenable.merge(const []);

    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        final lang = widget.store?.selectedLanguage ?? AppLanguage.english;
        final s = AppStrings.of(lang);
        final commonDocs = s.isTamil ? _commonDocumentsTa : _commonDocumentsEn;
        final guidancePhases = s.isTamil ? _guidancePhasesTa : _guidancePhasesEn;
        final applicationSteps =
            s.isTamil ? _applicationStepsTa : _applicationStepsEn;
        final readyCount = commonDocs
            .where((doc) => _isDocChecked(doc.$1))
            .length;
        final docProgress = readyCount / commonDocs.length;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              s.citizenGuide,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (widget.store != null)
                IconButton(
                  tooltip: s.profileSettingsTitle,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProfileSettingsScreen(
                        store: widget.store!,
                        authStore: widget.authStore,
                      ),
                    ),
                  ),
                  icon: const Icon(
                    Icons.manage_accounts_outlined,
                    color: AppColors.primaryBlue,
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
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
                            Icons.menu_book_rounded,
                            color: AppColors.pureWhite,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s.stepByStepReadiness,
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
                        'Follow these simple citizen guidelines so your scheme applications pass verification on the first review.',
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
              if (widget.store != null) ...[
                const SizedBox(height: 14),
                Card(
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
                            Expanded(
                              child: Text(
                                s.languagePreference,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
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
                              key: ValueKey('guide-lang-${option.code}'),
                              selected: selected,
                              selectedColor: AppColors.mintGreen,
                              onSelected: (_) =>
                                  widget.store!.setLanguage(option),
                              label: Text(option.nativeName),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ...List.generate(guidancePhases.length, (index) {
                final item = guidancePhases[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FadeSlideIn(
                    index: index + 1,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: item.$4.withValues(
                                  alpha: isDark ? 0.22 : 0.12,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(item.$3, color: item.$4, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.$1,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.$2,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              FadeSlideIn(
                index: 4,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.folder_special_rounded,
                              color: AppColors.primaryGreen,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.docReadinessQuickCheck,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              '$readyCount/${commonDocs.length}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: AppColors.primaryGreen,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: docProgress,
                            minHeight: 6,
                            backgroundColor: isDark
                                ? AppColors.darkBorder
                                : AppColors.skyBlue,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primaryGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...commonDocs.map((doc) {
                          final checked = _isDocChecked(doc.$1);
                          return CheckboxListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: AppColors.primaryGreen,
                            value: checked,
                            onChanged: (_) => _toggleDoc(doc.$1),
                            title: Text(
                              doc.$2,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                decoration: checked
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 5,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.vibrantBlue.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.route_rounded,
                                color: AppColors.vibrantBlue,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.stepByStepAppInstructions,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ...List.generate(applicationSteps.length, (index) {
                          final step = applicationSteps[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == applicationSteps.length - 1
                                  ? 0
                                  : 12,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: AppColors.pureWhite,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        step.$1,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        step.$2,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant,
                                              height: 1.35,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 6,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.public_rounded,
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
                                    s.officialGovPortals,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Tap any official portal to copy its verified link',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ..._officialPortals.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: OfficialLinkTile(
                              link: entry.$1,
                              subtitle: entry.$2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 7,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppGradients.blueGreenButton,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.support_agent_rounded,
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
                                    s.helpAndFaqTitle,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    s.helpAndFaqSubtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF102A2B)
                                : AppColors.mintGreen,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: AppColors.primaryGreen,
                                size: 19,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.citizenHelplineTitle,
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? const Color(0xFF6EE7B7)
                                            : AppColors.primaryGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      s.citizenHelplineDesc,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('faq-search-field'),
                          controller: _faqSearchController,
                          onChanged: (value) =>
                              setState(() => _faqQuery = value),
                          decoration: InputDecoration(
                            hintText: s.faqSearchHint,
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.vibrantBlue,
                            ),
                            suffixIcon: _faqQuery.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      _faqSearchController.clear();
                                      setState(() => _faqQuery = '');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...s.faqEntries
                            .where((faq) {
                              final q = _faqQuery.trim().toLowerCase();
                              if (q.isEmpty) return true;
                              return faq.question.toLowerCase().contains(q) ||
                                  faq.answer.toLowerCase().contains(q) ||
                                  faq.topic.toLowerCase().contains(q);
                            })
                            .map((faq) {
                              return Column(
                                children: [
                                  ExpansionTile(
                                    tilePadding: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.help_outline_rounded,
                                      color: AppColors.vibrantBlue,
                                    ),
                                    title: Text(
                                      faq.question,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 14,
                                        ),
                                        child: Text(
                                          faq.answer,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                                height: 1.4,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 1),
                                ],
                              );
                            }),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
