// To parse this JSON data, do
//
//     final userSessionModel = userSessionModelFromJson(jsonString);

import 'dart:convert';

UserSessionModel userSessionModelFromJson(String str) =>
    UserSessionModel.fromJson(json.decode(str));

String userSessionModelToJson(UserSessionModel data) =>
    json.encode(data.toJson());

class UserSessionModel {
  final int id;
  final String username;
  final String fullname;
  final String email;
  final String gender;
  final DateTime dob;
  final double height;
  final double weight;
  final bool isStaff;
  final bool isAdmin;
  final String university;
  final dynamic studentId;
  final DateTime createdAt;
  final double targetWeight;
  final List<String> dietPreferences;
  final List<String> includes;
  final List<String> allergies;
  final List<String> excludes;
  final List<String> goals;
  final String cookingSkills;
  final String userId;

  UserSessionModel({
    required this.id,
    required this.username,
    required this.fullname,
    required this.email,
    required this.gender,
    required this.dob,
    required this.height,
    required this.weight,
    required this.isStaff,
    required this.isAdmin,
    required this.university,
    required this.studentId,
    required this.createdAt,
    required this.targetWeight,
    required this.dietPreferences,
    required this.includes,
    required this.allergies,
    required this.excludes,
    required this.goals,
    required this.cookingSkills,
    required this.userId,
  });

  UserSessionModel copyWith({
    int? id,
    String? username,
    String? fullname,
    String? email,
    String? gender,
    DateTime? dob,
    double? height,
    double? weight,
    bool? isStaff,
    bool? isAdmin,
    String? university,
    dynamic studentId,
    DateTime? createdAt,
    double? targetWeight,
    List<String>? dietPreferences,
    List<String>? includes,
    List<String>? allergies,
    List<String>? excludes,
    List<String>? goals,
    String? cookingSkills,
    String? userId,
  }) => UserSessionModel(
    id: id ?? this.id,
    username: username ?? this.username,
    fullname: fullname ?? this.fullname,
    email: email ?? this.email,
    gender: gender ?? this.gender,
    dob: dob ?? this.dob,
    height: height ?? this.height,
    weight: weight ?? this.weight,
    isStaff: isStaff ?? this.isStaff,
    isAdmin: isAdmin ?? this.isAdmin,
    university: university ?? this.university,
    studentId: studentId ?? this.studentId,
    createdAt: createdAt ?? this.createdAt,
    targetWeight: targetWeight ?? this.targetWeight,
    dietPreferences: dietPreferences ?? this.dietPreferences,
    includes: includes ?? this.includes,
    allergies: allergies ?? this.allergies,
    excludes: excludes ?? this.excludes,
    goals: goals ?? this.goals,
    cookingSkills: cookingSkills ?? this.cookingSkills,
    userId: userId ?? this.userId,
  );

  factory UserSessionModel.fromJson(Map<String, dynamic> json) =>
      UserSessionModel(
        id: json["id"],
        username: json["username"],
        fullname: json["fullname"],
        email: json["email"],
        gender: json["gender"],
        dob: DateTime.parse(json["dob"]),
        height: json["height"]?.toDouble(),
        weight: json["weight"]?.toDouble(),
        isStaff: json["is_staff"],
        isAdmin: json["is_admin"],
        university: json["university"] ?? "",
        studentId: json["student_id"],
        createdAt: DateTime.parse(json["created_at"]),
        targetWeight: json["target_weight"]?.toDouble(),
        dietPreferences: List<String>.from(
          json["diet_preferences"].toString().split(",").map((x) => x.trim()),
        ),
        includes: List<String>.from(
          json["includes"].toString().split(",").map((x) => x.trim()),
        ),
        allergies: List<String>.from(
          json["allergies"].toString().split(",").map((x) => x.trim()),
        ),
        excludes: List<String>.from(
          json["excludes"].toString().split(",").map((x) => x.trim()),
        ),
        goals: List<String>.from(
          json["goals"].toString().split(",").map((x) => x.trim()),
        ),
        cookingSkills: json["cooking_skills"],
        userId: json["user_id"],
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "username": username,
    "fullname": fullname,
    "email": email,
    "gender": gender,
    "dob":
        "${dob.year.toString().padLeft(4, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}",
    "height": height,
    "weight": weight,
    "is_staff": isStaff,
    "university": university,
    "student_id": studentId,
    "created_at": createdAt.toIso8601String(),
    "target_weight": targetWeight,
    "diet_preferences": List<dynamic>.from(dietPreferences.map((x) => x)),
    "includes": List<dynamic>.from(includes.map((x) => x)),
    "allergies": List<dynamic>.from(allergies.map((x) => x)),
    "excludes": List<dynamic>.from(excludes.map((x) => x)),
    "goals": List<dynamic>.from(goals.map((x) => x)),
    "cooking_skills": cookingSkills,
    "user_id": userId,
  };
}
