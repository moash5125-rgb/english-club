import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_themes.dart';
import '../../../core/widgets/tactile_press.dart';

class AdminCoordinatePickerModal extends StatefulWidget {
  final String mapAsset;
  final double initialX;
  final double initialY;
  final int levelNumber;

  const AdminCoordinatePickerModal({
    super.key,
    required this.mapAsset,
    required this.initialX,
    required this.initialY,
    required this.levelNumber,
  });

  @override
  State<AdminCoordinatePickerModal> createState() => _AdminCoordinatePickerModalState();
}

class _AdminCoordinatePickerModalState extends State<AdminCoordinatePickerModal> {
  late double _selectedX;
  late double _selectedY;

  @override
  void initState() {
    super.initState();
    _selectedX = widget.initialX;
    _selectedY = widget.initialY;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: const Color(0xFF041614),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: LuxuryEmeraldColors.accentGold.withOpacity(0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              blurRadius: 24,
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Map Coordinate Picker',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: LuxuryEmeraldColors.accentGold,
                        ),
                      ),
                      Text(
                        'Tap anywhere along the path to position Level ${widget.levelNumber}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Live Coordinates Pill
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF102320),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LuxuryEmeraldColors.accentGold.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CALIBRATED COORDS:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: LuxuryEmeraldColors.secondary,
                    ),
                  ),
                  Text(
                    'X: ${_selectedX.toStringAsFixed(2)}  •  Y: ${_selectedY.toStringAsFixed(2)}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: LuxuryEmeraldColors.accentGold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Interactive Scrollable Map Canvas
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final previewW = constraints.maxWidth;
                  // Map aspect ratio 512 x 2064 = 4.03125
                  final previewH = previewW * (2064.0 / 512.0);

                  return SingleChildScrollView(
                    child: GestureDetector(
                      onTapUp: (details) {
                        final tapX = details.localPosition.dx;
                        final tapY = details.localPosition.dy;
                        setState(() {
                          _selectedX = (tapX / previewW).clamp(0.05, 0.95);
                          _selectedY = (tapY / previewH).clamp(0.05, 0.95);
                        });
                      },
                      child: Stack(
                        children: [
                          Image.asset(
                            widget.mapAsset,
                            width: previewW,
                            height: previewH,
                            fit: BoxFit.fill,
                          ),

                          // Dropped Pin
                          Positioned(
                            left: (_selectedX * previewW) - 18,
                            top: (_selectedY * previewH) - 36,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: LuxuryEmeraldColors.accentGold,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: LuxuryEmeraldColors.accentGold.withOpacity(0.8),
                                        blurRadius: 16,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${widget.levelNumber}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF041614),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 4,
                                  height: 8,
                                  color: LuxuryEmeraldColors.accentGold,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Footer Action
            Padding(
              padding: const EdgeInsets.all(16),
              child: TactilePress(
                onTap: () {
                  Navigator.of(context).pop(Offset(_selectedX, _selectedY));
                },
                child: Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFDD681),
                        Color(0xFFE7C26F),
                        Color(0xFFC9A24D),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: LuxuryEmeraldColors.accentGold.withOpacity(0.35),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'CONFIRM COORDINATES',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: const Color(0xFF041614),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
