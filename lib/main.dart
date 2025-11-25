// main.dart
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'theme.dart';
import 'dashboard.dart';
import 'camera_preview.dart';
import 'display_pictures_screen.dart';
import 'bmi.dart';
import 'calories.dart';
import 'waterlog.dart';
import 'profile.dart';
import 'recipes.dart';
import 'data_classes.dart';
import 'analytics_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Seed initial food list + recipes if not present
  final db = DataBaseHelper();
  final foods = await db.retrieveFoodList();
  if (foods.isEmpty) {
    final seed = [
      FoodItem(name: 'White Rice', caloriesPer100g: 130),
      FoodItem(name: 'Chicken Breast', caloriesPer100g: 165),
      FoodItem(name: 'Apple', caloriesPer100g: 52),
      FoodItem(name: 'Banana', caloriesPer100g: 89),
      FoodItem(name: 'Broccoli', caloriesPer100g: 34),
      FoodItem(name: 'Egg (whole)', caloriesPer100g: 155),
      FoodItem(name: 'Salmon', caloriesPer100g: 208),
      FoodItem(name: 'Bread (white)', caloriesPer100g: 265),
      FoodItem(name: 'Potato', caloriesPer100g: 77),
      FoodItem(name: 'Tofu', caloriesPer100g: 76),
    ];
    for (var f in seed) {
      await db.insertFoodItem(f);
    }
  }

  final r = await db.retrieveRecipes();
  if (r.isEmpty) {
    final seedR = [
      Recipe(
        title: 'Grilled Chicken Salad',
        description: 'Grilled chicken, mixed greens, olive oil.',
      ),
      Recipe(
        title: 'Oat Porridge with Fruits',
        description: 'Oats cooked with milk, topped with fruits.',
      ),
      Recipe(
        title: 'Steamed Vegetables',
        description: 'Broccoli, carrots and cauliflower steamed.',
      ),
      Recipe(
        title: 'Baked Salmon',
        description: 'Salmon with lemon and herbs.',
      ),
      Recipe(title: 'Quinoa Bowl', description: 'Quinoa, chickpeas, veggies.'),
      Recipe(
        title: 'Fruit Smoothie',
        description: 'Blend banana, berries and yogurt.',
      ),
      Recipe(
        title: 'Tofu Stir Fry',
        description: 'Stir fry tofu with vegetables and light soy.',
      ),
      Recipe(
        title: 'Egg White Omelette',
        description: 'Egg whites with spinach and tomato.',
      ),
      Recipe(
        title: 'Grilled Veg Wrap',
        description: 'Grilled vegetables in wholewheat wrap.',
      ),
      Recipe(
        title: 'Chia Pudding',
        description: 'Chia seeds soaked in milk with honey.',
      ),
    ];
    for (var rec in seedR) {
      await db.insertRecipe(rec);
    }
  }

  // Log app_open analytics
  await AnalyticsService.logEvent('app_open');

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Diary App',
      theme: appTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => DashboardPage(),
        '/camera': (context) => TakePictureScreenDiary(),
        '/display': (context) => DisplayPictureScreen(imagePath: ''),
        '/bmi': (context) => BMIScreen(),
        '/calories': (context) => CaloriesScreen(),
        '/water': (context) => WaterLogPage(),
        '/profile': (context) => ProfilePage(),
        '/recipes': (context) => RecipesPage(),
      },
    );
  }
}
