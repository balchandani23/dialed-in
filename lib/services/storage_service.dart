import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bean_model.dart';
import '../models/brew_model.dart';
import '../models/cafe_model.dart';

class StorageService {
  static const String _coffeesKey = 'dialed_coffees_data';
  static const String _beansKey = 'dialed_beans_data';
  static const String _cafesKey = 'dialed_cafes_data';
  static const String _userNameKey = 'dialed_user_name';
  static const String _customLabRecipesKey = 'dialed_custom_lab_recipes';

  // USER PROFILE
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }

  // CUSTOM LAB RECIPES
  static Future<List<LabRecipe>> getCustomLabRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_customLabRecipesKey) ?? [];
    final List<LabRecipe> list = [];
    for (final raw in rawList) {
      try {
        final decoded = json.decode(raw);
        if (decoded is Map<String, dynamic>) {
          list.add(LabRecipe.fromMap(decoded));
        }
      } catch (_) {}
    }
    return list;
  }

  static Future<void> saveCustomLabRecipe(LabRecipe recipe) async {
    final list = await getCustomLabRecipes();
    final existingIdx = list.indexWhere((r) => r.id == recipe.id);
    if (existingIdx != -1) {
      list[existingIdx] = recipe;
    } else {
      list.add(recipe);
    }
    final prefs = await SharedPreferences.getInstance();
    final stringList = list.map((e) => json.encode(e.toMap())).toList();
    await prefs.setStringList(_customLabRecipesKey, stringList);
  }

  static Future<void> deleteCustomLabRecipe(String id) async {
    final list = await getCustomLabRecipes();
    list.removeWhere((r) => r.id == id);
    final prefs = await SharedPreferences.getInstance();
    final stringList = list.map((e) => json.encode(e.toMap())).toList();
    await prefs.setStringList(_customLabRecipesKey, stringList);
  }

  // COFFEE JOURNALS
  static Future<List<CoffeeEntry>> getCoffees() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, CoffeeEntry> unifiedMap = {};

    _parseRawIntoMap(prefs.get(_coffeesKey), unifiedMap);

    final List<CoffeeEntry> result = unifiedMap.values.toList();

    for (var coffee in result) {
      coffee.recipes.sort((a, b) {
        if (a.isFavorite && !b.isFavorite) return -1;
        if (!a.isFavorite && b.isFavorite) return 1;
        return b.lastBrewed.compareTo(a.lastBrewed);
      });
    }

    result.sort((a, b) {
      final aDate = a.recipes.isNotEmpty ? a.recipes.first.lastBrewed : DateTime(2000);
      final bDate = b.recipes.isNotEmpty ? b.recipes.first.lastBrewed : DateTime(2000);
      return bDate.compareTo(aDate);
    });

    return result;
  }

  static void _parseRawIntoMap(dynamic rawData, Map<String, CoffeeEntry> map) {
    if (rawData == null) return;
    List<dynamic> items = [];

    if (rawData is List) {
      items = rawData;
    } else if (rawData is String) {
      try {
        final decoded = json.decode(rawData);
        if (decoded is List) {
          items = decoded;
        } else if (decoded is Map<String, dynamic>) {
          items = [decoded];
        }
      } catch (_) {}
    }

    for (final item in items) {
      try {
        Map<String, dynamic> itemMap;
        if (item is String) {
          itemMap = Map<String, dynamic>.from(json.decode(item));
        } else if (item is Map) {
          itemMap = Map<String, dynamic>.from(item);
        } else {
          continue;
        }

        if (itemMap.containsKey('coffee') || itemMap.containsKey('recipes') || itemMap.containsKey('name')) {
          final entry = CoffeeEntry.fromMap(itemMap);
          final key = entry.coffee.trim().toLowerCase();

          if (key.isNotEmpty) {
            if (map.containsKey(key)) {
              final existing = map[key]!;
              final mergedRecipes = List<BrewRecipe>.from(existing.recipes);
              for (final r in entry.recipes) {
                final rIdx = mergedRecipes.indexWhere((existingR) => existingR.id == r.id);
                if (rIdx != -1) {
                  mergedRecipes[rIdx] = r;
                } else {
                  mergedRecipes.add(r);
                }
              }
              map[key] = CoffeeEntry(
                id: existing.id,
                coffee: existing.coffee,
                roaster: existing.roaster.isNotEmpty ? existing.roaster : entry.roaster,
                origin: existing.origin.isNotEmpty ? existing.origin : entry.origin,
                recipes: mergedRecipes,
              );
            } else {
              map[key] = entry;
            }
          }
        }
      } catch (_) {}
    }
  }

  static Future<void> saveAllCoffees(List<CoffeeEntry> coffees) async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = coffees.map((e) => json.encode(e.toMap())).toList();
    await prefs.setStringList(_coffeesKey, stringList);
  }

  static Future<void> toggleRecipeFavorite(String coffeeId, String recipeId) async {
    final coffees = await getCoffees();
    final cIdx = coffees.indexWhere((c) => c.id == coffeeId);
    if (cIdx != -1) {
      final rIdx = coffees[cIdx].recipes.indexWhere((r) => r.id == recipeId);
      if (rIdx != -1) {
        final currentFav = coffees[cIdx].recipes[rIdx].isFavorite;
        coffees[cIdx].recipes[rIdx] = coffees[cIdx].recipes[rIdx].copyWith(isFavorite: !currentFav);
        await saveAllCoffees(coffees);
      }
    }
  }

  static Future<void> saveOrUpdateRecipe({
    String? existingCoffeeId,
    required String coffeeName,
    required String roaster,
    required String origin,
    required BrewRecipe recipe,
  }) async {
    final coffees = await getCoffees();
    int targetIndex = -1;

    if (existingCoffeeId != null && existingCoffeeId.isNotEmpty) {
      targetIndex = coffees.indexWhere((c) => c.id == existingCoffeeId);
    }

    if (targetIndex == -1) {
      targetIndex = coffees.indexWhere(
        (c) => c.coffee.trim().toLowerCase() == coffeeName.trim().toLowerCase(),
      );
    }

    if (targetIndex != -1) {
      final existingEntry = coffees[targetIndex];
      final updatedRecipes = List<BrewRecipe>.from(existingEntry.recipes);
      final recipeIndex = updatedRecipes.indexWhere((r) => r.id == recipe.id);

      if (recipeIndex != -1) {
        updatedRecipes[recipeIndex] = recipe;
      } else {
        updatedRecipes.add(recipe);
      }

      coffees[targetIndex] = CoffeeEntry(
        id: existingEntry.id,
        coffee: coffeeName,
        roaster: roaster.isNotEmpty ? roaster : existingEntry.roaster,
        origin: origin.isNotEmpty ? origin : existingEntry.origin,
        recipes: updatedRecipes,
      );
    } else {
      coffees.add(CoffeeEntry(
        id: existingCoffeeId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        coffee: coffeeName,
        roaster: roaster,
        origin: origin,
        recipes: [recipe],
      ));
    }

    await saveAllCoffees(coffees);
  }

  static Future<void> deleteCoffee(String id) async {
    final coffees = await getCoffees();
    coffees.removeWhere((c) => c.id == id);
    await saveAllCoffees(coffees);
  }

  // BEAN STASH
  static Future<List<CoffeeBean>> getBeans() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, CoffeeBean> unifiedMap = {};

    _parseRawBeansIntoMap(prefs.get(_beansKey), unifiedMap);

    final result = unifiedMap.values.toList();
    result.sort((a, b) => b.roastDate.compareTo(a.roastDate));
    return result;
  }

  static void _parseRawBeansIntoMap(dynamic rawData, Map<String, CoffeeBean> map) {
    if (rawData == null) return;
    List<dynamic> items = [];

    if (rawData is List) {
      items = rawData;
    } else if (rawData is String) {
      try {
        final decoded = json.decode(rawData);
        if (decoded is List) {
          items = decoded;
        } else if (decoded is Map<String, dynamic>) {
          items = [decoded];
        }
      } catch (_) {}
    }

    for (final item in items) {
      try {
        Map<String, dynamic> itemMap;
        if (item is String) {
          itemMap = Map<String, dynamic>.from(json.decode(item));
        } else if (item is Map) {
          itemMap = Map<String, dynamic>.from(item);
        } else {
          continue;
        }

        if (itemMap.containsKey('name')) {
          final bean = CoffeeBean.fromMap(itemMap);
          final key = bean.id.isNotEmpty ? bean.id : '${bean.name}_${bean.roaster}'.toLowerCase().trim();
          if (bean.name.isNotEmpty && !map.containsKey(key)) {
            map[key] = bean;
          }
        }
      } catch (_) {}
    }
  }

  static Future<void> saveBean(CoffeeBean bean) async {
    final beans = await getBeans();
    final idx = beans.indexWhere((b) => b.id == bean.id);
    if (idx != -1) {
      beans[idx] = bean;
    } else {
      beans.add(bean);
    }
    await saveAllBeans(beans);
  }

  static Future<void> saveAllBeans(List<CoffeeBean> beans) async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = beans.map((e) => json.encode(e.toMap())).toList();
    await prefs.setStringList(_beansKey, stringList);
  }

  static Future<void> deleteBean(String id) async {
    final beans = await getBeans();
    beans.removeWhere((b) => b.id == id);
    await saveAllBeans(beans);
  }

  // DEDUCT BAG WEIGHT
  static Future<void> deductBeanWeight(String coffeeName, double doseGrams) async {
    if (doseGrams <= 0) return;
    final beans = await getBeans();
    final idx = beans.indexWhere(
      (b) => b.name.trim().toLowerCase() == coffeeName.trim().toLowerCase() && b.status.toLowerCase() != 'finished',
    );

    if (idx != -1) {
      final current = beans[idx];
      final remaining = (current.weightGrams - doseGrams).clamp(0.0, 10000.0);
      final updated = CoffeeBean(
        id: current.id,
        name: current.name,
        roaster: current.roaster,
        origin: current.origin,
        process: current.process,
        roastLevel: current.roastLevel,
        roastDate: current.roastDate,
        status: remaining <= 0 ? 'Finished' : current.status,
        notes: current.notes,
        price: current.price,
        weightGrams: remaining,
      );
      beans[idx] = updated;
      await saveAllBeans(beans);
    }
  }

  // CAFE PASSPORT & WISHLIST
  static Future<List<CafeEntry>> getCafes() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cafesKey) ?? [];
    final List<CafeEntry> list = [];

    for (final raw in rawList) {
      try {
        final decoded = json.decode(raw);
        if (decoded is Map<String, dynamic>) {
          list.add(CafeEntry.fromMap(decoded));
        }
      } catch (_) {}
    }

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  static Future<void> saveCafe(CafeEntry cafe) async {
    final list = await getCafes();
    final idx = list.indexWhere((c) => c.id == cafe.id);
    if (idx != -1) {
      list[idx] = cafe;
    } else {
      list.add(cafe);
    }
    final prefs = await SharedPreferences.getInstance();
    final stringList = list.map((c) => json.encode(c.toMap())).toList();
    await prefs.setStringList(_cafesKey, stringList);
  }

  static Future<void> deleteCafe(String id) async {
    final list = await getCafes();
    list.removeWhere((c) => c.id == id);
    final prefs = await SharedPreferences.getInstance();
    final stringList = list.map((c) => json.encode(c.toMap())).toList();
    await prefs.setStringList(_cafesKey, stringList);
  }

  // JSON BACKUP & RESTORE
  static Future<String> exportFullBackupJson() async {
    final coffees = await getCoffees();
    final beans = await getBeans();
    final cafes = await getCafes();
    final customRecipes = await getCustomLabRecipes();
    final userName = await getUserName();

    final backupMap = {
      'version': '1.3.0',
      'timestamp': DateTime.now().toIso8601String(),
      'userName': userName ?? 'Brewer',
      'coffees': coffees.map((c) => c.toMap()).toList(),
      'beans': beans.map((b) => b.toMap()).toList(),
      'cafes': cafes.map((c) => c.toMap()).toList(),
      'customLabRecipes': customRecipes.map((r) => r.toMap()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(backupMap);
  }

  static Future<bool> restoreFullBackupJson(String rawJson) async {
    try {
      final decoded = json.decode(rawJson);
      if (decoded is! Map<String, dynamic>) return false;

      if (decoded.containsKey('userName') && decoded['userName'] is String) {
        await setUserName(decoded['userName']);
      }

      if (decoded.containsKey('coffees') && decoded['coffees'] is List) {
        final List<CoffeeEntry> parsedCoffees = [];
        for (final item in decoded['coffees']) {
          if (item is Map<String, dynamic>) {
            parsedCoffees.add(CoffeeEntry.fromMap(item));
          }
        }
        await saveAllCoffees(parsedCoffees);
      }

      if (decoded.containsKey('beans') && decoded['beans'] is List) {
        final List<CoffeeBean> parsedBeans = [];
        for (final item in decoded['beans']) {
          if (item is Map<String, dynamic>) {
            parsedBeans.add(CoffeeBean.fromMap(item));
          }
        }
        await saveAllBeans(parsedBeans);
      }

      if (decoded.containsKey('cafes') && decoded['cafes'] is List) {
        final prefs = await SharedPreferences.getInstance();
        final List<String> stringList = [];
        for (final item in decoded['cafes']) {
          if (item is Map<String, dynamic>) {
            stringList.add(json.encode(item));
          }
        }
        await prefs.setStringList(_cafesKey, stringList);
      }

      if (decoded.containsKey('customLabRecipes') && decoded['customLabRecipes'] is List) {
        final prefs = await SharedPreferences.getInstance();
        final List<String> stringList = [];
        for (final item in decoded['customLabRecipes']) {
          if (item is Map<String, dynamic>) {
            stringList.add(json.encode(item));
          }
        }
        await prefs.setStringList(_customLabRecipesKey, stringList);
      }

      return true;
    } catch (_) {
      return false;
    }
  }

  // CSV EXPORT
  static Future<String> exportCsv() async {
    final coffees = await getCoffees();
    final buffer = StringBuffer();
    buffer.writeln('Coffee,Roaster,Origin,Method,Dose,Water,Temp,Grind,Time,Rating,Notes,Date');
    for (final c in coffees) {
      for (final r in c.recipes) {
        buffer.writeln(
          '"${c.coffee}","${c.roaster}","${c.origin}","${r.method}","${r.dose}","${r.water}","${r.temperature}","${r.grind}","${r.time}",${r.rating},"${r.notes}","${r.lastBrewed.toIso8601String()}"',
        );
      }
    }
    return buffer.toString();
  }
}