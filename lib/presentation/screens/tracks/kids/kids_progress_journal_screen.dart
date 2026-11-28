import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../providers/app_providers.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';
import '../../../widgets/rewards/interactive_3d_trophy.dart';
import '../../../widgets/rewards/realistic_star_widgets.dart';

/// Child Progress, Mistakes Review & Rewards Reference Page.
/// Shows:
/// - The child's active companion & personal name ("Mohamed's Explorer Journal")
/// - Total Stars, Coins, Rank tier progress & completed Units across Levels 1..5
/// - Mistakes Bank showing full unclipped mistake explanations for easy practice
/// - Direct link to Interactive 3D Trophy Showcase
class KidsProgressJournalScreen extends ConsumerStatefulWidget {
  const KidsProgressJournalScreen({super.key});

  @override
  ConsumerState<KidsProgressJournalScreen> createState() =>
      _KidsProgressJournalScreenState();
}

class _KidsProgressJournalScreenState
    extends ConsumerState<KidsProgressJournalScreen> {
  int _tab = 0; // 0 = Progress, 1 = Mistakes Bank, 2 = Trophies

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final totalStars = user?.stars ?? 120;
    final streak = user?.streak ?? 5;

    return ValueListenableBuilder<int>(
      valueListenable: KidsStateManager.instance.revision,
      builder: (context, _, __) {
        final mgr = KidsStateManager.instance;
        final userName = mgr.getExplorerUserName();
        final buddy = mgr.getSelectedBuddy();
        final buddyName = mgr.getBuddyName(buddy);
        final coins = mgr.getExplorerCoins();
        final rank = mgr.getExplorerRank(totalStars);
        final mistakes = mgr.getMistakes();

        int totalCompletedUnits = 0;
        for (int lvl = 1; lvl <= 5; lvl++) {
          totalCompletedUnits += mgr.getCompletedUnitsCount(lvl);
        }

        final titleText = userName.isNotEmpty
            ? '$userName\'s Explorer Journal'
            : 'My Explorer Journal';

        return Scaffold(
          backgroundColor: const Color(0xFFE0F2FE),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF7DD3FC),
                  Color(0xFFE0F2FE),
                  Color(0xFFFEF9C3),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
                              ),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            titleText,
                            softWrap: true,
                            style: GoogleFonts.fredoka(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0C4A6E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Buddy & Stats Hero Banner
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: ClayPillowCard(
                      borderRadius: 26,
                      glowMode: ClayPillowGlow.gold,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const ActiveExplorerAvatar(
                            width: 78,
                            height: 104,
                            isHappy: true,
                            showNameBadge: false,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${rank.emoji} ${rank.title}',
                                  softWrap: true,
                                  style: GoogleFonts.fredoka(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF92400E),
                                  ),
                                ),
                                Text(
                                  'With $buddyName • $totalCompletedUnits/40 Units Mastered',
                                  softWrap: true,
                                  style: GoogleFonts.nunito(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF475569),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _statChip(
                                      const Realistic3DStar(size: 16),
                                      '$totalStars Stars',
                                      const Color(0xFFE0F2FE),
                                      const Color(0xFF0369A1),
                                    ),
                                    _statChip(
                                      const GoldCoin3DBadge(size: 16),
                                      '$coins Coins',
                                      const Color(0xFFFEF3C7),
                                      const Color(0xFF92400E),
                                    ),
                                    _statChip(
                                      const Icon(
                                        Icons.local_fire_department_rounded,
                                        size: 16,
                                        color: Color(0xFFEA580C),
                                      ),
                                      '$streak Day Streak',
                                      const Color(0xFFFFEDD5),
                                      const Color(0xFF9A3412),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 3 Tab Pills
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        _tabButton(0, 'Progress', Icons.map_rounded),
                        const SizedBox(width: 8),
                        _tabButton(
                          1,
                          'Mistakes (${mistakes.length})',
                          Icons.lightbulb_rounded,
                        ),
                        const SizedBox(width: 8),
                        _tabButton(2, 'Trophies', Icons.emoji_events_rounded),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: _tab == 0
                        ? _buildLevelsProgressList(mgr)
                        : (_tab == 1
                            ? _buildMistakesBankList(mistakes, mgr)
                            : SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  4,
                                  14,
                                  20,
                                ),
                                child: Interactive3DTrophyShowcase(
                                  totalStars: totalStars,
                                ),
                              )),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statChip(
    Widget icon,
    String text,
    Color bg,
    Color fg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.fredoka(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(int index, String label, IconData icon) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          OfflineSoundEffects.instance.play(KidsSfx.tap);
          setState(() => _tab = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [Color(0xFF0EA5E9), Color(0xFF2563EB)],
                  )
                : null,
            color: active ? null : Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 1.8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? Colors.white : const Color(0xFF334155),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  softWrap: true,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : const Color(0xFF334155),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelsProgressList(KidsStateManager mgr) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 20),
      itemCount: 5,
      itemBuilder: (context, idx) {
        final lvl = idx + 1;
        final done = mgr.getCompletedUnitsCount(lvl);
        final units = KidsUnitsCatalog.getUnitsForLevel(lvl);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ClayPillowCard(
            borderRadius: 22,
            showInnerNest: false,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Level $lvl Adventure',
                      style: GoogleFonts.fredoka(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF4E2A12),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$done / 8 Units',
                      style: GoogleFonts.fredoka(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: done / 8.0,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF22C55E),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: units.map((u) {
                    final uDone = mgr.isUnitCompleted(lvl, u.unitNumber);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: uDone
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: uDone
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: Text(
                        '${u.badgeEmoji} U${u.unitNumber}${uDone ? ' ✓' : ''}',
                        style: GoogleFonts.fredoka(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: uDone
                              ? const Color(0xFF15803D)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMistakesBankList(
    List<MistakeEntry> mistakes,
    KidsStateManager mgr,
  ) {
    if (mistakes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: ClayPillowCard(
          borderRadius: 26,
          glowMode: ClayPillowGlow.green,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BuddyPortraitBadge(size: 70),
              const SizedBox(height: 12),
              Text(
                mgr.personalizedMessage(
                  'No mistakes saved right now! Keep shining!',
                ),
                textAlign: TextAlign.center,
                softWrap: true,
                style: GoogleFonts.fredoka(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF15803D),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 20),
      itemCount: mistakes.length + 1,
      itemBuilder: (context, idx) {
        if (idx == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Clay3DButton(
              text: 'Clear All Reviewed Mistakes ✓',
              height: 44,
              fontSize: 13.5,
              surfaceColor: const Color(0xFF10B981),
              lipColor: const Color(0xFF047857),
              onTap: () async {
                OfflineSoundEffects.instance.play(KidsSfx.chime);
                await mgr.clearAllMistakes();
              },
            ),
          );
        }
        final m = mistakes[idx - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ClayPillowCard(
            borderRadius: 22,
            glowMode: ClayPillowGlow.coral,
            showInnerNest: false,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Lv.${m.levelNumber} • ${m.skill}',
                        style: GoogleFonts.fredoka(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF9F1239),
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        OfflineSoundEffects.instance.play(KidsSfx.tap);
                        mgr.removeMistake(m.id);
                      },
                      child: Text(
                        'Mastered ✓',
                        style: GoogleFonts.fredoka(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  m.question,
                  softWrap: true,
                  style: GoogleFonts.fredoka(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF4E2A12),
                  ),
                ),
                const SizedBox(height: 6),
                if (m.chosenAnswer.isNotEmpty)
                  Text(
                    'Tried: "${m.chosenAnswer}"   →   Correct: "${m.correctAnswer}"',
                    softWrap: true,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0369A1),
                    ),
                  )
                else
                  Text(
                    'Correct: "${m.correctAnswer}"',
                    softWrap: true,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0369A1),
                    ),
                  ),
                if (m.tip.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BuddyPortraitBadge(size: 32),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          m.tip,
                          softWrap: true,
                          style: GoogleFonts.nunito(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
