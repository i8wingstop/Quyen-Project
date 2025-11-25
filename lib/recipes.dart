// recipes.dart
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'data_classes.dart';
import 'analytics_service.dart';

class RecipesPage extends StatefulWidget {
  const RecipesPage({Key? key}) : super(key: key);
  @override
  _RecipesPageState createState() => _RecipesPageState();
}

class _RecipesPageState extends State<RecipesPage> {
  final db = DataBaseHelper();
  List<Recipe> recipes = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    recipes = await db.retrieveRecipes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Healthy Recipes'),
      ),
      body: ListView.builder(
        itemCount: recipes.length,
        itemBuilder: (_, i) {
          final r = recipes[i];
          return ListTile(
            title: Text(r.title),
            subtitle: Text(r.description),
            onTap: () async {
              await AnalyticsService.logEvent('recipe_view');
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(r.title),
                  content: Text(r.description),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
