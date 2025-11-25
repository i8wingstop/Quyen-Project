// database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'data_classes.dart';

class DataBaseHelper {
  // ------------------------
  // INITIALIZE DATABASE
  // ------------------------
  Future<Database> initializedDB() async {
    // Get device's DB path
    String dbPath = await getDatabasesPath();

    // Open or create DB
    return openDatabase(
      join(dbPath, "food_diary.db"),
      version: 1,
      onCreate: (Database db, int version) async {
        // ------------------------
        // Create Diary Table
        // ------------------------
        await db.execute('''
          CREATE TABLE Diary (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            imagePath TEXT NOT NULL,
            comment TEXT NOT NULL,
            calories INTEGER NOT NULL,
            timestamp TEXT NOT NULL
          )
        ''');

        // ------------------------
        // Create Food List Table
        // ------------------------
        await db.execute('''
          CREATE TABLE FoodList (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            caloriesPer100g INTEGER NOT NULL
          )
        ''');

        // ------------------------
        // Create Recipes Table
        // ------------------------
        await db.execute('''
          CREATE TABLE Recipes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL
          )
        ''');

        // ------------------------
        // Create Profile Table
        // ------------------------
        await db.execute('''
          CREATE TABLE Profile (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            age INTEGER NOT NULL,
            heightCm REAL NOT NULL,
            weightKg REAL NOT NULL
          )
        ''');
      },
    );
  }

  // ------------------------
  // DIARY CRUD
  // ------------------------

  Future<int> insertDiaryEntry(DiaryEntry entry) async {
    final db = await initializedDB();
    return db.insert(
      "Diary",
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DiaryEntry>> retrieveDiaryEntries() async {
    final db = await initializedDB();
    final List<Map<String, dynamic>> result = await db.query(
      "Diary",
      orderBy: "id DESC",
    );
    return result.map((e) => DiaryEntry.fromMap(e)).toList();
  }

  Future<void> deleteDiaryEntry(int id) async {
    final db = await initializedDB();
    await db.delete("Diary", where: "id = ?", whereArgs: [id]);
  }

  // ------------------------
  // FOOD LIST CRUD
  // ------------------------

  Future<int> insertFoodItem(FoodItem item) async {
    final db = await initializedDB();
    return db.insert(
      "FoodList",
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FoodItem>> retrieveFoodList() async {
    final db = await initializedDB();
    final List<Map<String, dynamic>> result = await db.query(
      "FoodList",
      orderBy: "name ASC",
    );
    return result.map((e) => FoodItem.fromMap(e)).toList();
  }

  Future<void> deleteFoodItem(int id) async {
    final db = await initializedDB();
    await db.delete("FoodList", where: "id = ?", whereArgs: [id]);
  }

  // ------------------------
  // RECIPES CRUD
  // ------------------------

  Future<int> insertRecipe(Recipe recipe) async {
    final db = await initializedDB();
    return db.insert(
      "Recipes",
      recipe.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Recipe>> retrieveRecipes() async {
    final db = await initializedDB();
    final List<Map<String, dynamic>> result = await db.query(
      "Recipes",
      orderBy: "title ASC",
    );
    return result.map((e) => Recipe.fromMap(e)).toList();
  }

  // ------------------------
  // PROFILE CRUD
  // ------------------------

  Future<int> insertOrUpdateProfile(Profile profile) async {
    final db = await initializedDB();

    // Check if a row exists
    final List<Map<String, dynamic>> result = await db.query(
      "Profile",
      limit: 1,
    );

    if (result.isEmpty) {
      return db.insert("Profile", profile.toMap());
    } else {
      int id = result.first["id"];
      return db.update(
        "Profile",
        profile.toMap(),
        where: "id = ?",
        whereArgs: [id],
      );
    }
  }

  Future<Profile?> retrieveProfile() async {
    final db = await initializedDB();
    final List<Map<String, dynamic>> result = await db.query(
      "Profile",
      limit: 1,
    );

    if (result.isEmpty) return null;
    return Profile.fromMap(result.first);
  }

  // ------------------------
  // CLEAR DATABASE (useful for testing)
  // ------------------------

  Future<void> clearAllData() async {
    final db = await initializedDB();
    await db.delete("Diary");
    await db.delete("FoodList");
    await db.delete("Recipes");
    await db.delete("Profile");
  }
}
