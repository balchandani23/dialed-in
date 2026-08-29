import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/bean_model.dart';
import '../models/brew_model.dart';
import '../services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'Brewer';
  List<CoffeeEntry> _coffees = [];
  List<CoffeeBean> _beans = [];
  bool _isLoading = true;

  final String _portfolioUrl = 'https://bhavyabalchandani.com';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final name = await StorageService.getUserName();
    final coffees = await StorageService.getCoffees();
    final beans = await StorageService.getBeans();

    if (!mounted) return;
    setState(() {
      if (name != null && name.trim().isNotEmpty) {
        _userName = name.trim();
      }
      _coffees = coffees;
      _beans = beans;
      _isLoading = false;
    });
  }

  Future<void> _launchPortfolio() async {
    final uri = Uri.parse(_portfolioUrl);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open portfolio URL'), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open browser'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  void _showEditNameDialog() {
    final nameCtrl = TextEditingController(text: _userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Brewer Profile', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2D211B))),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'Enter your name or barista handle',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63)))),
          TextButton(
            onPressed: () async {
              final newName = nameCtrl.text.trim();
              if (newName.isNotEmpty) {
                await StorageService.setUserName(newName);
                setState(() => _userName = newName);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('SAVE', style: TextStyle(color: Color(0xFF5C4033), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _exportDataCsv() async {
    final csv = await StorageService.exportCsv();
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All journal logs copied to clipboard in CSV format!'), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _exportFullBackupJson() async {
    final rawJson = await StorageService.exportFullBackupJson();
    await Clipboard.setData(ClipboardData(text: rawJson));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Complete JSON backup copied to clipboard!'), behavior: SnackBarBehavior.floating),
    );
  }

  void _showRestoreDialog() {
    final jsonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EE),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Restore Backup from JSON', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2D211B))),
        content: TextField(
          controller: jsonCtrl,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Paste backup JSON string here...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5DDD3))),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL', style: TextStyle(color: Color(0xFF806F63)))),
          TextButton(
            onPressed: () async {
              final text = jsonCtrl.text.trim();
              if (text.isNotEmpty) {
                final success = await StorageService.restoreFullBackupJson(text);
                if (ctx.mounted) Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Backup successfully restored!' : 'Invalid JSON format'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                if (success) _loadProfileData();
              }
            },
            child: const Text('RESTORE', style: TextStyle(color: Color(0xFF5C4033), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalRecipes = _coffees.fold(0, (sum, c) => sum + c.recipes.length);
    final totalSpent = _beans.fold<double>(0.0, (sum, b) => sum + b.price);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D211B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'PROFILE & ABOUT',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFF2D211B)),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C4033)))
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // BREWER PROFILE CARD
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE5DDD3)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(color: const Color(0xFFE8DED4), borderRadius: BorderRadius.circular(18)),
                          alignment: Alignment.center,
                          child: const Icon(Icons.person_rounded, size: 30, color: Color(0xFF5C4033)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2D211B))),
                              const SizedBox(height: 2),
                              const Text('Specialty Coffee Explorer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4F7CAC))),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF5C4033)),
                          tooltip: 'Edit Name',
                          onPressed: _showEditNameDialog,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // LIFETIME STATS SUMMARY
                  const Text('LIFETIME BREW RECORD', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF806F63))),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: const Color(0xFFE8DED4), borderRadius: BorderRadius.circular(22)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _profileStat('LOGS', '$totalRecipes'),
                        Container(width: 1, height: 32, color: const Color(0xFFD5C9BD)),
                        _profileStat('ORIGINS', '${_coffees.length} Lots'),
                        Container(width: 1, height: 32, color: const Color(0xFFD5C9BD)),
                        _profileStat('SPENT', '₹${totalSpent.toStringAsFixed(0)}'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // DATA MANAGEMENT
                  const Text('DATA MANAGEMENT & BACKUP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF806F63))),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5DDD3)),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.backup_table_outlined, color: Color(0xFF5C4033)),
                          title: const Text('Backup Library (JSON)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2D211B))),
                          subtitle: const Text('Copy full portable database string to clipboard', style: TextStyle(fontSize: 11, color: Color(0xFF806F63))),
                          trailing: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF5C4033)),
                          onTap: _exportFullBackupJson,
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFE5DDD3)),
                        ListTile(
                          leading: const Icon(Icons.restore_page_outlined, color: Color(0xFF4F7CAC)),
                          title: const Text('Restore Library (JSON)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2D211B))),
                          subtitle: const Text('Paste raw backup JSON to recover data', style: TextStyle(fontSize: 11, color: Color(0xFF806F63))),
                          trailing: const Icon(Icons.paste_rounded, size: 18, color: Color(0xFF4F7CAC)),
                          onTap: _showRestoreDialog,
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFE5DDD3)),
                        ListTile(
                          leading: const Icon(Icons.file_download_outlined, color: Color(0xFF5C4033)),
                          title: const Text('Export Journal to CSV', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2D211B))),
                          subtitle: const Text('Copy raw extractions to clipboard for Sheets/Excel', style: TextStyle(fontSize: 11, color: Color(0xFF806F63))),
                          trailing: const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF5C4033)),
                          onTap: _exportDataCsv,
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFE5DDD3)),
                        const ListTile(
                          leading: Icon(Icons.shield_outlined, color: Color(0xFF4F7CAC)),
                          title: Text('Local Offline Storage', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2D211B))),
                          subtitle: Text('100% private on-device storage. No cloud tracking.', style: TextStyle(fontSize: 11, color: Color(0xFF806F63))),
                          trailing: Icon(Icons.check_circle_rounded, size: 18, color: Color(0xFF4F7CAC)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ABOUT DIALED IN
                  const Text('ABOUT DIALED IN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF806F63))),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5DDD3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: const Color(0xFF5C4033), borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.coffee_rounded, size: 20, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dialed In Companion', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF2D211B))),
                                Text('Specialty Extraction & Sensory Engine', style: TextStyle(fontSize: 11, color: Color(0xFF806F63))),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Built for coffee purists and home baristas. Dialed In lets you record water-to-dose brew ratios, grind profiles, and multidimensional radar taste maps across V60, AeroPress, and espresso lots.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF806F63), height: 1.45),
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: Color(0xFFE5DDD3)),
                        const SizedBox(height: 14),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Version', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF806F63))),
                            Text('v1.2.0 (Build Stable)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF2D211B))),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // DEVELOPER PROFILE
                  const Text('DEVELOPER PROFILE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Color(0xFF806F63))),
                  const SizedBox(height: 10),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      onTap: _launchPortfolio,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE5DDD3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(color: const Color(0xFF5C4033).withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                              alignment: Alignment.center,
                              child: const Icon(Icons.code_rounded, size: 22, color: Color(0xFF5C4033)),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bhavya Balchandani',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF2D211B)),
                                  ),
                                  SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Creator & Lead Dev',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF806F63)),
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(Icons.open_in_new_rounded, size: 11, color: Color(0xFF4F7CAC)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: const Color(0xFFE8DED4), borderRadius: BorderRadius.circular(10)),
                              child: const Text('Portfolio', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF5C4033))),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _profileStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2D211B))),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.9, color: Color(0xFF806F63))),
      ],
    );
  }
}