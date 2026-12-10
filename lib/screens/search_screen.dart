import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/loading_error.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final List<Meal> favorites;
  final bool Function(Meal meal) isFavorite;
  final Future<void> Function(Meal meal) onToggleFavorite;

  const SearchScreen({
    super.key,
    required this.favorites,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = MealApi();
  final _controller = TextEditingController();
  List<Meal>? _results;
  String? _error;
  bool _hasSearched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _hasSearched = true;
      _results = null;
      _error = null;
    });
    try {
      final results = await _api.searchMeals(name);
      if (!mounted) return;
      setState(() => _results = results);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error =
            'Could not search for recipes. Check your internet connection.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: 'Search by meal name',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: _search,
                icon: const Icon(Icons.arrow_forward),
              ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: _error != null
              ? ErrorView(message: _error!, onRetry: _search)
              : _results == null && _hasSearched
              ? const LoadingView()
              : _results == null
              ? const Center(child: Text('Enter a meal name to begin'))
              : _results!.isEmpty
              ? const Center(child: Text('No meals found. Try another name.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _results!.length,
                  itemBuilder: (context, index) {
                    final meal = _results![index];
                    return MealCard(
                      meal: meal,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MealDetailScreen(
                              mealId: meal.id,
                              isFavorite: widget.isFavorite,
                              onToggleFavorite: widget.onToggleFavorite,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
