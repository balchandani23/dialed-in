import 'dart:async';
import 'package:flutter/material.dart';
import '../models/bean_model.dart';
import '../models/brew_model.dart';
import '../services/storage_service.dart';
import '../widgets/radar_chart.dart';

class LogBrewScreen extends StatefulWidget {
  final String? existingCoffeeId;
  final String? initialCoffee;
  final String? initialRoaster;
  final String? initialOrigin;
  final BrewRecipe? recipeToEdit;

  const LogBrewScreen({
    super.key,
    this.existingCoffeeId,
    this.initialCoffee,
    this.initialRoaster,
    this.initialOrigin,
    this.recipeToEdit,
  });

  @override
  State<LogBrewScreen> createState() => _LogBrewScreenState();
}

class _LogBrewScreenState extends State<LogBrewScreen> {
  final coffeeController = TextEditingController();
  final roasterController = TextEditingController();
  final originController = TextEditingController();
  final customMethodController = TextEditingController();
  final doseController = TextEditingController();
  final waterController = TextEditingController();
  final tempController = TextEditingController();
  final grindController = TextEditingController();
  final timeController = TextEditingController();
  final notesController = TextEditingController();

  String selectedMethod = 'V60';
  double rating = 0.0;
  DateTime selectedDate = DateTime.now();

  double _acidity = 3.0;
  double _sweetness = 3.0;
  double _body = 3.0;
  double _clarity = 3.0;
  double _aftertaste = 3.0;

  final List<String> _flavorTags = [
    'Floral', 'Jasmine', 'Citrus', 'Berry', 'Stone Fruit',
    'Dark Chocolate', 'Caramel', 'Nutty', 'Spicy', 'Fermented'
  ];
  final List<String> _selectedTags = [];

  // Quick SCA Taste Notes Palette
  final List<String> _quickNotesPalette = [
    'Bright acidity', 'Clean finish', 'Juicy mouthfeel',
    'Syrupy body', 'Sweet aftertaste', 'Tea-like clarity'
  ];

  Timer? _stopwatchTimer;
  int _seconds = 0;
  bool _isTimerRunning = false;

  final List<String> brewMethods = [
    'V60', 'AeroPress', 'AeroPress (Inverted)', 'French Press', 'Espresso',
    'Chemex', 'Moka Pot', 'Cold Brew', 'Kalita Wave', 'Origami', 'Other',
  ];

  @override
  void initState() {
    super.initState();
    coffeeController.text = widget.initialCoffee ?? '';
    roasterController.text = widget.initialRoaster ?? '';
    originController.text = widget.initialOrigin ?? '';

    final r = widget.recipeToEdit;
    if (r != null) {
      selectedMethod = r.method;
      if (!brewMethods.contains(r.method)) {
        brewMethods.insert(brewMethods.length - 1, r.method);
      }
      doseController.text = r.dose;
      waterController.text = r.water;
      tempController.text = r.temperature;
      grindController.text = r.grind;
      timeController.text = r.time;
      notesController.text = r.notes;
      rating = r.rating;
      selectedDate = r.lastBrewed;

      _acidity = r.tasteProfile.acidity;
      _sweetness = r.tasteProfile.sweetness;
      _body = r.tasteProfile.body;
      _clarity = r.tasteProfile.clarity;
      _aftertaste = r.tasteProfile.aftertaste;

      for (var t in r.flavorTags) {
        if (!_flavorTags.contains(t)) _flavorTags.add(t);
      }
      _selectedTags.addAll(r.flavorTags);
    }
  }

  @override
  void dispose() {
    _stopwatchTimer?.cancel();
    coffeeController.dispose();
    roasterController.dispose();
    originController.dispose();
    customMethodController.dispose();
    doseController.dispose();
    waterController.dispose();
    tempController.dispose();
    grindController.dispose();
    timeController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void _toggleStopwatch() {
    if (_isTimerRunning) {
      _stopwatchTimer?.cancel();
    } else {
      _stopwatchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _seconds++);
      });
    }
    setState(() => _isTimerRunning = !_isTimerRunning);
  }

  void _resetStopwatch() {
    _stopwatchTimer?.cancel();
    setState(() {
      _seconds = 0;
      _isTimerRunning = false;
    });
  }

  void _applyTimeToField() {
    final min = (_seconds ~/ 60).toString().padLeft(2, '0');
    final sec = (_seconds % 60).toString().padLeft(2, '0');
    setState(() => timeController.text = '$min:$sec');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Applied $min:$sec to Brew Time!'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showAddCustomMethodDialog() {
    final methodCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        title: const Text('Add Custom Method', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D211B))),
        content: TextField(
          controller: methodCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g., Origami Dripper, Switch, Flair 58'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63)))),
          TextButton(
            onPressed: () {
              final newMethod = methodCtrl.text.trim();
              if (newMethod.isNotEmpty) {
                setState(() {
                  if (!brewMethods.contains(newMethod)) {
                    brewMethods.insert(brewMethods.length - 1, newMethod);
                  }
                  selectedMethod = newMethod;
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

  void _showAddCustomTagDialog() {
    final tagCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        title: const Text('Add Custom Flavor Tag', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D211B))),
        content: TextField(
          controller: tagCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g., Bergamot, Papaya, Hazelnut'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63)))),
          TextButton(
            onPressed: () {
              final newTag = tagCtrl.text.trim();
              if (newTag.isNotEmpty) {
                setState(() {
                  if (!_flavorTags.contains(newTag)) _flavorTags.add(newTag);
                  if (!_selectedTags.contains(newTag)) _selectedTags.add(newTag);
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

  Future<void> _saveBrew() async {
    final coffeeName = coffeeController.text.trim();
    if (coffeeName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a coffee name'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final combinedNotes = [
      if (_selectedTags.isNotEmpty) _selectedTags.join(', '),
      if (notesController.text.trim().isNotEmpty) notesController.text.trim()
    ].join(' • ');

    final existingBeans = await StorageService.getBeans();
    final beanExists = existingBeans.any((b) => b.name.trim().toLowerCase() == coffeeName.toLowerCase());

    if (!beanExists) {
      final newBean = CoffeeBean(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: coffeeName,
        roaster: roasterController.text.trim().isEmpty ? 'Specialty Roaster' : roasterController.text.trim(),
        origin: originController.text.trim().isEmpty ? 'Single Origin' : originController.text.trim(),
        process: 'Washed',
        roastLevel: 'Light',
        roastDate: selectedDate,
        status: 'Open',
        notes: combinedNotes,
        price: 0.0,
        weightGrams: 250.0,
      );
      await StorageService.saveBean(newBean);
    }

    final recipe = BrewRecipe(
      id: widget.recipeToEdit?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      method: selectedMethod,
      dose: doseController.text.trim(),
      water: waterController.text.trim(),
      temperature: tempController.text.trim(),
      grind: grindController.text.trim(),
      time: timeController.text.trim(),
      rating: rating,
      notes: notesController.text.trim(),
      flavorTags: _selectedTags,
      tasteProfile: TasteProfile(
        acidity: _acidity,
        sweetness: _sweetness,
        body: _body,
        clarity: _clarity,
        aftertaste: _aftertaste,
      ),
      lastBrewed: selectedDate,
      isFavorite: widget.recipeToEdit?.isFavorite ?? false,
    );

    await StorageService.saveOrUpdateRecipe(
      existingCoffeeId: widget.existingCoffeeId,
      coffeeName: coffeeName,
      roaster: roasterController.text.trim(),
      origin: originController.text.trim(),
      recipe: recipe,
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF806F63), fontSize: 14),
      prefixIcon: Icon(icon, color: const Color(0xFF5C4033), size: 20),
      filled: true,
      fillColor: const Color(0xFFF7F3EE),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF5C4033), width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timerMin = (_seconds ~/ 60).toString().padLeft(2, '0');
    final timerSec = (_seconds % 60).toString().padLeft(2, '0');
    final currentTaste = TasteProfile(
      acidity: _acidity,
      sweetness: _sweetness,
      body: _body,
      clarity: _clarity,
      aftertaste: _aftertaste,
    );
    final int roundedRating = rating.round();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF7EE),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D211B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.recipeToEdit != null ? 'EDIT RECIPE' : 'LOG A BREW',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFF2D211B)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Record your brew.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF2D211B))),
            const SizedBox(height: 4),
            const Text('Dial-in extraction parameters & sensory profile map.', style: TextStyle(fontSize: 14, color: Color(0xFF806F63))),
            const SizedBox(height: 20),

            // LIVE STOPWATCH
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: const Color(0xFFE8DED4), borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Text('$timerMin:$timerSec', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2D211B))),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFF5C4033), padding: const EdgeInsets.all(8), minimumSize: const Size(36, 36)),
                    onPressed: _toggleStopwatch,
                    icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 20),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _resetStopwatch,
                    icon: const Icon(Icons.refresh, color: Color(0xFF5C4033), size: 22),
                  ),
                  const Spacer(),
                  Material(
                    color: _seconds > 0 ? const Color(0xFF5C4033) : const Color(0xFFD5C9BD),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: _seconds > 0 ? _applyTimeToField : null,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_downward, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text('Use Time', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            TextField(controller: coffeeController, decoration: _inputDecoration('Coffee Name', Icons.coffee_outlined)),
            const SizedBox(height: 12),
            TextField(controller: roasterController, decoration: _inputDecoration('Roaster', Icons.storefront_outlined)),
            const SizedBox(height: 12),
            TextField(controller: originController, decoration: _inputDecoration('Origin / Region', Icons.public_outlined)),

            const SizedBox(height: 24),

            const Text('BREW DATE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF806F63))),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(color: const Color(0xFFF7F3EE), borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, color: Color(0xFF5C4033), size: 20),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF2D211B)),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFF806F63)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('BREW METHOD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF806F63))),
                InkWell(
                  onTap: _showAddCustomMethodDialog,
                  child: const Row(
                    children: [
                      Icon(Icons.add, size: 14, color: Color(0xFF5C4033)),
                      SizedBox(width: 4),
                      Text('Add Custom Method', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF5C4033))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: const Color(0xFFF7F3EE), borderRadius: BorderRadius.circular(16)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedMethod,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF5C4033)),
                  items: brewMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedMethod = val);
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text('RECIPE PARAMETERS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF806F63))),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: doseController, keyboardType: TextInputType.number, decoration: _inputDecoration('Dose (g)', Icons.scale_outlined))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: waterController, keyboardType: TextInputType.number, decoration: _inputDecoration('Water (g)', Icons.water_drop_outlined))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: tempController, keyboardType: TextInputType.number, decoration: _inputDecoration('Temp (°C)', Icons.thermostat_outlined))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: grindController, decoration: _inputDecoration('Grind size', Icons.tune))),
              ],
            ),
            const SizedBox(height: 12),
            TextField(controller: timeController, decoration: _inputDecoration('Brew time (e.g. 02:45)', Icons.timer_outlined)),

            const SizedBox(height: 28),

            const Text('SENSORY TASTE MAP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF806F63))),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
              child: Column(
                children: [
                  Center(child: RadarTasteChart(profile: currentTaste, size: 210)),
                  const SizedBox(height: 16),
                  _tasteSlider('Acidity', _acidity, (v) => setState(() => _acidity = v)),
                  _tasteSlider('Sweetness', _sweetness, (v) => setState(() => _sweetness = v)),
                  _tasteSlider('Body', _body, (v) => setState(() => _body = v)),
                  _tasteSlider('Clarity', _clarity, (v) => setState(() => _clarity = v)),
                  _tasteSlider('Aftertaste', _aftertaste, (v) => setState(() => _aftertaste = v)),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('FLAVOR PROFILE TAGS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF806F63))),
                InkWell(
                  onTap: _showAddCustomTagDialog,
                  child: const Row(
                    children: [
                      Icon(Icons.add, size: 14, color: Color(0xFF5C4033)),
                      SizedBox(width: 4),
                      Text('Add Custom Tag', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF5C4033))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _flavorTags.map((tag) {
                final isSelected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag),
                  selected: isSelected,
                  selectedColor: const Color(0xFFE8DED4),
                  backgroundColor: const Color(0xFFF7F3EE),
                  checkmarkColor: const Color(0xFF5C4033),
                  labelStyle: TextStyle(
                    color: isSelected ? const Color(0xFF5C4033) : const Color(0xFF806F63),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide.none),
                  onSelected: (val) {
                    setState(() {
                      val ? _selectedTags.add(tag) : _selectedTags.remove(tag);
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            const Text('OVERALL RATING', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF806F63))),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < roundedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                            size: 34,
                            color: const Color(0xFF5C4033),
                          );
                        }),
                      ),
                      Text(
                        rating == 0.0 ? 'Not rated' : '${rating.toStringAsFixed(1)} / 5',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                      ),
                    ],
                  ),
                  Slider(
                    value: rating,
                    min: 0.0,
                    max: 5.0,
                    divisions: 50,
                    activeColor: const Color(0xFF5C4033),
                    inactiveColor: const Color(0xFFF7F3EE),
                    onChanged: (v) => setState(() => rating = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            TextField(controller: notesController, maxLines: 3, decoration: _inputDecoration('Tasting notes & remarks...', Icons.edit_note_outlined)),

            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _quickNotesPalette.map((notePhrase) {
                return ActionChip(
                  label: Text(notePhrase),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0xFFE5DDD3)),
                  ),
                  labelStyle: const TextStyle(fontSize: 11, color: Color(0xFF5C4033), fontWeight: FontWeight.w600),
                  onPressed: () {
                    final current = notesController.text.trim();
                    setState(() {
                      notesController.text = current.isEmpty ? notePhrase : '$current • $notePhrase';
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _saveBrew,
                icon: const Icon(Icons.check),
                label: const Text('SAVE RECIPE TO COFFEE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5C4033),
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

  Widget _tasteSlider(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF806F63))),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 1.0,
            max: 5.0,
            divisions: 8,
            activeColor: const Color(0xFF5C4033),
            inactiveColor: const Color(0xFFF7F3EE),
            onChanged: onChanged,
          ),
        ),
        Text(value.toStringAsFixed(1), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2D211B))),
      ],
    );
  }
}