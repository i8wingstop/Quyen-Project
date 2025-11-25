// data_classes.dart

// ------------------------------
// Diary Entry Model
// ------------------------------
class DiaryEntry {
  int? id; // nullable because DB auto-increments
  final String imagePath; // MUST always have value
  final String comment; // MUST always have value
  final int calories; // MUST always have value
  final String timestamp; // MUST always have value

  DiaryEntry({
    this.id,
    required this.imagePath,
    required this.comment,
    required this.calories,
    required this.timestamp,
  });

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'],
      imagePath: map['imagePath'],
      comment: map['comment'],
      calories: map['calories'],
      timestamp: map['timestamp'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'comment': comment,
      'calories': calories,
      'timestamp': timestamp,
    };
  }
}

// ------------------------------
// Food Item Model
// ------------------------------
class FoodItem {
  int? id;
  final String name;
  final int caloriesPer100g;

  FoodItem({
    this.id,
    required this.name,
    required this.caloriesPer100g,
  });

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'],
      name: map['name'],
      caloriesPer100g: map['caloriesPer100g'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'caloriesPer100g': caloriesPer100g,
    };
  }
}

// ------------------------------
// Recipe Model
// ------------------------------
class Recipe {
  int? id;
  final String title;
  final String description;

  Recipe({
    this.id,
    required this.title,
    required this.description,
  });

  factory Recipe.fromMap(Map<String, dynamic> map) {
    return Recipe(
      id: map['id'],
      title: map['title'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
    };
  }
}

// ------------------------------
// Profile Model
// ------------------------------
class Profile {
  int? id;
  final String name;
  final int age;
  final double heightCm;
  final double weightKg;

  Profile({
    this.id,
    required this.name,
    required this.age,
    required this.heightCm,
    required this.weightKg,
  });

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      heightCm: map['heightCm'],
      weightKg: map['weightKg'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'heightCm': heightCm,
      'weightKg': weightKg,
    };
  }
}
