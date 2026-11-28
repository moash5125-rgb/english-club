import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/kids_state_manager.dart';
import '../../../core/theme/app_themes.dart';
import '../../../core/widgets/tactile_press.dart';
import '../../../data/models/exercise_model.dart';
import '../../../data/models/kids_unit_model.dart';
import '../../../data/models/level_model.dart';
import '../../providers/app_providers.dart';
import 'admin_coordinate_picker_modal.dart';

class AdminCurriculumScreen extends ConsumerStatefulWidget {
  final String track; // 'kids' or 'youth'

  const AdminCurriculumScreen({
    super.key,
    required this.track,
  });

  @override
  ConsumerState<AdminCurriculumScreen> createState() => _AdminCurriculumScreenState();
}

class _AdminCurriculumScreenState extends ConsumerState<AdminCurriculumScreen> {
  List<LevelModel> _levels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLevels();
  }

  Future<void> _loadLevels() async {
    final curriculumRepo = ref.read(curriculumRepositoryProvider);
    final list = await curriculumRepo.getLevels(widget.track);
    if (mounted) {
      setState(() {
        _levels = list;
        _isLoading = false;
      });
    }
  }

  void _showAddEditLevelModal({LevelModel? existingLevel}) {
    final isEditing = existingLevel != null;
    final titleCtrl = TextEditingController(text: existingLevel?.title ?? '');
    final numCtrl = TextEditingController(
      text: (existingLevel?.levelNumber ?? (_levels.length + 1)).toString(),
    );
    double mapX = existingLevel?.mapX ?? 0.50;
    double mapY = existingLevel?.mapY ?? 0.50;
    bool isUnlocked = existingLevel?.isUnlockedByDefault ?? false;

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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEditing ? 'Edit Stage' : 'Add New Stage',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: LuxuryEmeraldColors.accentGold,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Title Field
                  Text('Stage Title', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF102320),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      hintText: 'e.g. Whispering Woods',
                      hintStyle: const TextStyle(color: Colors.white38),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Level Number Field
                  Text('Level Number', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: numCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF102320),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Map Coordinates Picker Row
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF102320),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Map Coordinates',
                              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            Text(
                              'X: ${mapX.toStringAsFixed(2)}  â€¢  Y: ${mapY.toStringAsFixed(2)}',
                              style: GoogleFonts.plusJakartaSans(color: LuxuryEmeraldColors.accentGold, fontSize: 12),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B2D2A),
                            foregroundColor: LuxuryEmeraldColors.accentGold,
                          ),
                          onPressed: () async {
                            final mapAsset = widget.track == 'kids'
                                ? 'assets/images/kids_map.png'
                                : 'assets/images/youth_map.png';
                            final res = await showDialog<Offset>(
                              context: context,
                              builder: (_) => AdminCoordinatePickerModal(
                                mapAsset: mapAsset,
                                initialX: mapX,
                                initialY: mapY,
                                levelNumber: int.tryParse(numCtrl.text) ?? 1,
                              ),
                            );
                            if (res != null) {
                              setModalState(() {
                                mapX = res.dx;
                                mapY = res.dy;
                              });
                            }
                          },
                          icon: const Icon(Icons.pin_drop_rounded, size: 16),
                          label: const Text('Pick on Map'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Unlocked Switch
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Unlocked by Default', style: GoogleFonts.plusJakartaSans(color: Colors.white)),
                    value: isUnlocked,
                    activeColor: LuxuryEmeraldColors.accentGold,
                    onChanged: (val) => setModalState(() => isUnlocked = val),
                  ),
                  const SizedBox(height: 20),

                  // Save Button
                  TactilePress(
                    onTap: () async {
                      final title = titleCtrl.text.trim();
                      final num = int.tryParse(numCtrl.text) ?? _levels.length + 1;
                      if (title.isEmpty) return;

                      final now = DateTime.now().toUtc().toIso8601String();
                      final curriculumRepo = ref.read(curriculumRepositoryProvider);

                      if (isEditing) {
                        final updated = existingLevel.copyWith(
                          title: title,
                          levelNumber: num,
                          mapX: mapX,
                          mapY: mapY,
                          isUnlockedByDefault: isUnlocked,
                          updatedAt: now,
                        );
                        await curriculumRepo.updateLevel(updated);
                      } else {
                        final newLvl = LevelModel(
                          id: '${widget.track}_lvl_$num',
                          track: widget.track,
                          levelNumber: num,
                          title: title,
                          mapX: mapX,
                          mapY: mapY,
                          isUnlockedByDefault: isUnlocked,
                          createdAt: now,
                          updatedAt: now,
                        );
                        await curriculumRepo.insertLevel(newLvl);
                      }

                      if (ctx.mounted) {
                        Navigator.of(ctx).pop();
                      }
                      if (mounted) {
                        _loadLevels();
                      }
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
                          isEditing ? 'SAVE CHANGES' : 'CREATE LEVEL',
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
        },
      ),
    );
  }

  void _deleteLevel(LevelModel level) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF102320),
        title: Text('Delete Level?', style: GoogleFonts.playfairDisplay(color: Colors.white)),
        content: Text('Delete Level ${level.levelNumber} ("${level.title}")?', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repo = ref.read(curriculumRepositoryProvider);
      await repo.deleteLevel(level.id);
      _loadLevels();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKids = widget.track == 'kids';

    return Scaffold(
      backgroundColor: LuxuryEmeraldColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF071F1C), Color(0xFF041614)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        TactilePress(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF102320),
                              border: Border.all(color: LuxuryEmeraldColors.accentGold.withOpacity(0.5)),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: LuxuryEmeraldColors.accentGold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isKids ? 'Kids Map Curriculum' : 'Youth Map Curriculum',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: LuxuryEmeraldColors.accentGold,
                              ),
                            ),
                            Text(
                              '${_levels.length} Calibrated Stages',
                              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: LuxuryEmeraldColors.secondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LuxuryEmeraldColors.accentGold,
                        foregroundColor: const Color(0xFF041614),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => _showAddEditLevelModal(),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Level', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ],
                ),
              ),

              // Levels List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: LuxuryEmeraldColors.accentGold))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _levels.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final lvl = _levels[idx];
                          return TactilePress(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AdminLevelExercisesScreen(level: lvl),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF102320).withOpacity(0.9),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF1B2D2A),
                                      border: Border.all(color: LuxuryEmeraldColors.accentGold.withOpacity(0.5)),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${lvl.levelNumber}',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w800,
                                          color: LuxuryEmeraldColors.accentGold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          lvl.title,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          'Coords: (${lvl.mapX.toStringAsFixed(2)}, ${lvl.mapY.toStringAsFixed(2)})',
                                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white54),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isKids)
                                    IconButton(
                                      tooltip: '8 Units & Song/Video Media',
                                      icon: const Icon(
                                        Icons.library_music_rounded,
                                        size: 18,
                                        color: LuxuryEmeraldColors.accentGold,
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AdminLevelUnitsMediaScreen(
                                              level: lvl,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_rounded, size: 18, color: LuxuryEmeraldColors.secondary),
                                    onPressed: () => _showAddEditLevelModal(existingLevel: lvl),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFFFB4AB)),
                                    onPressed: () => _deleteLevel(lvl),
                                  ),
                                  const Icon(Icons.chevron_right, color: Colors.white24),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Admin 8-Unit Content, Suno Song Audio & Video Manager for any Kids Level.
class AdminLevelUnitsMediaScreen extends StatefulWidget {
  final LevelModel level;

  const AdminLevelUnitsMediaScreen({super.key, required this.level});

  @override
  State<AdminLevelUnitsMediaScreen> createState() =>
      _AdminLevelUnitsMediaScreenState();
}

class _AdminLevelUnitsMediaScreenState
    extends State<AdminLevelUnitsMediaScreen> {
  late final List<KidsUnitSpec> _units;

  @override
  void initState() {
    super.initState();
    _units = KidsUnitsCatalog.getUnitsForLevel(widget.level.levelNumber);
  }

  Future<void> _editUnitMedia(KidsUnitSpec unit) async {
    final existing = KidsStateManager.instance
        .getUnitMediaConfig(unit.levelNumber, unit.unitNumber);
    final defaults = KidsUnitsCatalog.defaultMediaFor(unit);

    final titleCtrl =
        TextEditingController(text: existing?.customTitle ?? unit.title);
    final subCtrl =
        TextEditingController(text: existing?.customSubtitle ?? unit.subtitle);
    final audioCtrl = TextEditingController(text: existing?.audioSource ?? '');
    final videoCtrl = TextEditingController(text: existing?.videoSource ?? '');
    final lyricsCtrl = TextEditingController(
      text: (existing?.lyrics.trim().isNotEmpty == true)
          ? existing!.lyrics
          : defaults.lyrics.join('\n'),
    );
    String selectedScene = (existing?.sceneName.isNotEmpty == true)
        ? existing!.sceneName
        : defaults.scene.name;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF071F1C),
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${unit.badgeEmoji} Unit ${unit.unitNumber} Content & Media',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: LuxuryEmeraldColors.accentGold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _darkField(titleCtrl, 'Unit Title', 'e.g. Magical Vowels'),
                const SizedBox(height: 10),
                _darkField(subCtrl, 'Unit Subtitle', 'e.g. Short A & Cat'),
                const SizedBox(height: 10),
                _darkField(
                  audioCtrl,
                  'Suno Song Audio (Asset path or HTTPS MP3 URL)',
                  'e.g. https://cdn.suno.ai/...mp3 or assets/audio/u1.mp3',
                ),
                const SizedBox(height: 10),
                _darkField(
                  videoCtrl,
                  'Nature / Lesson Video (Asset path or HTTPS MP4 URL)',
                  'Optional â€” leave empty for Scenic Animated Cinema',
                ),
                const SizedBox(height: 10),
                Text(
                  'Nature Theater Scene Theme',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: selectedScene,
                  dropdownColor: const Color(0xFF102320),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF102320),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: NatureSceneTheme.values
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.name,
                          child: Text(s.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedScene = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: lyricsCtrl,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Sing-Along Lyrics (1 line per verse)',
                    labelStyle: const TextStyle(color: Colors.white60),
                    filled: true,
                    fillColor: const Color(0xFF102320),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    TextButton(
                      onPressed: () async {
                        await KidsStateManager.instance.clearUnitMediaConfig(
                          unit.levelNumber,
                          unit.unitNumber,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) setState(() {});
                      },
                      child: const Text(
                        'Reset Default',
                        style: TextStyle(color: Colors.white60),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LuxuryEmeraldColors.accentGold,
                        foregroundColor: const Color(0xFF041614),
                      ),
                      onPressed: () async {
                        await KidsStateManager.instance.saveUnitMediaConfig(
                          UnitMediaConfig(
                            levelNumber: unit.levelNumber,
                            unitNumber: unit.unitNumber,
                            customTitle: titleCtrl.text.trim(),
                            customSubtitle: subCtrl.text.trim(),
                            audioSource: audioCtrl.text.trim(),
                            videoSource: videoCtrl.text.trim(),
                            lyrics: lyricsCtrl.text.trim(),
                            sceneName: selectedScene,
                          ),
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) setState(() {});
                      },
                      child: const Text(
                        'Save Unit Media',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    titleCtrl.dispose();
    subCtrl.dispose();
    audioCtrl.dispose();
    videoCtrl.dispose();
    lyricsCtrl.dispose();
  }

  Widget _darkField(TextEditingController c, String label, String hint) {
    return TextField(
      controller: c,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
        filled: true,
        fillColor: const Color(0xFF102320),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryEmeraldColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF071F1C), Color(0xFF041614)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: LuxuryEmeraldColors.accentGold,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Level ${widget.level.levelNumber} â€¢ 8 Units & Media',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Tap any unit to attach Suno songs, videos, scenery & lyrics',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: LuxuryEmeraldColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _units.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final unit = _units[idx];
                    final override = KidsStateManager.instance
                        .getUnitMediaConfig(unit.levelNumber, unit.unitNumber);
                    final hasSong =
                        (override?.audioSource ?? '').trim().isNotEmpty;
                    final hasVideo =
                        (override?.videoSource ?? '').trim().isNotEmpty;
                    final shownTitle =
                        (override?.customTitle ?? '').trim().isNotEmpty
                            ? override!.customTitle
                            : unit.title;
                    return InkWell(
                      onTap: () => _editUnitMedia(unit),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF102320),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: hasSong || hasVideo
                                ? LuxuryEmeraldColors.accentGold
                                : Colors.white12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              unit.badgeEmoji,
                              style: const TextStyle(fontSize: 26),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Unit ${unit.unitNumber}: $shownTitle',
                                    softWrap: true,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${hasSong ? 'ðŸŽµ Suno Song Attached' : 'ðŸŽµ Scenic Song Default'} â€¢ ${hasVideo ? 'ðŸŽ¬ Video Attached' : 'ðŸŒ„ Nature Vista'}',
                                    softWrap: true,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: LuxuryEmeraldColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.edit_note_rounded,
                              color: LuxuryEmeraldColors.accentGold,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Exercises screen for a specific level across all 4 skills
class AdminLevelExercisesScreen extends ConsumerStatefulWidget {
  final LevelModel level;

  const AdminLevelExercisesScreen({
    super.key,
    required this.level,
  });

  @override
  ConsumerState<AdminLevelExercisesScreen> createState() => _AdminLevelExercisesScreenState();
}

class _AdminLevelExercisesScreenState extends ConsumerState<AdminLevelExercisesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final List<String> _skills = ['listening', 'speaking', 'reading', 'writing'];
  List<ExerciseModel> _exercises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        _loadExercises();
      }
    });
    _loadExercises();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    final skill = _skills[_tabCtrl.index];
    final repo = ref.read(curriculumRepositoryProvider);
    final list = await repo.getExercises(widget.level.id, skill: skill);
    if (mounted) {
      setState(() {
        _exercises = list;
        _isLoading = false;
      });
    }
  }

  void _showAddEditExerciseModal({ExerciseModel? existing}) {
    final isEditing = existing != null;
    final currentSkill = _skills[_tabCtrl.index];

    final promptCtrl = TextEditingController(text: existing?.promptText ?? '');
    final audioCtrl = TextEditingController(text: existing?.audioText ?? '');
    final answerCtrl = TextEditingController(text: existing?.correctAnswer ?? '');
    final optionsCtrl = TextEditingController(
      text: existing?.optionsJson ?? '["Option 1", "Option 2", "Option 3", "Option 4"]',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFF071F1C),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? 'Edit ${currentSkill.toUpperCase()} Exercise' : 'New ${currentSkill.toUpperCase()} Exercise',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: LuxuryEmeraldColors.accentGold,
                ),
              ),
              const SizedBox(height: 14),

              Text('Prompt Question Text', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
              const SizedBox(height: 4),
              TextField(
                controller: promptCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF102320),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),

              Text('Audio / Spoken Text (TTS Engine)', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
              const SizedBox(height: 4),
              TextField(
                controller: audioCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF102320),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),

              Text('Correct Answer', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
              const SizedBox(height: 4),
              TextField(
                controller: answerCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF102320),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 10),

              if (currentSkill != 'writing') ...[
                Text('Options JSON (Array)', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 4),
                TextField(
                  controller: optionsCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF102320),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              TactilePress(
                onTap: () async {
                  final prompt = promptCtrl.text.trim();
                  final answer = answerCtrl.text.trim();
                  if (prompt.isEmpty || answer.isEmpty) return;

                  final now = DateTime.now().toUtc().toIso8601String();
                  final repo = ref.read(curriculumRepositoryProvider);

                  if (isEditing) {
                    final updated = ExerciseModel(
                      id: existing.id,
                      levelId: widget.level.id,
                      skill: currentSkill,
                      type: existing.type,
                      promptText: prompt,
                      audioText: audioCtrl.text.trim().isEmpty ? null : audioCtrl.text.trim(),
                      optionsJson: optionsCtrl.text.trim(),
                      correctAnswer: answer,
                      orderIndex: existing.orderIndex,
                      createdAt: existing.createdAt,
                      updatedAt: now,
                    );
                    await repo.updateExercise(updated);
                  } else {
                    final newEx = ExerciseModel(
                      id: '${widget.level.id}_${currentSkill}_${DateTime.now().millisecondsSinceEpoch}',
                      levelId: widget.level.id,
                      skill: currentSkill,
                      type: 'standard',
                      promptText: prompt,
                      audioText: audioCtrl.text.trim().isEmpty ? null : audioCtrl.text.trim(),
                      optionsJson: optionsCtrl.text.trim(),
                      correctAnswer: answer,
                      orderIndex: _exercises.length + 1,
                      createdAt: now,
                      updatedAt: now,
                    );
                    await repo.insertExercise(newEx);
                  }

                  if (ctx.mounted) {
                    Navigator.of(ctx).pop();
                  }
                  if (mounted) {
                    _loadExercises();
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
                      isEditing ? 'UPDATE EXERCISE' : 'SAVE EXERCISE',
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
        ),
      ),
    );
  }

  void _deleteExercise(ExerciseModel ex) async {
    final repo = ref.read(curriculumRepositoryProvider);
    await repo.deleteExercise(ex.id);
    _loadExercises();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryEmeraldColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF071F1C), Color(0xFF041614)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: LuxuryEmeraldColors.accentGold),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Level ${widget.level.levelNumber} Exercises',
                              style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                            Text(widget.level.title, style: const TextStyle(fontSize: 11, color: LuxuryEmeraldColors.secondary)),
                          ],
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LuxuryEmeraldColors.accentGold,
                        foregroundColor: const Color(0xFF041614),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => _showAddEditExerciseModal(),
                      child: const Text('+ Add', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ],
                ),
              ),

              // 4 Skills Tabs
              TabBar(
                controller: _tabCtrl,
                indicatorColor: LuxuryEmeraldColors.accentGold,
                labelColor: LuxuryEmeraldColors.accentGold,
                unselectedLabelColor: Colors.white54,
                tabs: const [
                  Tab(text: 'Listening'),
                  Tab(text: 'Speaking'),
                  Tab(text: 'Reading'),
                  Tab(text: 'Writing'),
                ],
              ),
              const SizedBox(height: 8),

              // Exercises List
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: LuxuryEmeraldColors.accentGold))
                    : _exercises.isEmpty
                        ? Center(
                            child: Text('No exercises for this skill.', style: GoogleFonts.plusJakartaSans(color: Colors.white38)),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _exercises.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, idx) {
                              final ex = _exercises[idx];
                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF102320),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white10),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ex.promptText,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'Answer: ${ex.correctAnswer}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              color: LuxuryEmeraldColors.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 16, color: LuxuryEmeraldColors.secondary),
                                      onPressed: () => _showAddEditExerciseModal(existing: ex),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 16, color: Color(0xFFFFB4AB)),
                                      onPressed: () => _deleteExercise(ex),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
