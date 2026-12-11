import 'package:flutter/material.dart';

import 'config.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'screens/search_screen.dart';
import 'services/meal_api.dart';
import 'widgets/about_dialog.dart';

void main() {
  runApp(const RecipeExplorerApp());
}

/// Root widget. It is stateful only to remember light / dark mode (bonus).
class RecipeExplorerApp extends StatefulWidget {
  const RecipeExplorerApp({super.key});

  @override
  State<RecipeExplorerApp> createState() => _RecipeExplorerAppState();
}

class _RecipeExplorerAppState extends State<RecipeExplorerApp> {
  bool _dark = false;

  // Personal color theme: change seedColor to make the app yours.
  static const Color _seed = Color(0xFF9572E);

  ThemeData _theme(Brightness brightness) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
        scaffoldBackgroundColor: const Color(0xFFFFC0CB),
      );


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: RootScreen(
        isDark: _dark,
        onToggleDark: () => setState(() => _dark = !_dark),
      ),
    );
  }
}

/// Holds the app bar and the bottom navigation bar with the three tabs.
class RootScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleDark;

  const RootScreen({super.key, required this.isDark, required this.onToggleDark});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;
  bool _loadingRandom = false;

  // IndexedStack keeps every tab alive, so switching tabs keeps your place.
  final List<Widget> _tabs = const [
    HomeScreen(),
    SearchScreen(),
    FavoritesScreen(),
  ];

  final List<String> _titles = const [appName, 'Search', 'Favorites'];

  /// Bonus: open a random recipe.
  Future<void> _openRandomMeal() async {
    if (_loadingRandom) return;
    setState(() => _loadingRandom = true);
    try {
      final meal = await MealApi().fetchRandomMeal();
      if (!mounted) return;
      if (meal != null) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loadingRandom = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Random meal',
            icon: const Icon(Icons.casino),
            onPressed: _openRandomMeal,
          ),
          IconButton(
            tooltip: 'Dark mode',
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleDark,
          ),
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: () => showAboutAppDialog(context),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
        ],
      ),
    );
  }
}
