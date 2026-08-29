import 'package:flutter/material.dart';
import '../models/brew_model.dart';
import '../services/storage_service.dart';
import '../widgets/recipe_share_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<CoffeeEntry> _allCoffees = [];
  List<CoffeeEntry> _filteredCoffees = [];
  bool _isLoading = true;
  String _selectedMethodFilter = 'All';

  final List<String> _methodFilters = [
    'All', 'V60', 'AeroPress', 'Espresso', 'French Press', 'Chemex', 'Top Rated (4.5★+)'
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_filterCoffees);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final coffees = await StorageService.getCoffees();
    if (!mounted) return;
    setState(() {
      _allCoffees = coffees;
      _filteredCoffees = coffees;
      _isLoading = false;
    });
  }

  void _filterCoffees() {
    final query = _searchController.text.trim().toLowerCase();

    setState(() {
      _filteredCoffees = _allCoffees.where((c) {
        final matchesQuery = query.isEmpty ||
            c.coffee.toLowerCase().contains(query) ||
            c.roaster.toLowerCase().contains(query) ||
            c.origin.toLowerCase().contains(query) ||
            c.recipes.any((r) =>
                r.method.toLowerCase().contains(query) ||
                r.notes.toLowerCase().contains(query) ||
                r.flavorTags.any((t) => t.toLowerCase().contains(query)));

        if (!matchesQuery) return false;

        if (_selectedMethodFilter == 'All') return true;
        if (_selectedMethodFilter == 'Top Rated (4.5★+)') {
          return c.recipes.any((r) => r.rating >= 4.5);
        }
        return c.recipes.any((r) => r.method.toLowerCase() == _selectedMethodFilter.toLowerCase());
      }).toList();
    });
  }

  void _openShareSheetForCoffee(CoffeeEntry coffee) {
    if (coffee.recipes.isEmpty) return;

    if (coffee.recipes.length == 1) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => RecipeShareSheet(
          coffee: coffee,
          recipe: coffee.recipes.first,
        ),
      );
    } else {
      // If multiple extraction recipes exist for this coffee, let the user pick which method to share
      showModalBottomSheet(
        context: context,
        backgroundColor: const Color(0xFFF7F3EE),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) => Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SHARE ${coffee.coffee.toUpperCase()}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: Color(0xFF2D211B),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Select which recipe card to share:',
                style: TextStyle(fontSize: 12, color: Color(0xFF806F63)),
              ),
              const SizedBox(height: 16),
              ...coffee.recipes.map((r) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE5DDD3)),
                    ),
                    child: ListTile(
                      title: Text(
                        r.method,
                        style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2D211B)),
                      ),
                      subtitle: Text(
                        '${r.dose}g : ${r.water}g  •  ${r.lastBrewed.day}/${r.lastBrewed.month}/${r.lastBrewed.year}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF806F63)),
                      ),
                      trailing: const Icon(Icons.ios_share_outlined, size: 18, color: Color(0xFF5C4033)),
                      onTap: () {
                        Navigator.pop(ctx);
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => RecipeShareSheet(
                            coffee: coffee,
                            recipe: r,
                          ),
                        );
                      },
                    ),
                  )),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        title: const Text(
          'SEARCH EXTRACTIONS',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFF2D211B)),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C4033)))
          : Column(
              children: [
                // Search Input
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search beans, roasters, notes & origins...',
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF806F63)),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF5C4033), size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18, color: Color(0xFF806F63)),
                              onPressed: () {
                                _searchController.clear();
                                _filterCoffees();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE5DDD3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE5DDD3)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFF5C4033), width: 1.5),
                      ),
                    ),
                  ),
                ),

                // Method & Rating Filter Chips
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _methodFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final filter = _methodFilters[i];
                      final isSelected = _selectedMethodFilter == filter;

                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedMethodFilter = filter);
                          _filterCoffees();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF5C4033) : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF5C4033) : const Color(0xFFE5DDD3),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            filter,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? Colors.white : const Color(0xFF806F63),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Search Results
                Expanded(
                  child: _filteredCoffees.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off_outlined, size: 48, color: const Color(0xFF806F63).withOpacity(0.4)),
                              const SizedBox(height: 12),
                              const Text('No matching coffees or recipes found.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D211B))),
                              const SizedBox(height: 4),
                              const Text('Try adjusting your search query or filter chip.', style: TextStyle(color: Color(0xFF806F63), fontSize: 13)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
                          itemCount: _filteredCoffees.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            final c = _filteredCoffees[i];
                            final methods = c.recipes.map((r) => r.method).toSet().join(', ');

                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () => _openShareSheetForCoffee(c),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFFE5DDD3)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.02),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              c.coffee,
                                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2D211B)),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(color: const Color(0xFFF7F3EE), borderRadius: BorderRadius.circular(8)),
                                                child: Text(
                                                  '${c.recipes.length} ${c.recipes.length == 1 ? "recipe" : "recipes"}',
                                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Icon(Icons.ios_share_outlined, size: 16, color: Color(0xFF5C4033)),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${c.roaster} • ${c.origin}',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4F7CAC)),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(Icons.coffee_maker_outlined, size: 14, color: Color(0xFF806F63)),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              'Methods: $methods',
                                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF806F63)),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}