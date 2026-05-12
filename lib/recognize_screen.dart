import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'api_service.dart';
import 'camera_capture_screen.dart';
import 'demo_image.dart';
import 'face_frame_widget.dart';
import 'result_screen.dart';

class RecognizeScreen extends StatefulWidget {
  const RecognizeScreen({super.key});

  @override
  State<RecognizeScreen> createState() => _RecognizeScreenState();
}

class _RecognizeScreenState extends State<RecognizeScreen> {
  final _api = ApiService();
  final _picker = ImagePicker();

  Uint8List? _selectedImageBytes;
  String _selectedImageName = 'face.jpg';
  bool _isLoading = false;
  String? _errorMsg;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
        requestFullMetadata: false,
      );

      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = picked.name.isNotEmpty ? picked.name : 'face.jpg';
        _errorMsg = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = 'Unable to open gallery: $e';
      });
    }
  }

  Future<void> _captureImage() async {
    if (kIsWeb) {
      setState(() {
        _errorMsg = 'Camera capture is not available in web. Use Demo or Gallery.';
      });
      return;
    }

    final result = await Navigator.push<CameraCaptureResult>(
      context,
      MaterialPageRoute(
        builder: (_) => const CameraCaptureScreen(accentColor: Color(0xFF7C4DFF)),
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      _selectedImageBytes = result.bytes;
      _selectedImageName = result.filename;
      _errorMsg = null;
    });
  }

  Future<void> _loadDemoFace() async {
    try {
      final bytes = await loadDemoFaceBytes();
      if (!mounted) return;
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = 'demo_face.jpg';
        _errorMsg = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = 'Unable to load demo face: $e';
      });
    }
  }

  Future<void> _recognize() async {
    if (_selectedImageBytes == null) {
      setState(() => _errorMsg = 'Please capture or select a face photo first.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final response = await _api.recognizeFace(
        imageBytes: _selectedImageBytes!,
        filename: _selectedImageName,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            isSuccess: response.recognized,
            title: response.recognized ? 'Face Recognized!' : 'Not Recognized',
            subtitle: response.recognized
                ? 'Hello, ${response.name}! 👋'
                : 'Unknown person',
            message: response.message,
            userId: response.userId,
            email: response.email,
            confidence: response.confidence,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMsg = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF7C4DFF);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: accent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'RECOGNIZE FACE',
          style: GoogleFonts.orbitron(
            color: accent,
            fontSize: 16,
            letterSpacing: 3,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: accent.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: accent.withOpacity(0.8), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Look directly at the camera. Good lighting improves accuracy.',
                      style: TextStyle(
                        color: textColor.withOpacity(isDark ? 0.7 : 0.68),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 24),

            FaceFrameWidget(
              imageBytes: _selectedImageBytes,
              accentColor: accent,
              onPickFromCamera: _captureImage,
              onPickFromGallery: () => _pickImage(ImageSource.gallery),
              onPickDemo: _loadDemoFace,
            ).animate(delay: 100.ms).fadeIn().scale(begin: const Offset(0.9, 0.9)),

            const SizedBox(height: 32),

            if (_errorMsg != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4B6E).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFF4B6E).withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFFF4B6E), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMsg!,
                        style: const TextStyle(color: Color(0xFFFF4B6E), fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn().shake(),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _recognize,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.fingerprint, size: 22),
                label: Text(
                  _isLoading ? 'SCANNING...' : 'IDENTIFY ME',
                  style: GoogleFonts.orbitron(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 8,
                  shadowColor: accent.withOpacity(0.4),
                ),
              ),
            ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),

            const SizedBox(height: 40),

            if (_isLoading)
              Column(
                children: [
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      color: accent,
                      strokeWidth: 3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Analyzing facial features...',
                    style: TextStyle(
                      color: textColor.withOpacity(isDark ? 0.5 : 0.58),
                      fontSize: 13,
                    ),
                  ),
                ],
              ).animate().fadeIn(),
          ],
        ),
      ),
    );
  }
}
