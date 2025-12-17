// To parse this JSON data, do
//
//     final pantryModel = pantryModelFromJson(jsonString);

import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

List<PantryModel> pantryModelFromJson(String str) => List<PantryModel>.from(
  json.decode(str).map((x) => PantryModel.fromJson(x)),
);

String pantryModelToJson(List<PantryModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class PantryModel extends Equatable {
  final String id;
  final String name;
  final String category;
  final String type;
  final String unit;
  final double quantity;
  final double calories;
  final double carbs;
  final double protein;
  final double fats;
  final bool enabled;
  final DateTime? lastUpdateDate;
  final DateTime recheckDate;
  final String addedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String university;

  const PantryModel({
    this.id = "",
    required this.name,
    required this.category,
    required this.type,
    required this.unit,
    required this.quantity,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fats,
    required this.enabled,
    this.lastUpdateDate,
    required this.recheckDate,
    required this.addedBy,
    this.createdAt,
    this.updatedAt,
    required this.university,
  });

  PantryModel copyWith({
    String? id,
    String? name,
    String? category,
    String? type,
    String? unit,
    double? quantity,
    double? calories,
    double? carbs,
    double? protein,
    double? fats,
    bool? enabled,
    dynamic lastUpdateDate,
    DateTime? recheckDate,
    String? addedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? university,
  }) => PantryModel(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    type: type ?? this.type,
    unit: unit ?? this.unit,
    quantity: quantity ?? this.quantity,
    calories: calories ?? this.calories,
    carbs: carbs ?? this.carbs,
    protein: protein ?? this.protein,
    fats: fats ?? this.fats,
    enabled: enabled ?? this.enabled,
    lastUpdateDate: lastUpdateDate ?? this.lastUpdateDate,
    recheckDate: recheckDate ?? this.recheckDate,
    addedBy: addedBy ?? this.addedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    university: university ?? this.university,
  );

  factory PantryModel.fromJson(Map<String, dynamic> json) => PantryModel(
    id: json["id"],
    name: json["name"],
    category: json["category"],
    type: json["type"],
    unit: json["unit"],
    quantity: double.parse(json["quantity"]?.toString() ?? "0"),
    calories: double.parse(json["calories"]?.toString() ?? "0"),
    carbs: double.parse(json["carbs"]?.toString() ?? "0"),
    protein: double.parse(json["protein"]?.toString() ?? "0"),
    fats: double.parse(json["fats"]?.toString() ?? "0"),
    enabled: json["enabled"],
    lastUpdateDate:
        DateTime.tryParse(json["last_update_date"] ?? "") ?? DateTime.now(),
    recheckDate: DateTime.tryParse(json["recheck_date"]) ?? DateTime.now(),
    addedBy: json["added_by"],
    createdAt: DateTime.tryParse(json["created_at"]) ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json["updated_at"]) ?? DateTime.now(),
    university: json["university"],
  );

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = {
      "name": name,
      "category": category,
      "type": type,
      "unit": unit,
      "quantity": quantity,
      "calories": calories,
      "carbs": carbs,
      "protein": protein,
      "fats": fats,
      "enabled": enabled,
      "last_update_date": DateFormat(
        "yyyy-MM-dd",
      ).format(lastUpdateDate ?? DateTime.now()),
      "recheck_date": DateFormat(
        "yyyy-MM-dd",
      ).format(recheckDate ?? DateTime.now().add(Duration(days: 10))),
      "added_by": addedBy,

      "university": university,
    };
    if (id.trim() != "") {
      data.addEntries([MapEntry("id", id)]);
    }
    return data;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    type,
    unit,
    quantity,
    calories,
    carbs,
    protein,
    fats,
    enabled,
    lastUpdateDate,
    recheckDate,
    addedBy,
    createdAt,
    updatedAt,
    university,
  ];

  static Map<String, List<Map<String, dynamic>>> groupByCategory(
    List<PantryModel> items,
  ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (var item in items) {
      grouped.putIfAbsent(item.category, () => []);
      grouped[item.category]!.add(item.toJson());
    }

    return grouped;
  }
}
