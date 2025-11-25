// waterlog.dart
import 'package:flutter/material.dart';
import 'shared_preferences_helper.dart';
import 'analytics_service.dart';

class WaterLogPage extends StatefulWidget {
  const WaterLogPage({Key? key}) : super(key: key);
  @override
  _WaterLogPageState createState() => _WaterLogPageState();
}

class _WaterLogPageState extends State<WaterLogPage> {
  int cupsToday = 0; // number of 250ml cups

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final map = await SharedPreferencesHelper.getDictionary('water_log');
    final today = DateTime.now().toIso8601String().split('T').first;
    cupsToday = map[today] ?? 0;
    setState(() {});
  }

  Future<void> _increment() async {
    final map = await SharedPreferencesHelper.getDictionary('water_log');
    final today = DateTime.now().toIso8601String().split('T').first;
    cupsToday++;
    map[today] = cupsToday;
    await SharedPreferencesHelper.saveDictionary('water_log', map);
    await AnalyticsService.logEvent('water_intake');
    setState(() {});
  }

  Future<void> _decrement() async {
    if (cupsToday > 0) {
      final map = await SharedPreferencesHelper.getDictionary('water_log');
      final today = DateTime.now().toIso8601String().split('T').first;
      cupsToday--;
      map[today] = cupsToday;
      await SharedPreferencesHelper.saveDictionary('water_log', map);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daily Water Intake'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Cups today (250ml):', style: TextStyle(fontSize: 18)),
            Text(
              '$cupsToday',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(onPressed: _decrement, child: Text('-')),
                SizedBox(width: 12),
                ElevatedButton(onPressed: _increment, child: Text('+')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
