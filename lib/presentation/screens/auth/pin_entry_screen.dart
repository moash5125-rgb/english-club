import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/kids_clay_theme.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../providers/app_providers.dart';
import '../../widgets/kids_clay/clay_pillow_card.dart';
import '../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../widgets/kids_clay/rive_mascot_widget.dart';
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
  final RiveMascotController _mascotController = RiveMascotController();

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

    await Future.delayed(const Duration(milliseconds: 420));

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final result = await authRepo.verifyPin(widget.username, _pin);

      if (!mounted) return;

      if (result.isSuccess) {
        setState(() => _verdict = PinVerdict.success);
        _mascotController.fireReaction();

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
        setState(() => _verdict = PinVerdict.failure);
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
      setState(() => _verdict = PinVerdict.failure);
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

  String get _mascotHint {
    if (_verdict == PinVerdict.success) return 'Unlocked! Let\'s play! 🎉';
    if (_verdict == PinVerdict.failure) return 'Oops! Wrong code, try again! 😅';
    if (_verdict == PinVerdict.evaluating) return 'Checking your secret key... ✨';
    if (_pin.isNotEmpty) return '${_pin.length}/6 digits entered 🔐';
    return 'Enter your 6-digit secret PIN! 🔑';
  }

  @override
  Widget build(BuildContext context) {
    final firstName = widget.fullName.split(' ').first;

    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: const Color(0xFFE0F2FE),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFBAE6FD),
                Color(0xFFF0FDF4),
                Color(0xFFFFFBEB),
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;
                final availableWidth = constraints.maxWidth;
                final isCompact = availableHeight < 680 || availableWidth < 360;
                final mascotSize = isCompact ? 56.0 : 76.0;
                final maxKeyByW = ((availableWidth - 72) / 3.4).clamp(46.0, 62.0);
                final keySize = math.min(
                  ((availableHeight - 430) / 4.4).clamp(46.0, 62.0),
                  maxKeyByW,
                );
                final rowGap = isCompact ? 7.0 : 10.0;
                final colGap = isCompact ? 14.0 : 22.0;

                Widget mainContent = Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 1. Top Navigation Bar + Greeting + Live Mascot Companion + PIN Box
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: _isLocked
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFBAE6FD),
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0xFF93C5FD),
                                      offset: Offset(0, 3),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Color(0xFF0369A1),
                                  size: 20,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.92),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFF86EFAC),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.lock_rounded,
                                    size: 13,
                                    color: Color(0xFF15803D),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    widget.userType == AuthUserType.admin
                                        ? 'ADMIN PASSCODE'
                                        : 'EXPLORER PASSCODE',
                                    style: GoogleFonts.fredoka(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF166534),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isCompact ? 6 : 10),

                        // Solo Animated 3D Explorer Fox Stage (No extra portrait badge)
                        Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            // Soft glowing aura halo under Fox's paws
                            Container(
                              width: mascotSize + 24,
                              height: mascotSize + 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    (_verdict == PinVerdict.failure
                                            ? const Color(0xFFFB7185)
                                            : const Color(0xFFFDE047))
                                        .withOpacity(0.32),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            AnimatedScale(
                              scale: _verdict == PinVerdict.success
                                  ? 1.09
                                  : (_pin.isNotEmpty ? 1.04 : 1.0),
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutBack,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                transform: Matrix4.translationValues(
                                  0,
                                  _verdict == PinVerdict.success
                                      ? -10.0
                                      : (_pin.length.isOdd ? -4.0 : 0.0),
                                  0,
                                ),
                                child: ExplorerFoxAvatar(
                                  width: mascotSize + 24,
                                  height: mascotSize + 40,
                                  isHappy:
                                      _verdict == PinVerdict.success ||
                                          _pin.isNotEmpty,
                                  isThinking: _verdict == PinVerdict.failure,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: isCompact ? 6 : 10),

                        Text(
                          'Welcome back, $firstName! 👋',
                          style: GoogleFonts.fredoka(
                            fontSize: isCompact ? 20 : 23,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            _mascotHint,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _verdict == PinVerdict.failure
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF0369A1),
                            ),
                          ),
                        ),
                        SizedBox(height: isCompact ? 10 : 14),

                        // Cushioned Cream Pillow Wrapper around PinMorphingBox
                        ClayPillowCard(
                          borderRadius: 24,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          glowMode: _verdict == PinVerdict.failure
                              ? ClayPillowGlow.coral
                              : (_verdict == PinVerdict.success
                                  ? ClayPillowGlow.green
                                  : ClayPillowGlow.none),
                          showInnerNest: false,
                          child: PinMorphingBox(
                            pinLength: 6,
                            currentPin: _pin,
                            verdict: _verdict,
                          ),
                        ),
                      ],
                    ),

                    // 2. Bouncy 3D Tactile Keypad
                    _buildNumericKeypad(
                      keySize: keySize,
                      rowGap: rowGap,
                      colGap: colGap,
                    ),

                    // 3. Friendly Bottom Tip
                    Container(
                      margin: EdgeInsets.only(bottom: isCompact ? 4 : 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFDE68A),
                          width: 1.2,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.username.toLowerCase() == 'admin'
                              ? '🔑 Admin Quick PIN: 123456'
                              : '🛡️ Safe & Private Explorer Vault',
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ),
                  ],
                );

                if (availableHeight < 680) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: mainContent,
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18.0,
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
                  tint: const Color(0xFFE0F2FE),
                  lipColor: const Color(0xFF7DD3FC),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: const Color(0xFF0369A1),
                        content: Text(
                          'Enter your 6 digits above! 🔐',
                          style: GoogleFonts.fredoka(color: Colors.white),
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.face_retouching_natural_rounded,
                    size: keySize * 0.42,
                    color: const Color(0xFF0284C7),
                  ),
                );
              } else if (type == 'back') {
                childWidget = _buildKeypadCircle(
                  size: keySize,
                  tint: const Color(0xFFFFEDD5),
                  lipColor: const Color(0xFFFDBA74),
                  onTap: _onBackspacePressed,
                  child: Icon(
                    Icons.backspace_rounded,
                    size: keySize * 0.38,
                    color: const Color(0xFFEA580C),
                  ),
                );
              } else {
                childWidget = _buildKeypadCircle(
                  size: keySize,
                  tint: Colors.white,
                  lipColor: const Color(0xFFBAE6FD),
                  onTap: () => _onDigitPressed(type),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          type,
                          style: GoogleFonts.fredoka(
                            fontSize: keySize * 0.44,
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        if (sub.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 1.5),
                            child: Text(
                              sub,
                              style: GoogleFonts.nunito(
                                fontSize: (keySize * 0.14).clamp(7.5, 9.5),
                                height: 1.0,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ),
                      ],
                    ),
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
    required Color tint,
    required Color lipColor,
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
          splashColor: KidsClayTheme.actionGreen.withOpacity(0.22),
          highlightColor: KidsClayTheme.actionGreen.withOpacity(0.10),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tint,
              border: Border.all(
                color: lipColor,
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: lipColor,
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 6),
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
