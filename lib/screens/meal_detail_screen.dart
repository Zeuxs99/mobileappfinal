import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/loading_error.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final bool Function(Meal meal) isFavorite;
  final Future<void> Function(Meal meal) onToggleFavorite;

  const MealDetailScreen({
    super.key,
    required this.mealId,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final _api = MealApi();
  Meal? _meal;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _meal = null;
      _error = null;
    });
    try {
      final meal = await _api.fetchMealDetail(widget.mealId);
      if (!mounted) return;
      setState(() => _meal = meal);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error =
            'Could not load this recipe. Check your internet connection.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_meal?.name ?? 'Recipe'),
        actions: [
          if (_meal != null)
            IconButton(
              tooltip: widget.isFavorite(_meal!)
                  ? 'Remove from favorites'
                  : 'Add to favorites',
              onPressed: () async {
                await widget.onToggleFavorite(_meal!);
                if (mounted) setState(() {});
              },
              icon: Icon(
                widget.isFavorite(_meal!)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
            ),
        ],
      ),
      body: _error != null
          ? ErrorView(message: _error!, onRetry: _load)
          : _meal == null
          ? const LoadingView()
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(
                    _meal!.thumbnail,
                    width: double.infinity,
                    height: 260,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(height: 260),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _meal!.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            Chip(label: Text(_meal!.category)),
                            Chip(label: Text(_meal!.area)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Ingredients',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        for (final ingredient in _meal!.ingredients)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• '),
                                Expanded(child: Text(ingredient)),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          'Instructions',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(_meal!.instructions),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
