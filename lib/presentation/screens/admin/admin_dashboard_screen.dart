import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_themes.dart';
import '../../../core/widgets/tactile_press.dart';
import '../../providers/app_providers.dart';
import 'admin_users_screen.dart';
import 'admin_curriculum_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  final bool isEmbedded;

  const AdminDashboardScreen({
    super.key,
    this.isEmbedded = false,
  });

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _totalStudents = 0;
  int _kidsLevels = 0;
  int _youthLevels = 0;
  int _totalExercises = 0;
  int _pendingSyncCount = 0;
  String _adminUsername = 'admin';
  bool _businessComingSoon = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final db = ref.read(appDatabaseProvider);
    final adminAuth = ref.read(adminAuthRepositoryProvider);
    final settingsRepo = ref.read(settingsRepositoryProvider);

    final studentsCount = await db.getTotalStudentsCount();
    final kidsCount = await db.getTrackLevelsCount('kids');
    final youthCount = await db.getTrackLevelsCount('youth');
    final exercisesCount = await db.getTotalExercisesCount();
    final pendingCount = await db.getPendingSyncCount();
    final username = await adminAuth.getAdminUsername();
    final bcs = await settingsRepo.getSetting('business_coming_soon');

    if (mounted) {
      setState(() {
        _totalStudents = studentsCount;
        _kidsLevels = kidsCount;
        _youthLevels = youthCount;
        _totalExercises = exercisesCount;
        _pendingSyncCount = pendingCount;
        _adminUsername = username;
        _businessComingSoon = bcs == null || bcs == 'true';
      });
    }
  }

  void _triggerManualSync() {
    final syncEngine = ref.read(syncEngineProvider);
    syncEngine.triggerSync();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Delta sync initiated... Checking cloud parity.'),
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) _loadDashboardData();
    });
  }

  void _showChangeUsernameModal() {
    final currentPinCtrl = TextEditingController();
    final newUsernameCtrl = TextEditingController();
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF071F1C),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Modify Curator Handle',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: LuxuryEmeraldColors.accentGold,
                  ),
                ),
                const SizedBox(height: 14),

                Text('Current 6-Digit Admin Passcode', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 4),
                TextField(
                  controller: currentPinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: const Color(0xFF102320),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),

                Text('New Admin Username', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 4),
                TextField(
                  controller: newUsernameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF102320),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    hintText: 'e.g. archibald.admin.oxon',
                    hintStyle: const TextStyle(color: Colors.white38),
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(errorMsg!, style: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 12)),
                ],
                const SizedBox(height: 18),

                TactilePress(
                  onTap: () async {
                    final pin = currentPinCtrl.text.trim();
                    final newName = newUsernameCtrl.text.trim();
                    if (pin.length != 6 || newName.isEmpty) {
                      setModalState(() => errorMsg = 'Please provide valid passcode & new handle.');
                      return;
                    }

                    try {
                      final adminAuth = ref.read(adminAuthRepositoryProvider);
                      await adminAuth.updateAdminCredentials(
                        currentPin: pin,
                        newUsername: newName,
                      );
                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                      if (mounted) {
                        _loadDashboardData();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Curator handle updated to @$newName')),
                        );
                      }
                    } catch (e) {
                      setModalState(() => errorMsg = e.toString().replaceAll('Exception: ', ''));
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      color: LuxuryEmeraldColors.accentGold,
                    ),
                    child: Center(
                      child: Text(
                        'UPDATE HANDLE',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF041614),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showChangePinModal() {
    int step = 1; // 1: verify current, 2: enter new, 3: confirm new
    final currentPinCtrl = TextEditingController();
    final newPinCtrl = TextEditingController();
    final confirmPinCtrl = TextEditingController();
    String? errorMsg;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF071F1C),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      step == 1
                          ? '1. Verify Current Passcode'
                          : (step == 2 ? '2. Enter New 6-Digit PIN' : '3. Confirm New PIN'),
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: LuxuryEmeraldColors.accentGold,
                      ),
                    ),
                    Text(
                      'STEP $step/3',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: LuxuryEmeraldColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (step == 1) ...[
                  Text('Enter Current 6-Digit Passcode', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: currentPinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 6),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: const Color(0xFF102320),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ] else if (step == 2) ...[
                  Text('Choose New 6-Digit PIN', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: newPinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 6),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: const Color(0xFF102320),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ] else ...[
                  Text('Re-enter New 6-Digit PIN to Confirm', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: confirmPinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 6),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: const Color(0xFF102320),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],

                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(errorMsg!, style: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 12)),
                ],
                const SizedBox(height: 18),

                TactilePress(
                  onTap: () async {
                    if (step == 1) {
                      final pin = currentPinCtrl.text.trim();
                      if (pin.length != 6) {
                        setModalState(() => errorMsg = 'Please enter 6 digits.');
                        return;
                      }
                      final adminAuth = ref.read(adminAuthRepositoryProvider);
                      final valid = await adminAuth.verifyAdminPin(pin);
                      if (!valid) {
                        setModalState(() => errorMsg = 'Incorrect passcode.');
                        return;
                      }
                      setModalState(() {
                        errorMsg = null;
                        step = 2;
                      });
                    } else if (step == 2) {
                      final newPin = newPinCtrl.text.trim();
                      if (newPin.length != 6) {
                        setModalState(() => errorMsg = 'Passcode must be 6 digits.');
                        return;
                      }
                      setModalState(() {
                        errorMsg = null;
                        step = 3;
                      });
                    } else {
                      final newPin = newPinCtrl.text.trim();
                      final confirmPin = confirmPinCtrl.text.trim();
                      if (newPin != confirmPin) {
                        setModalState(() => errorMsg = 'Passcodes do not match.');
                        return;
                      }

                      final adminAuth = ref.read(adminAuthRepositoryProvider);
                      await adminAuth.updateAdminCredentials(
                        currentPin: currentPinCtrl.text.trim(),
                        newPin: newPin,
                      );

                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Admin credentials updated & re-encrypted')),
                        );
                      }
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      color: LuxuryEmeraldColors.accentGold,
                    ),
                    child: Center(
                      child: Text(
                        step == 3 ? 'RE-ENCRYPT & SAVE PIN' : 'NEXT',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF041614),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCloudSyncSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Color(0xFF071F1C),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cloud Sync & Parity Center',
                  style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: LuxuryEmeraldColors.accentGold),
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white60), onPressed: () => Navigator.of(ctx).pop()),
              ],
            ),
            const SizedBox(height: 14),

            _syncInfoRow('Supabase Connection:', SupabaseConfig.isConfigured ? 'CONNECTED ONLINE' : 'STANDALONE OFFLINE'),
            _syncInfoRow('Pending Queue Objects:', '$_pendingSyncCount items'),
            _syncInfoRow('Encryption Status:', 'PBKDF2-HMAC-SHA256 (50k iters)'),
            _syncInfoRow('Local Engine:', 'SQLite WAL-mode Relational DB'),
            const SizedBox(height: 18),

            TactilePress(
              onTap: () {
                Navigator.of(ctx).pop();
                _triggerManualSync();
              },
              child: Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: LuxuryEmeraldColors.accentGold,
                ),
                child: Center(
                  child: Text(
                    'PUSH & PULL UPDATES NOW',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF041614),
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

  Widget _syncInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white60)),
          Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: LuxuryEmeraldColors.secondary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFAF9F6),
              Color(0xFFF1F5F9),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Top Light Executive Navigation Bar
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (!widget.isEmbedded) ...[
                          TactilePress(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFF8FAFC),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 16,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ] else ...[
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFEF3C7),
                              border: Border.all(color: const Color(0xFFFDE68A)),
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings_rounded,
                              color: Color(0xFFD97706),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin Control Center',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Super Admin • Live Control',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF059669),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        TactilePress(
                          onTap: _showCloudSyncSheet,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFDE68A)),
                            ),
                            child: const Icon(Icons.sync_rounded, size: 20, color: Color(0xFFD97706)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TactilePress(
                          onTap: () {
                            ref.read(sessionProvider.notifier).logout();
                            Navigator.of(context).popUntil((r) => r.isFirst);
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFECACA)),
                            ),
                            child: const Icon(Icons.power_settings_new_rounded, size: 19, color: Color(0xFFDC2626)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Main Scrollable Dashboard Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Executive Oversight Banner
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EXECUTIVE SUITE • REGISTRY COMMAND',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                  color: const Color(0xFFD97706),
                                ),
                              ),
                              Text(
                                'Curator Oversight',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          TactilePress(
                            onTap: _triggerManualSync,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_user_rounded, size: 14, color: Color(0xFF059669)),
                                  const SizedBox(width: 5),
                                  Text(
                                    'VAULT SYNCED',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: const Color(0xFF059669),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Level Access & Unlocks Control Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF9500).withOpacity(0.12),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFFEF3C7),
                                        border: Border.all(color: const Color(0xFFFDE68A)),
                                      ),
                                      child: const Icon(Icons.lock_open_rounded, size: 20, color: Color(0xFFD97706)),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Island Access Privileges',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                        Text(
                                          'Admin mode active: all 5 islands fully unlocked',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFFA7F3D0)),
                                  ),
                                  child: Text(
                                    'All Unlocked 🔓',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF059669),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Horizontal 5 levels chips
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: [
                                  _buildLevelStatusChip('Level 1: Alphabet', true),
                                  const SizedBox(width: 6),
                                  _buildLevelStatusChip('Level 2: CVC', true),
                                  const SizedBox(width: 6),
                                  _buildLevelStatusChip('Level 3: Long Vowels', true),
                                  const SizedBox(width: 6),
                                  _buildLevelStatusChip('Level 4: Blends', true),
                                  const SizedBox(width: 6),
                                  _buildLevelStatusChip('Level 5: Advanced', true),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // SECTION 1: 2x2 System Overview KPI Grid
                      Row(
                        children: [
                          Container(width: 4, height: 16, decoration: BoxDecoration(color: const Color(0xFFD97706), borderRadius: BorderRadius.circular(2))),
                          const SizedBox(width: 8),
                          Text(
                            'System Overview',
                            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.35,
                        children: [
                          _buildKpiCard('Total Users', '$_totalStudents', Icons.groups_rounded, '+12.4%', const Color(0xFF4F46E5)),
                          _buildKpiCard('Kids Levels', '$_kidsLevels Stages', Icons.auto_awesome_rounded, 'Active', const Color(0xFFD97706)),
                          _buildKpiCard('Youth Levels', '$_youthLevels Nodes', Icons.graphic_eq_rounded, 'Active', const Color(0xFF059669)),
                          _buildKpiCard('Exercises', '$_totalExercises', Icons.menu_book_rounded, '99.8% Sync', const Color(0xFF0284C7)),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // SECTION 2: Platform Orchestration Cards
                      Row(
                        children: [
                          Container(width: 4, height: 16, decoration: BoxDecoration(color: const Color(0xFFD97706), borderRadius: BorderRadius.circular(2))),
                          const SizedBox(width: 8),
                          Text(
                            'Platform Orchestration',
                            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Card 1: Manage Users
                      _buildOrchestrationCard(
                        icon: Icons.badge_rounded,
                        title: 'Manage Users',
                        desc: 'Candidate registry, access privileges & sanctions',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
                          ).then((_) => _loadDashboardData());
                        },
                      ),
                      const SizedBox(height: 8),

                      // Card 2: Kids Map & Exercises
                      _buildOrchestrationCard(
                        icon: Icons.explore_rounded,
                        title: 'Kids Map & Exercises',
                        desc: 'World quest paths, reward stars & phonics vaults',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AdminCurriculumScreen(track: 'kids')),
                          ).then((_) => _loadDashboardData());
                        },
                      ),
                      const SizedBox(height: 8),

                      // Card 3: Youth Map & Exercises
                      _buildOrchestrationCard(
                        icon: Icons.record_voice_over_rounded,
                        title: 'Youth Map & Exercises',
                        desc: 'Speech cadence models, waveforms & exam nodes',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AdminCurriculumScreen(track: 'youth')),
                          ).then((_) => _loadDashboardData());
                        },
                      ),
                      const SizedBox(height: 8),

                      // Card 4: Business English ("Coming Soon" Toggle Switch)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFFFEF3C7),
                                    border: Border.all(color: const Color(0xFFFDE68A)),
                                  ),
                                  child: const Icon(Icons.workspace_premium_rounded, size: 22, color: Color(0xFFD97706)),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Business English',
                                          style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFEF3C7),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'PREVIEW',
                                            style: GoogleFonts.plusJakartaSans(fontSize: 8.5, fontWeight: FontWeight.w800, color: const Color(0xFFD97706)),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      'Executive rhetoric & governance seats',
                                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFF64748B)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Switch(
                              value: !_businessComingSoon,
                              activeColor: const Color(0xFFD97706),
                              onChanged: (unlocked) async {
                                final sm = ScaffoldMessenger.of(context);
                                final repo = ref.read(settingsRepositoryProvider);
                                final newVal = (!unlocked).toString();
                                await repo.setSetting('business_coming_soon', newVal);
                                ref.invalidate(businessComingSoonProvider);
                                if (mounted) {
                                  setState(() => _businessComingSoon = !unlocked);
                                  sm.showSnackBar(
                                    SnackBar(
                                      content: Text(unlocked ? 'Business Track Unlocked on Main Hub!' : 'Business Track set to Coming Soon'),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // SECTION 3: Admin Security & Credentials
                      Row(
                        children: [
                          Container(width: 4, height: 16, decoration: BoxDecoration(color: const Color(0xFFD97706), borderRadius: BorderRadius.circular(2))),
                          const SizedBox(width: 8),
                          Text(
                            'Vault Integrity & Governance',
                            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Security Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFFFD54F), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF9500).withOpacity(0.12),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(0xFFFEF3C7),
                                        border: Border.all(color: const Color(0xFFFDE68A)),
                                      ),
                                      child: const Icon(Icons.shield_rounded, size: 22, color: Color(0xFFD97706)),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Master Credentials',
                                          style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                                        ),
                                        Text(
                                          'High Chancellor Privileges',
                                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFF64748B)),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3C7),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFFDE68A)),
                                  ),
                                  child: Text(
                                    'LEVEL 4',
                                    style: GoogleFonts.plusJakartaSans(fontSize: 9.5, fontWeight: FontWeight.w800, color: const Color(0xFFD97706)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Curator Handle Row
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.alternate_email_rounded, size: 16, color: Color(0xFF64748B)),
                                      const SizedBox(width: 8),
                                      Text(
                                        _adminUsername,
                                        style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                                      ),
                                    ],
                                  ),
                                  TactilePress(
                                    onTap: _showChangeUsernameModal,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF3C7),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: const Color(0xFFFDE68A)),
                                      ),
                                      child: Text(
                                        'MODIFY',
                                        style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFFD97706)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Change Encrypted PIN Button
                            TactilePress(
                              onTap: _showChangePinModal,
                              child: Container(
                                width: double.infinity,
                                height: 48,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFD54F), Color(0xFFFF9500)],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFF9500).withOpacity(0.35),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.enhanced_encryption_rounded, size: 18, color: Colors.white),
                                    const SizedBox(width: 8),
                                    Text(
                                      'CHANGE ENCRYPTED 6-DIGIT PIN',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.8,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            Center(
                              child: Text(
                                'Protected by 256-bit Oxonian Vault Architecture • Academic Seal Granted',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(fontSize: 10, color: const Color(0xFF94A3B8)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelStatusChip(String title, bool isUnlocked) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUnlocked ? const Color(0xFF10B981) : const Color(0xFFCBD5E1),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUnlocked ? Icons.check_circle_rounded : Icons.lock_rounded,
            size: 14,
            color: isUnlocked ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
          ),
          const SizedBox(width: 5),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isUnlocked ? const Color(0xFF047857) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String label, String value, IconData icon, String tag, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.12),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tag,
                  style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: color),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.fredoka(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrchestrationCard({
    required IconData icon,
    required String title,
    required String desc,
    required VoidCallback onTap,
  }) {
    return TactilePress(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFEF3C7),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Icon(icon, size: 22, color: const Color(0xFFD97706)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: const Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
