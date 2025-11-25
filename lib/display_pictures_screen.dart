// display_pictures_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'shared_preferences_helper.dart';
import 'database_helper.dart';
import 'data_classes.dart';
import 'analytics_service.dart';

class DisplayPictureScreen extends StatefulWidget {
  final String imagePath;
  DisplayPictureScreen({required this.imagePath});

  @override
  _DisplayPictureScreenState createState() =>
      _DisplayPictureScreenState(imagePath: imagePath);
}

class _DisplayPictureScreenState extends State<DisplayPictureScreen> {
  final String imagePath;

  _DisplayPictureScreenState({required this.imagePath});

  Widget displayedImage = Container();
  Map<String, dynamic> myAppImagePaths = {};

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    myAppImagePaths = await SharedPreferencesHelper.getDictionary(
      'myAppImagePaths',
    );

    setState(() {
      displayedImage = displayImage(imagePath);
    });
  }

  Widget displayImage(String path) {
    File imageFile = File(path);

    Container emptyPath = Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'No Image Selected!',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );

    if (imageFile.existsSync()) {
      return Container(
        height: 300,
        child: Image.file(
          imageFile,
          fit: BoxFit.cover,
        ),
      );
    } else if (myAppImagePaths.isEmpty) {
      return emptyPath;
    } else {
      if (File(myAppImagePaths.values.first).existsSync()) {
        return Container(
          height: 300,
          child: Image.file(
            File(myAppImagePaths.values.first),
            fit: BoxFit.cover,
          ),
        );
      } else {
        return emptyPath;
      }
    }
  }

  void handleImagePressed(String path) {
    setState(() {
      displayedImage = displayImage(path);
    });
  }

  // ------------------------
  // CREATE DIARY ENTRY LOGIC
  // ------------------------
  Future<void> createDiaryEntry() async {
    if (imagePath.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("No image selected!")));
      return;
    }

    String comment = "";
    String caloriesStr = "0";

    // Input dialog
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text("Create Diary Entry"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: "Comment"),
                onChanged: (v) => comment = v,
              ),
              TextField(
                decoration: InputDecoration(labelText: "Calories"),
                keyboardType: TextInputType.number,
                onChanged: (v) => caloriesStr = v,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.pop(ctx),
            ),
            TextButton(
              child: Text("Save"),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        );
      },
    );

    int calories = int.tryParse(caloriesStr) ?? 0;

    // Save into SQLite DB
    final db = DataBaseHelper();
    final entry = DiaryEntry(
      imagePath: imagePath,
      comment: comment,
      calories: calories,
      timestamp: DateTime.now().toIso8601String(),
    );

    await db.insertDiaryEntry(entry);
    await AnalyticsService.logEvent("diary_entry_created");

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Diary entry saved!")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Display the Picture'),
      ),
      body: Center(
        child: Column(
          children: [
            displayedImage,

            // --------------------
            // BUTTONS SECTION
            // --------------------
            SizedBox(height: 10),

            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/camera');
              },
              child: Text('Take Another Picture'),
            ),

            SizedBox(height: 10),

            ElevatedButton(
              onPressed: createDiaryEntry,
              child: Text("Create Diary Entry"),
            ),

            SizedBox(height: 10),

            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                ),
                itemCount: myAppImagePaths.length,
                itemBuilder: (BuildContext context, int index) {
                  String key = myAppImagePaths.keys.elementAt(index);
                  String img = myAppImagePaths[key]!;

                  return GestureDetector(
                    onTap: () => handleImagePressed(img),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.0),
                        image: DecorationImage(
                          image: FileImage(File(img)),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
