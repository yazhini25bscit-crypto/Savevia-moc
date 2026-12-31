import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum SchemeCategory {
  education('Education', Icons.school_rounded, AppColors.vibrantBlue),
  agriculture('Agriculture', Icons.agriculture_rounded, AppColors.vibrantGreen),
  healthcare('Healthcare', Icons.local_hospital_rounded, AppColors.primaryGreen),
  women('Women', Icons.volunteer_activism_rounded, Color(0xFF0F766E)),
  employment('Employment', Icons.work_rounded, Color(0xFF0284C7)),
  housing('Housing', Icons.home_work_rounded, AppColors.primaryBlue),
  seniorCitizen('Senior Citizen', Icons.elderly_rounded, Color(0xFF0D9488));

  const SchemeCategory(this.label, this.icon, this.accentColor);

  final String label;
  final IconData icon;
  final Color accentColor;
}

class ChecklistStep {
  const ChecklistStep({
    required this.id,
    required this.title,
    required this.detail,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String detail;
  final bool isCompleted;

  ChecklistStep copyWith({bool? isCompleted}) {
    return ChecklistStep(
      id: id,
      title: title,
      detail: detail,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

enum ApplicationStage {
  saved('Bookmarked', Icons.bookmark_added_rounded, 0.2),
  preparing('Preparing Docs', Icons.folder_open_rounded, 0.45),
  submitted('Submitted', Icons.send_rounded, 0.7),
  verified('Under Verification', Icons.fact_check_rounded, 0.85),
  approved('Approved', Icons.verified_rounded, 1.0);

  const ApplicationStage(this.label, this.icon, this.weight);

  final String label;
  final IconData icon;
  final double weight;
}

class OfficialLink {
  const OfficialLink({
    required this.label,
    required this.url,
  });

  final String label;
  final String url;
}

class VerificationSchedule {
  const VerificationSchedule({
    required this.phase,
    required this.dateLabel,
  });

  final String phase;
  final String dateLabel;
}

class SchemeBookmark {
  const SchemeBookmark({
    required this.id,
    required this.title,
    required this.department,
    required this.category,
    required this.summary,
    required this.benefitHighlight,
    this.benefits = const [],
    required this.exampleUseCase,
    required this.eligibility,
    required this.documentsRequired,
    required this.nextSteps,
    required this.checklist,
    required this.deadlineLabel,
    this.officialLinks = const [],
    this.verificationDates = const [],
    this.keywords = const [],
    this.isBookmarked = false,
    this.isCustom = false,
  });

  final String id;
  final String title;
  final String department;
  final SchemeCategory category;
  final String summary;
  final String benefitHighlight;
  final List<String> benefits;
  final String exampleUseCase;
  final List<String> eligibility;
  final List<String> documentsRequired;
  final List<String> nextSteps;
  final List<ChecklistStep> checklist;
  final String deadlineLabel;
  final List<OfficialLink> officialLinks;
  final List<VerificationSchedule> verificationDates;
  final List<String> keywords;
  final bool isBookmarked;
  final bool isCustom;

  int get completedStepsCount => checklist.where((step) => step.isCompleted).length;

  double get progress =>
      checklist.isEmpty ? 0 : completedStepsCount / checklist.length;

  bool matchesQuery(String rawQuery) {
    final normalized = rawQuery.trim().toLowerCase();
    if (normalized.isEmpty) {
      return true;
    }

    final tokens = normalized
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    if (tokens.isEmpty) {
      return true;
    }

    final searchableCorpus = [
      title,
      department,
      category.label,
      summary,
      benefitHighlight,
      exampleUseCase,
      deadlineLabel,
      ...keywords,
      ...eligibility,
      ...documentsRequired,
      ...nextSteps,
    ].join(' ').toLowerCase();

    return tokens.every(searchableCorpus.contains);
  }

  SchemeBookmark copyWith({
    bool? isBookmarked,
    List<ChecklistStep>? checklist,
  }) {
    return SchemeBookmark(
      id: id,
      title: title,
      department: department,
      category: category,
      summary: summary,
      benefitHighlight: benefitHighlight,
      benefits: benefits,
      exampleUseCase: exampleUseCase,
      eligibility: eligibility,
      documentsRequired: documentsRequired,
      nextSteps: nextSteps,
      checklist: checklist ?? this.checklist,
      deadlineLabel: deadlineLabel,
      officialLinks: officialLinks,
      verificationDates: verificationDates,
      keywords: keywords,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isCustom: isCustom,
    );
  }
}

const List<SchemeBookmark> kSampleSchemes = [
  SchemeBookmark(
    id: 'merit-scholarship',
    title: 'Post-Matric Merit Scholarship',
    department: 'National Scholarship Portal (NSP) • Govt. of India',
    category: SchemeCategory.education,
    summary:
        'Tuition fee reimbursement and maintenance allowance for post-Class 10 students via Aadhaar-seeded DBT using a 14-digit One Time Registration (OTR).',
    benefitHighlight: 'Tuition + DBT Allowance (NSP 2026–27)',
    benefits: [
      'Direct tuition fee support and annual maintenance allowance via DBT',
      'Covers Class 11–12, ITI, Diploma, Graduation, Post-Graduation & Ph.D.',
      'Unified 14-digit OTR tracking for fresh and renewal applications',
    ],
    exampleUseCase:
        'Example: A college student with family income up to ₹2.50 Lakh generates a 14-digit OTR on scholarships.gov.in and uploads fee receipt & income proof before Dec 31, 2026.',
    eligibility: [
      'Indian citizen studying above Class 10 (11–12, ITI, Diploma, UG/PG)',
      'Annual household income up to ₹2.50 Lakh (SC/ST) or ₹1.50 Lakh (OBC/EBC)',
      'Mandatory 14-digit One Time Registration (OTR) with Aadhaar',
    ],
    documentsRequired: [
      'Aadhaar Card (for OTR & face/biometric auth)',
      'Aadhaar-seeded Bank Passbook for DBT',
      'Income & Caste/Community Certificates',
      'Previous Marksheet & Current Institution Fee Receipt',
    ],
    nextSteps: [
      'Generate your 14-digit OTR on scholarships.gov.in or NSP OTR App',
      'Verify eligibility and select your Post-Matric scheme before closing date',
      'Submit form and hand over printed slip to college/institute nodal officer',
    ],
    checklist: [
      ChecklistStep(
        id: 'ms-1',
        title: 'Generate 14-digit NSP OTR ID',
        detail: 'Complete Aadhaar face/biometric authentication on NSP OTR App.',
      ),
      ChecklistStep(
        id: 'ms-2',
        title: 'Verify Aadhaar-seeded DBT bank account',
        detail: 'Confirm NPCI mapper is active on your student savings account.',
      ),
      ChecklistStep(
        id: 'ms-3',
        title: 'Submit form & save acknowledgment slip',
        detail: 'Complete institute verification before Jan–Feb scrutiny.',
      ),
    ],
    deadlineLabel: '2026–27 Open Jun 1 – Dec 31, 2026',
    officialLinks: [
      OfficialLink(
        label: 'National Scholarship Portal (NSP)',
        url: 'https://scholarships.gov.in',
      ),
    ],
    verificationDates: [
      VerificationSchedule(
        phase: 'NSP 2026–27 Application Window',
        dateLabel: 'June 1, 2026 – December 31, 2026',
      ),
      VerificationSchedule(
        phase: 'Institute, District & State Verification',
        dateLabel: 'January – February 2027',
      ),
      VerificationSchedule(
        phase: 'DBT Scholarship Disbursement',
        dateLabel: 'Post state/ministry final approval',
      ),
    ],
    keywords: ['tuition', 'college', 'student', 'dbt', 'bonafide', 'fee', 'nsp', 'otr'],
    isBookmarked: true,
  ),
  SchemeBookmark(
    id: 'citizen-health-shield',
    title: 'Citizen Health Shield Cover',
    department: 'Ayushman Bharat PM-JAY • National Health Authority',
    category: SchemeCategory.healthcare,
    summary:
        'Cashless secondary and tertiary hospital care up to ₹5 Lakh/year, including universal Ayushman Vay Vandana cover for all senior citizens aged 70+.',
    benefitHighlight: '₹5L/yr Cashless Cover (PM-JAY)',
    benefits: [
      'Cashless hospitalization up to ₹5,00,000 per family/year at empanelled hospitals',
      'Separate ₹5L/yr top-up cover for citizens aged 70+ regardless of income',
      'Zero waiting period for pre-existing conditions from day one',
    ],
    exampleUseCase:
        'Example: A 72-year-old senior or an eligible family completes Aadhaar OTP e-KYC on beneficiary.nha.gov.in to download their cashless Ayushman card.',
    eligibility: [
      'Listed in PM-JAY beneficiary registry OR Indian citizen aged 70+ (any income)',
      'Age for 70+ Vay Vandana Card verified via Aadhaar date of birth',
      'Valid Aadhaar-based e-KYC completion required',
    ],
    documentsRequired: [
      'Aadhaar Card (sole mandatory ID for 70+ enrollment)',
      'Aadhaar-linked Mobile Number for OTP e-KYC',
      'Ration / Family Registry Card (for family registry check)',
    ],
    nextSteps: [
      'Check status via "Am I Eligible" on pmjay.gov.in or beneficiary.nha.gov.in',
      'Complete Aadhaar e-KYC online, via Ayushman App, or at a CSC / Ayushman Mitra',
      'Download digital Ayushman / Vay Vandana card and locate empanelled clinics',
    ],
    checklist: [
      ChecklistStep(
        id: 'hs-1',
        title: 'Check registry or 70+ eligibility online',
        detail: 'Verify beneficiary details on beneficiary.nha.gov.in.',
      ),
      ChecklistStep(
        id: 'hs-2',
        title: 'Complete Aadhaar OTP / biometric e-KYC',
        detail: 'Use the official Ayushman App or visit nearest CSC desk.',
      ),
      ChecklistStep(
        id: 'hs-3',
        title: 'Download card & save hospital list',
        detail: 'Keep digital card ready for cashless admission.',
      ),
    ],
    deadlineLabel: 'Year-round enrollment',
    officialLinks: [
      OfficialLink(
        label: 'Beneficiary e-KYC Portal (NHA)',
        url: 'https://beneficiary.nha.gov.in',
      ),
      OfficialLink(
        label: 'Ayushman Bharat PM-JAY Official',
        url: 'https://pmjay.gov.in',
      ),
    ],
    verificationDates: [
      VerificationSchedule(
        phase: 'Aadhaar e-KYC Verification',
        dateLabel: 'Instant to 48 hours via NHA / CSC',
      ),
      VerificationSchedule(
        phase: 'Card Activation Window',
        dateLabel: 'Active immediately upon e-KYC approval',
      ),
    ],
    keywords: ['hospital', 'medical', 'cashless', 'insurance', 'ration card', 'ekyc', 'pmjay', 'ayushman'],
    isBookmarked: true,
  ),
  SchemeBookmark(
    id: 'urban-housing-grant',
    title: 'First-Home Interest Subsidy',
    department: 'PMAY-U 2.0 (ISS) • Ministry of Housing & Urban Affairs',
    category: SchemeCategory.housing,
    summary:
        '4% interest subsidy on the first ₹8 Lakh of a home loan (up to ₹1.80 Lakh total) for eligible EWS, LIG, and MIG urban first-time homeowners.',
    benefitHighlight: '4% Subsidy • Up to ₹1.80L (PMAY-U 2.0)',
    benefits: [
      '4% per annum interest subsidy on the first ₹8 Lakh of home loan',
      'Maximum subsidy benefit up to ₹1.80 Lakh credited to loan account',
      'Preference for ownership/co-ownership with female head of household',
    ],
    exampleUseCase:
        'Example: An LIG family with ₹4.8 Lakh annual income taking a home loan after Sep 1, 2024 applies through a participating PLI bank with Aadhaar, PAN, and no-pucca-house declaration.',
    eligibility: [
      'Annual household income: EWS ≤₹3L, LIG ≤₹6L, MIG ≤₹9L',
      'Beneficiary family must not own a pucca house anywhere in India',
      'Home loan sanctioned & disbursed on or after September 1, 2024',
    ],
    documentsRequired: [
      'Aadhaar Card & PAN Card (linked for family members)',
      'Address Proof (Utility Bill / Ration Card)',
      'Income Proof (Certificate / Salary Slips / ITR)',
      'Sale Agreement / Construction Estimate & No-Pucca-House Declaration',
    ],
    nextSteps: [
      'Register citizen demand profile on pmay-urban.gov.in or pmaymis.gov.in',
      'Apply for home loan through a registered Primary Lending Institution (PLI)',
      'Track digital subsidy claim status after loan disbursement',
    ],
    checklist: [
      ChecklistStep(
        id: 'uh-1',
        title: 'Register citizen assessment online',
        detail: 'Submit family & income tier details on pmay-urban.gov.in.',
      ),
      ChecklistStep(
        id: 'uh-2',
        title: 'Prepare no-pucca-house declaration',
        detail: 'Confirm Aadhaar & PAN linkage for all adult family members.',
      ),
      ChecklistStep(
        id: 'uh-3',
        title: 'Submit loan file to registered PLI bank',
        detail: 'Collect PMAY-U 2.0 application tracking ID from lender.',
      ),
    ],
    deadlineLabel: 'Active for loans from Sep 1, 2024',
    officialLinks: [
      OfficialLink(
        label: 'PMAY-U 2.0 Official Portal',
        url: 'https://pmay-urban.gov.in',
      ),
      OfficialLink(
        label: 'PMAY-U MIS Tracking Portal',
        url: 'https://pmaymis.gov.in',
      ),
    ],
    verificationDates: [
      VerificationSchedule(
        phase: 'PLI Document & Title Verification',
        dateLabel: 'During home loan sanction & disbursement',
      ),
      VerificationSchedule(
        phase: 'Central Subsidy Release',
        dateLabel: 'Credited in installments post-disbursement',
      ),
    ],
    keywords: ['home loan', 'mortgage', 'property', 'urban', 'flat', 'house', 'pmay'],
  ),
  SchemeBookmark(
    id: 'agri-drip-support',
    title: 'Micro-Irrigation & Drip Subsidy',
    department: 'PMKSY – Per Drop More Crop • Dept. of Agriculture',
    category: SchemeCategory.agriculture,
    summary:
        'Central subsidy of 55% for small/marginal farmers and 45% for other farmers on drip and sprinkler irrigation up to 5 hectares.',
    benefitHighlight: '55% Small / 45% Other Subsidy (PDMC)',
    benefits: [
      '55% subsidy for Small & Marginal farmers; 45% for Other farmers (plus state top-ups)',
      'Covers drip and sprinkler systems up to 5 hectares per beneficiary',
      'Improves farm water-use efficiency and reduces pumping/fertilizer costs',
    ],
    exampleUseCase:
        'Example: A smallholder with 2 hectares and a borewell uploads land ROR extract & Aadhaar on their state agriculture portal, completes officer inspection, and installs an empanelled drip kit.',
    eligibility: [
      'Indian citizen owning or holding valid lease on cultivable farmland',
      'Reliable irrigation source (borewell, open well, pond, or canal)',
      '7-year lock-in period since any prior micro-irrigation subsidy on same land',
    ],
    documentsRequired: [
      'Aadhaar Card (for biometric/DBT seeding)',
      'Land Record Extract (Patta / 7-12 / 8-A / ROR Khatauni)',
      'Aadhaar-linked Bank Passbook or Cancelled Cheque',
      'Caste Certificate (if claiming SC/ST state top-up)',
    ],
    nextSteps: [
      'Check central guidelines on pmksy.gov.in and apply on your State Agriculture Portal or UMANG',
      'Complete pre-installation plot verification with local agriculture officer',
      'Install via empanelled vendor and complete post-install inspection for DBT',
    ],
    checklist: [
      ChecklistStep(
        id: 'ag-1',
        title: 'Download latest land record extract',
        detail: 'Ensure survey/patta number matches applicant Aadhaar name.',
      ),
      ChecklistStep(
        id: 'ag-2',
        title: 'Apply on State Agriculture / UMANG portal',
        detail: 'Wait for pre-work officer clearance before installation.',
      ),
    ],
    deadlineLabel: 'State seasonal intake open',
    officialLinks: [
      OfficialLink(
        label: 'PMKSY Official Portal',
        url: 'https://pmksy.gov.in',
      ),
      OfficialLink(
        label: 'UMANG Citizen Services',
        url: 'https://web.umang.gov.in',
      ),
    ],
    verificationDates: [
      VerificationSchedule(
        phase: 'Agriculture Officer Pre-Inspection',
        dateLabel: '7–14 days after state portal submission',
      ),
      VerificationSchedule(
        phase: 'Post-Installation Verification & DBT',
        dateLabel: 'Within 21 days of empanelled installation',
      ),
    ],
    keywords: ['farmer', 'water', 'sprinkler', 'crop', 'borewell', 'farm', 'pmksy', 'pdmc'],
  ),
  SchemeBookmark(
    id: 'skill-bridge-grant',
    title: 'Youth Skill Bridge & Toolkit',
    department: 'PMKVY 4.0 • Skill India Digital Hub (MSDE)',
    category: SchemeCategory.employment,
    summary:
        'Free short-term industry training and Recognition of Prior Learning (RPL) across AI, Drone, Green Energy, and core trades with national certification.',
    benefitHighlight: '100% Free Training + Certification (PMKVY 4.0)',
    benefits: [
      '100% free short-term training, special projects & RPL certification',
      'Industry 4.0, AI, 5G, Drone, and Green Energy job-role courses',
      'Rozgar/Kaushal Mela placement and apprenticeship tracking on SIDH',
    ],
    exampleUseCase:
        'Example: A young job seeker registers with Aadhaar e-KYC on skillindiadigital.gov.in, enrolls in a nearby solar technician batch, and earns NSDC/SSC certification.',
    eligibility: [
      'Indian national with valid Aadhaar card for OTP/biometric KYC',
      'Age & minimum education meet chosen Sector Skill Council (SSC) role',
      'Prior work experience required only for Recognition of Prior Learning (RPL)',
    ],
    documentsRequired: [
      'Aadhaar Card & Aadhaar-linked Mobile Number',
      'Educational Qualification Marksheets (per job role)',
      'Aadhaar-linked Bank Account Details & Passport Photo',
    ],
    nextSteps: [
      'Register and complete Aadhaar KYC on skillindiadigital.gov.in',
      'Select an accredited nearby Training Center and preferred job role',
      'Complete practical assessment to download official Skill India certificate',
    ],
    checklist: [
      ChecklistStep(
        id: 'sk-1',
        title: 'Complete SIDH Aadhaar e-KYC',
        detail: 'Create candidate profile at skillindiadigital.gov.in.',
      ),
      ChecklistStep(
        id: 'sk-2',
        title: 'Enroll in accredited center batch',
        detail: 'Verify batch schedule and carry original qualification proofs.',
      ),
    ],
    deadlineLabel: 'Rolling batch enrollment',
    officialLinks: [
      OfficialLink(
        label: 'Skill India Digital Hub (SIDH)',
        url: 'https://www.skillindiadigital.gov.in',
      ),
    ],
    verificationDates: [
      VerificationSchedule(
        phase: 'Candidate e-KYC & Batch Enrollment',
        dateLabel: 'Immediate online verification on SIDH',
      ),
      VerificationSchedule(
        phase: 'SSC Assessment & Certificate Issue',
        dateLabel: 'Final week of completed training batch',
      ),
    ],
    keywords: ['job', 'vocational', 'solar', 'apprentice', 'placement', 'youth', 'pmkvy', 'sidh'],
  ),
  SchemeBookmark(
    id: 'women-enterprise-grant',
    title: 'Women Self-Help & Enterprise Grant',
    department: 'DAY-NRLM & Lakhpati Didi • Ministry of Rural Development',
    category: SchemeCategory.women,
    summary:
        'Revolving fund (₹20k–₹30k), Community Investment Fund, and collateral-free SHG bank credit from ₹1.5 Lakh with interest subvention for women.',
    benefitHighlight: 'SHG Funds + 7% Credit Linkage (DAY-NRLM)',
    benefits: [
      'Revolving Fund of ₹20,000–₹30,000 directly to eligible SHGs',
      'Collateral-free SHG bank credit starting at ₹1.5 Lakh (with CIF support)',
      'Interest subvention reducing loan interest effectively to 7% p.a. or lower up to ₹3L',
    ],
    exampleUseCase:
        'Example: A rural woman active in a DAY-NRLM Self-Help Group prepares a Household Livelihood Plan with her Village Organization to unlock subsidized tailoring/dairy enterprise credit.',
    eligibility: [
      'Woman residing in a rural household in India',
      'Active member of a registered DAY-NRLM Self-Help Group (Panchasutras)',
      'Ages 18–50 for targeted Lakhpati Didi skill & enterprise training tracks',
    ],
    documentsRequired: [
      'Aadhaar Card / Voter ID & Passport Photos',
      'SHG Passbook / Village Organization Membership Proof',
      'Aadhaar-linked Bank Passbook & Household Livelihood Plan',
    ],
    nextSteps: [
      'Join or verify SHG registration via local CRP or Block Mission Management Unit',
      'Prepare Household Livelihood Plan (HLP) recorded on LokOS / Digital Aajeevika',
      'Submit SHG credit/CIF proposal through Cluster Level Federation (CLF)',
    ],
    checklist: [
      ChecklistStep(
        id: 'wm-1',
        title: 'Verify SHG Panchasutra & LokOS status',
        detail: 'Confirm active group savings & repayment record with CRP.',
      ),
      ChecklistStep(
        id: 'wm-2',
        title: 'Draft Household Livelihood Plan',
        detail: 'Record enterprise activity and equipment cost with VO/CLF.',
      ),
    ],
    deadlineLabel: 'Ongoing SHG & CLF cycles',
    officialLinks: [
      OfficialLink(
        label: 'DAY-NRLM Aajeevika Portal',
        url: 'https://aajeevika.gov.in',
      ),
      OfficialLink(
        label: 'Lakhpati Didi Official Portal',
        url: 'https://lakhpatididi.gov.in',
      ),
    ],
    verificationDates: [
      VerificationSchedule(
        phase: 'BMMU & CLF SHG Grading Review',
        dateLabel: 'Monthly cluster federation meetings',
      ),
      VerificationSchedule(
        phase: 'Bank Credit Linkage & Subvention',
        dateLabel: 'Processed post CLF recommendation',
      ),
    ],
    keywords: ['women', 'shg', 'entrepreneur', 'business', 'loan', 'subsidy', 'nrlm', 'lakhpati'],
  ),
  SchemeBookmark(
    id: 'senior-dignity-pension',
    title: 'Senior Citizen Monthly Support',
    department: 'IGNOAPS (NSAP) • Ministry of Rural Development',
    category: SchemeCategory.seniorCitizen,
    summary:
        'Monthly Direct Benefit Transfer pension for BPL senior citizens aged 60+ (₹200/month central share ages 60–79; ₹500/month age 80+, plus state top-ups).',
    benefitHighlight: '₹200–₹500/mo Central + State Top-up',
    benefits: [
      'Central pension: ₹200/month (ages 60–79) and ₹500/month (age 80+)',
      'Additional monthly State/UT pension top-up added automatically where applicable',
      'Direct Benefit Transfer (DBT) into bank or post office savings account',
    ],
    exampleUseCase:
        'Example: A 64-year-old BPL resident submits Aadhaar age proof, BPL listing proof, and bank passbook at the Gram Panchayat / Municipal office for monthly DBT pension.',
    eligibility: [
      'Age 60 years or older with valid government age proof',
      'Household listed Below Poverty Line (BPL) per State/Central criteria',
      'Not receiving any other regular Central Government pension',
    ],
    documentsRequired: [
      'Age Proof (Aadhaar, Voter ID, Birth Certificate, or Medical Board Proof)',
      'BPL Card / BPL Database Inclusion Proof',
      'Aadhaar-linked Bank or Post Office Passbook & Photos',
    ],
    nextSteps: [
      'Submit IGNOAPS application at Gram Panchayat/BDO (rural) or Municipal/Social Welfare office (urban)',
      'Apply digitally via State e-District or UMANG where enabled',
      'Track sanction status on nsap.nic.in and complete annual life verification',
    ],
    checklist: [
      ChecklistStep(
        id: 'sr-1',
        title: 'Verify BPL listing & age proof match',
        detail: 'Ensure name and age match across Aadhaar, BPL card, and passbook.',
      ),
      ChecklistStep(
        id: 'sr-2',
        title: 'Submit application & save receipt',
        detail: 'Collect stamped acknowledgment from BDO / Municipal office.',
      ),
    ],
    deadlineLabel: 'Always open (Annual Nov review)',
    officialLinks: [
      OfficialLink(
        label: 'National Social Assistance Programme (NSAP)',
        url: 'https://nsap.nic.in',
      ),
    ],
    verificationDates: [
      VerificationSchedule(
        phase: 'BDO / Municipal Eligibility Scrutiny',
        dateLabel: '15–30 days from office submission',
      ),
      VerificationSchedule(
        phase: 'Annual Life Certificate Verification',
        dateLabel: 'November 1 – November 30 every year',
      ),
    ],
    keywords: ['elderly', 'retirement', 'welfare', 'monthly allowance', '60+', 'nsap', 'ignoaps', 'bpl'],
  ),
];
