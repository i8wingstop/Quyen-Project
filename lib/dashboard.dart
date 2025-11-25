import 'dart:io';
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'data_classes.dart';
import 'analytics_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  DashboardPageState createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  final db = DataBaseHelper();
  List<DiaryEntry> entries = [];
  int _selectedIndex = 0;

  final List<Widget> _pages = []; // will be initialized in initState

  @override
  void initState() {
    super.initState();
    _pages.add(buildDiaryPage()); // Home tab
    _pages.add(const Center(child: Text('BMI Page')));
    _pages.add(const Center(child: Text('Calories Page')));
    _pages.add(const Center(child: Text('Water Page')));
    _pages.add(const Center(child: Text('Profile Page')));
    _pages.add(const Center(child: Text('Recipes Page')));
    loadEntries();
  }

  Future<void> loadEntries() async {
    final loadedEntries = await db.retrieveDiaryEntries();
    if (!mounted) return;
    setState(() {
      entries = loadedEntries;
    });
  }

  Widget buildDiaryPage() {
    return Column(
      children: [
        Expanded(
          child: entries.isEmpty
              ? const Center(
                  child: Text(
                    'No diary entries yet. Take a photo to create an entry.',
                  ),
                )
              : ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    return ListTile(
                      leading: e.imagePath.isNotEmpty
                          ? Image.file(
                              File(e.imagePath),
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.fastfood),
                      title: Text(
                        e.comment.isEmpty ? '(no comment)' : e.comment,
                      ),
                      subtitle: Text(
                        '${DateTime.parse(e.timestamp).toLocal()} • ${e.calories} kcal',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          if (e.id != null) {
                            await db.deleteDiaryEntry(e.id!);
                            await AnalyticsService.logEvent('diary_delete');
                            if (!mounted) return;
                            loadEntries();
                          }
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _openCamera() async {
    await AnalyticsService.logEvent('open_camera');

    // Push to camera page and wait for result
    final result = await Navigator.pushNamed(context, '/camera');
    if (result == true) {
      // A new diary entry was created, reload
      loadEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Diary Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () async {
              final a = await AnalyticsService.getAnalytics();
              if (!mounted) return;
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Analytics'),
                  content: Text(a.toString()),
                ),
              );
            },
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _openCamera,
              child: const Icon(Icons.add_a_photo),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Diary'),
          BottomNavigationBarItem(
            icon: Icon(Icons.monitor_weight),
            label: 'BMI',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_fire_department),
            label: 'Calories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_drink),
            label: 'Water',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Recipes'),
        ],
      ),
    );
  }
}
