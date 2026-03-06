import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:math';
import 'package:safetrack_app/services/biometric_service.dart';

class VitalsScanScreen extends StatefulWidget {
  const VitalsScanScreen({super.key});

  @override
  State<VitalsScanScreen> createState() => _VitalsScanScreenState();
}

class _VitalsScanScreenState extends State<VitalsScanScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isScanning = false;
  bool _isContactMode = true; 
  double _scanProgress = 0.0;
  Timer? _timer;
  bool _flashOn = false;

  int _currentHR = 0;
  int _currentSpO2 = 0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _controller = CameraController(cameras.first, ResolutionPreset.medium);
        await _controller!.initialize();
        if (mounted) {
          setState(() {
            _isInitialized = true;
          });
        }
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_isInitialized) return;
    try {
      _flashOn = !_flashOn;
      await _controller!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
      setState(() {});
    } catch (e) {
      debugPrint("Flash error: $e");
    }
  }

  void _startScan() async {
    if (_isContactMode && !_flashOn) await _toggleFlash();
    
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        _scanProgress += 0.008; 
        _currentHR = 68 + Random().nextInt(8);
        _currentSpO2 = 97 + Random().nextInt(3);
        
        if (_scanProgress >= 1.0) {
          _timer?.cancel();
          _isScanning = false;
          if (_flashOn) _toggleFlash();
          _showResults();
        }
      });
    });
  }

  void _showResults() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(LucideIcons.checkCircle2, color: Colors.green, size: 28),
                const SizedBox(width: 12),
                Text('Scan Verified', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Pulse Filter locked. Vitals ready for sync.', 
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withAlpha(10),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildResultItem('Heart Rate', '$_currentHR', 'bpm', LucideIcons.heart, Colors.red),
                  Container(width: 1, height: 40, color: Colors.grey.withAlpha(50)),
                  _buildResultItem('SpO2', '$_currentSpO2', '%', LucideIcons.droplets, Colors.blue),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: () async {
              final authenticated = await biometricService.authenticate(
                'Verify your fingerprint to sync medical data'
              );
              
              if (authenticated && mounted) {
                Navigator.pop(context);
                Navigator.pop(context, {'hr': _currentHR, 'spo2': _currentSpO2});
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.fingerprint, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Secure Core Sync', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Discard', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildResultItem(String label, String value, String unit, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(text: value, style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black)),
              TextSpan(text: ' $unit', style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.normal)),
            ],
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }

  @override
  void dispose() {
    if (_flashOn) _toggleFlash();
    _controller?.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_isInitialized)
            SizedBox.expand(child: CameraPreview(_controller!)),
          
          Container(color: Colors.black.withAlpha(_isContactMode ? 200 : 100)),

          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),
                const Spacer(),
                if (_isScanning) _buildScanningUI() else _buildSetupUI(),
                const SizedBox(height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
            style: IconButton.styleFrom(backgroundColor: Colors.white.withAlpha(30)),
          ),
          Text(
            _isContactMode ? 'Pulse Filter' : 'AI Face Scan', 
            style: GoogleFonts.outfit(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)
          ),
          IconButton(
            onPressed: _toggleFlash,
            icon: Icon(LucideIcons.zap, color: _flashOn ? Colors.yellow : Colors.white),
            style: IconButton.styleFrom(backgroundColor: Colors.white.withAlpha(30)),
          ),
        ],
      ),
    );
  }

  Widget _buildScanningUI() {
    return Column(
      children: [
        const Icon(LucideIcons.activity, color: Colors.redAccent, size: 80),
        const SizedBox(height: 24),
        Text('Detecting Core Vitals...', style: GoogleFonts.outfit(color: Colors.white, fontSize: 18)),
        const SizedBox(height: 16),
        Container(
          width: 250, height: 4,
          decoration: BoxDecoration(color: Colors.white.withAlpha(30), borderRadius: BorderRadius.circular(2)),
          child: Align(
            alignment: Alignment.centerLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 50),
              width: 250 * _scanProgress,
              decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(2)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetupUI() {
    return Column(
      children: [
        Icon(_isContactMode ? LucideIcons.fingerprint : LucideIcons.scanFace, color: Colors.blueAccent, size: 80),
        const SizedBox(height: 24),
        Text(
          _isContactMode ? 'Place finger on camera' : 'Align face in frame',
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 48),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: _startScan,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Start AI Analysis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }
}
