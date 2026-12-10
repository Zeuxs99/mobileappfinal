import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  List<Meal> _favorites = [];
  final _storage = FavoritesStorage();

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    try {
      final favorites = await _storage.loadFavorites();
      if (!mounted) return;
      setState(() => _favorites = favorites);
    } catch (_) {
      // Keep an empty favorites list if local storage is unavailable.
    }
  }

  Future<void> _toggleFavorite(Meal meal) async {
    final exists = _favorites.any((item) => item.id == meal.id);
    setState(() {
      if (exists) {
        _favorites.removeWhere((item) => item.id == meal.id);
      } else {
        _favorites = [meal, ..._favorites];
      }
    });
    await _storage.saveFavorites(_favorites);
  }

  bool _isFavorite(Meal meal) => _favorites.any((item) => item.id == meal.id);

  void _showAbout() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Savor Scout'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 38, child: Icon(Icons.restaurant, size: 38)),
            SizedBox(height: 12),
            Text('Student Name'),
            Text('Student ID'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        favorites: _favorites,
        isFavorite: _isFavorite,
        onToggleFavorite: _toggleFavorite,
      ),
      SearchScreen(
        favorites: _favorites,
        isFavorite: _isFavorite,
        onToggleFavorite: _toggleFavorite,
      ),
      FavoritesScreen(
        favorites: _favorites,
        isFavorite: _isFavorite,
        onToggleFavorite: _toggleFavorite,
      ),
    ];
    final titles = ['Savor Scout', 'Search Recipes', 'Favorites'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: [
          IconButton(
            tooltip: 'About',
            onPressed: _showAbout,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
