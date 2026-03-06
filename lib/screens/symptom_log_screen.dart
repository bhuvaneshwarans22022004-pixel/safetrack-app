import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:safetrack_app/auth_controller.dart';
import 'dart:convert';

class SymptomLogScreen extends StatefulWidget {
  const SymptomLogScreen({super.key});

  @override
  State<SymptomLogScreen> createState() => _SymptomLogScreenState();
}

class _SymptomLogScreenState extends State<SymptomLogScreen> {
  double _heartRate = 72;
  double _spo2 = 98;
  double _temperature = 36.6;
  final List<String> _selectedSymptoms = [];
  
  final List<Map<String, dynamic>> _allSymptoms = [
    {'name': 'Fatigue', 'icon': LucideIcons.cloudRain},
    {'name': 'Cough', 'icon': LucideIcons.wind},
    {'name': 'Fever', 'icon': LucideIcons.thermometer},
    {'name': 'Body Ache', 'icon': LucideIcons.activity},
    {'name': 'Nausea', 'icon': LucideIcons.droplets},
    {'name': 'Shortness of Breath', 'icon': LucideIcons.wind},
  ];

  bool _isSubmitting = false;

  Future<void> _submitLog() async {
    setState(() => _isSubmitting = true);
    
    final report = {
      "user_id": authController.userName ?? "Unknown User",
      "heart_rate": _heartRate.toInt(),
      "spo2": _spo2.toInt(),
      "blood_pressure": "120/80",
      "temperature": _temperature,
      "symptoms": _selectedSymptoms,
    };

    try {
      final baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:8000');
      final response = await http.post(
        Uri.parse('$baseUrl/report'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(report),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Log submitted successfully!')),
          );
          Navigator.pop(context);
        }
      } else {
        throw Exception("Failed to submit log");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e. Try using localhost if on Web/Desktop.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('New Symptom Log', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInLeft(
              child: Text(
                'Enter Your Vitals',
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),
            _buildVitalSlider('Heart Rate', _heartRate, 40, 180, 'bpm', (v) => setState(() => _heartRate = v)),
            _buildVitalSlider('SpO2', _spo2, 80, 100, '%', (v) => setState(() => _spo2 = v)),
            _buildVitalSlider('Temperature', _temperature, 35.0, 42.0, '°C', (v) => setState(() => _temperature = v)),
            
            const SizedBox(height: 32),
            FadeInLeft(
              delay: const Duration(milliseconds: 200),
              child: Text(
                'Symptoms Experienced',
                style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _allSymptoms.map((s) => _buildSymptomChip(s)).toList(),
            ),
            
            const SizedBox(height: 48),
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitLog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                    shadowColor: Colors.blueAccent.withAlpha(50),
                  ),
                  child: _isSubmitting 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Submit Daily Log', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalSlider(String title, double value, double min, double max, String unit, Function(double) onChange) {
    return FadeInUp(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('${value.toStringAsFixed(1)} $unit', 
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            activeColor: Colors.blueAccent,
            onChanged: onChange,
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomChip(Map<String, dynamic> symptom) {
    bool isSelected = _selectedSymptoms.contains(symptom['name']);
    return FilterChip(
      label: Text(symptom['name']),
      avatar: Icon(symptom['icon'], size: 18, color: isSelected ? Colors.white : Colors.grey),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedSymptoms.add(symptom['name']);
          } else {
            _selectedSymptoms.remove(symptom['name']);
          }
        });
      },
      selectedColor: Colors.blueAccent,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
