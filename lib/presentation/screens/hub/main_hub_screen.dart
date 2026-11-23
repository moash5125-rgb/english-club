import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_themes.dart';
import '../../../data/sync/sync_engine.dart';
import '../../providers/app_providers.dart';
import '../../widgets/connection_status_pill.dart';
import '../../widgets/luxury_glass_container.dart';
import '../../widgets/luxury_gold_button.dart';
import '../auth/login_screen.dart';
import '../admin/admin_dashboard_screen.dart';
import '../tracks/kids/kids_subtrack_screen.dart';
import '../tracks/youth/youth_map_screen.dart';
import '../../widgets/sponge_staggered_entrance.dart';
import '../../widgets/leo_mascot_guide.dart';

class MainHubScreen extends ConsumerStatefulWidget {
  const MainHubScreen({super.key});

  @override
  ConsumerState<MainHubScreen> createState() => _MainHubScreenState();
}

class _MainHubScreenState extends ConsumerState<MainHubScreen> {
  int _activeTabIndex = 0;
  bool _showLeoGuide = true;

  void _navigateToKids() {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const KidsSubTrackScreen(),
        transitionsBuilder: (_, animation, __, child) {
          final scale = Tween<double>(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          );
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryEmeraldColors.background,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LuxuryEmeraldColors.backgroundRadial,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(
                      color: const Color(0xFFC9A24D).withOpacity(0.55),
                      width: 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFC9A24D).withOpacity(0.08),
                        blurRadius: 16,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(23.0),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        children: [
                          // Active Tab Content inside Golden Frame
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: _buildActiveTabContent(),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Floating Glass Bottom Navigation Bar
                          _buildFloatingGlassNavBar(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Cloud Guidance Overlay
          if (_showLeoGuide && _activeTabIndex == 0)
            Positioned(
              bottom: 84,
              right: 14,
              child: LeoMascotOverlay(
                message: "Ready for adventure? ✨ Tap Kids Track to explore phonics islands!",
                actionLabel: "Let's Go! 🚀",
                onDismiss: () => setState(() => _showLeoGuide = false),
                onAction: () {
                  setState(() => _showLeoGuide = false);
                  _navigateToKids();
                },
              ),
            )
          else if (_activeTabIndex == 0)
            Positioned(
              bottom: 84,
              right: 18,
              child: LeoBuddyButton(
                onTap: () {
                  setState(() => _showLeoGuide = true);
                },
                hasUnread: false,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveTabContent() {
    final session = ref.watch(sessionProvider);
    final isAdmin = session.isAdmin || session.user?.role == 'admin';

    if (_activeTabIndex == 0) {
      return _buildHomeTab();
    } else if (_activeTabIndex == 1) {
      return _buildProfileTab();
    } else if (_activeTabIndex == 2 && isAdmin) {
      return const AdminDashboardScreen(isEmbedded: true);
    } else {
      return _buildHomeTab();
    }
  }

  // ===========================================================================
  // TAB 0: HOME — THE THREE TRACK CARDS (EXACT MATCH TO REFERENCE)
  // ===========================================================================
  Widget _buildHomeTab() {
    final businessComingSoonAsync = ref.watch(businessComingSoonProvider);
    final isBusinessComingSoon = businessComingSoonAsync.value ?? true;

    return Column(
      key: const ValueKey<int>(0),
      children: [
        // 1. Kids Card (Sponge Cascade 0)
        Expanded(
          child: SpongeStaggeredEntrance(
            index: 0,
            direction: AxisDirection.down,
            child: LeoPulseHighlight(
              isHighlightActive: _showLeoGuide,
              child: _HubTrackCard(
                imagePath: 'assets/images/card_kids.png',
                fallbackTitle: 'Kids Realm',
                fallbackGradient: const [Color(0xFF0D1B6B), Color(0xFF050C3F)],
                isKidsCard: true,
                onTap: () {
                  if (_showLeoGuide) {
                    setState(() => _showLeoGuide = false);
                  }
                  _navigateToKids();
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. Youth Card (Sponge Cascade 1)
        Expanded(
          child: SpongeStaggeredEntrance(
            index: 1,
            direction: AxisDirection.down,
            child: _HubTrackCard(
              imagePath: 'assets/images/card_youth.png',
              fallbackTitle: 'Youth Realm',
              fallbackGradient: const [Color(0xFF141C2E), Color(0xFF0E131E)],
              onTap: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    transitionDuration: const Duration(milliseconds: 400),
                    pageBuilder: (_, __, ___) => const YouthMapScreen(),
                    transitionsBuilder: (_, animation, __, child) {
                      final scale = Tween<double>(begin: 0.92, end: 1.0).animate(
                        CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                      );
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: scale, child: child),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 3. Business Card (Sponge Cascade 2)
        Expanded(
          child: SpongeStaggeredEntrance(
            index: 2,
            direction: AxisDirection.down,
            child: _HubTrackCard(
              imagePath: 'assets/images/card_business.png',
              fallbackTitle: 'Business Realm',
              fallbackGradient: const [Color(0xFF261D0C), Color(0xFF100C05)],
              isLocked: isBusinessComingSoon,
              lockBadge: isBusinessComingSoon
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xDD041614),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFDFBA68).withOpacity(0.85),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDFBA68).withOpacity(0.25),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lock_rounded,
                            size: 11,
                            color: Color(0xFFFDD681),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'COMING SOON',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                              color: const Color(0xFFFDD681),
                            ),
                          ),
                        ],
                      ),
                    )
                  : null,
              onTap: () {
                if (isBusinessComingSoon) {
                  try {
                    HapticFeedback.lightImpact();
                  } catch (_) {}
                  ScaffoldMessenger.of(context).removeCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: const Color(0xFF041614),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: const Color(0xFFDFBA68).withOpacity(0.7),
                          width: 1.0,
                        ),
                      ),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(16),
                      content: Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            color: Color(0xFFFDD681),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Business English track is coming soon!',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFD2E7E2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 1: PROFILE — STUDENT DETAILS, SYNC STATUS, LOGOUT
  // ===========================================================================
  Widget _buildProfileTab() {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final syncState = ref.watch(syncStateProvider);

    return SingleChildScrollView(
      key: const ValueKey<int>(1),
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      child: Column(
        children: [
          // Header with Title & Connection Status Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'STUDENT PROFILE',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: LuxuryEmeraldColors.primary,
                ),
              ),
              const ConnectionStatusPill(),
            ],
          ),
          const SizedBox(height: 18),

          // 3D Avatar Halo Crest
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: LuxuryEmeraldColors.primary.withOpacity(0.28),
                      blurRadius: 26,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              Container(
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LuxuryEmeraldColors.goldGradient,
                ),
                child: ClipOval(
                  child: user != null && user.avatarPath.isNotEmpty
                      ? Image.asset(
                          user.avatarPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            size: 42,
                            color: LuxuryEmeraldColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.school,
                          size: 42,
                          color: LuxuryEmeraldColors.primary,
                        ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: LuxuryEmeraldColors.primary,
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: LuxuryEmeraldColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Student Name & Handle
          Text(
            user?.fullName ?? (session.isAdmin ? 'Salon Administrator' : 'Fellow Academic'),
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: LuxuryEmeraldColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            '@${user?.username ?? (session.isAdmin ? 'admin' : 'fellow')} • Oxford & Cambridge Salon',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: LuxuryEmeraldColors.primary,
            ),
          ),
          const SizedBox(height: 18),

          // Academic Stats Vault Card
          LuxuryGlassContainer(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatPill(
                  icon: Icons.star_rounded,
                  color: LuxuryEmeraldColors.primary,
                  value: '${user?.stars ?? 0}',
                  label: 'STARS',
                ),
                _buildDivider(),
                _buildStatPill(
                  icon: Icons.emoji_events_rounded,
                  color: const Color(0xFFFFB800),
                  value: '${user?.trophies ?? 0}',
                  label: 'TROPHIES',
                ),
                _buildDivider(),
                _buildStatPill(
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFFF8A00),
                  value: '${user?.streak ?? 1}d',
                  label: 'STREAK',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Offline-First Sync Engine Status Card
          LuxuryGlassContainer(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.sync_rounded,
                          size: 18,
                          color: LuxuryEmeraldColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'DATA SYNCHRONIZATION',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: LuxuryEmeraldColors.primary,
                          ),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        ref.read(syncEngineProvider).triggerSync();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Manual sync cycle triggered',
                              style: GoogleFonts.plusJakartaSans(fontSize: 12),
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: LuxuryEmeraldColors.surfaceContainerHigh.withOpacity(0.6),
                          border: Border.all(
                            color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.3),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          'Sync Now',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: LuxuryEmeraldColors.secondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  syncState.when(
                    data: (s) {
                      switch (s) {
                        case SyncConnectionState.online:
                        case SyncConnectionState.synced:
                          return 'Cloud Sync Active (PostgreSQL + RLS Online)';
                        case SyncConnectionState.offline:
                          return 'Offline Vault Active (Local SQLite Engine)';
                        case SyncConnectionState.syncing:
                          return 'Synchronizing records with Supabase...';
                        case SyncConnectionState.error:
                          return 'Local SQLite Vault (Cloud sync pending retry)';
                      }
                    },
                    loading: () => 'Detecting network connectivity...',
                    error: (_, __) => 'Offline Vault Active',
                  ),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: LuxuryEmeraldColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Logout Fellowship Button
          LuxuryGoldButton(
            text: 'Logout Fellowship',
            icon: Icons.logout_rounded,
            height: 48,
            onPressed: () {
              ref.read(sessionProvider.notifier).logout();
              Navigator.of(context).pushAndRemoveUntil(
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => const LoginScreen(),
                  transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
                ),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ===========================================================================
  // FLOATING GLASS BOTTOM NAVIGATION BAR (MATCH 04_MAIN_HUB_REF/SCREEN.PNG)
  // ===========================================================================
  Widget _buildFloatingGlassNavBar() {
    final session = ref.watch(sessionProvider);
    final isAdmin = session.isAdmin || session.user?.role == 'admin';

    return Container(
      height: 56.0,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: LuxuryEmeraldColors.primary.withOpacity(0.08),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavIcon(index: 0, icon: Icons.explore_rounded, label: 'Tracks'),
          _buildNavIcon(index: 1, icon: Icons.person_rounded, label: 'Profile'),
          if (isAdmin)
            _buildNavIcon(index: 2, icon: Icons.admin_panel_settings_rounded, label: 'Admin'),
        ],
      ),
    );
  }

  Widget _buildNavIcon({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isActive = _activeTabIndex == index;
    final activeColor = LuxuryEmeraldColors.primary;
    const inactiveColor = Color(0xFF94A3B8);

    return InkWell(
      onTap: () {
        if (_activeTabIndex != index) {
          try {
            HapticFeedback.selectionClick();
          } catch (_) {}
          setState(() => _activeTabIndex = index);
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 3),
            if (isActive)
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: activeColor,
                  boxShadow: [
                    BoxShadow(
                      color: activeColor,
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              )
            else
              const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  // Helper widgets for tabs
  Widget _buildStatPill({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: LuxuryEmeraldColors.onSurface,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: LuxuryEmeraldColors.outline,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 32,
      color: LuxuryEmeraldColors.outlineVariant.withOpacity(0.3),
    );
  }

}

// =============================================================================
// REUSABLE HIGH-RES HUB TRACK CARD WITH TACTILE SCALE-DOWN ANIMATION
// =============================================================================
class _HubTrackCard extends StatefulWidget {
  final String imagePath;
  final String fallbackTitle;
  final List<Color> fallbackGradient;
  final VoidCallback onTap;
  final bool isLocked;
  final bool isKidsCard;
  final Widget? lockBadge;

  const _HubTrackCard({
    required this.imagePath,
    required this.fallbackTitle,
    required this.fallbackGradient,
    required this.onTap,
    this.isLocked = false,
    this.isKidsCard = false,
    this.lockBadge,
  });

  @override
  State<_HubTrackCard> createState() => _HubTrackCardState();
}

class _HubTrackCardState extends State<_HubTrackCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        try {
          HapticFeedback.selectionClick();
        } catch (_) {}
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFDFBA68).withOpacity(0.38),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: const Color(0xFFDFBA68).withOpacity(0.08),
                blurRadius: 8,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // High-Res Asset Background Image
                Image.asset(
                  widget.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.fallbackGradient,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        widget.fallbackTitle,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                // Subtle Luxury Translucent Dim Overlay if Locked
                if (widget.isLocked)
                  Container(
                    color: Colors.black.withOpacity(0.35),
                  ),

                // Frosted Gold Lock Badge
                if (widget.lockBadge != null)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: widget.lockBadge!,
                  ),

                // 3D Kids Adventure World Badges
                if (widget.isKidsCard) ...[
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8EC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFFC800),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFC800).withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🌟', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          Text(
                            '3D ADVENTURE',
                            style: GoogleFonts.fredoka(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF3E2723),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF58CC02),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3F9A00).withValues(alpha: 0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🦁', style: TextStyle(fontSize: 13)),
                          const SizedBox(width: 4),
                          Text(
                            'START QUEST',
                            style: GoogleFonts.fredoka(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
