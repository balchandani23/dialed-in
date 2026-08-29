import 'dart:convert';

class CoffeeBean {
  final String id;
  final String name;
  final String roaster;
  final String origin;
  final String process;
  final String roastLevel;
  final DateTime roastDate;
  String status; // Open, Resting, Frozen, Finished
  final String varietal;
  final String notes;
  final double price;
  final double weightGrams;

  CoffeeBean({
    required this.id,
    required this.name,
    required this.roaster,
    required this.origin,
    required this.process,
    required this.roastLevel,
    required this.roastDate,
    required this.status,
    this.varietal = '',
    this.notes = '',
    this.price = 0.0,
    this.weightGrams = 250.0,
  });

  int get daysOffRoast => DateTime.now().difference(roastDate).inDays;

  String get peakStage {
    final days = daysOffRoast;
    if (days < 5) return 'Degassing';
    if (days <= 22) return 'Peak Sweetness';
    if (days <= 45) return 'Balanced';
    return 'Past Peak';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'roaster': roaster,
        'origin': origin,
        'process': process,
        'roastLevel': roastLevel,
        'roastDate': roastDate.toIso8601String(),
        'status': status,
        'varietal': varietal,
        'notes': notes,
        'price': price,
        'weightGrams': weightGrams,
      };

  factory CoffeeBean.fromMap(Map<String, dynamic> map) => CoffeeBean(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: map['name'] ?? '',
        roaster: map['roaster'] ?? '',
        origin: map['origin'] ?? '',
        process: map['process'] ?? 'Washed',
        roastLevel: map['roastLevel'] ?? 'Light',
        roastDate: DateTime.tryParse(map['roastDate'] ?? '') ??
            DateTime.now().subtract(const Duration(days: 7)),
        status: map['status'] ?? 'Open',
        varietal: map['varietal'] ?? '',
        notes: map['notes'] ?? '',
        price: (map['price'] ?? 0.0).toDouble(),
        weightGrams: (map['weightGrams'] ?? 250.0).toDouble(),
      );

  String toJson() => json.encode(toMap());

  factory CoffeeBean.fromJson(String source) =>
      CoffeeBean.fromMap(json.decode(source) as Map<String, dynamic>);
}