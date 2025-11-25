// calories.dart
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'data_classes.dart';
import 'analytics_service.dart';

class CaloriesScreen extends StatefulWidget {
  const CaloriesScreen({Key? key}) : super(key: key);
  @override
  _CaloriesScreenState createState() => _CaloriesScreenState();
}

class _CaloriesScreenState extends State<CaloriesScreen> {
  final db = DataBaseHelper();
  List<FoodItem> foods = [];
  FoodItem? selectedFood;
  double grams = 100;
  int resultCalories = 0;

  @override
  void initState() {
    super.initState();
    loadFoodList();
  }

  Future<void> loadFoodList() async {
    foods = await db.retrieveFoodList();
    if (foods.isNotEmpty) selectedFood = foods.first;
    setState(() {});
  }

  void calculate() async {
    if (selectedFood == null) return;
    resultCalories = ((selectedFood!.caloriesPer100g / 100) * grams).round();
    await AnalyticsService.logEvent('calories_calc');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calories Calculator'),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            DropdownButton<FoodItem>(
              isExpanded: true,
              value: selectedFood,
              items: foods.map((f) {
                return DropdownMenuItem(
                  value: f,
                  child: Text('${f.name} (${f.caloriesPer100g} kcal/100g)'),
                );
              }).toList(),
              onChanged: (v) => setState(() => selectedFood = v),
            ),
            TextFormField(
              initialValue: '100',
              decoration: InputDecoration(labelText: 'Grams'),
              keyboardType: TextInputType.number,
              onChanged: (v) => grams = double.tryParse(v) ?? grams,
            ),
            SizedBox(height: 12),
            ElevatedButton(onPressed: calculate, child: Text('Calculate')),
            SizedBox(height: 12),
            Text(
              'Result: $resultCalories kcal',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
