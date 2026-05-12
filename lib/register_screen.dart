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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _api = ApiService();
  final _picker = ImagePicker();

  Uint8List? _selectedImageBytes;
  String _selectedImageName = 'face.jpg';
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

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
        builder: (_) => const CameraCaptureScreen(accentColor: Color(0xFF00E5FF)),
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

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImageBytes == null) {
      setState(() => _errorMsg = 'Please capture or select a face photo.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });

    try {
      final response = await _api.registerFace(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        imageBytes: _selectedImageBytes!,
        filename: _selectedImageName,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            isSuccess: true,
            title: 'Registration Successful',
            subtitle: 'Welcome, ${response.name}!',
            message: response.message,
            userId: response.userId,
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
    const accent = Color(0xFF00E5FF);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: accent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'REGISTER FACE',
          style: GoogleFonts.orbitron(
            color: accent,
            fontSize: 16,
            letterSpacing: 3,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FaceFrameWidget(
                imageBytes: _selectedImageBytes,
                accentColor: accent,
                onPickFromCamera: _captureImage,
                onPickFromGallery: () => _pickImage(ImageSource.gallery),
                onPickDemo: _loadDemoFace,
              ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9)),

              const SizedBox(height: 32),

              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                hint: 'e.g. Budi Santoso',
                icon: Icons.person_outline,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 16),

              _buildTextField(
                controller: _emailController,
                label: 'Email',
                hint: 'e.g. budi@email.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),

              const SizedBox(height: 8),

              if (_errorMsg != null)
                Container(
                  margin: const EdgeInsets.only(top: 8),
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

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: const Color(0xFF0D0D1A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 8,
                    shadowColor: accent.withOpacity(0.4),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Color(0xFF0D0D1A),
                          ),
                        )
                      : Text(
                          'REGISTER',
                          style: GoogleFonts.orbitron(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 3,
                          ),
                        ),
                ),
              ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;
    final borderColor = textColor.withOpacity(isDark ? 0.1 : 0.18);

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF00E5FF), size: 20),
        labelStyle: TextStyle(color: textColor.withOpacity(isDark ? 0.6 : 0.62)),
        hintStyle: TextStyle(color: textColor.withOpacity(isDark ? 0.2 : 0.34)),
        filled: true,
        fillColor: theme.cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00E5FF)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF4B6E)),
        ),
      ),
    );
  }
}
