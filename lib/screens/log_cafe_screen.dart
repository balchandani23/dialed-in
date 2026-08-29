import 'package:flutter/material.dart';
import '../models/cafe_model.dart';
import '../services/storage_service.dart';

class LogCafeScreen extends StatefulWidget {
  final CafeEntry? cafeToEdit;
  final bool startAsWishlist;

  const LogCafeScreen({
    super.key,
    this.cafeToEdit,
    this.startAsWishlist = false,
  });

  @override
  State<LogCafeScreen> createState() => _LogCafeScreenState();
}

class _LogCafeScreenState extends State<LogCafeScreen> {
  final nameCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  final roasterCtrl = TextEditingController();
  final mustTryCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  final itemNameCtrl = TextEditingController();
  final itemNotesCtrl = TextEditingController();
  String itemCategory = 'Drink';

  String currentStatus = 'visited';
  DateTime selectedDate = DateTime.now();
  double rating = 5.0; // Can be 0.0 for unrated
  String selectedVibe = 'Specialty Pour-Over Bar';
  bool wouldRevisit = true;
  List<CafeItem> items = [];

  final List<String> vibeOptions = [
    'Specialty Pour-Over Bar',
    'Work / Laptop Friendly',
    'Quiet & Cozy',
    'Minimalist Roastery',
    'Outdoor & Pet Friendly',
    'Bakery & Brunch',
  ];

  @override
  void initState() {
    super.initState();
    currentStatus = widget.startAsWishlist ? 'wishlist' : 'visited';

    final c = widget.cafeToEdit;
    if (c != null) {
      nameCtrl.text = c.name;
      cityCtrl.text = c.city;
      areaCtrl.text = c.area;
      roasterCtrl.text = c.roaster;
      mustTryCtrl.text = c.mustTry;
      notesCtrl.text = c.notes;
      currentStatus = c.status;
      selectedDate = c.date;
      rating = c.overallRating;
      if (!vibeOptions.contains(c.vibe) && c.vibe.isNotEmpty) {
        vibeOptions.add(c.vibe);
      }
      selectedVibe = c.vibe.isNotEmpty ? c.vibe : 'Specialty Pour-Over Bar';
      wouldRevisit = c.wouldRevisit;
      items = List.from(c.items);
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    cityCtrl.dispose();
    areaCtrl.dispose();
    roasterCtrl.dispose();
    mustTryCtrl.dispose();
    notesCtrl.dispose();
    itemNameCtrl.dispose();
    itemNotesCtrl.dispose();
    super.dispose();
  }

  void _showAddCustomVibeDialog() {
    final customVibeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Add Custom Ambience / Vibe',
          style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2D211B), fontSize: 16),
        ),
        content: TextField(
          controller: customVibeCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'e.g. Vinyl Listening Lounge, Greenhouse',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63)))),
          TextButton(
            onPressed: () {
              final newVibe = customVibeCtrl.text.trim();
              if (newVibe.isNotEmpty) {
                setState(() {
                  if (!vibeOptions.contains(newVibe)) {
                    vibeOptions.add(newVibe);
                  }
                  selectedVibe = newVibe;
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('ADD & SELECT', style: TextStyle(color: Color(0xFF5C4033), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _addItem() {
    final name = itemNameCtrl.text.trim();
    if (name.isNotEmpty) {
      setState(() {
        items.add(CafeItem(
          name: name,
          category: itemCategory,
          notes: itemNotesCtrl.text.trim(),
        ));
        itemNameCtrl.clear();
        itemNotesCtrl.clear();
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5C4033),
              onPrimary: Colors.white,
              surface: Color(0xFFF7F3EE),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _saveCafe() async {
    final name = nameCtrl.text.trim();
    final city = cityCtrl.text.trim();

    if (name.isEmpty || city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter cafe name and city'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final isWishlist = currentStatus == 'wishlist';

    final cafe = CafeEntry(
      id: widget.cafeToEdit?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      city: city,
      area: areaCtrl.text.trim(),
      status: currentStatus,
      date: selectedDate,
      overallRating: isWishlist ? 0.0 : rating,
      totalSpend: 0.0,
      roaster: isWishlist ? '' : roasterCtrl.text.trim(),
      vibe: isWishlist ? '' : selectedVibe,
      mustTry: mustTryCtrl.text.trim(),
      wouldRevisit: wouldRevisit,
      items: isWishlist ? const [] : items,
      notes: notesCtrl.text.trim(),
    );

    await StorageService.saveCafe(cafe);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  InputDecoration _inputDecor(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF5C4033), size: 19),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF5C4033), width: 1.5)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWishlist = currentStatus == 'wishlist';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D211B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isWishlist ? 'BOOKMARK CAFE' : 'LOG CAFE VISIT',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFF2D211B)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Switcher
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: const Color(0xFFE8DED4), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  _statusTab('Visited Passport', 'visited'),
                  _statusTab('Wishlist Spot', 'wishlist'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            TextField(controller: nameCtrl, textCapitalization: TextCapitalization.words, decoration: _inputDecor('Cafe Name', Icons.storefront_outlined, hint: 'e.g. Subko, Araku, Blue Tokai')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: cityCtrl, textCapitalization: TextCapitalization.words, decoration: _inputDecor('City', Icons.location_city_outlined, hint: 'e.g. Mumbai'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: areaCtrl, textCapitalization: TextCapitalization.words, decoration: _inputDecor('Area / Neighborhood', Icons.place_outlined, hint: 'e.g. Bandra'))),
              ],
            ),

            // Visited-Only Detailed Section
            if (!isWishlist) ...[
              const SizedBox(height: 12),
              TextField(controller: roasterCtrl, textCapitalization: TextCapitalization.words, decoration: _inputDecor('Roaster / Coffee Served', Icons.coffee_outlined, hint: 'e.g. In-house micro-lot')),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('AMBIENCE & VIBE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Color(0xFF806F63))),
                  InkWell(
                    onTap: _showAddCustomVibeDialog,
                    child: const Row(
                      children: [
                        Icon(Icons.add, size: 14, color: Color(0xFF5C4033)),
                        SizedBox(width: 3),
                        Text('Add Custom', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF5C4033))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5DDD3))),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedVibe,
                    isExpanded: true,
                    items: vibeOptions.map((v) => DropdownMenuItem(value: v, child: Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)))).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedVibe = val);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),
              const Text('VISIT DATE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Color(0xFF806F63))),
              const SizedBox(height: 8),
              InkWell(
                onTap: _selectDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5DDD3))),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF5C4033)),
                      const SizedBox(width: 8),
                      Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D211B))),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              const Text('ITEMS ORDERED (DRINKS & FOOD)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Color(0xFF806F63))),
              const SizedBox(height: 8),

              // Item entry box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5DDD3))),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: itemNameCtrl,
                            decoration: InputDecoration(
                              hintText: 'Item (e.g. Flat White / Croissant)',
                              hintStyle: const TextStyle(fontSize: 12),
                              isDense: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: itemCategory,
                          underline: const SizedBox(),
                          items: ['Drink', 'Food'].map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => itemCategory = v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: itemNotesCtrl,
                            decoration: InputDecoration(
                              hintText: 'Notes (e.g. Peach notes / Flaky butter)',
                              hintStyle: const TextStyle(fontSize: 12),
                              isDense: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _addItem,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5C4033), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    if (items.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: Color(0xFFE8DED4)),
                      const SizedBox(height: 6),
                      ...items.map((item) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(item.category == 'Food' ? Icons.bakery_dining_outlined : Icons.coffee_outlined, size: 18, color: const Color(0xFF5C4033)),
                            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            subtitle: item.notes.isNotEmpty ? Text(item.notes, style: const TextStyle(fontSize: 11)) : null,
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle_outline, size: 16, color: Colors.redAccent),
                              onPressed: () => setState(() => items.remove(item)),
                            ),
                          )),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('OVERALL RATING (SET 0 FOR UNRATED)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Color(0xFF806F63))),
                  if (rating > 0)
                    InkWell(
                      onTap: () => setState(() => rating = 0.0),
                      child: const Text('Clear Rating', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF806F63))),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5DDD3))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(5, (i) {
                        final starValue = (i + 1).toDouble();
                        return GestureDetector(
                          onTap: () => setState(() => rating = (rating == starValue) ? 0.0 : starValue),
                          child: Icon(
                            i < rating.round() ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: const Color(0xFF5C4033),
                            size: 30,
                          ),
                        );
                      }),
                    ),
                    Text(
                      rating == 0 ? 'Unrated' : '${rating.toStringAsFixed(1)} / 5.0',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: rating == 0 ? const Color(0xFF806F63) : const Color(0xFF5C4033),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
            TextField(controller: mustTryCtrl, decoration: _inputDecor(isWishlist ? 'Saved For / Must-Try Item' : 'Must-Try Recommendation', Icons.recommend_outlined, hint: 'e.g. Geisha Pour-over & Cruffin')),
            const SizedBox(height: 12),
            TextField(controller: notesCtrl, maxLines: 3, decoration: _inputDecor(isWishlist ? 'Notes & Recommendation Source' : 'Notes & Impressions', Icons.edit_note_outlined, hint: isWishlist ? 'e.g. Recommended by Alex on Instagram' : 'Atmosphere, seating, wifi, parking notes...')),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _saveCafe,
                icon: const Icon(Icons.check),
                label: Text(
                  isWishlist ? 'SAVE TO WISHLIST' : 'STAMP TO PASSPORT',
                  style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A3428),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusTab(String label, String value) {
    final isSelected = currentStatus == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => currentStatus = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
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