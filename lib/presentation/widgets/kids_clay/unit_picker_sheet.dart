import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/kids_state_manager.dart';
import '../../../core/services/offline_sound_effects.dart';
import '../../../data/models/kids_unit_model.dart';
import 'clay_3d_button.dart';
import 'clay_pillow_card.dart';
import 'kids_mascot_avatars.dart';

/// Prompts the learner when opening a mini-game from a Level Map or Arcade:
/// choose either "Continue Current Unit" or pick any unlocked Unit (1..8) in this Level.
class UnitPickerSheet extends StatelessWidget {
  final int levelNumber;
  final String gameTitle;
  final String gameEmoji;
  final Color accentColor;
  final List<KidsUnitSpec> units;
  final int activeUnitNumber;
  final bool isAdmin;

  const UnitPickerSheet({
    super.key,
    required this.levelNumber,
    required this.gameTitle,
    required this.gameEmoji,
    required this.accentColor,
    required this.units,
    required this.activeUnitNumber,
    required this.isAdmin,
  });

  static Future<KidsUnitSpec?> show({
    required BuildContext context,
    required int levelNumber,
    required String gameTitle,
    required String gameEmoji,
    required Color accentColor,
    required List<KidsUnitSpec> units,
    required int activeUnitNumber,
    required bool isAdmin,
  }) {
    if (units.isEmpty) return Future.value(null);
    return showModalBottomSheet<KidsUnitSpec>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => UnitPickerSheet(
        levelNumber: levelNumber,
        gameTitle: gameTitle,
        gameEmoji: gameEmoji,
        accentColor: accentColor,
        units: units,
        activeUnitNumber: activeUnitNumber,
        isAdmin: isAdmin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeUnit = units.firstWhere(
      (u) => u.unitNumber == activeUnitNumber,
      orElse: () => units.first,
    );
    final promptText = KidsStateManager.instance.personalizedMessage(
      'Play $gameTitle on your current Unit ${activeUnit.unitNumber}, or pick another unit from Level $levelNumber!',
      greetingPrefix: 'Hello',
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          child: ClayCreamBoard(
            borderRadius: 30,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDFC79E),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accentColor.withValues(alpha: 0.45),
                            width: 1.8,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            gameEmoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gameTitle,
                              softWrap: true,
                              style: GoogleFonts.fredoka(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF4E2A12),
                              ),
                            ),
                            Text(
                              'Level $levelNumber • Select Unit Content',
                              style: GoogleFonts.nunito(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BuddyPortraitBadge(size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            promptText,
                            softWrap: true,
                            style: GoogleFonts.fredoka(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF334155),
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Clay3DButton.primary(
                    text: '▶ CURRENT: UNIT ${activeUnit.unitNumber} (${activeUnit.title})',
                    width: double.infinity,
                    height: 54,
                    fontSize: 14.5,
                    onTap: () {
                      OfflineSoundEffects.instance.play(KidsSfx.tap);
                      Navigator.of(context).pop(activeUnit);
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Or choose any Unit in Level $levelNumber:',
                    style: GoogleFonts.fredoka(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7A4B22),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: units.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 2.15,
                    ),
                    itemBuilder: (ctx, i) {
                      final u = units[i];
                      final isCompleted = KidsStateManager.instance
                          .isUnitCompleted(levelNumber, u.unitNumber);
                      final isCurrent = u.unitNumber == activeUnitNumber;
                      final isUnlocked = isAdmin ||
                          isCompleted ||
                          u.unitNumber <= activeUnitNumber;
                      final customTitle = KidsStateManager.instance
                          .getUnitMediaConfig(levelNumber, u.unitNumber)
                          ?.customTitle
                          .trim();
                      final displayTitle =
                          (customTitle != null && customTitle.isNotEmpty)
                              ? customTitle
                              : u.title;

                      return GestureDetector(
                        onTap: () {
                          try {
                            HapticFeedback.selectionClick();
                          } catch (_) {}
                          if (!isUnlocked) {
                            OfflineSoundEffects.instance.play(KidsSfx.oops);
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: const Color(0xFF0F172A),
                                content: Text(
                                  KidsStateManager.instance.personalizedMessage(
                                    'Complete earlier units first to unlock Unit ${u.unitNumber}!',
                                  ),
                                  style: GoogleFonts.fredoka(color: Colors.white),
                                ),
                              ),
                            );
                            return;
                          }
                          OfflineSoundEffects.instance.play(KidsSfx.tap);
                          Navigator.of(context).pop(u);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFFECFCCB)
                                : (isUnlocked
                                    ? Colors.white
                                    : const Color(0xFFF1F5F9)),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isCurrent
                                  ? const Color(0xFF65A30D)
                                  : (isUnlocked
                                      ? u.color.withValues(alpha: 0.45)
                                      : const Color(0xFFCBD5E1)),
                              width: isCurrent ? 2.2 : 1.4,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                isUnlocked ? u.badgeEmoji : '🔒',
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Unit ${u.unitNumber}',
                                            style: GoogleFonts.fredoka(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: isUnlocked
                                                  ? const Color(0xFF1E293B)
                                                  : const Color(0xFF64748B),
                                            ),
                                          ),
                                          if (isCurrent) ...[
                                            const SizedBox(width: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 5,
                                                vertical: 1,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF65A30D),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                'NOW',
                                                style: GoogleFonts.fredoka(
                                                  fontSize: 8.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ] else if (isCompleted) ...[
                                            const SizedBox(width: 4),
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              size: 13,
                                              color: Color(0xFF16A34A),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Text(
                                      displayTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.nunito(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF64748B),
                                      ),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
