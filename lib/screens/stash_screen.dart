import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bean_model.dart';
import '../services/storage_service.dart';

class StashScreen extends StatefulWidget {
  const StashScreen({super.key});

  @override
  State<StashScreen> createState() => _StashScreenState();
}

class _StashScreenState extends State<StashScreen> {
  List<CoffeeBean> _beans = [];
  bool _isLoading = true;
  int _selectedFilter = 0; // 0 = Active, 1 = Finished
  double _defaultDoseGrams = 15.0; // Customizable standard dose

  static const String _dosePrefKey = 'dialed_user_default_dose';

  @override
  void initState() {
    super.initState();
    _loadDosePreference();
    _loadBeans();
  }

  Future<void> _loadDosePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDose = prefs.getDouble(_dosePrefKey);
    if (savedDose != null && savedDose > 0) {
      if (mounted) setState(() => _defaultDoseGrams = savedDose);
    }
  }

  Future<void> _saveDosePreference(double dose) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_dosePrefKey, dose);
    if (mounted) setState(() => _defaultDoseGrams = dose);
  }

  Future<void> _loadBeans() async {
    final list = await StorageService.getBeans();
    if (!mounted) return;
    setState(() {
      _beans = list;
      _isLoading = false;
    });
  }

  Future<void> _deleteBean(CoffeeBean bean) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Coffee Bean?',
          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2D211B)),
        ),
        content: Text(
          'Remove "${bean.name}" from your bean stash?',
          style: const TextStyle(color: Color(0xFF806F63)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'DELETE',
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.deleteBean(bean.id);
      _loadBeans();
    }
  }

  // DEDUCT 1 CUP FROM ACTIVE BAG
  Future<void> _deductOneCup(CoffeeBean bean) async {
    final newWeight = (bean.weightGrams - _defaultDoseGrams).clamp(0.0, 10000.0);
    final isNowFinished = newWeight <= 0;

    final updated = CoffeeBean(
      id: bean.id,
      name: bean.name,
      roaster: bean.roaster,
      origin: bean.origin,
      process: bean.process,
      roastLevel: bean.roastLevel,
      roastDate: bean.roastDate,
      status: isNowFinished ? 'Finished' : bean.status,
      notes: bean.notes,
      price: bean.price,
      weightGrams: newWeight,
    );

    await StorageService.saveBean(updated);
    await _loadBeans();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNowFinished
              ? '${bean.name} is now empty and moved to Finished Archives!'
              : 'Deducted ${_defaultDoseGrams.toStringAsFixed(0)}g from ${bean.name}. (${newWeight.toStringAsFixed(0)}g remaining)',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _toggleBeanStatus(CoffeeBean bean) async {
    final isCurrentlyFinished = bean.status.toLowerCase() == 'finished';
    final newStatus = isCurrentlyFinished ? 'Open' : 'Finished';

    final updated = CoffeeBean(
      id: bean.id,
      name: bean.name,
      roaster: bean.roaster,
      origin: bean.origin,
      process: bean.process,
      roastLevel: bean.roastLevel,
      roastDate: bean.roastDate,
      status: newStatus,
      notes: bean.notes,
      price: bean.price,
      weightGrams: isCurrentlyFinished && bean.weightGrams <= 0 ? 250.0 : bean.weightGrams,
    );

    await StorageService.saveBean(updated);
    _loadBeans();
  }

  String _getRoastWindow(int days) {
    if (days < 5) return 'Resting';
    if (days <= 28) return 'Peak Flavor';
    return 'Past Peak';
  }

  Color _getRoastWindowColor(int days) {
    if (days < 5) return const Color(0xFF806F63);
    if (days <= 28) return const Color(0xFF4F7CAC);
    return const Color(0xFF8B5E3C);
  }

  void _showDoseSettingsDialog() {
    final doseCtrl = TextEditingController(text: _defaultDoseGrams.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Dose per Cup Setting',
          style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2D211B), fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose your standard dose to accurately calculate cups remaining per bag:',
              style: TextStyle(fontSize: 12, color: Color(0xFF806F63)),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [15.0, 18.0, 20.0].map((preset) {
                final isSelected = _defaultDoseGrams == preset;
                return GestureDetector(
                  onTap: () {
                    _saveDosePreference(preset);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF5C4033) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF5C4033) : const Color(0xFFE5DDD3),
                      ),
                    ),
                    child: Text(
                      '${preset.toStringAsFixed(0)}g',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: isSelected ? Colors.white : const Color(0xFF2D211B),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: doseCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Custom Dose',
                suffixText: 'g',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63))),
          ),
          TextButton(
            onPressed: () {
              final customVal = double.tryParse(doseCtrl.text.trim());
              if (customVal != null && customVal > 0) {
                _saveDosePreference(customVal);
                Navigator.pop(ctx);
              }
            },
            child: const Text('SAVE DOSE', style: TextStyle(color: Color(0xFF5C4033), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showAddEditBeanDialog({CoffeeBean? beanToEdit}) {
    final isEditing = beanToEdit != null;
    final nameCtrl = TextEditingController(text: beanToEdit?.name ?? '');
    final roasterCtrl = TextEditingController(text: beanToEdit?.roaster ?? '');
    final originCtrl = TextEditingController(text: beanToEdit?.origin ?? '');
    final processCtrl = TextEditingController(text: beanToEdit?.process ?? 'Washed');
    final roastLevelCtrl = TextEditingController(text: beanToEdit?.roastLevel ?? 'Light');
    final weightCtrl = TextEditingController(
      text: beanToEdit != null ? beanToEdit.weightGrams.toStringAsFixed(0) : '250',
    );
    final priceCtrl = TextEditingController(
      text: beanToEdit != null && beanToEdit.price > 0 ? beanToEdit.price.toStringAsFixed(0) : '',
    );
    final notesCtrl = TextEditingController(text: beanToEdit?.notes ?? '');

    DateTime selectedDate = beanToEdit?.roastDate ?? DateTime.now();
    String currentStatus = beanToEdit?.status ?? 'Open';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F3EE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.90,
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'EDIT COFFEE LOT' : 'ADD NEW COFFEE LOT',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: Color(0xFF2D211B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Track bag weight, origin, roast date and cost',
                          style: TextStyle(fontSize: 12, color: Color(0xFF806F63)),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF2D211B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: _spaciousInput(
                            label: 'Coffee / Lot Name',
                            icon: Icons.coffee_outlined,
                            hintText: 'e.g. Monsoon Malabar, Worka Sakaro',
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: roasterCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: _spaciousInput(
                                  label: 'Roaster',
                                  icon: Icons.storefront_outlined,
                                  hintText: 'e.g. Blue Tokai',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: originCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: _spaciousInput(
                                  label: 'Origin / Region',
                                  icon: Icons.public_outlined,
                                  hintText: 'e.g. Chikmagalur',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: processCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: _spaciousInput(
                                  label: 'Process',
                                  icon: Icons.waves,
                                  hintText: 'Washed / Natural',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: roastLevelCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: _spaciousInput(
                                  label: 'Roast Level',
                                  icon: Icons.local_fire_department_outlined,
                                  hintText: 'Light / Medium',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: weightCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _spaciousInput(
                                  label: 'Bag Size',
                                  icon: Icons.scale_outlined,
                                  suffixText: 'g',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: priceCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _spaciousInput(
                                  label: 'Price',
                                  icon: Icons.currency_rupee,
                                  hintText: 'Optional',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        InkWell(
                          onTap: () async {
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
                            if (picked != null) {
                              setSheetState(() => selectedDate = picked);
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE5DDD3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined, size: 20, color: Color(0xFF5C4033)),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'ROAST DATE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.8,
                                        color: Color(0xFF806F63),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF2D211B),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                const Icon(Icons.chevron_right, color: Color(0xFF806F63)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: notesCtrl,
                          maxLines: 3,
                          decoration: _spaciousInput(
                            label: 'Flavor Notes & Remarks',
                            icon: Icons.edit_note_outlined,
                            hintText: 'e.g. Orange blossom, milk chocolate, high sweetness...',
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      if (name.isNotEmpty) {
                        final weight = double.tryParse(weightCtrl.text.trim()) ?? 250.0;
                        final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;

                        final bean = CoffeeBean(
                          id: beanToEdit?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                          name: name,
                          roaster: roasterCtrl.text.trim().isEmpty ? 'Specialty Roaster' : roasterCtrl.text.trim(),
                          origin: originCtrl.text.trim().isEmpty ? 'Single Origin' : originCtrl.text.trim(),
                          process: processCtrl.text.trim().isEmpty ? 'Washed' : processCtrl.text.trim(),
                          roastLevel: roastLevelCtrl.text.trim().isEmpty ? 'Light' : roastLevelCtrl.text.trim(),
                          roastDate: selectedDate,
                          status: currentStatus,
                          notes: notesCtrl.text.trim(),
                          price: price,
                          weightGrams: weight,
                        );

                        await StorageService.saveBean(bean);
                        _loadBeans();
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
                      isEditing ? 'UPDATE COFFEE LOT' : 'SAVE TO STASH',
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

  InputDecoration _spaciousInput({
    required String label,
    required IconData icon,
    String? hintText,
    String? suffixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      suffixText: suffixText,
      suffixStyle: const TextStyle(color: Color(0xFF806F63), fontWeight: FontWeight.bold, fontSize: 13),
      labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF806F63), fontWeight: FontWeight.w500),
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFAFA298)),
      prefixIcon: Icon(icon, color: const Color(0xFF5C4033), size: 19),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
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

  @override
  Widget build(BuildContext context) {
    final totalGrams = _beans.fold<double>(0.0, (sum, b) => sum + b.weightGrams);
    final totalSpent = _beans.fold<double>(0.0, (sum, b) => sum + b.price);
    final pricedBagsCount = _beans.where((b) => b.price > 0).length;
    final avgCost = pricedBagsCount > 0 ? (totalSpent / pricedBagsCount) : 0.0;

    final weightDisplay = totalGrams >= 1000
        ? '${(totalGrams / 1000).toStringAsFixed(1)} kg'
        : '${totalGrams.toStringAsFixed(0)} g';

    final activeBeans = _beans.where((b) => b.status.toLowerCase() != 'finished').toList()
      ..sort((a, b) => b.roastDate.compareTo(a.roastDate));

    final finishedBeans = _beans.where((b) => b.status.toLowerCase() == 'finished').toList()
      ..sort((a, b) => b.roastDate.compareTo(a.roastDate));

    final displayedBeans = _selectedFilter == 0 ? activeBeans : finishedBeans;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        title: const Text(
          'BEAN STASH',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
            color: Color(0xFF2D211B),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_outlined, color: Color(0xFF5C4033), size: 22),
            tooltip: 'Configure Standard Dose',
            onPressed: _showDoseSettingsDialog,
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF5C4033), size: 26),
            onPressed: () => _showAddEditBeanDialog(),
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
                        _summaryTag('CONSUMED', weightDisplay),
                        Container(width: 1, height: 30, color: const Color(0xFFD5C9BD)),
                        _summaryTag('TOTAL SPENT', '₹${totalSpent.toStringAsFixed(0)}'),
                        Container(width: 1, height: 30, color: const Color(0xFFD5C9BD)),
                        _summaryTag('AVG BAG COST', '₹${avgCost.toStringAsFixed(0)}'),
                      ],
                    ),
                  ),
                ),

                // Active / Finished Segment Tabs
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
                        _tabButton('Active Stash (${activeBeans.length})', 0),
                        _tabButton('Finished (${finishedBeans.length})', 1),
                      ],
                    ),
                  ),
                ),

                // Bags List
                Expanded(
                  child: displayedBeans.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _selectedFilter == 0 ? Icons.inventory_2_outlined : Icons.archive_outlined,
                                size: 48,
                                color: const Color(0xFF806F63).withOpacity(0.4),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _selectedFilter == 0 ? 'No active coffee bags in stash.' : 'No finished bags archived yet.',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D211B)),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _selectedFilter == 0 ? 'Tap + above to add a fresh whole bean lot.' : 'Bags marked as finished will appear here.',
                                style: const TextStyle(color: Color(0xFF806F63), fontSize: 13),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
                          itemCount: displayedBeans.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 14),
                          itemBuilder: (context, i) {
                            final bean = displayedBeans[i];
                            final isFinished = bean.status.toLowerCase() == 'finished';

                            final remainingGrams = isFinished ? 0.0 : bean.weightGrams;
                            final estimatedCups = isFinished ? 0 : (remainingGrams / _defaultDoseGrams).floor();

                            final roastStatus = _getRoastWindow(bean.daysOffRoast);
                            final roastStatusColor = _getRoastWindowColor(bean.daysOffRoast);

                            return Container(
                              padding: const EdgeInsets.all(18),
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
                                              bean.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 17,
                                                color: Color(0xFF2D211B),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${bean.roaster} • ${bean.origin}',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Color(0xFF4F7CAC),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF5C4033)),
                                        tooltip: 'Edit Bean',
                                        onPressed: () => _showAddEditBeanDialog(beanToEdit: bean),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFF806F63)),
                                        tooltip: 'Delete Bean',
                                        onPressed: () => _deleteBean(bean),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  // SPACIOUS 2-ROW SPEC MATRIX WITH DEDUCT BUTTON
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7F3EE),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: const Color(0xFFE8DED4)),
                                    ),
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          child: Row(
                                            children: [
                                              _spaciousMetricBlock('ROAST', bean.roastLevel),
                                              Container(width: 1, height: 24, color: const Color(0xFFD5C9BD), margin: const EdgeInsets.symmetric(horizontal: 10)),
                                              Expanded(child: _spaciousMetricBlock('PROCESS', bean.process)),
                                              Container(width: 1, height: 24, color: const Color(0xFFD5C9BD), margin: const EdgeInsets.symmetric(horizontal: 10)),
                                              _spaciousMetricBlock(
                                                'REMAINING',
                                                isFinished ? '0 g' : '${bean.weightGrams.toStringAsFixed(0)} g',
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Divider(height: 1, color: Color(0xFFE8DED4)),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: _spaciousMetricBlock(
                                                  'CUPS LEFT (@${_defaultDoseGrams.toStringAsFixed(0)}g)',
                                                  isFinished ? '0 cups (Empty)' : '~$estimatedCups cups left',
                                                  valueColor: isFinished ? const Color(0xFF806F63) : const Color(0xFF5C4033),
                                                ),
                                              ),
                                              // QUICK DEDUCT 1 CUP BUTTON
                                              if (!isFinished) ...[
                                                InkWell(
                                                  onTap: () => _deductOneCup(bean),
                                                  borderRadius: BorderRadius.circular(8),
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFE8DED4),
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(color: const Color(0xFFD5C9BD)),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        const Icon(Icons.remove, size: 12, color: Color(0xFF5C4033)),
                                                        const SizedBox(width: 2),
                                                        Text(
                                                          '1 Cup (-${_defaultDoseGrams.toStringAsFixed(0)}g)',
                                                          style: const TextStyle(
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.w800,
                                                            color: Color(0xFF5C4033),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                Container(width: 1, height: 24, color: const Color(0xFFD5C9BD), margin: const EdgeInsets.symmetric(horizontal: 8)),
                                              ],
                                              Expanded(
                                                child: _spaciousMetricBlock(
                                                  'MATURITY',
                                                  isFinished ? 'Archived Lot' : '$roastStatus (${bean.daysOffRoast}d off)',
                                                  valueColor: isFinished ? const Color(0xFF806F63) : roastStatusColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  if (bean.notes.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      bean.notes,
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF806F63), height: 1.3),
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Roasted: ${bean.roastDate.day}/${bean.roastDate.month}/${bean.roastDate.year}',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF806F63)),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => _toggleBeanStatus(bean),
                                        icon: Icon(
                                          isFinished ? Icons.refresh : Icons.check_circle_outline,
                                          size: 14,
                                        ),
                                        label: Text(
                                          isFinished ? 'Reopen Bag' : 'Mark as Finished',
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: isFinished ? const Color(0xFF4F7CAC) : const Color(0xFF5C4033),
                                          side: BorderSide(
                                            color: isFinished ? const Color(0xFF4F7CAC).withOpacity(0.4) : const Color(0xFFE8DED4),
                                          ),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _spaciousMetricBlock(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
            color: Color(0xFF806F63),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: valueColor ?? const Color(0xFF2D211B),
          ),
        ),
      ],
    );
  }

  Widget _summaryTag(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF2D211B)),
        ),
        const SizedBox(height: 2),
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
    );
  }

  Widget _tabButton(String title, int index) {
    final isSelected = _selectedFilter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ]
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