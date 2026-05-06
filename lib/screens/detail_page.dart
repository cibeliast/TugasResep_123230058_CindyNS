import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive/hive.dart';
import '../models/recipe.dart';

class DetailPage extends StatefulWidget {
  final String idMeal;
  const DetailPage({super.key, required this.idMeal});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map mealDetail = {};
  bool isLoading = true;
  late Box<Recipe> favoriteBox;

  @override
  void initState() {
    super.initState();
    favoriteBox = Hive.box<Recipe>('favorites');
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    final response = await http.get(Uri.parse('https://www.themealdb.com/api/json/v1/1/lookup.php?i=${widget.idMeal}')); // Fetch menggunakan ID[cite: 2]
    if (response.statusCode == 200) {
      setState(() {
        mealDetail = json.decode(response.body)['meals'][0];
        isLoading = false;
      });
    }
  }

  void toggleFavorite() {
    if (isFavorite()) {
      favoriteBox.delete(widget.idMeal); // Hapus jika sudah favorit[cite: 2]
    } else {
      favoriteBox.put(widget.idMeal, Recipe(
        idMeal: mealDetail['idMeal'],
        strMeal: mealDetail['strMeal'],
        strMealThumb: mealDetail['strMealThumb'],
      )); // Simpan ke Hive[cite: 1]
    }
    setState(() {});
  }

  bool isFavorite() => favoriteBox.containsKey(widget.idMeal);

  List<String> getIngredients() {
    List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      String? ingredient = mealDetail['strIngredient$i'];
      String? measure = mealDetail['strMeasure$i'];
      if (ingredient != null && ingredient.isNotEmpty) {
        ingredients.add('$ingredient ${measure != null ? "($measure)" : ""}');
      }
    }
    return ingredients;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Theme.of(context).primaryColor),
        ),
      );
    }

    final ingredients = getIngredients();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 350,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    mealDetail['strMealThumb'],
                    fit: BoxFit.cover,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black26,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            backgroundColor: Theme.of(context).primaryColor,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mealDetail['strMeal'],
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${mealDetail['strCategory']} • ${mealDetail['strArea']}',
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        onPressed: toggleFavorite,
                        icon: Icon(isFavorite() ? Icons.favorite : Icons.favorite_border),
                        style: IconButton.styleFrom(
                          backgroundColor: isFavorite() ? Colors.red.shade50 : Colors.grey.shade100,
                          foregroundColor: isFavorite() ? Colors.red : Colors.grey,
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Ingredients',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: ingredients.length,
                    padding: EdgeInsets.zero,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              ingredients[index],
                              style: const TextStyle(fontSize: 16, color: Colors.black87),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 32),
                  const Text(
                    'Cooking Instructions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    mealDetail['strInstructions'],
                    style: const TextStyle(fontSize: 16, height: 1.8, color: Colors.black87),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}