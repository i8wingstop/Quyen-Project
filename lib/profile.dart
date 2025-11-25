// profile.dart
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'data_classes.dart';
import 'analytics_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final db = DataBaseHelper();
  String name = '';
  int age = 20;
  double heightCm = 170;
  double weightKg = 70;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await db.retrieveProfile();
    if (p != null) {
      name = p.name;
      age = p.age;
      heightCm = p.heightCm;
      weightKg = p.weightKg;
      setState(() {});
    }
  }

  Future<void> _save() async {
    final prof = Profile(
      name: name,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
    );
    await db.insertOrUpdateProfile(prof);
    await AnalyticsService.logEvent('profile_saved');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Profile saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: name,
                decoration: InputDecoration(labelText: 'Name'),
                onSaved: (v) => name = v ?? name,
              ),
              TextFormField(
                initialValue: age.toString(),
                decoration: InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
                onSaved: (v) => age = int.tryParse(v ?? '') ?? age,
              ),
              TextFormField(
                initialValue: heightCm.toString(),
                decoration: InputDecoration(labelText: 'Height (cm)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => heightCm = double.tryParse(v ?? '') ?? heightCm,
              ),
              TextFormField(
                initialValue: weightKg.toString(),
                decoration: InputDecoration(labelText: 'Weight (kg)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => weightKg = double.tryParse(v ?? '') ?? weightKg,
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  _formKey.currentState!.save();
                  _save();
                },
                child: Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
