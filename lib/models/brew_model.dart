class TasteProfile {
  final double acidity;
  final double sweetness;
  final double body;
  final double clarity;
  final double aftertaste;

  TasteProfile({
    this.acidity = 3.0,
    this.sweetness = 3.0,
    this.body = 3.0,
    this.clarity = 3.0,
    this.aftertaste = 3.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'acidity': acidity,
      'sweetness': sweetness,
      'body': body,
      'clarity': clarity,
      'aftertaste': aftertaste,
    };
  }

  factory TasteProfile.fromMap(Map<String, dynamic> map) {
    return TasteProfile(
      acidity: (map['acidity'] ?? 3.0).toDouble(),
      sweetness: (map['sweetness'] ?? 3.0).toDouble(),
      body: (map['body'] ?? 3.0).toDouble(),
      clarity: (map['clarity'] ?? 3.0).toDouble(),
      aftertaste: (map['aftertaste'] ?? 3.0).toDouble(),
    );
  }
}

class BrewRecipe {
  final String id;
  final String method;
  final String dose;
  final String water;
  final String temperature;
  final String grind;
  final String time;
  final double rating;
  final String notes;
  final List<String> flavorTags;
  final TasteProfile tasteProfile;
  final DateTime lastBrewed;
  final bool isFavorite;

  BrewRecipe({
    required this.id,
    required this.method,
    required this.dose,
    required this.water,
    required this.temperature,
    required this.grind,
    required this.time,
    required this.rating,
    required this.notes,
    required this.flavorTags,
    required this.tasteProfile,
    required this.lastBrewed,
    this.isFavorite = false,
  });

  String get calculatedRatio {
    final d = double.tryParse(dose.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final w = double.tryParse(water.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    if (d > 0 && w > 0) {
      return '1:${(w / d).toStringAsFixed(1)}';
    }
    return '';
  }

  BrewRecipe copyWith({
    String? id,
    String? method,
    String? dose,
    String? water,
    String? temperature,
    String? grind,
    String? time,
    double? rating,
    String? notes,
    List<String>? flavorTags,
    TasteProfile? tasteProfile,
    DateTime? lastBrewed,
    bool? isFavorite,
  }) {
    return BrewRecipe(
      id: id ?? this.id,
      method: method ?? this.method,
      dose: dose ?? this.dose,
      water: water ?? this.water,
      temperature: temperature ?? this.temperature,
      grind: grind ?? this.grind,
      time: time ?? this.time,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      flavorTags: flavorTags ?? this.flavorTags,
      tasteProfile: tasteProfile ?? this.tasteProfile,
      lastBrewed: lastBrewed ?? this.lastBrewed,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'method': method,
      'dose': dose,
      'water': water,
      'temperature': temperature,
      'grind': grind,
      'time': time,
      'rating': rating,
      'notes': notes,
      'flavorTags': flavorTags,
      'tasteProfile': tasteProfile.toMap(),
      'lastBrewed': lastBrewed.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  factory BrewRecipe.fromMap(Map<String, dynamic> map) {
    return BrewRecipe(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      method: map['method'] ?? 'V60',
      dose: map['dose'] ?? '',
      water: map['water'] ?? '',
      temperature: map['temperature'] ?? '',
      grind: map['grind'] ?? '',
      time: map['time'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      notes: map['notes'] ?? '',
      flavorTags: List<String>.from(map['flavorTags'] ?? []),
      tasteProfile: map['tasteProfile'] != null
          ? TasteProfile.fromMap(Map<String, dynamic>.from(map['tasteProfile']))
          : TasteProfile(),
      lastBrewed: map['lastBrewed'] != null
          ? DateTime.tryParse(map['lastBrewed']) ?? DateTime.now()
          : DateTime.now(),
      isFavorite: map['isFavorite'] ?? false,
    );
  }
}

class CoffeeEntry {
  final String id;
  final String coffee;
  final String roaster;
  final String origin;
  final List<BrewRecipe> recipes;

  CoffeeEntry({
    required this.id,
    required this.coffee,
    required this.roaster,
    required this.origin,
    required this.recipes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'coffee': coffee,
      'roaster': roaster,
      'origin': origin,
      'recipes': recipes.map((r) => r.toMap()).toList(),
    };
  }

  factory CoffeeEntry.fromMap(Map<String, dynamic> map) {
    var rawRecipes = map['recipes'];
    List<BrewRecipe> parsedRecipes = [];
    if (rawRecipes is List) {
      parsedRecipes = rawRecipes
          .map((r) => BrewRecipe.fromMap(Map<String, dynamic>.from(r)))
          .toList();
    }

    return CoffeeEntry(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      coffee: map['coffee'] ?? map['name'] ?? '',
      roaster: map['roaster'] ?? '',
      origin: map['origin'] ?? '',
      recipes: parsedRecipes,
    );
  }
}

class LabRecipe {
  final String id;
  final String name;
  final String method;
  final double defaultCoffeeGrams;
  final double defaultWaterGrams;
  final double ratio;
  final String grindSize;
  final String targetTime;
  final String description;
  final bool isCustom;

  LabRecipe({
    required this.id,
    required this.name,
    required this.method,
    required this.defaultCoffeeGrams,
    required this.defaultWaterGrams,
    required this.ratio,
    required this.grindSize,
    required this.targetTime,
    required this.description,
    this.isCustom = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'method': method,
      'defaultCoffeeGrams': defaultCoffeeGrams,
      'defaultWaterGrams': defaultWaterGrams,
      'ratio': ratio,
      'grindSize': grindSize,
      'targetTime': targetTime,
      'description': description,
      'isCustom': isCustom,
    };
  }

  factory LabRecipe.fromMap(Map<String, dynamic> map) {
    return LabRecipe(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: map['name'] ?? '',
      method: map['method'] ?? 'V60',
      defaultCoffeeGrams: (map['defaultCoffeeGrams'] ?? 15.0).toDouble(),
      defaultWaterGrams: (map['defaultWaterGrams'] ?? 250.0).toDouble(),
      ratio: (map['ratio'] ?? 16.6).toDouble(),
      grindSize: map['grindSize'] ?? 'Medium-Fine',
      targetTime: map['targetTime'] ?? '03:00',
      description: map['description'] ?? '',
      isCustom: map['isCustom'] ?? true,
    );
  }
}