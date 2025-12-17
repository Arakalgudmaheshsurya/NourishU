import 'package:intl/intl.dart';

class OnboardingModel {
  final DateTime? dob;
  final String? gender;
  final double? weight;
  final double? targetWeight;
  final double? height;
  final List<String> dietPreferences;
  final List<String> includes;
  final List<String> allergies;
  final List<String> excludes;
  final List<String> goals;
  final String? cookingSkills;
  final String? university;

  OnboardingModel({
    this.dob,
    this.gender,
    this.weight,
    this.targetWeight,
    this.height,
    this.dietPreferences = const [],
    this.includes = const [],
    this.allergies = const [],
    this.excludes = const [],
    this.goals = const [],
    this.cookingSkills,
    this.university,
  });

  // to json
  Map<String, dynamic> toJson() => {
    "dob": DateFormat("yyyy-MM-dd").format(dob ?? DateTime.now()),
    "gender": gender,
    "weight": weight,
    "target_weight": targetWeight,
    "height": height,
    "diet_preferences": dietPreferences.join(","),
    "includes": includes.join(","),
    "allergies": allergies.join(","),
    "excludes": excludes.join(","),
    "goals": goals.join(","),
    "cooking_skills": cookingSkills,
    "university": university,
  };

  // copy with
  OnboardingModel copyWith({
    DateTime? dob,
    String? gender,
    double? weight,
    double? targetWeight,
    double? height,
    List<String>? dietPreferences,
    List<String>? includes,
    List<String>? allergies,
    List<String>? excludes,
    List<String>? goals,
    String? cookingSkills,
    String? university,
  }) {
    return OnboardingModel(
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      weight: weight ?? this.weight,
      targetWeight: targetWeight ?? this.targetWeight,
      height: height ?? this.height,
      dietPreferences: dietPreferences ?? this.dietPreferences,
      includes: includes ?? this.includes,
      allergies: allergies ?? this.allergies,
      excludes: excludes ?? this.excludes,
      goals: goals ?? this.goals,
      cookingSkills: cookingSkills ?? this.cookingSkills,
      university: university ?? this.university,
    );
  }
}
