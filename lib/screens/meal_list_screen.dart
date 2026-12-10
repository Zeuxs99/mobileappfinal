import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/loading_error.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String category;
  final List<Meal> favorites;
  final bool Function(Meal meal) isFavorite;
  final Future<void> Function(Meal meal) onToggleFavorite;

  const MealListScreen({
    super.key,
    required this.category,
    required this.favorites,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final _api = MealApi();
  List<Meal>? _meals;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _meals = null;
      _error = null;
    });
    try {
      final meals = await _api.fetchMealsByCategory(widget.category);
      if (!mounted) return;
      setState(() => _meals = meals);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error =
            'Could not load ${widget.category} meals. Check your internet connection.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: _error != null
          ? ErrorView(message: _error!, onRetry: _load)
          : _meals == null
          ? const LoadingView()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(8),
                itemCount: _meals!.length,
                itemBuilder: (context, index) {
                  final meal = _meals![index];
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
    );
  }
}
