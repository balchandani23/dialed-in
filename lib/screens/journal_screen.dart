import 'package:flutter/material.dart';
import '../models/brew_model.dart';
import '../services/storage_service.dart';
import '../widgets/radar_chart.dart';
import '../widgets/recipe_share_sheet.dart';
import 'log_brew_screen.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => JournalScreenState();
}

class JournalScreenState extends State<JournalScreen> {
  List<CoffeeEntry> _coffees = [];
  bool _isLoading = true;
  bool _showOnlyFavorites = false;

  @override
  void initState() {
    super.initState();
    loadCoffees();
  }

  Future<void> loadCoffees() async {
    final list = await StorageService.getCoffees();
    if (!mounted) return;
    setState(() {
      _coffees = list;
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite(CoffeeEntry coffee, BrewRecipe recipe) async {
    await StorageService.toggleRecipeFavorite(coffee.id, recipe.id);
    await loadCoffees();
  }

  Future<void> _duplicateRecipe(CoffeeEntry coffee, BrewRecipe recipe) async {
    final duplicated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => LogBrewScreen(
          existingCoffeeId: coffee.id,
          initialCoffee: coffee.coffee,
          initialRoaster: coffee.roaster,
          initialOrigin: coffee.origin,
          recipeToEdit: recipe.copyWith(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            lastBrewed: DateTime.now(),
            isFavorite: false,
          ),
        ),
      ),
    );

    if (duplicated == true) {
      await loadCoffees();
    }
  }

  Future<void> _deleteRecipe(CoffeeEntry coffee, BrewRecipe recipe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Recipe?',
          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2D211B)),
        ),
        content: Text(
          'Remove "${recipe.method}" from ${coffee.coffee}?',
          style: const TextStyle(color: Color(0xFF806F63)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('DELETE', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final all = await StorageService.getCoffees();
      final cIdx = all.indexWhere((c) => c.id == coffee.id);
      if (cIdx != -1) {
        final updatedRecipes = List<BrewRecipe>.from(all[cIdx].recipes)
          ..removeWhere((r) => r.id == recipe.id);

        if (updatedRecipes.isEmpty) {
          all.removeAt(cIdx);
        } else {
          all[cIdx] = CoffeeEntry(
            id: all[cIdx].id,
            coffee: all[cIdx].coffee,
            roaster: all[cIdx].roaster,
            origin: all[cIdx].origin,
            recipes: updatedRecipes,
          );
        }
        await StorageService.saveAllCoffees(all);
        loadCoffees();
      }
    }
  }

  void _openShareSheet(CoffeeEntry coffee, BrewRecipe recipe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecipeShareSheet(
        coffee: coffee,
        recipe: recipe,
      ),
    );
  }

  // METHOD & CUP COMPARATOR MODAL SHEET
  void _openComparisonModal(CoffeeEntry coffee) {
    if (coffee.recipes.length < 2) return;

    BrewRecipe recipeA = coffee.recipes[0];
    BrewRecipe recipeB = coffee.recipes[1];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F3EE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.90,
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'EXTRACTION COMPARATOR',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              color: Color(0xFF2D211B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            coffee.coffee,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF4F7CAC), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF2D211B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Method Selectors
                Row(
                  children: [
                    Expanded(
                      child: _comparatorDropdown('RECIPE A', recipeA, coffee.recipes, (r) {
                        setModalState(() => recipeA = r);
                      }, const Color(0xFF5C4033)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _comparatorDropdown('RECIPE B', recipeB, coffee.recipes, (r) {
                        setModalState(() => recipeB = r);
                      }, const Color(0xFF4F7CAC)),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        // Dual-Overlay Radar Chart
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xFFE5DDD3)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _legendPill(recipeA.method, const Color(0xFF5C4033)),
                                  const SizedBox(width: 16),
                                  _legendPill(recipeB.method, const Color(0xFF4F7CAC)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ComparativeRadarChart(
                                profileA: recipeA.tasteProfile,
                                profileB: recipeB.tasteProfile,
                                colorA: const Color(0xFF5C4033),
                                colorB: const Color(0xFF4F7CAC),
                                size: 210,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Side-by-Side Spec Comparison Matrix
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFE5DDD3)),
                          ),
                          child: Column(
                            children: [
                              _compareRow('Dose & Water', '${recipeA.dose}g / ${recipeA.water}g', '${recipeB.dose}g / ${recipeB.water}g'),
                              const Divider(height: 1, color: Color(0xFFE8DED4)),
                              _compareRow('Brew Ratio', recipeA.calculatedRatio, recipeB.calculatedRatio),
                              const Divider(height: 1, color: Color(0xFFE8DED4)),
                              _compareRow('Grind Size', recipeA.grind, recipeB.grind),
                              const Divider(height: 1, color: Color(0xFFE8DED4)),
                              _compareRow('Water Temp', '${recipeA.temperature}°C', '${recipeB.temperature}°C'),
                              const Divider(height: 1, color: Color(0xFFE8DED4)),
                              _compareRow('Target Time', recipeA.time, recipeB.time),
                              const Divider(height: 1, color: Color(0xFFE8DED4)),
                              _compareRow('Overall Rating', '★ ${recipeA.rating.toStringAsFixed(1)}', '★ ${recipeB.rating.toStringAsFixed(1)}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _comparatorDropdown(
    String label,
    BrewRecipe current,
    List<BrewRecipe> all,
    ValueChanged<BrewRecipe> onChanged,
    Color activeColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: activeColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: activeColor, letterSpacing: 0.8)),
          DropdownButtonHideUnderline(
            child: DropdownButton<BrewRecipe>(
              value: current,
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down, size: 18, color: activeColor),
              items: all.map((r) {
                return DropdownMenuItem<BrewRecipe>(
                  value: r,
                  child: Text(
                    r.method,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2D211B)),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) onChanged(val);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendPill(String label, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }

  Widget _compareRow(String label, String valA, String valB) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(valA, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF5C4033)))),
          Expanded(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF806F63)))),
          Expanded(child: Text(valB, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4F7CAC)))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayedCoffees = _coffees.map((c) {
      if (!_showOnlyFavorites) return c;
      final favRecipes = c.recipes.where((r) => r.isFavorite).toList();
      return CoffeeEntry(
        id: c.id,
        coffee: c.coffee,
        roaster: c.roaster,
        origin: c.origin,
        recipes: favRecipes,
      );
    }).where((c) => c.recipes.isNotEmpty).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        title: const Text(
          'COFFEE JOURNAL',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
            color: Color(0xFF2D211B),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showOnlyFavorites ? Icons.star_rounded : Icons.star_outline_rounded,
              color: _showOnlyFavorites ? const Color(0xFFD4A373) : const Color(0xFF5C4033),
              size: 26,
            ),
            tooltip: _showOnlyFavorites ? 'Show All Brews' : 'Show Favorites Only',
            onPressed: () {
              setState(() => _showOnlyFavorites = !_showOnlyFavorites);
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF5C4033), size: 26),
            tooltip: 'Log New Brew',
            onPressed: () async {
              final added = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const LogBrewScreen()),
              );
              if (added == true) loadCoffees();
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C4033)))
          : displayedCoffees.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _showOnlyFavorites ? Icons.star_outline_rounded : Icons.menu_book_outlined,
                        size: 48,
                        color: const Color(0xFF806F63).withOpacity(0.4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _showOnlyFavorites ? 'No favorite recipes pinned yet.' : 'Your journal is empty.',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF2D211B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _showOnlyFavorites
                            ? 'Star any recipe in your journal to add it to favorites.'
                            : 'Log your first cup to start building your record.',
                        style: const TextStyle(color: Color(0xFF806F63), fontSize: 13),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFF5C4033),
                  onRefresh: loadCoffees,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                    itemCount: displayedCoffees.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 18),
                    itemBuilder: (context, i) {
                      final coffee = displayedCoffees[i];
                      final hasMultipleRecipes = coffee.recipes.length > 1;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Coffee Header Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        coffee.coffee,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF2D211B),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${coffee.roaster.isNotEmpty ? coffee.roaster : "Specialty"} ${coffee.origin.isNotEmpty ? "• ${coffee.origin}" : ""}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF4F7CAC),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // COMPARE CUPS BUTTON (Appears when >=2 recipes exist)
                                if (hasMultipleRecipes) ...[
                                  InkWell(
                                    onTap: () => _openComparisonModal(coffee),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8DED4),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: const Color(0xFFD5C9BD)),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.compare_arrows_rounded, size: 14, color: Color(0xFF5C4033)),
                                          SizedBox(width: 3),
                                          Text(
                                            'Compare',
                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],

                                InkWell(
                                  onTap: () async {
                                    final added = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => LogBrewScreen(
                                          existingCoffeeId: coffee.id,
                                          initialCoffee: coffee.coffee,
                                          initialRoaster: coffee.roaster,
                                          initialOrigin: coffee.origin,
                                        ),
                                      ),
                                    );
                                    if (added == true) loadCoffees();
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7F3EE),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFFE8DED4)),
                                    ),
                                    child: const Icon(
                                      Icons.add_rounded,
                                      size: 18,
                                      color: Color(0xFF5C4033),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            // Nested Recipes
                            ...coffee.recipes.map((recipe) {
                              final ratio = recipe.calculatedRatio;
                              final brewDateFormatted =
                                  '${recipe.lastBrewed.day.toString().padLeft(2, '0')}/${recipe.lastBrewed.month.toString().padLeft(2, '0')}/${recipe.lastBrewed.year}';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7F3EE),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: recipe.isFavorite ? const Color(0xFFD4A373) : const Color(0xFFE8DED4),
                                    width: recipe.isFavorite ? 1.5 : 1.0,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE8DED4),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            recipe.method,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF5C4033),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            brewDateFormatted,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF806F63),
                                            ),
                                          ),
                                        ),
                                        _compactIconButton(
                                          icon: recipe.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                                          color: recipe.isFavorite ? const Color(0xFFD4A373) : const Color(0xFF806F63),
                                          tooltip: recipe.isFavorite ? 'Remove Favorite' : 'Mark as Favorite',
                                          onTap: () => _toggleFavorite(coffee, recipe),
                                        ),
                                        const SizedBox(width: 2),
                                        _compactIconButton(
                                          icon: Icons.ios_share_outlined,
                                          color: const Color(0xFF5C4033),
                                          tooltip: 'Share Recipe Card',
                                          onTap: () => _openShareSheet(coffee, recipe),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),

                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 5,
                                      children: [
                                        if (recipe.dose.isNotEmpty || recipe.water.isNotEmpty)
                                          _specBadge(Icons.scale_outlined, '${recipe.dose}g : ${recipe.water}g'),
                                        if (ratio.isNotEmpty)
                                          _specBadge(Icons.coffee_outlined, ratio),
                                        if (recipe.temperature.isNotEmpty)
                                          _specBadge(Icons.thermostat_outlined, '${recipe.temperature}°C'),
                                        if (recipe.grind.isNotEmpty)
                                          _specBadge(Icons.tune, recipe.grind),
                                        if (recipe.time.isNotEmpty)
                                          _specBadge(Icons.timer_outlined, recipe.time),
                                        if (recipe.rating > 0)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.star_rounded, size: 15, color: Color(0xFF5C4033)),
                                              const SizedBox(width: 2),
                                              Text(
                                                recipe.rating.toStringAsFixed(1),
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      alignment: Alignment.center,
                                      child: RadarTasteChart(
                                        profile: recipe.tasteProfile,
                                        size: 135,
                                      ),
                                    ),

                                    if (recipe.flavorTags.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: recipe.flavorTags.map((tag) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: const Color(0xFFE8DED4)),
                                            ),
                                            child: Text(
                                              tag,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF5C4033),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],

                                    if (recipe.notes.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        '"${recipe.notes}"',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontStyle: FontStyle.italic,
                                          color: Color(0xFF806F63),
                                        ),
                                      ),
                                    ],

                                    const SizedBox(height: 10),
                                    const Divider(height: 1, color: Color(0xFFE8DED4)),
                                    const SizedBox(height: 6),

                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _actionItem(
                                          icon: Icons.copy_rounded,
                                          label: 'Duplicate',
                                          color: const Color(0xFF5C4033),
                                          onTap: () => _duplicateRecipe(coffee, recipe),
                                        ),
                                        Container(
                                          height: 12,
                                          width: 1,
                                          margin: const EdgeInsets.symmetric(horizontal: 10),
                                          color: const Color(0xFFD5C9BD),
                                        ),
                                        _actionItem(
                                          icon: Icons.edit_outlined,
                                          label: 'Edit',
                                          color: const Color(0xFF5C4033),
                                          onTap: () async {
                                            final updated = await Navigator.push<bool>(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => LogBrewScreen(
                                                  existingCoffeeId: coffee.id,
                                                  initialCoffee: coffee.coffee,
                                                  initialRoaster: coffee.roaster,
                                                  initialOrigin: coffee.origin,
                                                  recipeToEdit: recipe,
                                                ),
                                              ),
                                            );
                                            if (updated == true) loadCoffees();
                                          },
                                        ),
                                        Container(
                                          height: 12,
                                          width: 1,
                                          margin: const EdgeInsets.symmetric(horizontal: 10),
                                          color: const Color(0xFFD5C9BD),
                                        ),
                                        _actionItem(
                                          icon: Icons.delete_outline,
                                          label: 'Delete',
                                          color: const Color(0xFF806F63),
                                          onTap: () => _deleteRecipe(coffee, recipe),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _actionItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactIconButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 17, color: color),
        ),
      ),
    );
  }

  Widget _specBadge(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: const Color(0xFF806F63)),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2D211B)),
        ),
      ],
    );
  }
}