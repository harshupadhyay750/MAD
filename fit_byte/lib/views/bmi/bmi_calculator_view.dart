import 'package:flutter/material.dart';

class BMICalculatorView extends StatefulWidget {
  const BMICalculatorView({super.key});

  @override
  State<BMICalculatorView> createState() => _BMICalculatorViewState();
}

class _BMICalculatorViewState extends State<BMICalculatorView> {
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  double? _bmiResult;
  String _bmiCategory = '';

  void _calculateBMI() {
    double height = double.tryParse(_heightController.text) ?? 0;
    double weight = double.tryParse(_weightController.text) ?? 0;

    if (height > 0 && weight > 0) {
      // BMI = weight (kg) / [height (m)]^2
      double heightInMeters = height / 100;
      setState(() {
        _bmiResult = weight / (heightInMeters * heightInMeters);
        if (_bmiResult! < 18.5) {
          _bmiCategory = 'Underweight';
        } else if (_bmiResult! < 25) {
          _bmiCategory = 'Normal';
        } else if (_bmiResult! < 30) {
          _bmiCategory = 'Overweight';
        } else {
          _bmiCategory = 'Obese';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BMI Calculator')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Height (cm)',
                prefixIcon: Icon(Icons.height),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                prefixIcon: Icon(Icons.monitor_weight_outlined),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _calculateBMI,
              child: const Text('Calculate BMI'),
            ),
            if (_bmiResult != null) ...[
              const SizedBox(height: 40),
              Text(
                'Your BMI',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                _bmiResult!.toStringAsFixed(1),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                _bmiCategory,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: _getCategoryColor(),
                    ),
              ),
              const SizedBox(height: 24),
              _buildSuggestions(),
            ],
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (_bmiCategory) {
      case 'Normal': return Colors.green;
      case 'Underweight': return Colors.orange;
      case 'Overweight': return Colors.orange;
      case 'Obese': return Colors.red;
      default: return Colors.black;
    }
  }

  Widget _buildSuggestions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Suggestion: Maintain a balanced diet and regular exercise to stay within the healthy BMI range.',
        textAlign: TextAlign.center,
      ),
    );
  }
}
