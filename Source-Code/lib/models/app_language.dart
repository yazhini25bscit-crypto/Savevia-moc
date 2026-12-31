enum AppLanguage {
  english('en', 'English', 'EN'),
  tamil('ta', 'தமிழ்', 'TA'),
  hindi('hi', 'हिन्दी', 'HI');

  const AppLanguage(this.code, this.nativeName, this.shortCode);

  final String code;
  final String nativeName;
  final String shortCode;
}

class OnboardingSlideContent {
  const OnboardingSlideContent({
    required this.badge,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final String badge;
  final String title;
  final String description;
  final List<String> highlights;
}

class OnboardingLocalizedText {
  const OnboardingLocalizedText({
    required this.languageLabel,
    required this.skipLabel,
    required this.backLabel,
    required this.nextLabel,
    required this.getStartedLabel,
    required this.slides,
  });

  final String languageLabel;
  final String skipLabel;
  final String backLabel;
  final String nextLabel;
  final String getStartedLabel;
  final List<OnboardingSlideContent> slides;

  static OnboardingLocalizedText forLanguage(AppLanguage language) {
    switch (language) {
      case AppLanguage.english:
        return const OnboardingLocalizedText(
          languageLabel: 'Choose Language',
          skipLabel: 'Skip',
          backLabel: 'Back',
          nextLabel: 'Next',
          getStartedLabel: 'Get Started',
          slides: [
            OnboardingSlideContent(
              badge: 'STEP 1 • SEARCH & BOOKMARK',
              title: 'Search & Bookmark Government Schemes',
              description:
                  'Find public benefits fast by keyword, department, or category, and bookmark important schemes for offline access.',
              highlights: [
                'Instant search across schemes, offices & examples',
                'Filter by Education, Health, Housing & more',
                'One-tap bookmarking saved on your device',
              ],
            ),
            OnboardingSlideContent(
              badge: 'STEP 2 • ELIGIBILITY',
              title: 'Understand Eligibility with Clear Examples',
              description:
                  'Check age, income, and residency rules upfront alongside real citizen examples before starting any application.',
              highlights: [
                'Plain-language eligibility criteria per scheme',
                'Real citizen examples showing how to qualify',
                'Avoid rejections by verifying rules early',
              ],
            ),
            OnboardingSlideContent(
              badge: 'STEP 3 • DOCUMENT CHECKLIST',
              title: 'Track Documents & Next Steps Effortlessly',
              description:
                  'Keep required certificates ready and check off each action step in your personal readiness checklist.',
              highlights: [
                'Complete list of required ID & income proofs',
                'Interactive step-by-step action checklist',
                'Visual progress bar for every saved scheme',
              ],
            ),
          ],
        );
      case AppLanguage.tamil:
        return const OnboardingLocalizedText(
          languageLabel: 'மொழியைத் தேர்ந்தெடுக்கவும்',
          skipLabel: 'தவிர்',
          backLabel: 'பின்',
          nextLabel: 'அடுத்து',
          getStartedLabel: 'தொடங்கவும்',
          slides: [
            OnboardingSlideContent(
              badge: 'படி 1 • தேடல் & புக்மார்க்',
              title: 'திட்டங்களைத் தேடி புக்மார்க் செய்யுங்கள்',
              description:
                  'துறை அல்லது பிரிவு வாரியாக அரசு திட்டங்களை விரைவாகத் தேடி, ஆஃப்லைனில் பார்க்க புக்மார்க் செய்யுங்கள்.',
              highlights: [
                'பெயர் மற்றும் துறை மூலம் உடனடி தேடல்',
                'கல்வி, மருத்துவம், வீட்டுவசதி வடிகட்டிகள்',
                'ஒரே தட்டலில் திட்டங்களைச் சேமிக்கலாம்',
              ],
            ),
            OnboardingSlideContent(
              badge: 'படி 2 • தகுதி விவரம்',
              title: 'எளிய உதாரணங்களுடன் தகுதியைச் சரிபார்க்கவும்',
              description:
                  'விண்ணப்பிக்கும் முன் வயது, வருமானம் மற்றும் வசிப்பிட தகுதிகளை தெளிவான உதாரணங்களுடன் அறிந்து கொள்ளுங்கள்.',
              highlights: [
                'ஒவ்வொரு திட்டத்திற்கும் எளிய தகுதி விதிகள்',
                'நடைமுறை குடிமக்கள் உதாரணங்கள்',
                'விண்ணப்பத் தவறுகளைத் தவிர்க்க வழிகாட்டுதல்',
              ],
            ),
            OnboardingSlideContent(
              badge: 'படி 3 • ஆவணப் பட்டியல்',
              title: 'ஆவணங்கள் & அடுத்த படிகளைக் கண்காணிக்கவும்',
              description:
                  'தேவையான சான்றிதழ்களைத் தயாராக வைத்து, உங்கள் செயல்பாட்டுப் பட்டியலில் ஒவ்வொரு படியையும் குறிக்கவும்.',
              highlights: [
                'தேவையான அடையாள மற்றும் வருமான சான்றிதழ் பட்டியல்',
                'செயல்படுத்தக்கூடிய படிப்படியான சரிபார்ப்புப் பட்டியல்',
                'சேமித்த திட்டங்களின் முன்னேற்றக் குறியீடு',
              ],
            ),
          ],
        );
      case AppLanguage.hindi:
        return const OnboardingLocalizedText(
          languageLabel: 'भाषा चुनें',
          skipLabel: 'छोड़ें',
          backLabel: 'पीछे',
          nextLabel: 'आगे',
          getStartedLabel: 'शुरू करें',
          slides: [
            OnboardingSlideContent(
              badge: 'चरण 1 • खोजें और बुकमार्क करें',
              title: 'सरकारी योजनाएँ खोजें और बुकमार्क करें',
              description:
                  'कीवर्ड, विभाग या श्रेणी से योजनाएँ तुरंत खोजें और ऑफ़लाइन देखने के लिए उन्हें बुकमार्क करें।',
              highlights: [
                'योजना और विभाग के अनुसार तेज़ खोज',
                'शिक्षा, स्वास्थ्य, आवास आदि फ़िल्टर',
                'एक टैप में अपने फ़ोन पर बुकमार्क सेव करें',
              ],
            ),
            OnboardingSlideContent(
              badge: 'चरण 2 • पात्रता जांच',
              title: 'स्पष्ट उदाहरणों के साथ पात्रता समझें',
              description:
                  'आवेदन करने से पहले आयु, आय और निवास नियम तथा वास्तविक नागरिक उदाहरण आसानी से देखें।',
              highlights: [
                'हर योजना के सरल पात्रता नियम',
                'पात्रता समझाने वाले स्पष्ट उदाहरण',
                'आवेदन से पहले सही तैयारी सुनिश्चित करें',
              ],
            ),
            OnboardingSlideContent(
              badge: 'चरण 3 • दस्तावेज़ चेकलिस्ट',
              title: 'दस्तावेज़ और अगले कदम ट्रैक करें',
              description:
                  'जरूरी प्रमाणपत्र तैयार रखें और अपनी व्यक्तिगत चेकलिस्ट में हर कदम पूरा होने पर टिक करें।',
              highlights: [
                'पहचान और आय प्रमाणपत्रों की पूरी सूची',
                'इंटरैक्टिव चरण-दर-चरण चेकलिस्ट',
                'हर सेव की गई योजना की प्रगति देखें',
              ],
            ),
          ],
        );
    }
  }
}
