import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_themes.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../providers/app_providers.dart';
import '../../widgets/pin_morphing_box.dart';
import '../hub/main_hub_screen.dart';

class PinEntryScreen extends ConsumerStatefulWidget {
  final String username;
  final String fullName;
  final String avatarPath;
  final AuthUserType userType;

  const PinEntryScreen({
    super.key,
    required this.username,
    required this.fullName,
    required this.avatarPath,
    this.userType = AuthUserType.student,
  });

  @override
  ConsumerState<PinEntryScreen> createState() => _PinEntryScreenState();
}

class _PinEntryScreenState extends ConsumerState<PinEntryScreen> {
  String _pin = '';
  PinVerdict _verdict = PinVerdict.idle;
  bool _isLocked = false;
  final FocusNode _keyboardFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _keyboardFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _onDigitPressed(String digit) {
    if (_isLocked || _pin.length >= 6) return;

    try {
      HapticFeedback.lightImpact();
    } catch (_) {}

    setState(() {
      _pin += digit;
    });

    if (_pin.length == 6) {
      _verifyPasscode();
    }
  }

  void _onBackspacePressed() {
    if (_isLocked || _pin.isEmpty) return;

    try {
      HapticFeedback.lightImpact();
    } catch (_) {}

    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _verdict = PinVerdict.idle;
    });
  }

  Future<void> _verifyPasscode() async {
    setState(() {
      _verdict = PinVerdict.evaluating;
      _isLocked = true;
    });

    // Provide luxury fluid animation pacing (~450ms)
    await Future.delayed(const Duration(milliseconds: 450));

    try {
      final authRepo = ref.read(authRepositoryProvider);

      final result = await authRepo.verifyPin(widget.username, _pin);

      if (!mounted) return;

      if (result.isSuccess) {
        setState(() {
          _verdict = PinVerdict.success;
        });

        // Set session state
        if (result.userType == AuthUserType.admin) {
          ref.read(sessionProvider.notifier).setAdminUser();
        } else if (result.userModel != null) {
          ref.read(sessionProvider.notifier).setStudentUser(result.userModel!);
        }

        await Future.delayed(const Duration(milliseconds: 650));
        if (!mounted) return;

        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 450),
            pageBuilder: (_, __, ___) => const MainHubScreen(),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
          (route) => false,
        );
      } else {
        setState(() {
          _verdict = PinVerdict.failure;
        });

        await Future.delayed(const Duration(milliseconds: 900));
        if (!mounted) return;

        setState(() {
          _pin = '';
          _verdict = PinVerdict.idle;
          _isLocked = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _verdict = PinVerdict.failure;
      });

      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;

      setState(() {
        _pin = '';
        _verdict = PinVerdict.idle;
        _isLocked = false;
      });
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent && !_isLocked) {
      final label = event.logicalKey.keyLabel;
      if (RegExp(r'^[0-9]$').hasMatch(label)) {
        _onDigitPressed(label);
      } else if (event.logicalKey == LogicalKeyboardKey.backspace) {
        _onBackspacePressed();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: LuxuryEmeraldColors.background,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LuxuryEmeraldColors.backgroundRadial,
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;
                final isCompact = availableHeight < 680;

                final avatarSize = isCompact ? 56.0 : 64.0;
                final keySize =
                    ((availableHeight - 430) / 4.4).clamp(50.0, 62.0);
                final rowGap = isCompact ? 7.0 : 10.0;
                final colGap = isCompact ? 16.0 : 22.0;

                Widget mainContent = Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Bar + Identity + PIN Morph Box
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top Navigation Bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: LuxuryEmeraldColors.secondary,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: _isLocked
                                  ? null
                                  : () => Navigator.of(context).pop(),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: LuxuryEmeraldColors.surfaceContainerHigh
                                    .withOpacity(0.6),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: LuxuryEmeraldColors.outlineVariant
                                      .withOpacity(0.2),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.lock_rounded,
                                    size: 11,
                                    color: LuxuryEmeraldColors.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'VAULT SECURED',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1,
                                      color:
                                          LuxuryEmeraldColors.primaryFixedDim,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isCompact ? 8 : 12),

                        // Avatar Halo Frame
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: avatarSize + 8,
                              height: avatarSize + 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: LuxuryEmeraldColors.primary
                                        .withOpacity(0.22),
                                    blurRadius: 20,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: avatarSize,
                              height: avatarSize,
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    LuxuryEmeraldColors.surfaceContainerHighest,
                                border: Border.all(
                                  color: LuxuryEmeraldColors.primaryContainer
                                      .withOpacity(0.7),
                                  width: 1.2,
                                ),
                              ),
                              child: ClipOval(
                                child: widget.avatarPath.isNotEmpty
                                    ? Image.asset(
                                        widget.avatarPath,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(
                                          Icons.school,
                                          size: 32,
                                          color: LuxuryEmeraldColors.primary,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.school,
                                        size: 32,
                                        color: LuxuryEmeraldColors.primary,
                                      ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: LuxuryEmeraldColors.primary,
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  size: 13,
                                  color: LuxuryEmeraldColors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isCompact ? 6 : 8),

                        // Aristocratic Registry Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: LuxuryEmeraldColors.secondaryContainer
                                .withOpacity(0.4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.school_rounded,
                                size: 12,
                                color: LuxuryEmeraldColors.secondary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'ACADEMIC REGISTRY • OXFORD & CAMBRIDGE',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.7,
                                  color: LuxuryEmeraldColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isCompact ? 6 : 8),

                        // Greeting & Subtitle
                        Text(
                          'Welcome back, ${widget.fullName.split(' ').first}',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: isCompact ? 20 : 22,
                            fontWeight: FontWeight.w600,
                            color: LuxuryEmeraldColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Enter your 6-digit passcode for entry',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w400,
                            color: LuxuryEmeraldColors.secondary,
                          ),
                        ),
                        SizedBox(height: isCompact ? 12 : 16),

                        // Signature 6-Box Morphing PIN Animation
                        PinMorphingBox(
                          pinLength: 6,
                          currentPin: _pin,
                          verdict: _verdict,
                        ),
                      ],
                    ),

                    // Middle Keypad Section
                    _buildNumericKeypad(
                      keySize: keySize,
                      rowGap: rowGap,
                      colGap: colGap,
                    ),

                    // Bottom Security Badge (Shortened to guarantee 0 overflow)
                    Container(
                      margin: EdgeInsets.only(bottom: isCompact ? 4 : 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: LuxuryEmeraldColors.surfaceContainerLowest
                            .withOpacity(0.8),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: LuxuryEmeraldColors.outlineVariant
                              .withOpacity(0.2),
                          width: 0.6,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.shield_rounded,
                              size: 13,
                              color: LuxuryEmeraldColors.primaryFixedDim,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '256-Bit Encrypted Vault',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: LuxuryEmeraldColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );

                if (availableHeight < 560) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 8.0,
                    ),
                    child: mainContent,
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 8.0,
                  ),
                  child: mainContent,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumericKeypad({
    required double keySize,
    required double rowGap,
    required double colGap,
  }) {
    final rows = [
      [
        {'digit': '1', 'sub': ''},
        {'digit': '2', 'sub': 'ABC'},
        {'digit': '3', 'sub': 'DEF'},
      ],
      [
        {'digit': '4', 'sub': 'GHI'},
        {'digit': '5', 'sub': 'JKL'},
        {'digit': '6', 'sub': 'MNO'},
      ],
      [
        {'digit': '7', 'sub': 'PQRS'},
        {'digit': '8', 'sub': 'TUV'},
        {'digit': '9', 'sub': 'WXYZ'},
      ],
      [
        {'digit': 'bio', 'sub': ''},
        {'digit': '0', 'sub': '+'},
        {'digit': 'back', 'sub': ''},
      ],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows.map((row) {
        final isLast = rows.indexOf(row) == rows.length - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : rowGap),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: row.map((item) {
              final type = item['digit']!;
              final sub = item['sub']!;

              Widget childWidget;
              if (type == 'bio') {
                childWidget = _buildKeypadCircle(
                  size: keySize,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Passkey / Biometric authentication ready'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.face_rounded,
                    size: keySize * 0.44,
                    color: LuxuryEmeraldColors.primary,
                  ),
                );
              } else if (type == 'back') {
                childWidget = _buildKeypadCircle(
                  size: keySize,
                  onTap: _onBackspacePressed,
                  child: Icon(
                    Icons.backspace_outlined,
                    size: keySize * 0.38,
                    color: LuxuryEmeraldColors.primaryFixedDim,
                  ),
                );
              } else {
                childWidget = _buildKeypadCircle(
                  size: keySize,
                  onTap: () => _onDigitPressed(type),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        type,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: keySize * 0.42,
                          fontWeight: FontWeight.w600,
                          color: LuxuryEmeraldColors.onSurface,
                        ),
                      ),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: (keySize * 0.13).clamp(7.0, 9.0),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: LuxuryEmeraldColors.secondary,
                          ),
                        ),
                    ],
                  ),
                );
              }

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: colGap / 2),
                child: childWidget,
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildKeypadCircle({
    required double size,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLocked ? null : onTap,
          customBorder: const CircleBorder(),
          splashColor: LuxuryEmeraldColors.primary.withOpacity(0.18),
          highlightColor: LuxuryEmeraldColors.primary.withOpacity(0.08),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: LuxuryEmeraldColors.surfaceContainer.withOpacity(0.7),
              border: Border.all(
                color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.2),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
