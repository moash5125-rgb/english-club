import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/theme/kids_clay_theme.dart';
import '../../../../core/widgets/tactile_press.dart';
import '../../../providers/app_providers.dart';

/// Parent Hub (Screen 11) - Gated, Calm & Insightful Control Center for Parents
class ParentHubScreen extends ConsumerStatefulWidget {
  const ParentHubScreen({super.key});

  @override
  ConsumerState<ParentHubScreen> createState() => _ParentHubScreenState();
}

class _ParentHubScreenState extends ConsumerState<ParentHubScreen> {
  bool _kidModeLock = true;
  bool _offlineAdventureMode = true;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final studentName = user?.fullName ?? user?.username ?? 'Young Explorer';
    final totalStars = user?.stars ?? 0;
    final coins = KidsStateManager.instance.getExplorerCoins();
    final rank = KidsStateManager.instance.getExplorerRank(totalStars);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TactilePress(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        'Parent Hub 🛡️',
                        style: GoogleFonts.fredoka(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        'Learning Insights & Safeguards',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person_rounded, size: 14, color: Color(0xFF2563EB)),
                        const SizedBox(width: 4),
                        Text(
                          studentName,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1D4ED8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. Scrollable Report Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Summary KPI Cards (3 Pastel Cards)
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricCard(
                            emoji: '⭐',
                            title: 'Total Stars',
                            value: '$totalStars ⭐',
                            color: const Color(0xFFFEF3C7),
                            borderColor: const Color(0xFFFDE68A),
                            textColor: const Color(0xFF92400E),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildMetricCard(
                            emoji: '🪙',
                            title: 'Coins Earned',
                            value: '$coins 🪙',
                            color: const Color(0xFFFFEDD5),
                            borderColor: const Color(0xFFFED7AA),
                            textColor: const Color(0xFF9A3412),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildMetricCard(
                            emoji: rank.emoji,
                            title: 'Rank',
                            value: rank.title,
                            color: const Color(0xFFDCFCE7),
                            borderColor: const Color(0xFFBBF7D0),
                            textColor: const Color(0xFF166534),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Weekly Skills Progress
                    _buildSectionContainer(
                      title: 'Weekly Skills Mastery',
                      icon: Icons.insights_rounded,
                      child: Column(
                        children: [
                          _buildSkillRow('Listening & Comprehension', 0.88, const Color(0xFF38BDF8)),
                          const SizedBox(height: 10),
                          _buildSkillRow('Speaking & Pronunciation', 0.74, const Color(0xFFFB923C)),
                          const SizedBox(height: 10),
                          _buildSkillRow('Phonics & Sound Blends', 0.92, const Color(0xFFA855F7)),
                          const SizedBox(height: 10),
                          _buildSkillRow('Letter Tracing & Writing', 0.80, const Color(0xFF4ADE80)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Parental Controls & Safeguards
                    _buildSectionContainer(
                      title: 'Controls & Safety Modes',
                      icon: Icons.security_rounded,
                      child: Column(
                        children: [
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Kid Mode Lock (Safe Mode)',
                              style: GoogleFonts.nunito(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            subtitle: Text(
                              'Locks navigation directly inside Kids Adventure world on launch',
                              style: GoogleFonts.nunito(fontSize: 12, color: const Color(0xFF64748B)),
                            ),
                            value: _kidModeLock,
                            activeColor: KidsClayTheme.actionGreen,
                            onChanged: (val) => setState(() => _kidModeLock = val),
                          ),
                          const Divider(height: 16),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Offline Adventure Mode',
                              style: GoogleFonts.nunito(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            subtitle: Text(
                              'Keeps all current phonics assets & speech cached for offline play',
                              style: GoogleFonts.nunito(fontSize: 12, color: const Color(0xFF64748B)),
                            ),
                            value: _offlineAdventureMode,
                            activeColor: KidsClayTheme.actionGreen,
                            onChanged: (val) => setState(() => _offlineAdventureMode = val),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Smart Spaced Repetition Review Chest
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFDE68A), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: Text('🎁', style: TextStyle(fontSize: 26)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Smart Review Chest Active',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF78350F),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '6 words scheduled for spaced reinforcement this week (apple, bed, cat, ant, pin, sit).',
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF92400E),
                                  ),
                                ),
                              ],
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
    );
  }

  Widget _buildMetricCard({
    required String emoji,
    required String title,
    required String value,
    required Color color,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.fredoka(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: textColor.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContainer({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF3B82F6)),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.fredoka(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildSkillRow(String skill, double progress, Color barColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              skill,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF334155),
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: GoogleFonts.fredoka(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
