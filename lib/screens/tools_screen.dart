import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/brew_model.dart';
import '../services/storage_service.dart';
import '../widgets/recipe_share_sheet.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  int _activeTab = 0; // 0 = Recipes, 1 = Chrono, 2 = Barista Tools

  List<LabRecipe> _customRecipes = [];
  bool _isLoading = true;

  Timer? _timer;
  int _timerMilliseconds = 0;
  bool _isTimerActive = false;

  int _targetSeconds = 180;
  String _targetLabel = 'V60';

  final List<Map<String, dynamic>> _dialPresets = [
    {'name': 'Espresso', 'sec': 30, 'display': '0:30'},
    {'name': 'AeroPress', 'sec': 120, 'display': '2:00'},
    {'name': 'V60', 'sec': 180, 'display': '3:00'},
    {'name': 'Chemex', 'sec': 240, 'display': '4:00'},
    {'name': 'French Press', 'sec': 300, 'display': '5:00'},
    {'name': 'Cold Drip', 'sec': 480, 'display': '8:00'},
  ];

  @override
  void initState() {
    super.initState();
    _loadCustomRecipes();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadCustomRecipes() async {
    final custom = await StorageService.getCustomLabRecipes();
    if (!mounted) return;
    setState(() {
      _customRecipes = custom.reversed.toList();
      _isLoading = false;
    });
  }

  void _openLabShareSheet(LabRecipe recipe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecipeShareSheet(labRecipe: recipe),
    );
  }

  // 1. GRINDER CALIBRATION MODAL
  void _showGrinderConverterModal() {
    String selectedGrinder = 'Comandante C40';
    final settingCtrl = TextEditingController(text: '22');

    final Map<String, Map<String, dynamic>> grinderData = {
      'Comandante C40': {'fine': [10, 15], 'medFine': [15, 20], 'med': [20, 25], 'coarse': [25, 35], 'micronPerClick': 30},
      'Timemore C2/C3': {'fine': [10, 13], 'medFine': [14, 18], 'med': [18, 22], 'coarse': [23, 28], 'micronPerClick': 38},
      'Fellow Ode Gen 2': {'fine': [1, 3], 'medFine': [3, 5], 'med': [5, 7], 'coarse': [7, 9], 'micronPerClick': 75},
      'Baratza Encore': {'fine': [8, 12], 'medFine': [13, 17], 'med': [18, 22], 'coarse': [23, 30], 'micronPerClick': 40},
      '1Zpresso K-Ultra': {'fine': [3, 4.5], 'medFine': [4.5, 6.5], 'med': [6.5, 8], 'coarse': [8, 9.5], 'micronPerClick': 20},
      'Kingrinder K6': {'fine': [30, 60], 'medFine': [60, 90], 'med': [90, 110], 'coarse': [110, 140], 'micronPerClick': 16},
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F3EE),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final settingVal = double.tryParse(settingCtrl.text.trim()) ?? 0.0;
          final gInfo = grinderData[selectedGrinder]!;
          final micronPerClick = (gInfo['micronPerClick'] as int).toDouble();
          final estimatedMicrons = (settingVal * micronPerClick).round();

          String classification = 'Medium';
          String brewRecs = 'AeroPress, Kalita Wave, Clever Dripper';

          final fine = gInfo['fine'] as List;
          final medFine = gInfo['medFine'] as List;
          final med = gInfo['med'] as List;

          if (settingVal <= fine[1]) {
            classification = 'Fine / Espresso';
            brewRecs = 'Espresso, Moka Pot, Turkish';
          } else if (settingVal <= medFine[1]) {
            classification = 'Medium-Fine / Pour Over';
            brewRecs = 'V60, Kalita Wave, Origami, AeroPress';
          } else if (settingVal <= med[1]) {
            classification = 'Medium / Filter';
            brewRecs = 'Chemex, AeroPress, Batch Brew';
          } else {
            classification = 'Coarse / Immersion';
            brewRecs = 'French Press, Cold Brew, Cupping';
          }

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
            padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.tune, color: Color(0xFF5C4033), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'GRINDER CALIBRATION',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Color(0xFF2D211B)),
                          ),
                        ],
                      ),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const Text('Convert grinder click settings to universal particle size (µm)', style: TextStyle(fontSize: 12, color: Color(0xFF806F63))),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    value: selectedGrinder,
                    decoration: InputDecoration(
                      labelText: 'Grinder Model',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                    ),
                    items: grinderData.keys.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedGrinder = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: settingCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setModalState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Setting / Clicks Number',
                      suffixText: 'clicks / dial',
                      prefixIcon: const Icon(Icons.settings_suggest_outlined, color: Color(0xFF5C4033), size: 18),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5DDD3))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Classification:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF806F63))),
                            Text(classification, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF5C4033))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Est. Particle Size:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF806F63))),
                            Text('~$estimatedMicrons µm', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF2D211B))),
                          ],
                        ),
                        const Divider(height: 20, color: Color(0xFFE8DED4)),
                        const Text('RECOMMENDED METHODS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: Color(0xFF806F63))),
                        const SizedBox(height: 4),
                        Text(brewRecs, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2D211B))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 2. WATER DILUTION MODAL
  void _showDilutionCalculatorModal() {
    final yieldCtrl = TextEditingController(text: '36');
    double dilutionRatio = 5.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F3EE),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final baseYield = double.tryParse(yieldCtrl.text.trim()) ?? 0.0;
          final bypassWater = baseYield * dilutionRatio;
          final totalBeverage = baseYield + bypassWater;

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
            padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.water_drop_outlined, color: Color(0xFF5C4033), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'BYPASS & DILUTION',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Color(0xFF2D211B)),
                          ),
                        ],
                      ),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const Text('Calculate exact hot water bypass for Americanos, Long Blacks & Cold Brew', style: TextStyle(fontSize: 12, color: Color(0xFF806F63))),
                  const SizedBox(height: 18),
                  TextField(
                    controller: yieldCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setModalState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Base Espresso / Concentrate Yield',
                      suffixText: 'g',
                      prefixIcon: const Icon(Icons.coffee_rounded, color: Color(0xFF5C4033), size: 18),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('DILUTION RATIO', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: Color(0xFF806F63))),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ratioButton('1:1 (Cold Brew)', 1.0, dilutionRatio, (r) => setModalState(() => dilutionRatio = r)),
                      _ratioButton('1:4 (Strong)', 4.0, dilutionRatio, (r) => setModalState(() => dilutionRatio = r)),
                      _ratioButton('1:5 (Classic)', 5.0, dilutionRatio, (r) => setModalState(() => dilutionRatio = r)),
                      _ratioButton('1:6 (Mild)', 6.0, dilutionRatio, (r) => setModalState(() => dilutionRatio = r)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5DDD3))),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Bypass Hot Water to Add:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF806F63))),
                            Text('${bypassWater.toStringAsFixed(0)} g', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF5C4033))),
                          ],
                        ),
                        const Divider(height: 20, color: Color(0xFFE8DED4)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Beverage Yield:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF2D211B))),
                            Text('${totalBeverage.toStringAsFixed(0)} g', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2D211B))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _ratioButton(String label, double ratioVal, double currentVal, ValueChanged<double> onSelect) {
    final isSelected = currentVal == ratioVal;
    return GestureDetector(
      onTap: () => onSelect(ratioVal),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5C4033) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? const Color(0xFF5C4033) : const Color(0xFFE5DDD3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: isSelected ? Colors.white : const Color(0xFF806F63),
          ),
        ),
      ),
    );
  }

  // 3. COFFEE COMPASS MODAL
  void _showCoffeeCompassModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F3EE),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.explore_outlined, color: Color(0xFF5C4033), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'COFFEE COMPASS',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Color(0xFF2D211B)),
                    ),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Text('Diagnostic guide to dial in grind size & water temperature', style: TextStyle(fontSize: 12, color: Color(0xFF806F63))),
            const SizedBox(height: 18),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _compassCard(
                    title: 'UNDER-EXTRACTED (SOUR / SHARP / WEAK)',
                    color: const Color(0xFFD4A373),
                    symptoms: 'Sour lemon acidity, quick watery drawdown, lack of sweetness, thin body.',
                    solution: '• Grind Finer\n• Increase Water Temperature (e.g. 93°C → 96°C)\n• Extend contact time or add an extra pour',
                  ),
                  const SizedBox(height: 14),
                  _compassCard(
                    title: 'OVER-EXTRACTED (BITTER / DRY / HARSH)',
                    color: const Color(0xFF8B5E3C),
                    symptoms: 'Astringent dry mouthfeel, burnt ash tones, lingering harsh bitterness.',
                    solution: '• Grind Coarser\n• Decrease Water Temperature (e.g. 96°C → 91°C)\n• Shorten total brew time or reduce agitation',
                  ),
                  const SizedBox(height: 14),
                  _compassCard(
                    title: 'PERFECTLY DIALED EXTRACTION',
                    color: const Color(0xFF4F7CAC),
                    symptoms: 'Vibrant balanced acidity, high perceived sweetness, clean finish, rounded body.',
                    solution: 'Save recipe to Journal & pin as favorite!',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compassCard({required String title, required Color color, required String symptoms, required String solution}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5DDD3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: color, letterSpacing: 0.8)),
          const SizedBox(height: 6),
          Text(symptoms, style: const TextStyle(fontSize: 12, color: Color(0xFF806F63), height: 1.3)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF7F3EE), borderRadius: BorderRadius.circular(12)),
            child: Text(solution, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2D211B), height: 1.4)),
          ),
        ],
      ),
    );
  }

  void _showCustomTargetDialog() {
    final minCtrl = TextEditingController(text: (_targetSeconds ~/ 60).toString());
    final secCtrl = TextEditingController(text: (_targetSeconds % 60).toString().padLeft(2, '0'));
    final labelCtrl = TextEditingController(text: _targetLabel == 'Custom' ? '' : _targetLabel);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Set Custom Target Dial', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2D211B), fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Method / Label', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF806F63))),
            const SizedBox(height: 6),
            TextField(
              controller: labelCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: 'e.g. Kalita, Origami, Switch',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
              ),
            ),
            const SizedBox(height: 14),
            const Text('Extraction Time Target', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF806F63))),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Minutes',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(':', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                ),
                Expanded(
                  child: TextField(
                    controller: secCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Seconds',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63)))),
          TextButton(
            onPressed: () {
              final min = int.tryParse(minCtrl.text.trim()) ?? 0;
              final sec = int.tryParse(secCtrl.text.trim()) ?? 0;
              final total = (min * 60) + sec;
              if (total > 0) {
                setState(() {
                  _targetSeconds = total;
                  _targetLabel = labelCtrl.text.trim().isNotEmpty ? labelCtrl.text.trim() : 'Custom';
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('SET TARGET', style: TextStyle(color: Color(0xFF5C4033), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showRecipeDialog({LabRecipe? recipeToEdit}) {
    final isEditing = recipeToEdit != null;
    final nameCtrl = TextEditingController(text: recipeToEdit?.name ?? '');
    final methodCtrl = TextEditingController(text: recipeToEdit?.method ?? 'V60');
    final doseCtrl = TextEditingController(
      text: recipeToEdit != null ? recipeToEdit.defaultCoffeeGrams.toStringAsFixed(1) : '15.0',
    );
    final waterCtrl = TextEditingController(
      text: recipeToEdit != null ? recipeToEdit.defaultWaterGrams.toStringAsFixed(0) : '250',
    );
    final grindCtrl = TextEditingController(text: recipeToEdit?.grindSize ?? 'Medium-Fine');
    final timeCtrl = TextEditingController(text: recipeToEdit?.targetTime ?? '03:00');
    final descCtrl = TextEditingController(text: recipeToEdit?.description ?? '');

    double currentRatio = 16.6;
    double d = double.tryParse(doseCtrl.text) ?? 15.0;
    double w = double.tryParse(waterCtrl.text) ?? 250.0;
    if (d > 0) currentRatio = w / d;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F3EE),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          void updateRatio() {
            final doseVal = double.tryParse(doseCtrl.text.trim()) ?? 0.0;
            final waterVal = double.tryParse(waterCtrl.text.trim()) ?? 0.0;
            setSheetState(() {
              if (doseVal > 0 && waterVal > 0) {
                currentRatio = waterVal / doseVal;
              } else {
                currentRatio = 0.0;
              }
            });
          }

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.90),
            padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEditing ? 'EDIT LAB RECIPE' : 'CREATE LAB RECIPE',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Color(0xFF2D211B)),
                    ),
                    IconButton(icon: const Icon(Icons.close, color: Color(0xFF2D211B)), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: _styledLabField(label: 'Recipe Name', icon: Icons.bookmark_border_outlined, hintText: 'e.g. Kasuya 4:6 Method'),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: methodCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: _styledLabField(label: 'Brew Method', icon: Icons.coffee_maker_outlined, hintText: 'e.g. V60'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: grindCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: _styledLabField(label: 'Grind Size', icon: Icons.tune, hintText: 'e.g. Medium-Fine'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: doseCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => updateRatio(),
                                decoration: _styledLabField(label: 'Coffee Dose', icon: Icons.scale_outlined, suffixText: 'g'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: waterCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => updateRatio(),
                                decoration: _styledLabField(label: 'Water Yield', icon: Icons.water_drop_outlined, suffixText: 'g'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(controller: timeCtrl, decoration: _styledLabField(label: 'Target Time', icon: Icons.timer_outlined, hintText: '03:00')),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                height: 54,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(color: const Color(0xFFE8DED4), borderRadius: BorderRadius.circular(16)),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calculate_outlined, size: 18, color: Color(0xFF5C4033)),
                                    const SizedBox(width: 8),
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('BREW RATIO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF806F63), letterSpacing: 0.8)),
                                        Text(currentRatio > 0 ? '1 : ${currentRatio.toStringAsFixed(1)}' : '—', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF2D211B))),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: descCtrl,
                          maxLines: 4,
                          decoration: _styledLabField(label: 'Brewing Instructions & Steps', icon: Icons.notes_outlined, hintText: '1. Bloom 50g for 45s\n2. Pour to 150g...'),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isNotEmpty) {
                        final dose = double.tryParse(doseCtrl.text.trim()) ?? 15.0;
                        final water = double.tryParse(waterCtrl.text.trim()) ?? 250.0;
                        final ratio = dose > 0 ? (water / dose) : 16.6;

                        final recipe = LabRecipe(
                          id: recipeToEdit?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                          name: nameCtrl.text.trim(),
                          method: methodCtrl.text.trim().isEmpty ? 'V60' : methodCtrl.text.trim(),
                          defaultCoffeeGrams: dose,
                          defaultWaterGrams: water,
                          ratio: ratio,
                          grindSize: grindCtrl.text.trim().isEmpty ? 'Medium' : grindCtrl.text.trim(),
                          targetTime: timeCtrl.text.trim().isEmpty ? '03:00' : timeCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          isCustom: true,
                        );

                        await StorageService.saveCustomLabRecipe(recipe);
                        await _loadCustomRecipes();
                        if (ctx.mounted) Navigator.pop(ctx);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A3428),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isEditing ? 'UPDATE LAB RECIPE' : 'ADD RECIPE TO LAB',
                      style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 14),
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

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() => _timerMilliseconds += 50);
    });
    setState(() => _isTimerActive = true);
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isTimerActive = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _timerMilliseconds = 0;
      _isTimerActive = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        title: const Text(
          'BREW LAB',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFF2D211B)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF5C4033), size: 26),
            tooltip: 'Add Custom Recipe',
            onPressed: () => _showRecipeDialog(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C4033)))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8DED4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        _tabButton('Recipes (${_customRecipes.length})', 0),
                        _tabButton('Chrono', 1),
                        _tabButton('Barista Tools', 2),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _activeTab == 0
                      ? _buildCustomRecipesList(_customRecipes)
                      : _activeTab == 1
                          ? _buildChronographStopwatch()
                          : _buildBaristaToolsHub(),
                ),
              ],
            ),
    );
  }

  Widget _tabButton(String title, int index) {
    final isSelected = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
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
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: isSelected ? const Color(0xFF2D211B) : const Color(0xFF806F63),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomRecipesList(List<LabRecipe> recipes) {
    if (recipes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.science_outlined, size: 48, color: const Color(0xFF806F63).withOpacity(0.4)),
            const SizedBox(height: 12),
            const Text(
              'No custom recipes created yet.',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D211B)),
            ),
            const SizedBox(height: 4),
            const Text('Tap + above to build and save your custom recipe.', style: TextStyle(color: Color(0xFF806F63), fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
      itemCount: recipes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, i) {
        final r = recipes[i];

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE5DDD3)),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.name,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF2D211B)),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F3EE),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            r.method.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF4F7CAC),
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.ios_share_outlined, size: 20, color: Color(0xFF5C4033)),
                    tooltip: 'Share PNG Card',
                    onPressed: () => _openLabShareSheet(r),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF5C4033)),
                    tooltip: 'Edit',
                    onPressed: () => _showRecipeDialog(recipeToEdit: r),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFF806F63)),
                    tooltip: 'Delete',
                    onPressed: () async {
                      await StorageService.deleteCustomLabRecipe(r.id);
                      _loadCustomRecipes();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EE),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE8DED4)),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: _recipeMetricBlock(
                              icon: Icons.scale_outlined,
                              label: 'DOSE & WATER',
                              value: '${r.defaultCoffeeGrams.toStringAsFixed(0)}g : ${r.defaultWaterGrams.toStringAsFixed(0)}g',
                            ),
                          ),
                          Container(width: 1, height: 38, color: const Color(0xFFD5C9BD)),
                          Expanded(
                            child: _recipeMetricBlock(
                              icon: Icons.coffee_outlined,
                              label: 'RATIO',
                              value: '1 : ${r.ratio.toStringAsFixed(1)}',
                              valueColor: const Color(0xFF5C4033),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: Color(0xFFE8DED4)),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: _recipeMetricBlock(
                              icon: Icons.tune,
                              label: 'GRIND SIZE',
                              value: r.grindSize,
                            ),
                          ),
                          Container(width: 1, height: 38, color: const Color(0xFFD5C9BD)),
                          Expanded(
                            child: _recipeMetricBlock(
                              icon: Icons.timer_outlined,
                              label: 'TARGET TIME',
                              value: r.targetTime,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (r.description.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5DDD3)),
                  ),
                  child: Text(
                    r.description,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF5C4033), height: 1.45, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _recipeMetricBlock({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: const Color(0xFF806F63)),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: Color(0xFF806F63),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: valueColor ?? const Color(0xFF2D211B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChronographStopwatch() {
    final totalSeconds = _timerMilliseconds ~/ 1000;
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    final tenths = ((_timerMilliseconds % 1000) ~/ 100).toString();

    final targetMin = (_targetSeconds ~/ 60).toString().padLeft(2, '0');
    final targetSec = (_targetSeconds % 60).toString().padLeft(2, '0');

    final totalElapsedSeconds = totalSeconds + ((_timerMilliseconds % 1000) / 1000.0);
    final extractionProgress = (totalElapsedSeconds / _targetSeconds).clamp(0.0, 1.0);
    final isOvertime = totalElapsedSeconds > _targetSeconds;

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    ..._dialPresets.map((preset) {
                      final isSelected = _targetSeconds == preset['sec'] && _targetLabel == preset['name'];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _targetSeconds = preset['sec'];
                              _targetLabel = preset['name'];
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF5C4033) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF5C4033) : const Color(0xFFE5DDD3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  preset['name'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected ? Colors.white : const Color(0xFF2D211B),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  preset['display'],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? const Color(0xFFD4A373) : const Color(0xFF806F63),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    GestureDetector(
                      onTap: _showCustomTargetDialog,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8DED4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFD5C9BD)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.add, size: 15, color: Color(0xFF5C4033)),
                            SizedBox(width: 4),
                            Text(
                              'Custom Dial',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 250,
                    height: 250,
                    child: CustomPaint(
                      painter: _ChronoRingPainter(
                        progress: extractionProgress,
                        isActive: _isTimerActive,
                        isOvertime: isOvertime,
                      ),
                    ),
                  ),
                  Container(
                    width: 215,
                    height: 215,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF5C4033).withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.coffee_rounded,
                          size: 20,
                          color: isOvertime
                              ? const Color(0xFFD4A373)
                              : (_isTimerActive ? const Color(0xFF5C4033) : const Color(0xFFD5C9BD)),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$minutes:$seconds',
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w900,
                                color: isOvertime ? const Color(0xFF8B5E3C) : const Color(0xFF2D211B),
                                letterSpacing: -1,
                              ),
                            ),
                            Text(
                              '.$tenths',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF806F63),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: isOvertime
                                ? const Color(0xFFD4A373).withOpacity(0.2)
                                : (_isTimerActive
                                    ? const Color(0xFF5C4033).withOpacity(0.12)
                                    : const Color(0xFFF7F3EE)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isOvertime
                                ? 'OVER-EXTRACTION'
                                : (_isTimerActive
                                    ? '$_targetLabel • EXTRACTING'
                                    : '$_targetLabel • TARGET $targetMin:$targetSec'),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: isOvertime
                                  ? const Color(0xFF8B5E3C)
                                  : (_isTimerActive ? const Color(0xFF5C4033) : const Color(0xFF806F63)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    iconSize: 24,
                    padding: const EdgeInsets.all(16),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFE8DED4),
                      foregroundColor: const Color(0xFF5C4033),
                    ),
                    onPressed: _timerMilliseconds > 0 ? _resetTimer : null,
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Reset Stopwatch',
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton.icon(
                    onPressed: _isTimerActive ? _pauseTimer : _startTimer,
                    icon: Icon(
                      _isTimerActive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 28,
                    ),
                    label: Text(
                      _isTimerActive ? 'PAUSE BREW' : (_timerMilliseconds > 0 ? 'RESUME' : 'START BREW'),
                      style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A3428),
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: const Color(0xFF4A3428).withOpacity(0.3),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: BARISTA TOOLS (DEDICATED HUB)
  // ---------------------------------------------------------------------------
  Widget _buildBaristaToolsHub() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      physics: const BouncingScrollPhysics(),
      children: [
        _toolFeatureCard(
          icon: Icons.tune,
          title: 'Grinder Click Converter',
          subtitle: 'Calibrate clicks across C40, Timemore, Ode 2, Encore, & K-Ultra to universal particle size (µm).',
          badgeText: 'CALIBRATION',
          actionText: 'Calibrate Grinder',
          badgeColor: const Color(0xFF5C4033),
          onTap: _showGrinderConverterModal,
        ),
        const SizedBox(height: 14),
        _toolFeatureCard(
          icon: Icons.water_drop_outlined,
          title: 'Bypass & Dilution Ratio',
          subtitle: 'Calculate exact hot water bypass yields for Americanos, Long Blacks, and Cold Brew concentrates.',
          badgeText: 'DILUTION',
          actionText: 'Calculate Bypass',
          badgeColor: const Color(0xFF4F7CAC),
          onTap: _showDilutionCalculatorModal,
        ),
        const SizedBox(height: 14),
        _toolFeatureCard(
          icon: Icons.explore_outlined,
          title: 'Coffee Compass Dial-In',
          subtitle: 'Instant diagnostic advisor to eliminate sourness or harsh bitterness by adjusting grind and temperature.',
          badgeText: 'DIAGNOSTIC',
          actionText: 'Open Compass Guide',
          badgeColor: const Color(0xFFD4A373),
          onTap: _showCoffeeCompassModal,
        ),
      ],
    );
  }

  Widget _toolFeatureCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badgeText,
    required String actionText,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5DDD3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F3EE),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE8DED4)),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: const Color(0xFF5C4033), size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF2D211B),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: badgeColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF806F63),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            actionText,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: badgeColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded, size: 12, color: badgeColor),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChronoRingPainter extends CustomPainter {
  final double progress;
  final bool isActive;
  final bool isOvertime;

  _ChronoRingPainter({
    required this.progress,
    required this.isActive,
    required this.isOvertime,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final trackPaint = Paint()
      ..color = const Color(0xFFE8DED4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius, trackPaint);

    final activePaint = Paint()
      ..color = isOvertime ? const Color(0xFFD4A373) : const Color(0xFF5C4033)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );

    final tickPaint = Paint()
      ..color = const Color(0xFFD5C9BD)
      ..strokeWidth = 2;
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30) * math.pi / 180;
      final inner = Offset(
        center.dx + (radius - 14) * math.cos(angle),
        center.dy + (radius - 14) * math.sin(angle),
      );
      final outer = Offset(
        center.dx + (radius - 8) * math.cos(angle),
        center.dy + (radius - 8) * math.sin(angle),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ChronoRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isActive != isActive ||
        oldDelegate.isOvertime != isOvertime;
  }
}

InputDecoration _styledLabField({
  required String label,
  required IconData icon,
  String? hintText,
  String? suffixText,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hintText,
    suffixText: suffixText,
    suffixStyle: const TextStyle(color: Color(0xFF806F63), fontWeight: FontWeight.w600, fontSize: 13),
    labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF806F63), fontWeight: FontWeight.w500),
    hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFAFA298)),
    prefixIcon: Icon(icon, color: const Color(0xFF5C4033), size: 18),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
  );
}