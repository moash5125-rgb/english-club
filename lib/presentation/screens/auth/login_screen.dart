import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/kids_clay_theme.dart';
import '../../providers/app_providers.dart';
import '../../widgets/connection_status_pill.dart';
import '../../widgets/kids_clay/clay_3d_button.dart';
import '../../widgets/kids_clay/clay_pillow_card.dart';
import '../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../widgets/kids_clay/live_3d_hero_stage.dart';
import '../../widgets/kids_clay/rive_mascot_widget.dart';
import '../../widgets/sponge_staggered_entrance.dart';
import 'pin_entry_screen.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final RiveMascotController _mascotController = RiveMascotController();

  bool _isExistingUser = true;
  bool _isLoading = false;
  bool _isFocused = false;
  bool _foxExcited = false;
  String? _errorMessage;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeOut),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    final isWidgetTest = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
    if (isWidgetTest) {
      _ambientController.value = 0.3;
    } else {
      _ambientController.repeat(reverse: true);
    }

    _focusNode.addListener(() {
      if (mounted) {
        setState(() => _isFocused = _focusNode.hasFocus);
        if (_focusNode.hasFocus) {
          _mascotController.fireReaction();
        }
      }
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _focusNode.dispose();
    _shakeController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _triggerError(String message) {
    setState(() {
      _errorMessage = message;
    });
    _shakeController.forward(from: 0.0);
  }

  Future<void> _handleSubmit() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      _triggerError('Please enter your username');
      return;
    }

    if (!_isExistingUser) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RegisterScreen(initialUsername: username),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final authRepo = ref.read(authRepositoryProvider);
    final lookup = await authRepo.lookupUsername(username);

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });

    if (lookup.exists) {
      _mascotController.fireReaction();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PinEntryScreen(
            username: lookup.username ?? username,
            fullName: lookup.fullName ?? username,
            avatarPath: lookup.avatarPath ?? 'assets/avatars/avatar_lion.png',
            userType: lookup.userType,
          ),
        ),
      );
    } else {
      _triggerError('Username not found. Try "admin" or register as new student.');
    }
  }

  String get _mascotSpeechBubble {
    if (_errorMessage != null) return 'Oops! Let\'s check that! 😅';
    if (_isFocused) return 'Awesome! Type your name! ✨';
    if (!_isExistingUser) return 'Yay! Pick your cool avatar! 🎉';
    return 'Ready to learn & play? 🚀';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2FE),
      body: Stack(
        children: [
          // 1. Vibrant Sky-Mint-Sunset Gradient & Drifting Playful Orbs
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFBAE6FD), // Bright playful sky
                  Color(0xFFECFEFF), // Fresh aqua mist
                  Color(0xFFF0FDF4), // Soft mint hill glow
                  Color(0xFFFEF9C3), // Sunny pastel gold
                ],
                stops: [0.0, 0.35, 0.72, 1.0],
              ),
            ),
          ),

          // Ambient Drifting Shapes (Suited for Kids & Youth alike!)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientController,
                builder: (context, _) {
                  final v = _ambientController.value;
                  return CustomPaint(
                    painter: _PlayfulPortalBackdropPainter(progress: v),
                  );
                },
              ),
            ),
          ),

          // 2. Main Scrollable Interactive Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Top Bar: Fun Journey Badge + Live Sync Pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFF7DD3FC),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0284C7).withOpacity(0.10),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('✨', style: TextStyle(fontSize: 13)),
                              const SizedBox(width: 5),
                              Text(
                                'KIDS & YOUTH',
                                style: GoogleFonts.fredoka(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0369A1),
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const ConnectionStatusPill(),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Interactive Mascot Stage (Tap buddy to swap Fox <-> Monster or high-five!)
                    SpongeStaggeredEntrance(
                      index: 0,
                      direction: AxisDirection.down,
                      offsetDistance: 45,
                      child: Column(
                        children: [
                          // Dynamic Cushioned Speech Bubble
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            child: Padding(
                              key: ValueKey(_mascotSpeechBubble),
                              padding: const EdgeInsets.only(bottom: 4),
                              child: ClayPillowCard(
                                borderRadius: 20,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                glowMode: _errorMessage != null
                                    ? ClayPillowGlow.coral
                                    : ClayPillowGlow.green,
                                showInnerNest: false,
                                child: Text(
                                  _mascotSpeechBubble,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: _errorMessage != null
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFF4A250B),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Mascot Stage (Fox Explorer Trixie ONLY - cheerful tap wave!)
                          GestureDetector(
                            onTap: () {
                              try {
                                HapticFeedback.lightImpact();
                              } catch (_) {}
                              setState(() => _foxExcited = true);
                              _mascotController.fireReaction();
                              Future.delayed(const Duration(milliseconds: 900), () {
                                if (mounted) setState(() => _foxExcited = false);
                              });
                            },
                            child: Column(
                              children: [
                                Live3DHeroStage(
                                  width: 174,
                                  height: 162,
                                  primaryGlow: const Color(0xFFFDE047),
                                  secondaryGlow: const Color(0xFF38BDF8),
                                  child: ExplorerFoxAvatar(
                                    key: const ValueKey('fox_buddy'),
                                    width: 126,
                                    height: 146,
                                    isHappy: _isFocused || !_isExistingUser || _foxExcited,
                                    isThinking: _errorMessage != null,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.85),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.auto_awesome_rounded,
                                        size: 12,
                                        color: Color(0xFFF59E0B),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Trixie Explorer • Tap to wave!',
                                        style: GoogleFonts.nunito(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF6B4226),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Main Cushioned Cream 3D Clay Portal Card
                    SpongeStaggeredEntrance(
                      index: 1,
                      direction: AxisDirection.up,
                      offsetDistance: 50,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: ClayCreamBoard(
                          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
                          borderRadius: 32,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                            // 1. Playful High-Energy Headline
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'ENGLISH ACADEMY',
                                style: GoogleFonts.fredoka(
                                  fontSize: 27,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                  color: const Color(0xFF0F172A),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Level up your English through games & quests',
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF64748B),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),

                            // 2. Bouncy 3D Segmented Mode Switch ('Sign In' / 'New Student')
                            Container(
                              width: double.infinity,
                              height: 48,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        try {
                                          HapticFeedback.selectionClick();
                                        } catch (_) {}
                                        setState(() {
                                          _isExistingUser = true;
                                          _errorMessage = null;
                                        });
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                          gradient: _isExistingUser
                                              ? const LinearGradient(
                                                  colors: [
                                                    Color(0xFF58CC02),
                                                    Color(0xFF22C55E),
                                                  ],
                                                )
                                              : null,
                                          boxShadow: _isExistingUser
                                              ? [
                                                  const BoxShadow(
                                                    color: Color(0xFF3F9A00),
                                                    offset: Offset(0, 2.5),
                                                    blurRadius: 0,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Sign In',
                                            style: GoogleFonts.fredoka(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: _isExistingUser
                                                  ? Colors.white
                                                  : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        try {
                                          HapticFeedback.selectionClick();
                                        } catch (_) {}
                                        setState(() {
                                          _isExistingUser = false;
                                          _errorMessage = null;
                                        });
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(20),
                                          gradient: !_isExistingUser
                                              ? const LinearGradient(
                                                  colors: [
                                                    Color(0xFFFF8A3D),
                                                    Color(0xFFF97316),
                                                  ],
                                                )
                                              : null,
                                          boxShadow: !_isExistingUser
                                              ? [
                                                  const BoxShadow(
                                                    color: Color(0xFFC2410C),
                                                    offset: Offset(0, 2.5),
                                                    blurRadius: 0,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: Center(
                                          child: Text(
                                            'New Student',
                                            style: GoogleFonts.fredoka(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: !_isExistingUser
                                                  ? Colors.white
                                                  : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 3. Error Banner
                            if (_errorMessage != null)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFFCA5A5),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      size: 17,
                                      color: Color(0xFFDC2626),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _errorMessage!,
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          color: const Color(0xFFDC2626),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                            // 4. Shaking Tactile Username Input Box
                            AnimatedBuilder(
                              animation: _shakeAnimation,
                              builder: (context, child) {
                                final shakeProgress = _shakeAnimation.value;
                                final offset = shakeProgress > 0 && shakeProgress < 1.0
                                    ? math.sin(shakeProgress * 4 * math.pi) *
                                        (1.0 - shakeProgress) *
                                        12.0
                                    : 0.0;
                                return Transform.translate(
                                  offset: Offset(offset, 0),
                                  child: child,
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                height: 56,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _errorMessage != null
                                        ? const Color(0xFFEF4444)
                                        : (_isFocused
                                            ? KidsClayTheme.actionGreen
                                            : const Color(0xFFCBD5E1)),
                                    width: _isFocused ? 2.4 : 1.6,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _isFocused
                                          ? KidsClayTheme.actionGreen.withOpacity(0.18)
                                          : Colors.black.withOpacity(0.03),
                                      blurRadius: _isFocused ? 12 : 4,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: _isFocused
                                            ? const Color(0xFFDCFCE7)
                                            : const Color(0xFFE0F2FE),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.person_rounded,
                                        color: _isFocused
                                            ? KidsClayTheme.actionGreenLip
                                            : const Color(0xFF0284C7),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextField(
                                        controller: _usernameController,
                                        focusNode: _focusNode,
                                        style: GoogleFonts.fredoka(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF0F172A),
                                        ),
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          hintText: _isExistingUser
                                              ? 'Enter username (e.g. admin)'
                                              : 'Pick a cool username',
                                          hintStyle: GoogleFonts.nunito(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF94A3B8),
                                          ),
                                        ),
                                        onSubmitted: (_) => _handleSubmit(),
                                      ),
                                    ),
                                    if (_isFocused)
                                      const Icon(
                                        Icons.auto_awesome_rounded,
                                        color: Color(0xFFFFB300),
                                        size: 20,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 5. Duolingo-Style 3D Clay Push Button ('Continue')
                            Clay3DButton.primary(
                              text: _isLoading
                                  ? 'LOADING...'
                                  : (_isExistingUser ? 'Continue ▶' : 'Create Profile ▶'),
                              width: double.infinity,
                              height: 54,
                              fontSize: 17,
                              onTap: _isLoading ? () {} : _handleSubmit,
                            ),

                            const SizedBox(height: 12),

                            // 6. Quick Explorer Hint Chip
                            if (_isExistingUser)
                              GestureDetector(
                                onTap: () {
                                  _usernameController.text = 'admin';
                                  _mascotController.fireReaction();
                                  setState(() => _errorMessage = null);
                                },
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFFDE68A),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    '⚡ Quick Tap: Fill "admin" to explore everything',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.nunito(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF92400E),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayfulPortalBackdropPainter extends CustomPainter {
  final double progress;

  _PlayfulPortalBackdropPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final dy = math.sin(progress * math.pi * 2) * 14;
    final dx = math.cos(progress * math.pi * 2) * 10;

    // Soft floating translucent spheres for depth
    canvas.drawCircle(
      Offset(size.width * 0.14 + dx, size.height * 0.16 + dy),
      56,
      Paint()..color = const Color(0xFF38BDF8).withOpacity(0.14),
    );
    canvas.drawCircle(
      Offset(size.width * 0.88 - dx, size.height * 0.25 - dy),
      72,
      Paint()..color = const Color(0xFFA855F7).withOpacity(0.10),
    );
    canvas.drawCircle(
      Offset(size.width * 0.18 - dx * 0.8, size.height * 0.84 - dy),
      64,
      Paint()..color = const Color(0xFF4ADE80).withOpacity(0.16),
    );
    canvas.drawCircle(
      Offset(size.width * 0.86 + dx * 0.6, size.height * 0.78 + dy * 0.8),
      52,
      Paint()..color = const Color(0xFFFACC15).withOpacity(0.18),
    );
  }

  @override
  bool shouldRepaint(covariant _PlayfulPortalBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
