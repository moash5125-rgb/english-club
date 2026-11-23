import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_themes.dart';
import '../../providers/app_providers.dart';
import '../../widgets/luxury_glass_container.dart';
import '../../widgets/luxury_gold_button.dart';
import '../hub/main_hub_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String? initialUsername;

  const RegisterScreen({super.key, this.initialUsername});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  String _pin = '';
  int _selectedAvatarIndex = 0;
  bool _isLoading = false;
  String? _errorMessage;

  final List<Map<String, String>> _avatars = [
    {
      'path': 'assets/avatars/avatar_lion.png',
      'name': 'Leo Sovereign',
      'tag': 'Crested',
    },
    {
      'path': 'assets/avatars/avatar_owl.png',
      'name': 'Archibald Owl',
      'tag': 'Rhetoric',
    },
    {
      'path': 'assets/avatars/avatar_cyber.png',
      'name': 'Nexus Cyber',
      'tag': 'Polyglot',
    },
    {
      'path': 'assets/avatars/avatar_astronaut.png',
      'name': 'Nova Astro',
      'tag': 'Pioneer',
    },
    {
      'path': 'assets/avatars/avatar_scholar.png',
      'name': 'Scholar Vance',
      'tag': 'Pedigree',
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialUsername != null && widget.initialUsername!.isNotEmpty) {
      _usernameController.text = widget.initialUsername!;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _onDigitEntered(String digit) {
    if (_pin.length < 6) {
      try {
        HapticFeedback.lightImpact();
      } catch (_) {}
      setState(() {
        _pin += digit;
      });
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      try {
        HapticFeedback.lightImpact();
      } catch (_) {}
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  Future<void> _handleRegister() async {
    final fullName = _fullNameController.text.trim();
    final username = _usernameController.text.trim();

    if (fullName.isEmpty) {
      setState(() => _errorMessage = 'Please enter your Full Name & Title.');
      return;
    }

    if (username.isEmpty) {
      setState(() => _errorMessage = 'Please enter an Aristocratic Handle (Username).');
      return;
    }

    if (_pin.length != 6) {
      setState(() => _errorMessage = 'Please enter a 6-digit Encrypted Vault Passcode.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final user = await authRepo.registerStudent(
        fullName: fullName,
        username: username,
        avatarPath: _avatars[_selectedAvatarIndex]['path']!,
        pin: _pin,
      );

      if (!mounted) return;
      ref.read(sessionProvider.notifier).setStudentUser(user);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainHubScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedAvatar = _avatars[_selectedAvatarIndex];

    return Scaffold(
      backgroundColor: LuxuryEmeraldColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LuxuryEmeraldColors.backgroundRadial,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                        color: LuxuryEmeraldColors.primary,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: LuxuryEmeraldColors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'CANDIDATE INDUCTION',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: LuxuryEmeraldColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Create Account',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: LuxuryEmeraldColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: LuxuryEmeraldColors.surfaceContainerHigh.withOpacity(0.6),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.verified_user_rounded,
                          size: 18,
                          color: LuxuryEmeraldColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Motto Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: LuxuryEmeraldColors.surfaceContainerLow.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.2),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.school_rounded,
                            size: 16,
                            color: LuxuryEmeraldColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'The Oxford & Cambridge Salon',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: LuxuryEmeraldColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'COHORT 2026',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: LuxuryEmeraldColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Outer Glass Frame Canvas
                LuxuryGlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar Selection Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.hotel_class_rounded,
                                size: 16,
                                color: LuxuryEmeraldColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'CHOOSE YOUR AVATAR',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: LuxuryEmeraldColors.primary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${selectedAvatar['name']}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: LuxuryEmeraldColors.primaryFixedDim,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Horizontal Avatar Carousel
                      SizedBox(
                        height: 104,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _avatars.length,
                          itemBuilder: (context, index) {
                            final avatar = _avatars[index];
                            final isSelected = index == _selectedAvatarIndex;

                            return GestureDetector(
                              onTap: () => setState(() => _selectedAvatarIndex = index),
                              child: Container(
                                margin: const EdgeInsets.only(right: 14),
                                child: Column(
                                  children: [
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          width: 72,
                                          height: 72,
                                          padding: const EdgeInsets.all(2.5),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: isSelected
                                                ? LuxuryEmeraldColors.goldGradient
                                                : null,
                                            color: isSelected
                                                ? null
                                                : LuxuryEmeraldColors.surfaceContainerHigh,
                                            boxShadow: isSelected
                                                ? [
                                                    BoxShadow(
                                                      color: LuxuryEmeraldColors.primary.withOpacity(0.35),
                                                      blurRadius: 14,
                                                      spreadRadius: 1,
                                                    ),
                                                  ]
                                                : [],
                                          ),
                                          child: ClipOval(
                                            child: Image.asset(
                                              avatar['path']!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Icon(
                                                Icons.person,
                                                color: LuxuryEmeraldColors.primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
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
                                                Icons.check,
                                                size: 13,
                                                color: LuxuryEmeraldColors.onPrimary,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      avatar['name']!.split(' ').first,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                        color: isSelected
                                            ? LuxuryEmeraldColors.primary
                                            : LuxuryEmeraldColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Error message (if any)
                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: LuxuryEmeraldColors.errorContainer.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: LuxuryEmeraldColors.error.withOpacity(0.5),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                size: 16,
                                color: LuxuryEmeraldColors.error,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: LuxuryEmeraldColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Field 1: Full Name & Title
                      _buildFieldLabel('Full Name', 'Required'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _fullNameController,
                        hint: 'e.g. Archibald Sterling',
                        icon: Icons.edit_note_rounded,
                      ),
                      const SizedBox(height: 16),

                      // Field 2: Aristocratic Handle (Username)
                      _buildFieldLabel('Username', 'Unique Handle'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _usernameController,
                        hint: 'e.g. archibald.sterling',
                        icon: Icons.alternate_email_rounded,
                      ),
                      const SizedBox(height: 18),

                      // Field 3: 6-Digit Encrypted Vault Passcode
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 14,
                                color: LuxuryEmeraldColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '6-DIGIT PASSCODE',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                  color: LuxuryEmeraldColors.primary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${_pin.length} OF 6 DIGITS',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: LuxuryEmeraldColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // 6 Pin Boxes
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(6, (index) {
                          final isFilled = index < _pin.length;
                          final isActive = index == _pin.length;

                          return Container(
                            width: 42,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isFilled
                                  ? LuxuryEmeraldColors.surfaceContainerHigh.withOpacity(0.9)
                                  : (isActive
                                      ? LuxuryEmeraldColors.surfaceContainerHighest.withOpacity(0.8)
                                      : LuxuryEmeraldColors.surfaceContainerLow.withOpacity(0.6)),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isActive
                                    ? LuxuryEmeraldColors.primary
                                    : (isFilled
                                        ? LuxuryEmeraldColors.primaryContainer.withOpacity(0.6)
                                        : LuxuryEmeraldColors.outlineVariant.withOpacity(0.2)),
                                width: isActive ? 1.5 : 1.0,
                              ),
                            ),
                            child: Center(
                              child: isFilled
                                  ? Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: LuxuryEmeraldColors.primary,
                                      ),
                                    )
                                  : (isActive
                                      ? Container(
                                          width: 2,
                                          height: 16,
                                          color: LuxuryEmeraldColors.primary.withOpacity(0.7),
                                        )
                                      : Container(
                                          width: 5,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.4),
                                          ),
                                        )),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 14),

                      // Miniature Numeric Pad for Pin Selection
                      _buildMiniKeypad(),
                      const SizedBox(height: 24),

                      // Grand Gold Submit Button
                      LuxuryGoldButton(
                        text: 'Start Learning',
                        icon: Icons.arrow_forward_rounded,
                        isLoading: _isLoading,
                        onPressed: _handleRegister,
                      ),
                      const SizedBox(height: 14),

                      // Academic Guarantee Micro-Footnote
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            const Icon(
                              Icons.security_rounded,
                              size: 13,
                              color: LuxuryEmeraldColors.secondary,
                            ),
                            Text(
                              'Protected by 256-bit PBKDF2-HMAC-SHA256 • Academic Seal',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: LuxuryEmeraldColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Bottom Honor Code
                Text(
                  'BY CONTINUING, YOU ACCEDE TO THE SALON STATUTES AND HONOR CODES OF OXFORD-CAMBRIDGE ACADEMIC DISCRETION.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: LuxuryEmeraldColors.outlineVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label, String badge) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
            color: LuxuryEmeraldColors.primary,
          ),
        ),
        Text(
          badge,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9.5,
            color: LuxuryEmeraldColors.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: LuxuryEmeraldColors.surfaceContainerLow.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.3),
          width: 0.8,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: LuxuryEmeraldColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: LuxuryEmeraldColors.onSurface,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: LuxuryEmeraldColors.outline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniKeypad() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            ...['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'].map(
              (digit) => InkWell(
                onTap: () => _onDigitEntered(digit),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: LuxuryEmeraldColors.surfaceContainerHigh.withOpacity(0.5),
                    border: Border.all(
                      color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.2),
                      width: 0.8,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      digit,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: LuxuryEmeraldColors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: _onBackspace,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: LuxuryEmeraldColors.surfaceContainerHigh.withOpacity(0.5),
                  border: Border.all(
                    color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.2),
                    width: 0.8,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.backspace_outlined,
                    size: 16,
                    color: LuxuryEmeraldColors.primaryFixedDim,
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
