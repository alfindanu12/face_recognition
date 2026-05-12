import 'dart:typed_data';

import 'package:flutter/material.dart';

class FaceFrameWidget extends StatelessWidget {
  final Uint8List? imageBytes;
  final Color accentColor;
  final VoidCallback onPickFromCamera;
  final VoidCallback onPickFromGallery;
  final VoidCallback onPickDemo;

  const FaceFrameWidget({
    super.key,
    required this.imageBytes,
    required this.accentColor,
    required this.onPickFromCamera,
    required this.onPickFromGallery,
    required this.onPickDemo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        GestureDetector(
          onTap: onPickFromCamera,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.cardColor,
              border: Border.all(color: accentColor.withOpacity(0.5), width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(isDark ? 0.15 : 0.18),
                  blurRadius: 30,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: ClipOval(
              child: imageBytes != null
                  ? Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                      width: 220,
                      height: 220,
                    )
                  : _EmptyFaceHint(accentColor: accentColor),
            ),
          ),
        ),

        const SizedBox(height: 16),

        _ScanLabel(accentColor: accentColor, hasImage: imageBytes != null),

        const SizedBox(height: 20),

        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            _CaptureButton(
              icon: Icons.camera_alt_outlined,
              label: 'Camera',
              color: accentColor,
              onTap: onPickFromCamera,
            ),
            _CaptureButton(
              icon: Icons.photo_library_outlined,
              label: 'Gallery',
              color: accentColor.withOpacity(0.6),
              onTap: onPickFromGallery,
            ),
            _CaptureButton(
              icon: Icons.auto_awesome_outlined,
              label: 'Demo',
              color: const Color(0xFF00E676),
              onTap: onPickDemo,
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyFaceHint extends StatelessWidget {
  final Color accentColor;
  const _EmptyFaceHint({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.face_outlined, size: 64, color: accentColor.withOpacity(0.4)),
        const SizedBox(height: 8),
        Text(
          'Tap to capture',
          style: TextStyle(
            color: textColor.withOpacity(0.5),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _ScanLabel extends StatelessWidget {
  final Color accentColor;
  final bool hasImage;
  const _ScanLabel({required this.accentColor, required this.hasImage});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasImage ? Icons.check_circle_outline : Icons.radio_button_unchecked,
            color: hasImage ? accentColor : accentColor.withOpacity(0.5),
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            hasImage ? 'Photo ready' : 'No photo selected',
            style: TextStyle(
              color: hasImage ? accentColor : accentColor.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _CaptureButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(isDark ? 0.4 : 0.26)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
