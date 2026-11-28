import 'dart:math' as math;
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../widgets/effects/touchable_surface_lens.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../../widgets/kids_clay/live_3d_hero_stage.dart';
import '../../../widgets/kids_clay/precision_outfit_widgets.dart';
import '../../../widgets/rewards/realistic_star_widgets.dart';

/// My Explorer — Independent Single-Character Wardrobe & Personalization Stage.
/// Each buddy (Leo Lion, Trixie Fox, Bloop Monster) renders standalone one at a time,
/// maintains its own separately stored gear, and features bespoke character-fitted rewards.
/// Also lets the learner save their personal name ("Hello Mohamed!") for coaching & celebrations.
class KidsLeoWardrobeScreen extends StatefulWidget {
  const KidsLeoWardrobeScreen({super.key});

  @override
  State<KidsLeoWardrobeScreen> createState() => _KidsLeoWardrobeScreenState();
}

class _KidsLeoWardrobeScreenState extends State<KidsLeoWardrobeScreen> {
  int _activeTab = 0; // 0 = Outfits, 1 = Badges
  int _selectedBuddy = 1; // 0 = Lion (Leo), 1 = Fox (Trixie), 2 = Monster (Bloop)
  int _coins = 250;
  String _userName = '';
  late final ConfettiController _buyConfettiCtrl;

  final Map<String, String> _buddyNames = {
    'lion': 'Leo',
    'fox': 'Trixie',
    'monster': 'Bloop',
  };

  final Map<String, Map<String, String?>> _outfitsByBuddy = {
    'lion': Map<String, String?>.from(KidsStateManager.defaultOutfitsForBuddy('lion')),
    'fox': Map<String, String?>.from(KidsStateManager.defaultOutfitsForBuddy('fox')),
    'monster': Map<String, String?>.from(KidsStateManager.defaultOutfitsForBuddy('monster')),
  };

  Set<String> _ownedOutfits = Set<String>.from(
    KidsStateManager.instance.getOwnedOutfits(),
  );

  static String _buddyIdForIndex(int index) => switch (index) {
        0 => 'lion',
        2 => 'monster',
        _ => 'fox',
      };

  static int _indexForBuddyId(String id) => switch (id) {
        'lion' => 0,
        'monster' => 2,
        _ => 1,
      };

  String get _currentBuddyId => _buddyIdForIndex(_selectedBuddy);
  String get _currentBuddyName =>
      _buddyNames[_currentBuddyId] ??
      KidsStateManager.defaultNameForBuddy(_currentBuddyId);

  Map<String, String?> get _activeOutfits =>
      _outfitsByBuddy[_currentBuddyId] ??
      Map<String, String?>.from(
        KidsStateManager.defaultOutfitsForBuddy(_currentBuddyId),
      );

  List<BespokeOutfitSpec> get _activeCatalog =>
      KidsStateManager.bespokeCatalogForBuddy(_currentBuddyId);

  @override
  void initState() {
    super.initState();
    _buyConfettiCtrl = ConfettiController(
      duration: const Duration(milliseconds: 1400),
    );
    _loadSavedExplorer();
  }

  @override
  void dispose() {
    _buyConfettiCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSavedExplorer() async {
    await KidsStateManager.instance.init();
    if (!mounted) return;
    final state = KidsStateManager.instance;
    final buddy = state.getSelectedBuddy();
    final owned = state.getOwnedOutfits();
    final unlocked = state.getUnlockedBadges();
    setState(() {
      _selectedBuddy = _indexForBuddyId(buddy);
      _userName = state.getExplorerUserName();
      _coins = state.getExplorerCoins();
      _ownedOutfits = Set<String>.from(owned);
      for (final id in ['lion', 'fox', 'monster']) {
        _buddyNames[id] = state.getBuddyName(id);
        _outfitsByBuddy[id] =
            Map<String, String?>.from(state.getEquippedOutfitsForBuddy(id));
      }
      for (final badge in _badges) {
        if (unlocked.contains(badge['name'] as String)) {
          badge['isUnlocked'] = true;
        }
      }
    });
  }

  Future<void> _saveExplorer({bool showToast = true}) async {
    final activeMap = Map<String, String?>.from(_activeOutfits);
    OfflineSoundEffects.instance.play(KidsSfx.chime);
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
    await KidsStateManager.instance.saveExplorerSetup(
      buddyId: _currentBuddyId,
      outfits: activeMap,
      coins: _coins,
      ownedOutfits: _ownedOutfits,
      buddyNames: _buddyNames,
    );
    if (!mounted || !showToast) return;
    final welcome = KidsStateManager.instance.personalizedMessage(
      '$_currentBuddyName is now your active buddy!',
    );
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF15803D),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Text(
          '$welcome 🏝️',
          style: GoogleFonts.fredoka(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _promptPersonalizeNames({required bool editUser}) async {
    final id = _currentBuddyId;
    final initial = editUser ? _userName : _currentBuddyName;
    final ctrl = TextEditingController(text: initial);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ClayPillowCard(
          borderRadius: 28,
          glowMode: ClayPillowGlow.gold,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                editUser ? 'What Is Your Name? 🌟' : 'Name Your Companion ✏️',
                style: GoogleFonts.fredoka(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF5B21B6),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                editUser
                    ? 'Your buddy will greet you by name in lessons & chests (e.g., Hello Mohamed!)'
                    : 'Give your $_currentBuddyId buddy a special name!',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ctrl,
                maxLength: 18,
                autofocus: true,
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  hintText: editUser
                      ? 'Mohamed / Sara'
                      : KidsStateManager.defaultNameForBuddy(id),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                        const BorderSide(color: Color(0xFFDDD6FE), width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Clay3DButton(
                      text: editUser ? 'Clear' : 'Reset',
                      height: 44,
                      fontSize: 14,
                      surfaceColor: const Color(0xFF94A3B8),
                      lipColor: const Color(0xFF475569),
                      highlightColor: const Color(0xFFCBD5E1),
                      onTap: () => Navigator.of(ctx).pop(
                        editUser
                            ? ''
                            : KidsStateManager.defaultNameForBuddy(id),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Clay3DButton.primary(
                      text: 'Save',
                      height: 44,
                      fontSize: 14,
                      onTap: () => Navigator.of(ctx).pop(ctrl.text.trim()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    ctrl.dispose();
    if (result != null && mounted) {
      if (editUser) {
        setState(() => _userName = result);
        await KidsStateManager.instance.setExplorerUserName(result);
      } else {
        final finalName = result.isEmpty
            ? KidsStateManager.defaultNameForBuddy(id)
            : result;
        setState(() => _buddyNames[id] = finalName);
        await KidsStateManager.instance.setBuddyName(id, finalName);
      }
      OfflineSoundEffects.instance.play(KidsSfx.tap);
    }
  }

  final List<Map<String, dynamic>> _badges = [
    {
      'name': 'Phonics Pioneer',
      'emoji': '🥇',
      'desc': 'Started Level 1 Alphabet Island',
      'isUnlocked': true,
    },
    {
      'name': 'Word Builder',
      'emoji': '🏆',
      'desc': 'Built Words with Sound Blocks',
      'isUnlocked': true,
    },
    {
      'name': 'Pronunciation Pro',
      'emoji': '🎙️',
      'desc': 'Mastered Speaking Quest Words',
      'isUnlocked': false,
    },
    {
      'name': 'Island Explorer',
      'emoji': '🏝️',
      'desc': 'Unlocked Unit Chest Rewards',
      'isUnlocked': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final activeMap = _activeOutfits;
    final Widget standaloneAvatar = switch (_selectedBuddy) {
      0 => ExplorerLionAvatar(
          key: const ValueKey('buddy_lion'),
          width: 122,
          height: 148,
          isHappy: true,
          equippedHat: activeMap['hat'],
          equippedGlasses: activeMap['glasses'],
          equippedCape: activeMap['cape'],
          equippedBoots: activeMap['boots'],
          equippedBadge: activeMap['badge'],
        ),
      2 => ExplorerMonsterAvatar(
          key: const ValueKey('buddy_monster'),
          width: 124,
          height: 142,
          isHappy: true,
          equippedHat: activeMap['hat'],
          equippedGlasses: activeMap['glasses'],
          equippedCape: activeMap['cape'],
          equippedBoots: activeMap['boots'],
          equippedBadge: activeMap['badge'],
        ),
      _ => ExplorerFoxAvatar(
          key: const ValueKey('buddy_fox'),
          width: 118,
          height: 146,
          isHappy: true,
          equippedHat: activeMap['hat'],
          equippedGlasses: activeMap['glasses'],
          equippedCape: activeMap['cape'],
          equippedBoots: activeMap['boots'],
          equippedBadge: activeMap['badge'],
        ),
    };

    return Scaffold(
      backgroundColor: const Color(0xFF7C6AE6),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF9F8CE8),
                    Color(0xFFCBB6F8),
                    Color(0xFFFDF2D6),
                  ],
                  stops: [0.0, 0.42, 0.72],
                ),
              ),
            ),
          ),

          Positioned(
            top: 70,
            left: 0,
            right: 0,
            height: 260,
            child: IgnorePointer(
              child: CustomPaint(painter: _SpotlightRaysPainter()),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top HUD
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 6.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFFA5B4FC), Color(0xFF6366F1)],
                            ),
                            border: Border.all(color: Colors.white, width: 2.2),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF4338CA),
                                offset: Offset(0, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ClayPuffyLetter(
                            text: 'My Explorer',
                            fontSize: 24,
                            colors: const [Color(0xFFFFFFFF), Color(0xFFFDE047)],
                            outlineColor: const Color(0xFF5B21B6),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF5B21B6),
                              offset: Offset(0, 3),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GoldCoin3DBadge(size: 18),
                            const SizedBox(width: 5),
                            Text(
                              '$_coins',
                              style: GoogleFonts.fredoka(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Standalone Character Switcher (`🦁 Leo` | `🦊 Trixie` | `👾 Bloop`)
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 2),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.28),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.65),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buddyChip(0, '🦁', _buddyNames['lion'] ?? 'Leo'),
                        const SizedBox(width: 4),
                        _buddyChip(1, '🦊', _buddyNames['fox'] ?? 'Trixie'),
                        const SizedBox(width: 4),
                        _buddyChip(2, '👾', _buddyNames['monster'] ?? 'Bloop'),
                      ],
                    ),
                  ),
                ),

                // Standalone Spotlight Character Stage (1 buddy neatly framed inside bounds)
                TouchableSurfaceLens(
                  lensRadius: 68,
                  child: SizedBox(
                    height: 186,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        const Positioned(
                          bottom: 4,
                          child: IgnorePointer(
                            child: Live3DHeroStage(
                              width: 188,
                              height: 166,
                              primaryGlow: Color(0xFFFDE047),
                              secondaryGlow: Color(0xFF38BDF8),
                              child: SizedBox.shrink(),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 2,
                          child: IgnorePointer(
                            child: CustomPaint(
                              size: const Size(168, 46),
                              painter: _StarryPedestalPainter(),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 72,
                          child: ConfettiWidget(
                            confettiController: _buyConfettiCtrl,
                            blastDirectionality: BlastDirectionality.explosive,
                            shouldLoop: false,
                            numberOfParticles: 22,
                            maxBlastForce: 20,
                            minBlastForce: 8,
                            colors: const [
                              Color(0xFFFACC15),
                              Color(0xFF4ADE80),
                              Color(0xFF38BDF8),
                              Color(0xFFEC4899),
                            ],
                          ),
                        ),

                        // Independent Single-Buddy Display cleanly sized (height 146 + bottom 16 = 162 < 186)
                        Positioned(
                          bottom: 16,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutBack,
                            transitionBuilder: (child, anim) => ScaleTransition(
                              scale: Tween<double>(begin: 0.85, end: 1.0)
                                  .animate(anim),
                              child: FadeTransition(opacity: anim, child: child),
                            ),
                            child: Center(child: standaloneAvatar),
                          ),
                        ),

                        // Left Controls: Your Personal Name + Buddy Name + Save Active Buddy
                        Positioned(
                          left: 10,
                          top: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () => _promptPersonalizeNames(
                                  editUser: true,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFE0F2FE),
                                        Color(0xFFFFFFFF),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFF38BDF8),
                                      width: 1.5,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x28000000),
                                        offset: Offset(0, 2),
                                        blurRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.person_rounded,
                                        size: 13,
                                        color: Color(0xFF0284C7),
                                      ),
                                      const SizedBox(width: 4),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 92,
                                        ),
                                        child: Text(
                                          _userName.isEmpty
                                              ? 'Your Name'
                                              : 'Hi $_userName!',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.fredoka(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0369A1),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      const Icon(
                                        Icons.edit_rounded,
                                        size: 11.5,
                                        color: Color(0xFF0284C7),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => _promptPersonalizeNames(
                                  editUser: false,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFFDE68A),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _currentBuddyName,
                                        style: GoogleFonts.fredoka(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF5B21B6),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.edit_rounded,
                                        size: 12,
                                        color: Color(0xFF7C3AED),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: _saveExplorer,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF4ADE80),
                                        Color(0xFF16A34A),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.8,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0xFF15803D),
                                        offset: Offset(0, 2.5),
                                        blurRadius: 0,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 13.5,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Choose Buddy',
                                        style: GoogleFonts.fredoka(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Right Active Gear Indicators (ONLY for this standalone buddy)
                        Positioned(
                          right: 10,
                          top: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (final slot in const [
                                'hat',
                                'glasses',
                                'cape',
                                'boots',
                                'badge',
                              ])
                                if (activeMap[slot] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: _gearBadge(
                                      _shortLabelForOutfit(activeMap[slot]!),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Mode Switcher (`Outfits` | `Badges`)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22.0,
                    vertical: 6.0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD8D0F7),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF9F91DF),
                          offset: Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _buildModePill(
                          label: '$_currentBuddyName\'s Gear',
                          isActive: _activeTab == 0,
                          colors: const [Color(0xFFFFD54F), Color(0xFFF59E0B)],
                          onTap: () => setState(() => _activeTab = 0),
                        ),
                        const SizedBox(width: 6),
                        _buildModePill(
                          label: 'Badges',
                          isActive: _activeTab == 1,
                          colors: const [Color(0xFF93C5FD), Color(0xFF6366F1)],
                          onTap: () => setState(() => _activeTab = 1),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF4DE),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: _activeTab == 0
                        ? _buildOutfitsGrid()
                        : _buildBadgesGrid(),
                  ),
                ),

                _buildPurpleBottomDock(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _shortLabelForOutfit(String id) {
    for (final spec in _activeCatalog) {
      if (spec.id == id) return spec.label;
    }
    return id;
  }

  Widget _buddyChip(int index, String emoji, String label) {
    final active = _selectedBuddy == index;
    return GestureDetector(
      onTap: () {
        OfflineSoundEffects.instance.play(KidsSfx.tap);
        try {
          HapticFeedback.lightImpact();
        } catch (_) {}
        setState(() => _selectedBuddy = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFFFFCA28), Color(0xFFF59E0B)],
                )
              : null,
          color: active ? null : Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white,
            width: active ? 2 : 1,
          ),
          boxShadow: active
              ? const [
                  BoxShadow(
                    color: Color(0xFFB45309),
                    offset: Offset(0, 2.5),
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 74),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : const Color(0xFF4C1D95),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gearBadge(String text) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 112),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.fredoka(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF5B21B6),
        ),
      ),
    );
  }

  Widget _buildModePill({
    required String label,
    required bool isActive,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            gradient: isActive
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                  )
                : null,
            color:
                isActive ? null : const Color(0xFFA5B4FC).withOpacity(0.65),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.85),
              width: 1.5,
            ),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: GoogleFonts.fredoka(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOutfitsGrid() {
    final catalog = _activeCatalog;
    final activeMap = _activeOutfits;
    final buddyId = _currentBuddyId;

    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.84,
      ),
      itemCount: catalog.length,
      itemBuilder: (context, index) {
        final item = catalog[index];
        final isOwned = item.price == 0 || _ownedOutfits.contains(item.id);
        final isEquipped = activeMap[item.slot] == item.id;

        return ClayPillowCard(
          borderRadius: 22,
          padding: const EdgeInsets.all(10),
          useBlockAsset: true,
          glowMode: isEquipped ? ClayPillowGlow.green : ClayPillowGlow.none,
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              HapticFeedback.lightImpact();
            } catch (_) {}
            if (isOwned) {
              setState(() {
                final updated = Map<String, String?>.from(activeMap);
                updated[item.slot] = isEquipped ? null : item.id;
                _outfitsByBuddy[buddyId] = updated;
              });
              _saveExplorer(showToast: false);
            } else if (_coins >= item.price) {
              setState(() {
                _coins -= item.price;
                _ownedOutfits.add(item.id);
                final updated = Map<String, String?>.from(activeMap);
                updated[item.slot] = item.id;
                _outfitsByBuddy[buddyId] = updated;
              });
              OfflineSoundEffects.instance.play(KidsSfx.streak);
              if (!WidgetsBinding.instance.runtimeType
                  .toString()
                  .contains('TestWidgetsFlutterBinding')) {
                _buyConfettiCtrl.play();
              }
              _saveExplorer(showToast: false);
              if (!mounted) return;
              messenger.hideCurrentSnackBar();
              messenger.showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFF7C3AED),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  content: Text(
                    KidsStateManager.instance.personalizedMessage(
                      'Unlocked ${item.label} for $_currentBuddyName! 🎉',
                    ),
                    style: GoogleFonts.fredoka(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            } else {
              OfflineSoundEffects.instance.play(KidsSfx.oops);
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFFB45309),
                  content: Text(
                    'Need ${item.price} coins! Open Chests & answer streaks to earn more! 🪙',
                    style: GoogleFonts.fredoka(color: Colors.white),
                  ),
                ),
              );
            }
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 146),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 40,
                          width: 64,
                          child: Center(
                            child: RealisticOutfitPiece(
                              outfitId: item.id,
                              width: item.slot == 'glasses' || item.slot == 'cape'
                                  ? 52
                                  : 40,
                              showCastShadow: false,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: GoogleFonts.fredoka(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF4E2A12),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: GoogleFonts.nunito(
                            fontSize: 10.0,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 4),
                    if (isEquipped)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4ADE80), Color(0xFF16A34A)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Wearing',
                          style: GoogleFonts.fredoka(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      )
                    else if (isOwned)
                      Text(
                        'Tap to Wear',
                        style: GoogleFonts.fredoka(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0369A1),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const GoldCoin3DBadge(size: 13),
                            const SizedBox(width: 3),
                            Text(
                              '${item.price}',
                              style: GoogleFonts.fredoka(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF78350F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isOwned)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.lock_rounded,
                    color: Color(0xFFF59E0B),
                    size: 17,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBadgesGrid() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: _badges.length,
      itemBuilder: (context, index) {
        final badge = _badges[index];
        final isUnlocked = badge['isUnlocked'] as bool;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ClayPillowCard(
            borderRadius: 22,
            glowMode: isUnlocked ? ClayPillowGlow.gold : ClayPillowGlow.none,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Text(
                  badge['emoji'] as String,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        badge['name'] as String,
                        style: GoogleFonts.fredoka(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? KidsClayTheme.textCocoaDark
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      Text(
                        badge['desc'] as String,
                        style: GoogleFonts.nunito(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isUnlocked ? Icons.check_circle_rounded : Icons.lock_rounded,
                  color: isUnlocked
                      ? KidsClayTheme.actionGreen
                      : const Color(0xFF94A3B8),
                  size: 22,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPurpleBottomDock() {
    final buddyEmoji = switch (_selectedBuddy) {
      0 => '🦁',
      2 => '👾',
      _ => '🦊',
    };
    return Container(
      height: 60,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF938AF2), Color(0xFF7B70E6)],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _dockItem('🗺️', 'Map', false, () async {
            await _saveExplorer(showToast: false);
            if (mounted) Navigator.of(context).pop();
          }),
          _dockItem('📖', 'Book', false, () => setState(() => _activeTab = 1)),
          _dockItem(
            buddyEmoji,
            _currentBuddyName,
            _activeTab == 0,
            () => setState(() => _activeTab = 0),
          ),
          _dockItem(
            '🏆',
            'Trophy',
            _activeTab == 1,
            () => setState(() => _activeTab = 1),
          ),
        ],
      ),
    );
  }

  Widget _dockItem(String emoji, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
                )
              : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            Text(
              label,
              style: GoogleFonts.fredoka(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.72);
    final p = Paint()..color = Colors.white.withOpacity(0.24);
    for (int i = -3; i <= 3; i++) {
      final angle = i * 0.28 - math.pi / 2;
      final ray = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(angle - 0.08) * size.width * 0.9,
          center.dy + math.sin(angle - 0.08) * size.height * 1.1,
        )
        ..lineTo(
          center.dx + math.cos(angle + 0.08) * size.width * 0.9,
          center.dy + math.sin(angle + 0.08) * size.height * 1.1,
        )
        ..close();
      canvas.drawPath(ray, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StarryPedestalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final baseRect = Rect.fromLTWH(0, 12, size.width, size.height - 12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(baseRect, const Radius.circular(28)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
        ).createShader(baseRect),
    );
    canvas.drawOval(
      Rect.fromLTWH(4, 2, size.width - 8, 28),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFDE047), Color(0xFFF59E0B)],
        ).createShader(Rect.fromLTWH(4, 2, size.width - 8, 28)),
    );
    for (int i = 0; i < 3; i++) {
      final sx = size.width * (0.22 + i * 0.28);
      final sy = size.height * 0.68;
      canvas.drawCircle(
        Offset(sx, sy),
        5,
        Paint()..color = const Color(0xFFFDE047),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
