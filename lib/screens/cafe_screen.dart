import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/cafe_model.dart';
import '../services/storage_service.dart';
import '../widgets/cafe_share_sheet.dart';
import 'log_cafe_screen.dart';

class CafeScreen extends StatefulWidget {
  const CafeScreen({super.key});

  @override
  State<CafeScreen> createState() => _CafeScreenState();
}

class _CafeScreenState extends State<CafeScreen> {
  List<CafeEntry> _cafes = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0 = Visited, 1 = Wishlist

  // Separate city filters for each tab
  String _selectedVisitedCity = 'All';
  String _selectedWishlistCity = 'All';

  @override
  void initState() {
    super.initState();
    _loadCafes();
  }

  Future<void> _loadCafes() async {
    final list = await StorageService.getCafes();
    if (!mounted) return;
    setState(() {
      _cafes = list;
      _isLoading = false;
    });
  }

  Future<void> _deleteCafe(CafeEntry cafe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Cafe?', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2D211B))),
        content: Text('Remove "${cafe.name}" from your records?', style: const TextStyle(color: Color(0xFF806F63))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63)))),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('DELETE', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.deleteCafe(cafe.id);
      _loadCafes();
    }
  }

  void _openShareCard(CafeEntry cafe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CafeShareSheet(cafe: cafe),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visitedList = _cafes.where((c) => c.status == 'visited').toList();
    final wishlistList = _cafes.where((c) => c.status == 'wishlist').toList();

    final activeList = _selectedTab == 0 ? visitedList : wishlistList;
    final activeSelectedCity = _selectedTab == 0 ? _selectedVisitedCity : _selectedWishlistCity;

    final cities = {'All', ...activeList.map((c) => c.city).where((c) => c.isNotEmpty)};
    final filteredList = activeSelectedCity == 'All'
        ? activeList
        : activeList.where((c) => c.city.toLowerCase() == activeSelectedCity.toLowerCase()).toList();

    final visitedCitiesCount = visitedList.map((c) => c.city.trim().toLowerCase()).toSet().length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        title: const Text(
          'CAFE PASSPORT',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
            color: Color(0xFF2D211B),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF5C4033), size: 26),
            tooltip: 'Log Cafe',
            onPressed: () async {
              final added = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => LogCafeScreen(startAsWishlist: _selectedTab == 1)),
              );
              if (added == true) _loadCafes();
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C4033)))
          : Column(
              children: [
                // Top Metrics Banner
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8DED4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _summaryTag('PASSPORT STAMPS', '${visitedList.length} visited'),
                        Container(width: 1, height: 30, color: const Color(0xFFD5C9BD)),
                        _summaryTag('CITIES EXPLORED', '$visitedCitiesCount cities'),
                        Container(width: 1, height: 30, color: const Color(0xFFD5C9BD)),
                        _summaryTag('WISHLIST', '${wishlistList.length} spots'),
                      ],
                    ),
                  ),
                ),

                // Visited / Wishlist Segment Tabs
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8DED4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        _tabButton('Visited Stamps (${visitedList.length})', 0),
                        _tabButton('Wishlist (${wishlistList.length})', 1),
                      ],
                    ),
                  ),
                ),

                // Independent City Filter Chips
                if (cities.length > 2) ...[
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: cities.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final city = cities.elementAt(i);
                        final isSelected = activeSelectedCity == city;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (_selectedTab == 0) {
                                _selectedVisitedCity = city;
                              } else {
                                _selectedWishlistCity = city;
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF5C4033) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isSelected ? const Color(0xFF5C4033) : const Color(0xFFE5DDD3)),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              city,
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
                  const SizedBox(height: 8),
                ],

                // Cafes List
                Expanded(
                  child: filteredList.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _selectedTab == 0 ? Icons.approval_outlined : Icons.bookmark_border_outlined,
                                size: 48,
                                color: const Color(0xFF806F63).withOpacity(0.4),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _selectedTab == 0 ? 'No passport stamps yet.' : 'No wishlist cafes saved yet.',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D211B)),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedTab == 0 ? 'Tap + above to stamp your first cafe visit.' : 'Save specialty spots you plan to explore.',
                                style: const TextStyle(color: Color(0xFF806F63), fontSize: 13),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
                          itemCount: filteredList.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 16),
                          itemBuilder: (context, i) {
                            final c = filteredList[i];
                            final isWishlist = c.status == 'wishlist';
                            final hasRating = !isWishlist && c.overallRating > 0.0;
                            final dateFormatted = '${c.date.day.toString().padLeft(2, '0')}/${c.date.month.toString().padLeft(2, '0')}/${c.date.year}';

                            return ClipPath(
                              clipper: const StampBorderClipper(holeRadius: 5.5),
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Top Header Badge
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF7F3EE),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: const Color(0xFFE8DED4)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                isWishlist ? Icons.bookmark_outline : Icons.verified_outlined,
                                                size: 13,
                                                color: isWishlist ? const Color(0xFF806F63) : const Color(0xFF5C4033),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                isWishlist ? 'WISHLIST SPOT' : 'PASSPORT STAMP',
                                                style: TextStyle(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: 1.0,
                                                  color: isWishlist ? const Color(0xFF806F63) : const Color(0xFF5C4033),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Spacer(),
                                        if (!isWishlist)
                                          Text(
                                            dateFormatted,
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF806F63)),
                                          ),
                                      ],
                                    ),

                                    const SizedBox(height: 10),

                                    // Cafe Name & City Header
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                c.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 19,
                                                  color: Color(0xFF2D211B),
                                                  height: 1.2,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${c.city}${c.area.isNotEmpty ? " • ${c.area}" : ""}',
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF4F7CAC),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (!isWishlist) ...[
                                          IconButton(
                                            icon: const Icon(Icons.ios_share_outlined, size: 18, color: Color(0xFF5C4033)),
                                            tooltip: 'Share Stamp Card',
                                            onPressed: () => _openShareCard(c),
                                          ),
                                        ],
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF5C4033)),
                                          tooltip: 'Edit',
                                          onPressed: () async {
                                            final updated = await Navigator.push<bool>(
                                              context,
                                              MaterialPageRoute(builder: (_) => LogCafeScreen(cafeToEdit: c)),
                                            );
                                            if (updated == true) _loadCafes();
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFF806F63)),
                                          tooltip: 'Delete',
                                          onPressed: () => _deleteCafe(c),
                                        ),
                                      ],
                                    ),

                                    // Metadata Chips (Only for Visited Stamps)
                                    if (!isWishlist) ...[
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          if (hasRating)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF7F3EE),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: const Color(0xFFE8DED4)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.star_rounded, size: 15, color: Color(0xFFD4A373)),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    c.overallRating.toStringAsFixed(1),
                                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF2D211B)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          if (c.vibe.isNotEmpty)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF7F3EE),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: const Color(0xFFE8DED4)),
                                              ),
                                              child: Text(
                                                c.vibe,
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF806F63)),
                                              ),
                                            ),
                                          if (c.roaster.isNotEmpty)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF7F3EE),
                                                borderRadius: BorderRadius.circular(8),
                                                border: Border.all(color: const Color(0xFFE8DED4)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.coffee_outlined, size: 12, color: Color(0xFF5C4033)),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    c.roaster,
                                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],

                                    if (c.items.isNotEmpty && !isWishlist) ...[
                                      const SizedBox(height: 12),
                                      const Divider(height: 1, color: Color(0xFFE8DED4)),
                                      const SizedBox(height: 8),
                                      const Text('ITEMS TRIED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.0, color: Color(0xFF806F63))),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: c.items.map((item) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF7F3EE),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: const Color(0xFFE8DED4)),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(item.category == 'Food' ? Icons.bakery_dining_outlined : Icons.coffee_outlined, size: 13, color: const Color(0xFF5C4033)),
                                                const SizedBox(width: 4),
                                                Text(item.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2D211B))),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],

                                    if (c.mustTry.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE8DED4).withOpacity(0.5),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isWishlist ? 'Saved For: ${c.mustTry}' : 'Must-Try: ${c.mustTry}',
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                                        ),
                                      ),
                                    ],

                                    if (c.notes.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        '"${c.notes}"',
                                        style: const TextStyle(fontSize: 12, color: Color(0xFF806F63), fontStyle: FontStyle.italic, height: 1.3),
                                      ),
                                    ],

                                    if (isWishlist) ...[
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final updated = await Navigator.push<bool>(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => LogCafeScreen(
                                                  cafeToEdit: c.copyWith(status: 'visited', date: DateTime.now()),
                                                ),
                                              ),
                                            );
                                            if (updated == true) _loadCafes();
                                          },
                                          icon: const Icon(Icons.check_circle_outline, size: 16),
                                          label: const Text('Stamp into Passport', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: const Color(0xFF5C4033),
                                            side: const BorderSide(color: Color(0xFFE8DED4)),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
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

  Widget _summaryTag(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF2D211B))),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: Color(0xFF806F63))),
      ],
    );
  }

  Widget _tabButton(String title, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 2))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isSelected ? const Color(0xFF2D211B) : const Color(0xFF806F63),
            ),
          ),
        ),
      ),
    );
  }
}

class StampBorderClipper extends CustomClipper<Path> {
  final double holeRadius;

  const StampBorderClipper({this.holeRadius = 5.0});

  @override
  Path getClip(Size size) {
    final path = Path();
    final diameter = holeRadius * 2;
    final spacing = diameter + 8.0;

    path.moveTo(0, 0);
    int hHoles = (size.width / spacing).floor();
    double hOffset = (size.width - (hHoles * spacing)) / 2;

    for (int i = 0; i < hHoles; i++) {
      final cx = hOffset + (i * spacing) + (spacing / 2);
      path.lineTo(cx - holeRadius, 0);
      path.arcToPoint(
        Offset(cx + holeRadius, 0),
        radius: Radius.circular(holeRadius),
        clockwise: false,
      );
    }
    path.lineTo(size.width, 0);

    int vHoles = (size.height / spacing).floor();
    double vOffset = (size.height - (vHoles * spacing)) / 2;

    for (int i = 0; i < vHoles; i++) {
      final cy = vOffset + (i * spacing) + (spacing / 2);
      path.lineTo(size.width, cy - holeRadius);
      path.arcToPoint(
        Offset(size.width, cy + holeRadius),
        radius: Radius.circular(holeRadius),
        clockwise: false,
      );
    }
    path.lineTo(size.width, size.height);

    for (int i = hHoles - 1; i >= 0; i--) {
      final cx = hOffset + (i * spacing) + (spacing / 2);
      path.lineTo(cx + holeRadius, size.height);
      path.arcToPoint(
        Offset(cx - holeRadius, size.height),
        radius: Radius.circular(holeRadius),
        clockwise: false,
      );
    }
    path.lineTo(0, size.height);

    for (int i = vHoles - 1; i >= 0; i--) {
      final cy = vOffset + (i * spacing) + (spacing / 2);
      path.lineTo(0, cy + holeRadius);
      path.arcToPoint(
        Offset(0, cy - holeRadius),
        radius: Radius.circular(holeRadius),
        clockwise: false,
      );
    }
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}