import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_themes.dart';
import '../../providers/app_providers.dart';
import '../../widgets/connection_status_pill.dart';
import '../../widgets/luxury_glass_container.dart';
import '../../widgets/luxury_gold_button.dart';
import '../../widgets/sponge_staggered_entrance.dart';
import 'pin_entry_screen.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isExistingUser = true;
  bool _isLoading = false;
  bool _isFocused = false;
  String? _errorMessage;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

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

    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _focusNode.dispose();
    _shakeController.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryEmeraldColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LuxuryEmeraldColors.backgroundRadial,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top Connection Pill
                  const Align(
                    alignment: Alignment.topRight,
                    child: ConnectionStatusPill(),
                  ),
                  const SizedBox(height: 12),

                  // Staggered Sponge-Cascade Entrance for the Login Vault Card
                  SpongeStaggeredEntrance(
                    index: 0,
                    direction: AxisDirection.down,
                    child: LuxuryGlassContainer(
                      padding: const EdgeInsets.all(26.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 1. Academy Crest & Golden Halo
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFFBA20).withOpacity(0.35),
                                      blurRadius: 30,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 80,
                                height: 80,
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LuxuryEmeraldColors.goldGradient,
                                ),
                                child: ClipOval(
                                  child: Container(
                                    color: Colors.white,
                                    child: Image.asset(
                                      'assets/avatars/avatar_scholar.png',
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, _) => const Icon(
                                        Icons.school_rounded,
                                        size: 40,
                                        color: Color(0xFF0F766E),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 2. Title & Minimalist Subtitle
                          Text(
                            'ENGLISH ACADEMY',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: LuxuryEmeraldColors.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Welcome to your gateway to English fluency',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF64748B),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),

                          // 3. User Segmented Toggle
                          Container(
                            width: double.infinity,
                            height: 44,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                                width: 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _isExistingUser = true;
                                      _errorMessage = null;
                                    }),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        gradient: _isExistingUser
                                            ? LuxuryEmeraldColors.goldGradient
                                            : null,
                                        color: _isExistingUser ? null : Colors.transparent,
                                        boxShadow: _isExistingUser
                                            ? [
                                                BoxShadow(
                                                  color: const Color(0xFFFFBA20).withOpacity(0.3),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Sign In',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: _isExistingUser
                                                ? const Color(0xFF04100E)
                                                : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _isExistingUser = false;
                                      _errorMessage = null;
                                    }),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        gradient: !_isExistingUser
                                            ? LuxuryEmeraldColors.goldGradient
                                            : null,
                                        color: !_isExistingUser ? null : Colors.transparent,
                                        boxShadow: !_isExistingUser
                                            ? [
                                                BoxShadow(
                                                  color: const Color(0xFFFFBA20).withOpacity(0.3),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'New Student',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: !_isExistingUser
                                                ? const Color(0xFF04100E)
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
                          const SizedBox(height: 18),

                          // 4. Error Banner (if any)
                          if (_errorMessage != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFEF4444).withOpacity(0.5),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 16,
                                    color: Color(0xFFDC2626),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: const Color(0xFFDC2626),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // 5. Username Input Field with Glowing Focus
                          AnimatedBuilder(
                            animation: _shakeAnimation,
                            builder: (context, child) {
                              final shakeProgress = _shakeAnimation.value;
                              final offset = shakeProgress > 0 && shakeProgress < 1.0
                                  ? sin(shakeProgress * 4 * pi) * (1.0 - shakeProgress) * 12.0
                                  : 0.0;
                              return Transform.translate(
                                offset: Offset(offset, 0),
                                child: child,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: _errorMessage != null
                                      ? const Color(0xFFEF4444)
                                      : (_isFocused
                                          ? const Color(0xFFFFBA20)
                                          : const Color(0xFFCBD5E1)),
                                  width: _isFocused ? 2.0 : 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _isFocused
                                        ? const Color(0xFFFFBA20).withOpacity(0.25)
                                        : Colors.black.withOpacity(0.04),
                                    blurRadius: _isFocused ? 12 : 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  AnimatedRotation(
                                    turns: _isFocused ? 0.03 : 0.0,
                                    duration: const Duration(milliseconds: 200),
                                    child: const Icon(
                                      Icons.person_rounded,
                                      color: Color(0xFF0F766E),
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _usernameController,
                                      focusNode: _focusNode,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF1E293B),
                                      ),
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        hintText: _isExistingUser
                                            ? 'Username (e.g. admin)'
                                            : 'Choose a new username',
                                        hintStyle: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          color: const Color(0xFF94A3B8),
                                        ),
                                      ),
                                      onSubmitted: (_) => _handleSubmit(),
                                    ),
                                  ),
                                  if (_isFocused)
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      color: Color(0xFFFFBA20),
                                      size: 18,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 6. Continue Button
                          LuxuryGoldButton(
                            text: 'Continue',
                            icon: Icons.arrow_forward_rounded,
                            isLoading: _isLoading,
                            onPressed: _handleSubmit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
