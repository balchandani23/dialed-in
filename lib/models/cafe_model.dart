class CafeItem {
  final String name;
  final String category; // 'Drink' or 'Food'
  final double rating;
  final String notes;

  CafeItem({
    required this.name,
    required this.category,
    this.rating = 5.0,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'rating': rating,
      'notes': notes,
    };
  }

  factory CafeItem.fromMap(Map<String, dynamic> map) {
    return CafeItem(
      name: map['name'] ?? '',
      category: map['category'] ?? 'Drink',
      rating: (map['rating'] ?? 5.0).toDouble(),
      notes: map['notes'] ?? '',
    );
  }
}

class CafeEntry {
  final String id;
  final String name;
  final String city;
  final String area;
  final String status; // 'visited' or 'wishlist'
  final DateTime date;
  final double overallRating;
  final double totalSpend;
  final String roaster;
  final String vibe;
  final String mustTry;
  final bool wouldRevisit;
  final List<CafeItem> items;
  final String notes;

  CafeEntry({
    required this.id,
    required this.name,
    required this.city,
    this.area = '',
    required this.status,
    required this.date,
    this.overallRating = 5.0,
    this.totalSpend = 0.0,
    this.roaster = '',
    this.vibe = 'Specialty Vibe',
    this.mustTry = '',
    this.wouldRevisit = true,
    this.items = const [],
    this.notes = '',
  });

  CafeEntry copyWith({
    String? id,
    String? name,
    String? city,
    String? area,
    String? status,
    DateTime? date,
    double? overallRating,
    double? totalSpend,
    String? roaster,
    String? vibe,
    String? mustTry,
    bool? wouldRevisit,
    List<CafeItem>? items,
    String? notes,
  }) {
    return CafeEntry(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      area: area ?? this.area,
      status: status ?? this.status,
      date: date ?? this.date,
      overallRating: overallRating ?? this.overallRating,
      totalSpend: totalSpend ?? this.totalSpend,
      roaster: roaster ?? this.roaster,
      vibe: vibe ?? this.vibe,
      mustTry: mustTry ?? this.mustTry,
      wouldRevisit: wouldRevisit ?? this.wouldRevisit,
      items: items ?? this.items,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'area': area,
      'status': status,
      'date': date.toIso8601String(),
      'overallRating': overallRating,
      'totalSpend': totalSpend,
      'roaster': roaster,
      'vibe': vibe,
      'mustTry': mustTry,
      'wouldRevisit': wouldRevisit,
      'items': items.map((i) => i.toMap()).toList(),
      'notes': notes,
    };
  }

  factory CafeEntry.fromMap(Map<String, dynamic> map) {
    var rawItems = map['items'];
    List<CafeItem> parsedItems = [];
    if (rawItems is List) {
      parsedItems = rawItems
          .map((i) => CafeItem.fromMap(Map<String, dynamic>.from(i)))
          .toList();
    }

    return CafeEntry(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: map['name'] ?? '',
      city: map['city'] ?? '',
      area: map['area'] ?? '',
      status: map['status'] ?? 'visited',
      date: map['date'] != null
          ? DateTime.tryParse(map['date']) ?? DateTime.now()
          : DateTime.now(),
      overallRating: (map['overallRating'] ?? 5.0).toDouble(),
      totalSpend: (map['totalSpend'] ?? 0.0).toDouble(),
      roaster: map['roaster'] ?? '',
      vibe: map['vibe'] ?? 'Specialty Vibe',
      mustTry: map['mustTry'] ?? '',
      wouldRevisit: map['wouldRevisit'] ?? true,
      items: parsedItems,
      notes: map['notes'] ?? '',
    );
  }
}