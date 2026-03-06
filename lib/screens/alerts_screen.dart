import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  List<dynamic> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  Future<void> _fetchAlerts() async {
    setState(() => _isLoading = true);
    final baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:8000');
    
    try {
      final response = await http.get(Uri.parse('$baseUrl/reports'));
      if (response.statusCode == 200) {
        final List<dynamic> allReports = jsonDecode(response.body);
        // Filter only critical/red alerts for this screen
        setState(() {
          _alerts = allReports.where((r) => 
            r['medical_analysis'] != null && 
            r['medical_analysis']['risk_level'].toString().startsWith('Red')
          ).toList();
        });
      }
    } catch (e) {
      debugPrint("Error fetching alerts: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Critical Health Alerts', 
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.red.shade800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: Colors.grey),
            onPressed: _fetchAlerts,
          ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.red))
        : _alerts.isEmpty 
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _alerts.length,
              itemBuilder: (context, index) {
                final alert = _alerts[index];
                return _buildAlertCard(alert, index);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.shieldCheck, size: 80, color: Colors.green.withAlpha(50)),
          const SizedBox(height: 16),
          Text('No Critical Alerts', 
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey)),
          const Text('All monitored systems are within stable ranges.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildAlertCard(dynamic alert, int index) {
    final analysis = alert['medical_analysis'];
    final timestamp = DateTime.parse(alert['timestamp']);
    
    return FadeInUp(
      delay: Duration(milliseconds: 100 * index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.red.shade100, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withAlpha(10),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.alertTriangle, color: Colors.red, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      alert['user_id'] ?? 'Unknown Patient',
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red.shade900),
                    ),
                  ],
                ),
                Text(
                  '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              analysis['status_summary'] ?? 'Urgent medical attention required.',
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                _buildVitalTag('HR: ${alert['heart_rate']}', Colors.red),
                _buildVitalTag('SpO2: ${alert['spo2']}%', Colors.blue),
                _buildVitalTag('Score: ${analysis['recovery_score']}', Colors.deepPurple),
              ],
            ),
            if (analysis['medical_alerts'] != null) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: (analysis['medical_alerts'] as List).map((msg) => 
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                        Expanded(child: Text(msg.toString(), style: const TextStyle(fontSize: 13, color: Colors.black87))),
                      ],
                    ),
                  )
                ).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVitalTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
