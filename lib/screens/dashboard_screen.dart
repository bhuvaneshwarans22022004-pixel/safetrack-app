import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:safetrack_app/screens/symptom_log_screen.dart';
import 'package:safetrack_app/screens/alerts_screen.dart';
import 'package:safetrack_app/auth_controller.dart';
import 'package:safetrack_app/screens/camera_scan_screen.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:safetrack_app/services/biometric_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _insights;
  bool _isLoadingInsights = true;

  @override
  void initState() {
    super.initState();
    _fetchCoreInsights();
  }

  Future<void> _fetchCoreInsights() async {
    try {
      final baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:8000');
      final response = await http.get(Uri.parse('$baseUrl/core/insights'));
      if (response.statusCode == 200) {
        setState(() {
          _insights = jsonDecode(response.body);
          _isLoadingInsights = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching insights: $e");
      setState(() => _isLoadingInsights = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchCoreInsights,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 32),
                _buildCoreInsights(isDark),
                _buildAnomalyAlerts(isDark),
                const SizedBox(height: 32),
                _buildDailyQuote(isDark),
                const SizedBox(height: 32),
                _buildSymptomPrompt(context),
                const SizedBox(height: 32),
                _buildSectionHeader('Health Vitals', 'Live'),
                const SizedBox(height: 16),
                _buildVitalsGrid(isDark),
                const SizedBox(height: 32),
                _buildSectionHeader('Recovery Trend', 'Weekly'),
                const SizedBox(height: 16),
                _buildRecoveryChart(isDark),
                const SizedBox(height: 32),
                _buildSectionHeader('Recent Activity', 'View All'),
                const SizedBox(height: 16),
                _buildRecentActivity(isDark),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCoreInsights(bool isDark) {
    if (_isLoadingInsights) {
      return Container(
        height: 100,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.withAlpha(10),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_insights == null) return const SizedBox();

    return FadeInRight(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.deepPurpleAccent.withAlpha(10),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.deepPurpleAccent.withAlpha(30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.activity, color: Colors.deepPurpleAccent, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'System Core Intelligence',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurpleAccent,
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () async {
                    // Authorized Export
                    final auth = await biometricService.authenticate(
                      'Authorize Clinical Report Export'
                    );
                    if (auth) {
                      final baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:8000');
                      final url = Uri.parse('$baseUrl/core/report/weekly');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.deepPurpleAccent.withAlpha(20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(LucideIcons.fileText, color: Colors.deepPurpleAccent, size: 14),
                        SizedBox(width: 6),
                        Text('Export PDF', style: TextStyle(color: Colors.deepPurpleAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInsightMetric('Health Index', '${_insights!['system_health_index']}%', LucideIcons.shield),
                _buildInsightMetric('Impending', '${_insights!['impending_failure_forecast']}', LucideIcons.shieldAlert),
                _buildInsightMetric('Pred. Recov.', '${_insights!['predicted_recovery_rate']}', LucideIcons.trendingUp),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnomalyAlerts(bool isDark) {
    final anomalies = _insights?['anomalies'] as List?;
    if (anomalies == null || anomalies.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Row(
          children: [
            const Icon(LucideIcons.zap, color: Colors.orange, size: 20),
            const SizedBox(width: 8),
            Text(
              'Special Oversight Required',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange.shade800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...anomalies.map((a) => FadeInLeft(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.withAlpha(30)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.orange.withAlpha(30), shape: BoxShape.circle),
                  child: const Icon(LucideIcons.trendingDown, color: Colors.orange, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Patient ${a['user_id']}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getForecastColor(a['forecast']).withAlpha(40),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              a['forecast'] ?? 'Unstable',
                              style: TextStyle(
                                color: _getForecastColor(a['forecast']),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Score drop: -${a['score_drop']} pts',
                        style: TextStyle(color: Colors.orange.shade800, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        a['status'] ?? 'Condition deteriorating rapidly.',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )).toList(),
      ],
    );
  }

  Color _getForecastColor(String? forecast) {
    switch (forecast) {
      case 'Stable': return Colors.green;
      case 'Declining': return Colors.orange;
      case 'Unstable': return Colors.red;
      case 'Grave': return Colors.deepPurple;
      default: return Colors.blue;
    }
  }

  Widget _buildInsightMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          action,
          style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildDailyQuote(bool isDark) {
    return FadeIn(
      delay: const Duration(milliseconds: 100),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withAlpha(10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blueAccent.withAlpha(20)),
        ),
        child: Row(
          children: [
            const Icon(LucideIcons.sparkles, color: Colors.blueAccent, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '"Health is the greatest wealth. Keep pushing!"',
                style: GoogleFonts.outfit(
                  fontStyle: FontStyle.italic,
                  color: isDark ? Colors.blue.shade200 : Colors.blue.shade900,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return FadeInDown(
      duration: const Duration(milliseconds: 500),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.blueAccent,
                  shape: BoxShape.circle,
                ),
                child: const CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11'),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                  ),
                  Text(
                    authController.userName ?? 'User',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AlertsScreen()),
                    );
                  },
                  icon: const Icon(LucideIcons.bell, size: 24, color: Colors.grey),
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  height: 10,
                  width: 10,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomPrompt(BuildContext context) {
    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3B82F6).withAlpha(60),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(40),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(LucideIcons.clipboardCheck, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily Health Check',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'How are you feeling today?',
                        style: TextStyle(color: Colors.white.withAlpha(180), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SymptomLogScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1D4ED8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Log Manually', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const VitalsScanScreen()),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white, width: 2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(LucideIcons.camera, size: 18),
                          const SizedBox(width: 8),
                          const Text('AI Scan', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalsGrid(bool isDark) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildVitalCard('Heart Rate', '72', 'bpm', LucideIcons.heart, Colors.redAccent, isDark),
        _buildVitalCard('SpO2', '98', '%', LucideIcons.droplets, Colors.blueAccent, isDark),
        _buildVitalCard('Early Warning', '2', '/10', LucideIcons.shieldAlert, Colors.deepPurpleAccent, isDark),
        _buildVitalCard('Temp', '36.6', '°C', LucideIcons.thermometer, Colors.greenAccent, isDark),
      ],
    );
  }

  Widget _buildVitalCard(String title, String value, String unit, IconData icon, Color color, bool isDark) {
    return FadeIn(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withAlpha(10),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withAlpha(25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 24),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: color.withAlpha(30), shape: BoxShape.circle),
                  child: Icon(LucideIcons.trendingUp, size: 12, color: color),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      TextSpan(
                        text: ' $unit',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecoveryChart(bool isDark) {
    return FadeInUp(
      child: Container(
        height: 220,
        padding: const EdgeInsets.fromLTRB(10, 24, 24, 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDark ? Colors.white.withAlpha(10) : Colors.grey.shade100),
        ),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) => FlLine(
                color: isDark ? Colors.white.withAlpha(10) : Colors.grey.withAlpha(20),
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    if (value.toInt() >= 0 && value.toInt() < days.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(days[value.toInt()], style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  const FlSpot(0, 30),
                  const FlSpot(1, 45),
                  const FlSpot(2, 40),
                  const FlSpot(3, 65),
                  const FlSpot(4, 55),
                  const FlSpot(5, 75),
                  const FlSpot(6, 70),
                ],
                isCurved: true,
                color: Colors.blueAccent,
                barWidth: 4,
                isStrokeCapRound: true,
                dotData: FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      Colors.blueAccent.withAlpha(40),
                      Colors.blueAccent.withAlpha(0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivity(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white.withAlpha(10) : Colors.grey.shade100),
      ),
      child: Column(
        children: [
          _buildActivityItem('Symptom Logged', '2 hours ago', LucideIcons.checkCircle, Colors.green),
          Divider(height: 1, color: isDark ? Colors.white.withAlpha(5) : Colors.grey.shade50),
          _buildActivityItem('Vitals Alert', '5 hours ago', LucideIcons.alertCircle, Colors.orange),
          Divider(height: 1, color: isDark ? Colors.white.withAlpha(5) : Colors.grey.shade50),
          _buildActivityItem('Doc Appointment', 'Yesterday', LucideIcons.calendar, Colors.blue),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String title, String time, IconData icon, Color color) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      trailing: const Icon(LucideIcons.chevronRight, color: Colors.grey, size: 16),
      onTap: () {},
    );
  }
}
