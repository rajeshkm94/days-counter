import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Color picker dialog with preset colors and advanced color wheel
class ColorPickerDialog extends StatefulWidget {
  final Color initialColor;
  final ValueChanged<Color> onColorChanged;

  const ColorPickerDialog({
    super.key,
    required this.initialColor,
    required this.onColorChanged,
  });

  @override
  State<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<ColorPickerDialog> {
  late Color _selectedColor;
  bool _showAdvanced = false;
  double _brightness = 1.0;
  double _hue = 0;
  double _saturation = 1.0;

  @override
  void initState() {
    super.initState();
    _selectedColor = widget.initialColor;
    
    // Extract HSV from initial color
    final hsv = HSVColor.fromColor(_selectedColor);
    _hue = hsv.hue;
    _saturation = hsv.saturation;
    _brightness = hsv.value;
  }

  void _updateColorFromHSV() {
    setState(() {
      _selectedColor = HSVColor.fromAHSV(1, _hue, _saturation, _brightness).toColor();
    });
    widget.onColorChanged(_selectedColor);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Color'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Preset colors grid
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppTheme.eventColors.map((color) {
                final isSelected = color == _selectedColor;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = color;
                      final hsv = HSVColor.fromColor(color);
                      _hue = hsv.hue;
                      _saturation = hsv.saturation;
                      _brightness = hsv.value;
                    });
                    widget.onColorChanged(color);
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      boxShadow: isSelected
                          ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8)]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 24)
                        : null,
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 16),
            
            // Advanced toggle
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _showAdvanced = !_showAdvanced;
                });
              },
              icon: Icon(_showAdvanced ? Icons.expand_less : Icons.palette),
              label: Text(_showAdvanced ? 'Hide Advanced' : 'Advanced Color'),
            ),
            
            // Advanced color picker
            if (_showAdvanced) ...[
              const SizedBox(height: 16),
              
              // Color wheel
              SizedBox(
                width: 200,
                height: 200,
                child: GestureDetector(
                  onPanDown: (details) => _handleColorWheelGesture(details.localPosition),
                  onPanUpdate: (details) => _handleColorWheelGesture(details.localPosition),
                  child: CustomPaint(
                    painter: _ColorWheelPainter(
                      brightness: _brightness,
                      selectedHue: _hue,
                      selectedSaturation: _saturation,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Brightness slider
              Row(
                children: [
                  const Icon(Icons.brightness_6, size: 20),
                  Expanded(
                    child: Slider(
                      value: _brightness,
                      onChanged: (value) {
                        _brightness = value;
                        _updateColorFromHSV();
                      },
                      activeColor: _selectedColor,
                    ),
                  ),
                ],
              ),
              
              // Selected color preview
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: _selectedColor,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selectedColor),
          child: const Text('Done'),
        ),
      ],
    );
  }

  void _handleColorWheelGesture(Offset position) {
    final center = const Offset(100, 100);
    final dx = position.dx - center.dx;
    final dy = position.dy - center.dy;
    
    // Calculate hue from angle
    double angle = atan2(dy, dx);
    _hue = (angle * 180 / pi + 360) % 360;
    
    // Calculate saturation from distance
    final distance = sqrt(dx * dx + dy * dy);
    _saturation = (distance / 100).clamp(0, 1);
    
    _updateColorFromHSV();
  }
}

/// Custom painter for the color wheel
class _ColorWheelPainter extends CustomPainter {
  final double brightness;
  final double selectedHue;
  final double selectedSaturation;

  _ColorWheelPainter({
    required this.brightness,
    required this.selectedHue,
    required this.selectedSaturation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    
    // Draw color dots in a circular pattern
    for (double angle = 0; angle < 360; angle += 15) {
      for (double sat = 0.2; sat <= 1.0; sat += 0.2) {
        final x = center.dx + cos(angle * pi / 180) * (radius * sat);
        final y = center.dy + sin(angle * pi / 180) * (radius * sat);
        
        final color = HSVColor.fromAHSV(1, angle, sat, brightness).toColor();
        final paint = Paint()..color = color;
        
        canvas.drawCircle(Offset(x, y), 8, paint);
      }
    }
    
    // Draw selection indicator
    final selectedX = center.dx + cos(selectedHue * pi / 180) * (radius * selectedSaturation);
    final selectedY = center.dy + sin(selectedHue * pi / 180) * (radius * selectedSaturation);
    
    final outlinePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    
    canvas.drawCircle(Offset(selectedX, selectedY), 12, outlinePaint);
  }

  @override
  bool shouldRepaint(covariant _ColorWheelPainter oldDelegate) {
    return brightness != oldDelegate.brightness ||
        selectedHue != oldDelegate.selectedHue ||
        selectedSaturation != oldDelegate.selectedSaturation;
  }
}

/// Show color picker dialog and return selected color
Future<Color?> showColorPickerDialog(
  BuildContext context, {
  required Color initialColor,
}) {
  return showDialog<Color>(
    context: context,
    builder: (context) => ColorPickerDialog(
      initialColor: initialColor,
      onColorChanged: (_) {},
    ),
  );
}
