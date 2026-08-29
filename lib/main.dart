import 'package:flutter/material.dart';
import 'models/bean_model.dart';
import 'models/brew_model.dart';
import 'services/storage_service.dart';
import 'screens/journal_screen.dart';
import 'screens/stash_screen.dart';
import 'screens/tools_screen.dart';
import 'screens/search_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/log_brew_screen.dart';
import 'screens/cafe_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DialedApp());
}

class DialedApp extends StatelessWidget {
  const DialedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dialed In',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF7F3EE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5C4033),
          primary: const Color(0xFF5C4033),
        ),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final GlobalKey<JournalScreenState> _journalKey = GlobalKey<JournalScreenState>();

  void _onBrewLogged() {
    _journalKey.currentState?.loadCoffees();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _HomeDashboardView(
        onNavigateToJournal: () => setState(() => _currentIndex = 1),
        onBrewLogged: _onBrewLogged,
      ),
      JournalScreen(key: _journalKey),
      const CafeScreen(),
      const SearchScreen(),
    ];

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvoked: (didPop) {
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
            if (index == 1) {
              _journalKey.currentState?.loadCoffees();
            }
          },
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE8DED4),
          elevation: 2,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: Color(0xFF5C4033)),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book, color: Color(0xFF5C4033)),
              label: 'Journal',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront_rounded, color: Color(0xFF5C4033)),
              label: 'Cafes',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search, color: Color(0xFF5C4033)),
              label: 'Search',
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeDashboardView extends StatefulWidget {
  final VoidCallback onNavigateToJournal;
  final VoidCallback onBrewLogged;

  const _HomeDashboardView({
    required this.onNavigateToJournal,
    required this.onBrewLogged,
  });

  @override
  State<_HomeDashboardView> createState() => _HomeDashboardViewState();
}

class _HomeDashboardViewState extends State<_HomeDashboardView> {
  List<CoffeeEntry> _coffees = [];
  List<CoffeeBean> _beans = [];
  String _userName = 'Brewer';
  bool _isLoading = true;

  String? _selectedStatFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final coffees = await StorageService.getCoffees();
    final beans = await StorageService.getBeans();
    final name = await StorageService.getUserName();

    if (!mounted) return;
    setState(() {
      _coffees = coffees;
      _beans = beans;
      if (name != null && name.trim().isNotEmpty) {
        _userName = name.trim();
      }
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalBrews = _coffees.fold(0, (sum, c) => sum + c.recipes.length);
    final uniqueRoasters = _coffees
        .map((c) => c.roaster.trim())
        .where((r) => r.isNotEmpty)
        .toSet()
        .toList();
    final totalCoffees = _coffees.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3EE),
        elevation: 0,
        title: RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
              color: Color(0xFF2D211B),
            ),
            children: [
              TextSpan(text: 'DIALED IN'),
              TextSpan(text: '.', style: TextStyle(color: Color(0xFFD4A373))),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline_rounded, color: Color(0xFF5C4033), size: 26),
            tooltip: 'Profile & Settings',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
              _loadData();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C4033)))
          : RefreshIndicator(
              color: const Color(0xFF5C4033),
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome back,',
                      style: TextStyle(fontSize: 14, color: Color(0xFF806F63), fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _userName,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF2D211B)),
                    ),
                    const SizedBox(height: 18),

                    // STASH & BREW LAB TILES
                    Row(
                      children: [
                        Expanded(
                          child: _toolTile(
                            title: 'Bean Stash',
                            subtitle: '${_beans.length} Bags',
                            icon: Icons.inventory_2_outlined,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const StashScreen()),
                              );
                              _loadData();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _toolTile(
                            title: 'Brew Lab',
                            subtitle: 'Ratio & Timers',
                            icon: Icons.science_outlined,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ToolsScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // LOG NEW BREW CTA
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final added = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(builder: (_) => const LogBrewScreen()),
                          );
                          if (added == true) {
                            await _loadData();
                            widget.onBrewLogged();
                          }
                        },
                        icon: const Icon(Icons.add, size: 20),
                        label: const Text(
                          'LOG NEW BREW',
                          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, fontSize: 13),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A3428),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // INTERACTIVE STATS CARDS ROW
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8DED4),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _interactiveStat(
                              label: 'BREWS',
                              count: '$totalBrews',
                              isSelected: _selectedStatFilter == 'brews',
                              onTap: () {
                                setState(() {
                                  _selectedStatFilter =
                                      _selectedStatFilter == 'brews' ? null : 'brews';
                                });
                              },
                            ),
                          ),
                          Container(width: 1, height: 32, color: const Color(0xFFD5C9BD)),
                          Expanded(
                            child: _interactiveStat(
                              label: 'ROASTERS',
                              count: '${uniqueRoasters.length}',
                              isSelected: _selectedStatFilter == 'roasters',
                              onTap: () {
                                setState(() {
                                  _selectedStatFilter =
                                      _selectedStatFilter == 'roasters' ? null : 'roasters';
                                });
                              },
                            ),
                          ),
                          Container(width: 1, height: 32, color: const Color(0xFFD5C9BD)),
                          Expanded(
                            child: _interactiveStat(
                              label: 'COFFEES',
                              count: '$totalCoffees',
                              isSelected: _selectedStatFilter == 'coffees',
                              onTap: () {
                                setState(() {
                                  _selectedStatFilter =
                                      _selectedStatFilter == 'coffees' ? null : 'coffees';
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // DYNAMIC DISPLAY SECTIONS
                    if (_selectedStatFilter == 'roasters') ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ROASTERS LOGGED',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: Color(0xFF806F63),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() => _selectedStatFilter = null),
                            child: const Text(
                              'Clear filter',
                              style: TextStyle(fontSize: 11, color: Color(0xFF5C4033), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (uniqueRoasters.isEmpty)
                        _emptyBox('No roasters recorded yet.')
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: uniqueRoasters.map((r) {
                            final count = _coffees.where((c) => c.roaster.trim().toLowerCase() == r.toLowerCase()).length;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE5DDD3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.storefront_outlined, size: 16, color: Color(0xFF5C4033)),
                                  const SizedBox(width: 6),
                                  Text(
                                    r,
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF2D211B)),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7F3EE),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF806F63)),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ] else if (_selectedStatFilter == 'coffees') ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ALL COFFEES (NEWEST FIRST)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: Color(0xFF806F63),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() => _selectedStatFilter = null),
                            child: const Text(
                              'Clear filter',
                              style: TextStyle(fontSize: 11, color: Color(0xFF5C4033), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_coffees.isEmpty)
                        _emptyBox('No coffees recorded yet.')
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _coffees.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final c = _coffees[i];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFE5DDD3)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.coffee,
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2D211B)),
                                      ),
                                      Text(
                                        c.roaster,
                                        style: const TextStyle(fontSize: 12, color: Color(0xFF4F7CAC), fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${c.recipes.length} methods',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF806F63)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'RECENT EXTRACTIONS',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                              color: Color(0xFF806F63),
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onNavigateToJournal,
                            child: const Text(
                              'Full Journal →',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF5C4033)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (_coffees.isEmpty)
                        _emptyBox('No brews logged yet. Tap "+ LOG NEW BREW" above to record your first recipe.')
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _coffees.take(4).length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final coffee = _coffees[i];
                            final latestRecipe = coffee.recipes.isNotEmpty ? coffee.recipes.first : null;

                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFE5DDD3)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          coffee.coffee,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                            color: Color(0xFF2D211B),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${coffee.roaster} ${latestRecipe != null ? "• ${latestRecipe.method}" : ""}',
                                          style: const TextStyle(fontSize: 12, color: Color(0xFF806F63), fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (latestRecipe != null && latestRecipe.rating > 0)
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded, size: 16, color: Color(0xFF5C4033)),
                                        const SizedBox(width: 3),
                                        Text(
                                          latestRecipe.rating.toStringAsFixed(1),
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF5C4033)),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _interactiveStat({
    required String label,
    required String count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: isSelected ? const Color(0xFF5C4033) : const Color(0xFF2D211B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: isSelected ? const Color(0xFF5C4033) : const Color(0xFF806F63),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5DDD3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF5C4033), size: 22),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2D211B)),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Color(0xFF806F63), fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyBox(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5DDD3)),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFF806F63), fontSize: 13),
      ),
    );
  }
}