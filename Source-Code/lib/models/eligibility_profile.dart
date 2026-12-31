import 'scheme_bookmark.dart';

class CitizenProfile {
  const CitizenProfile({
    required this.age,
    required this.annualIncome,
    required this.occupation,
    required this.state,
  });

  final int age;
  final int annualIncome;
  final String occupation;
  final String state;
}

class EligibilityRule {
  const EligibilityRule({
    required this.minAge,
    required this.maxAge,
    required this.maxIncome,
    required this.allowedOccupations,
    this.allowedStates = const [],
  });

  final int minAge;
  final int maxAge;
  final int maxIncome;
  final List<String> allowedOccupations;
  final List<String> allowedStates;
}

class EligibilityEvaluation {
  const EligibilityEvaluation({
    required this.scheme,
    required this.isEligible,
    required this.matchedReasons,
    required this.unmetReasons,
  });

  final SchemeBookmark scheme;
  final bool isEligible;
  final List<String> matchedReasons;
  final List<String> unmetReasons;
}

abstract final class EligibilityOptions {
  static const List<String> occupations = [
    'Student',
    'Farmer',
    'Employed / Salaried',
    'Self-Employed / Entrepreneur',
    'Homemaker / SHG',
    'Job Seeker',
    'Senior Citizen / Retired',
  ];

  static const List<String> states = [
    'All India / Any State',
    'Tamil Nadu',
    'Maharashtra',
    'Karnataka',
    'Kerala',
    'Gujarat',
    'Delhi',
    'Uttar Pradesh',
    'West Bengal',
    'Rajasthan',
    'Other State',
  ];
}

abstract final class EligibilityEvaluator {
  static const Map<String, EligibilityRule> _rules = {
    'merit-scholarship': EligibilityRule(
      minAge: 15,
      maxAge: 35,
      maxIncome: 250000,
      allowedOccupations: ['Student'],
    ),
    'citizen-health-shield': EligibilityRule(
      minAge: 0,
      maxAge: 120,
      maxIncome: 500000,
      allowedOccupations: EligibilityOptions.occupations,
    ),
    'urban-housing-grant': EligibilityRule(
      minAge: 18,
      maxAge: 70,
      maxIncome: 900000,
      allowedOccupations: [
        'Employed / Salaried',
        'Self-Employed / Entrepreneur',
        'Homemaker / SHG',
        'Farmer',
      ],
    ),
    'agri-drip-support': EligibilityRule(
      minAge: 18,
      maxAge: 80,
      maxIncome: 1500000,
      allowedOccupations: ['Farmer'],
    ),
    'skill-bridge-grant': EligibilityRule(
      minAge: 15,
      maxAge: 45,
      maxIncome: 800000,
      allowedOccupations: [
        'Student',
        'Job Seeker',
        'Self-Employed / Entrepreneur',
      ],
    ),
    'women-enterprise-grant': EligibilityRule(
      minAge: 18,
      maxAge: 60,
      maxIncome: 500000,
      allowedOccupations: [
        'Homemaker / SHG',
        'Self-Employed / Entrepreneur',
        'Farmer',
      ],
    ),
    'senior-dignity-pension': EligibilityRule(
      minAge: 60,
      maxAge: 120,
      maxIncome: 250000,
      allowedOccupations: [
        'Senior Citizen / Retired',
        'Homemaker / SHG',
        'Farmer',
      ],
    ),
  };

  static const EligibilityRule _defaultRule = EligibilityRule(
    minAge: 18,
    maxAge: 100,
    maxIncome: 800000,
    allowedOccupations: EligibilityOptions.occupations,
  );

  static List<EligibilityEvaluation> evaluateAll(
    List<SchemeBookmark> schemes,
    CitizenProfile profile,
  ) {
    final results = schemes
        .map((scheme) => evaluateScheme(scheme, profile))
        .toList();
    results.sort((a, b) {
      if (a.isEligible == b.isEligible) return 0;
      return a.isEligible ? -1 : 1;
    });
    return results;
  }

  static EligibilityEvaluation evaluateScheme(
    SchemeBookmark scheme,
    CitizenProfile profile,
  ) {
    final rule = _rules[scheme.id] ?? _defaultRule;
    final matched = <String>[];
    final unmet = <String>[];

    if (profile.age >= rule.minAge && profile.age <= rule.maxAge) {
      matched.add(
        'Age ${profile.age} fits ${rule.minAge}–${rule.maxAge} yrs',
      );
    } else {
      unmet.add(
        'Requires age ${rule.minAge}–${rule.maxAge} yrs (entered ${profile.age})',
      );
    }

    if (scheme.id == 'citizen-health-shield' && profile.age >= 70) {
      matched.add(
        'Age ${profile.age} qualifies for universal 70+ Ayushman Vay Vandana (any income)',
      );
    } else if (profile.annualIncome <= rule.maxIncome) {
      matched.add(
        'Income ₹${profile.annualIncome} is within ₹${rule.maxIncome} limit',
      );
    } else {
      unmet.add(
        'Household income exceeds ₹${rule.maxIncome} ceiling',
      );
    }

    if (rule.allowedOccupations.contains(profile.occupation)) {
      matched.add('Matches occupation: ${profile.occupation}');
    } else {
      unmet.add(
        'Targeted at: ${rule.allowedOccupations.take(2).join(', ')}',
      );
    }

    if (rule.allowedStates.isEmpty ||
        rule.allowedStates.contains(profile.state) ||
        profile.state == EligibilityOptions.states.first) {
      matched.add('Available for ${profile.state}');
    } else {
      unmet.add('Not active in ${profile.state}');
    }

    return EligibilityEvaluation(
      scheme: scheme,
      isEligible: unmet.isEmpty,
      matchedReasons: matched,
      unmetReasons: unmet,
    );
  }
}
