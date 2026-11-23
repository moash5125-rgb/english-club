import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/kids_clay_theme.dart';
import '../../../widgets/kids_clay/leo_mascot_widget.dart';

/// My Explorer - Mascot Wardrobe & Badges (Screen 10)
class KidsLeoWardrobeScreen extends StatefulWidget {
  const KidsLeoWardrobeScreen({super.key});

  @override
  State<KidsLeoWardrobeScreen> createState() => _KidsLeoWardrobeScreenState();
}

class _KidsLeoWardrobeScreenState extends State<KidsLeoWardrobeScreen> {
  int _activeTab = 0; // 0 = Outfits, 1 = Badges
  String? _equippedHat = 'safari';
  String? _equippedGlasses;
  String? _equippedCape;
  int _coins = 250;

  final List<Map<String, dynamic>> _outfits = [
    {
      'id': 'safari',
      'type': 'hat',
      'name': 'Safari Hat',
      'emoji': '🤠',
      'asset': 'assets/images/kids_clay/wardrobe_safari_hat_3d.png',
      'price': 0,
      'isOwned': true,
    },
    {
      'id': 'cool',
      'type': 'glasses',
      'name': 'Cool Shades',
      'emoji': '🕶️',
      'asset': 'assets/images/kids_clay/wardrobe_sunglasses_3d.png',
      'price': 100,
      'isOwned': true,
    },
    {
      'id': 'hero',
      'type': 'cape',
      'name': 'Hero Cape',
      'emoji': '🦸',
      'asset': 'assets/images/kids_clay/wardrobe_royal_cape_3d.png',
      'price': 150,
      'isOwned': false,
    },
    {
      'id': 'wizard',
      'type': 'hat',
      'name': 'Wizard Hat',
      'emoji': '🧙',
      'asset': 'assets/images/kids_clay/wardrobe_wizard_hat_3d.png',
      'price': 180,
      'isOwned': false,
    },
    {
      'id': 'rainbow_boots',
      'type': 'boots',
      'name': 'Rainbow Boots',
      'emoji': '👢',
      'asset': 'assets/images/kids_clay/wardrobe_rainbow_boots_3d.png',
      'price': 120,
      'isOwned': false,
    },
  ];

  final List<Map<String, dynamic>> _badges = [
    {
      'name': 'Phonics Pioneer',
      'emoji': '🥇',
      'desc': 'Mastered Level 1 Alphabet',
      'isUnlocked': true,
    },
    {
      'name': 'Word Builder',
      'emoji': '🏆',
      'desc': 'Built 20 Words in Monster Game',
      'isUnlocked': true,
    },
    {
      'name': 'Pronunciation Pro',
      'emoji': '🎙️',
      'desc': 'Recorded 15 Speaking Quests',
      'isUnlocked': false,
    },
    {
      'name': 'Island Explorer',
      'emoji': '🏝️',
      'desc': 'Unlocked Island 3',
      'isUnlocked': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6B46C1),
      body: Stack(
        children: [
          // 1. Starry Stage Backdrop Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF4A148C),
                    Color(0xFF6A1B9A),
                    Color(0xFF7B1FA2),
                  ],
                ),
              ),
            ),
          ),

          // 2. Foreground Content
          SafeArea(
            child: Column(
              children: [
                // Top Header Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Image.asset(
                          'assets/images/kids_clay/btn_back_purple_3d.png',
                          width: 44,
                          height: 44,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Color(0xFF4A148C),
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        'My Explorer 🦁',
                        style: GoogleFonts.fredoka(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: KidsClayTheme.cardWarmCream,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: KidsClayTheme.treasureGold, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🪙', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 4),
                            Text(
                              '$_coins',
                              style: GoogleFonts.fredoka(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: KidsClayTheme.textCocoaDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Spotlight Stage with Leo on 3D Pedestal (Screen 10)
                Container(
                  height: 190,
                  alignment: Alignment.center,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Circular Stage Glow
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.amber.withValues(alpha: 0.35),
                              blurRadius: 32,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      // 3D Avatar Pedestal Base
                      Positioned(
                        bottom: 4,
                        child: Image.asset(
                          'assets/images/kids_clay/avatar_pedestal_3d.png',
                          width: 140,
                          height: 48,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                      // Leo Explorer
                      Positioned(
                        bottom: 24,
                        child: LeoMascotWidget(
                          size: 110,
                          state: LeoMascotState.celebrate,
                          equippedHat: _equippedHat,
                          equippedGlasses: _equippedGlasses,
                          equippedCape: _equippedCape,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tab Switcher Pill (Outfits / Badges)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 8.0),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _activeTab = 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _activeTab == 0 ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Center(
                                child: Text(
                                  'Outfits',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: _activeTab == 0
                                        ? const Color(0xFF4A148C)
                                        : Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _activeTab = 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _activeTab == 1 ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Center(
                                child: Text(
                                  'Badges',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: _activeTab == 1
                                        ? const Color(0xFF4A148C)
                                        : Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Lower Sheet with Items
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: KidsClayTheme.cardWarmCream,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: _activeTab == 0 ? _buildOutfitsGrid() : _buildBadgesGrid(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutfitsGrid() {
    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _outfits.length,
      itemBuilder: (context, index) {
        final item = _outfits[index];
        final id = item['id'] as String;
        final type = item['type'] as String;
        final isOwned = item['isOwned'] as bool;
        final price = item['price'] as int;

        final isEquipped = (type == 'hat' && _equippedHat == id) ||
            (type == 'glasses' && _equippedGlasses == id) ||
            (type == 'cape' && _equippedCape == id);

        return GestureDetector(
          onTap: () {
            try {
              HapticFeedback.lightImpact();
            } catch (_) {}
            if (isOwned) {
              setState(() {
                if (type == 'hat') {
                  _equippedHat = isEquipped ? null : id;
                } else if (type == 'glasses') {
                  _equippedGlasses = isEquipped ? null : id;
                } else if (type == 'cape') {
                  _equippedCape = isEquipped ? null : id;
                }
              });
            } else if (_coins >= price) {
              setState(() {
                _coins -= price;
                item['isOwned'] = true;
                if (type == 'hat') _equippedHat = id;
                if (type == 'glasses') _equippedGlasses = id;
                if (type == 'cape') _equippedCape = id;
              });
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isEquipped ? KidsClayTheme.actionGreen : KidsClayTheme.cardBorder,
                width: isEquipped ? 2.5 : 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (item['asset'] != null)
                  Image.asset(
                    item['asset'] as String,
                    width: 44,
                    height: 44,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Text(item['emoji'] as String, style: const TextStyle(fontSize: 34)),
                  )
                else
                  Text(item['emoji'] as String, style: const TextStyle(fontSize: 34)),
                const SizedBox(height: 6),
                Text(
                  item['name'] as String,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KidsClayTheme.textCocoaDark,
                  ),
                ),
                const SizedBox(height: 4),
                if (isEquipped)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: KidsClayTheme.actionGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Wearing',
                      style: GoogleFonts.fredoka(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  )
                else if (isOwned)
                  Text(
                    'Owned',
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF64748B),
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🪙', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 2),
                      Text(
                        '$price',
                        style: GoogleFonts.fredoka(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: KidsClayTheme.speakingOrangeLip,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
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

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUnlocked ? KidsClayTheme.treasureGold : const Color(0xFFE2E8F0),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Text(
                badge['emoji'] as String,
                style: TextStyle(
                  fontSize: 32,
                  color: isUnlocked ? null : Colors.grey,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      badge['name'] as String,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isUnlocked
                            ? KidsClayTheme.textCocoaDark
                            : const Color(0xFF94A3B8),
                      ),
                    ),
                    Text(
                      badge['desc'] as String,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              if (isUnlocked)
                const Icon(Icons.check_circle_rounded, color: KidsClayTheme.actionGreen, size: 22)
              else
                const Icon(Icons.lock_rounded, color: Color(0xFF94A3B8), size: 20),
            ],
          ),
        );
      },
    );
  }
}
