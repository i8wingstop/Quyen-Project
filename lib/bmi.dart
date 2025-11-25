// bmi.dart
import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'data_classes.dart';
import 'analytics_service.dart';

class BMIScreen extends StatefulWidget {
  const BMIScreen({Key? key}) : super(key: key);
  @override
  _BMIScreenState createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  final _formKey = GlobalKey<FormState>();
  double heightCm = 170;
  double weightKg = 70;
  Profile? profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final db = DataBaseHelper();
    profile = await db.retrieveProfile();
    if (profile != null) {
      heightCm = profile!.heightCm;
      weightKg = profile!.weightKg;
      setState(() {});
    }
  }

  String _bmiCategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('BMI Calculator'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    initialValue: heightCm.toString(),
                    decoration: InputDecoration(labelText: 'Height (cm)'),
                    keyboardType: TextInputType.number,
                    onSaved: (v) =>
                        heightCm = double.tryParse(v ?? '') ?? heightCm,
                  ),
                  TextFormField(
                    initialValue: weightKg.toString(),
                    decoration: InputDecoration(labelText: 'Weight (kg)'),
                    keyboardType: TextInputType.number,
                    onSaved: (v) =>
                        weightKg = double.tryParse(v ?? '') ?? weightKg,
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      _formKey.currentState!.save();
                      await AnalyticsService.logEvent('bmi_calculated');
                      double heightM = heightCm / 100;
                      double bmi = weightKg / (heightM * heightM);
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text('BMI Result'),
                          content: Text(
                            'BMI: ${bmi.toStringAsFixed(1)}\nCategory: ${_bmiCategory(bmi)}',
                          ),
                        ),
                      );
                    },
                    child: Text('Calculate BMI'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
