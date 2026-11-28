import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/services/kids_state_manager.dart';
import '../../../../core/services/offline_sound_effects.dart';
import '../../../../data/models/kids_unit_model.dart';
import '../../../widgets/kids_clay/clay_3d_button.dart';
import '../../../widgets/kids_clay/clay_pillow_card.dart';
import '../../../widgets/kids_clay/kids_mascot_avatars.dart';

/// Scenic Unit Song, Video & Animated Nature Cinema Screen.
/// Supports:
/// - Custom Admin-configured Suno audio songs (`audioplayers`: bundled asset, HTTPS URL, or file path)
/// - Custom Admin-configured unit video (`video_player`: bundled asset or HTTPS URL)
/// - Lush interactive animated Nature Vista theater with live buddy sing-along & full readable lyrics
class UnitMediaTheaterScreen extends StatefulWidget {
  final KidsUnitSpec unit;

  const UnitMediaTheaterScreen({
    super.key,
    required this.unit,
  });

  @override
  State<UnitMediaTheaterScreen> createState() => _UnitMediaTheaterScreenState();
}

class _UnitMediaTheaterScreenState extends State<UnitMediaTheaterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sceneController;
  AudioPlayer? _audioPlayer;
  VideoPlayerController? _videoCtrl;
  bool _videoReady = false;
  bool _isPlayingAudio = false;
  bool _isPlayingVideo = false;
  bool _earnedListeningBonus = false;
  Duration _audioPos = Duration.zero;
  Duration _audioDur = Duration.zero;
  String? _mediaStatusNote;

  late UnitMediaDefault _defaultMedia;
  UnitMediaConfig? _adminOverride;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;

  @override
  void initState() {
    super.initState();
    _defaultMedia = KidsUnitsCatalog.defaultMediaFor(widget.unit);
    _adminOverride = KidsStateManager.instance
        .getUnitMediaConfig(widget.unit.levelNumber, widget.unit.unitNumber);

    _sceneController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    final isWidgetTest = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
    if (!isWidgetTest) {
      _sceneController.repeat();
      final player = AudioPlayer();
      _audioPlayer = player;
      _playerStateSub = player.onPlayerStateChanged.listen((s) {
        if (mounted) {
          setState(() => _isPlayingAudio = s == PlayerState.playing);
        }
      });
      _posSub = player.onPositionChanged.listen((d) {
        if (mounted) setState(() => _audioPos = d);
      });
      _durSub = player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _audioDur = d);
      });
      _initOptionalVideo();
    }
  }

  String get _effectiveTitle {
    final custom = _adminOverride?.customTitle.trim() ?? '';
    return custom.isNotEmpty ? custom : widget.unit.title;
  }

  String get _effectiveSubtitle {
    final custom = _adminOverride?.customSubtitle.trim() ?? '';
    return custom.isNotEmpty ? custom : widget.unit.subtitle;
  }

  String get _audioSrc => (_adminOverride?.audioSource ?? '').trim();
  String get _videoSrc => (_adminOverride?.videoSource ?? '').trim();

  NatureSceneTheme get _sceneTheme {
    final raw = _adminOverride?.sceneName.trim();
    if (raw != null && raw.isNotEmpty) {
      for (final val in NatureSceneTheme.values) {
        if (val.name == raw) return val;
      }
    }
    return _defaultMedia.scene;
  }

  List<String> get _lyricsLines {
    final customLyrics = (_adminOverride?.lyrics ?? '').trim();
    if (customLyrics.isNotEmpty) {
      return customLyrics
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return _defaultMedia.lyrics;
  }

  Future<void> _initOptionalVideo() async {
    final src = _videoSrc;
    if (src.isEmpty) return;
    try {
      final VideoPlayerController ctrl;
      if (src.startsWith('http://') || src.startsWith('https://')) {
        ctrl = VideoPlayerController.networkUrl(Uri.parse(src));
      } else {
        ctrl = VideoPlayerController.asset(src);
      }
      _videoCtrl = ctrl;
      await ctrl.initialize();
      if (!mounted) return;
      setState(() => _videoReady = true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _videoReady = false;
          _mediaStatusNote =
              'Showing Scenic Animated Cinema (video source unavailable offline).';
        });
      }
    }
  }

  Future<void> _toggleAudioPlay() async {
    OfflineSoundEffects.instance.play(KidsSfx.tap);
    if (_audioSrc.isEmpty) {
      setState(() {
        _mediaStatusNote =
            'No custom MP3 attached yet — Parent/Admin can paste a Suno MP3 URL or asset in Curriculum Editor!';
      });
      await _claimSingAlongReward();
      return;
    }

    final player = _audioPlayer;
    if (player == null) return;
    try {
      if (_isPlayingAudio) {
        await player.pause();
      } else {
        if (_audioPos > Duration.zero &&
            _audioDur > Duration.zero &&
            _audioPos < _audioDur) {
          await player.resume();
        } else if (_audioSrc.startsWith('http://') ||
            _audioSrc.startsWith('https://')) {
          await player.play(UrlSource(_audioSrc));
        } else if (_audioSrc.startsWith('assets/')) {
          await player.play(
            AssetSource(_audioSrc.replaceFirst('assets/', '')),
          );
        } else if (!kIsWeb) {
          await player.play(DeviceFileSource(_audioSrc));
        } else {
          await player.play(UrlSource(_audioSrc));
        }
        await _claimSingAlongReward();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _mediaStatusNote =
              'Could not load "$_audioSrc". Check path or connection.';
        });
      }
    }
  }

  Future<void> _claimSingAlongReward() async {
    if (_earnedListeningBonus) return;
    _earnedListeningBonus = true;
    await KidsStateManager.instance.addExplorerCoins(5);
    if (mounted) {
      OfflineSoundEffects.instance.play(KidsSfx.star);
    }
  }

  @override
  void dispose() {
    _sceneController.dispose();
    _playerStateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _audioPlayer?.dispose();
    _videoCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final greeting = KidsStateManager.instance.personalizedMessage(
      'Sing along & relax in Unit ${widget.unit.unitNumber}: $_effectiveTitle!',
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.16),
                        border: Border.all(color: Colors.white54, width: 1.6),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.unit.badgeEmoji} Unit ${widget.unit.unitNumber} Theater',
                          softWrap: true,
                          style: GoogleFonts.fredoka(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _effectiveSubtitle,
                          softWrap: true,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF93C5FD),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const BuddyPortraitBadge(size: 42),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                child: Column(
                  children: [
                    // Scenic Animated Nature Cinema OR Custom Video Stage
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white30, width: 2),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: _videoReady && _videoCtrl != null
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    VideoPlayer(_videoCtrl!),
                                    Positioned(
                                      right: 12,
                                      bottom: 12,
                                      child: FloatingActionButton.small(
                                        heroTag: 'unit_video_btn',
                                        backgroundColor:
                                            const Color(0xFFFACC15),
                                        onPressed: () {
                                          setState(() {
                                            if (_videoCtrl!.value.isPlaying) {
                                              _videoCtrl!.pause();
                                              _isPlayingVideo = false;
                                            } else {
                                              _videoCtrl!.play();
                                              _isPlayingVideo = true;
                                            }
                                          });
                                        },
                                        child: Icon(
                                          _isPlayingVideo
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                          color: const Color(0xFF1E293B),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Stack(
                                  children: [
                                    Positioned.fill(
                                      child: AnimatedBuilder(
                                        animation: _sceneController,
                                        builder: (_, __) => CustomPaint(
                                          painter: _ScenicNatureTheaterPainter(
                                            theme: _sceneTheme,
                                            t: _sceneController.value,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: 14,
                                      right: 14,
                                      bottom: 12,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.42),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: Colors.white30,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const BuddyPortraitBadge(size: 40),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                greeting,
                                                softWrap: true,
                                                style: GoogleFonts.fredoka(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                              ),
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

                    const SizedBox(height: 14),

                    // Suno Song / Music Player Card
                    ClayPillowCard(
                      width: double.infinity,
                      borderRadius: 24,
                      glowMode: _isPlayingAudio
                          ? ClayPillowGlow.rainbow
                          : ClayPillowGlow.gold,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFFF59E0B),
                                      Color(0xFFEA580C),
                                    ],
                                  ),
                                ),
                                child: Icon(
                                  _isPlayingAudio
                                      ? Icons.graphic_eq_rounded
                                      : Icons.music_note_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _defaultMedia.songTitle,
                                      softWrap: true,
                                      style: GoogleFonts.fredoka(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF4E2A12),
                                      ),
                                    ),
                                    Text(
                                      _audioSrc.isEmpty
                                          ? 'Ready for custom Suno MP3/URL in Admin'
                                          : 'Custom Unit Song Ready ♪',
                                      softWrap: true,
                                      style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF58CC02),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: _toggleAudioPlay,
                                icon: Icon(
                                  _isPlayingAudio
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                                label: Text(
                                  _isPlayingAudio ? 'Pause' : 'Play',
                                  style: GoogleFonts.fredoka(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_audioDur > Duration.zero) ...[
                            const SizedBox(height: 8),
                            Slider(
                              value: _audioPos.inMilliseconds
                                  .clamp(0, _audioDur.inMilliseconds)
                                  .toDouble(),
                              max: _audioDur.inMilliseconds.toDouble(),
                              onChanged: (v) {
                                _audioPlayer?.seek(
                                  Duration(milliseconds: v.toInt()),
                                );
                              },
                            ),
                          ],
                          if (_mediaStatusNote != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              _mediaStatusNote!,
                              softWrap: true,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0369A1),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Full Sing-Along Lyrics Card
                    ClayPillowCard(
                      width: double.infinity,
                      borderRadius: 24,
                      showInnerNest: false,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '🎵 Sing-Along Lyrics',
                            style: GoogleFonts.fredoka(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF5B21B6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final line in _lyricsLines)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                line,
                                softWrap: true,
                                style: GoogleFonts.fredoka(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF334155),
                                  height: 1.3,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    Clay3DButton.primary(
                      text: 'Done Watching & Singing! ✨',
                      width: double.infinity,
                      height: 48,
                      fontSize: 15,
                      onTap: () {
                        OfflineSoundEffects.instance.play(KidsSfx.chime);
                        Navigator.of(context).pop(true);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScenicNatureTheaterPainter extends CustomPainter {
  final NatureSceneTheme theme;
  final double t;

  const _ScenicNatureTheaterPainter({required this.theme, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final (Color topC, Color midC, Color hillC, Color frontHillC, bool nightStars) =
        switch (theme) {
      NatureSceneTheme.starlightRiver => (
          const Color(0xFF0F172A),
          const Color(0xFF312E81),
          const Color(0xFF1E3A8A),
          const Color(0xFF065F46),
          true,
        ),
      NatureSceneTheme.coralLagoon => (
          const Color(0xFF38BDF8),
          const Color(0xFFA5F3FC),
          const Color(0xFF2DD4BF),
          const Color(0xFF0D9488),
          false,
        ),
      NatureSceneTheme.rainbowForest => (
          const Color(0xFF93C5FD),
          const Color(0xFFFDF2F8),
          const Color(0xFF4ADE80),
          const Color(0xFF16A34A),
          false,
        ),
      NatureSceneTheme.mountainSunrise => (
          const Color(0xFFFB923C),
          const Color(0xFFFDE68A),
          const Color(0xFF6366F1),
          const Color(0xFF15803D),
          false,
        ),
      NatureSceneTheme.sunnyMeadow => (
          const Color(0xFF60A5FA),
          const Color(0xFFBAE6FD),
          const Color(0xFF86EFAC),
          const Color(0xFF22C55E),
          false,
        ),
    };

    // Sky gradient
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topC, midC],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Sun or Moon glow
    final celestialX = w * 0.78;
    final celestialY = h * 0.24 + math.sin(t * math.pi * 2) * 4;
    canvas.drawCircle(
      Offset(celestialX, celestialY),
      32,
      Paint()
        ..color = (nightStars ? Colors.white : const Color(0xFFFDE047))
            .withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      Offset(celestialX, celestialY),
      19,
      Paint()..color = nightStars ? const Color(0xFFF8FAFC) : const Color(0xFFFACC15),
    );

    if (nightStars) {
      for (int i = 0; i < 16; i++) {
        final sx = w * ((i * 0.17 + 0.05) % 0.92);
        final sy = h * ((i * 0.23 + 0.07) % 0.45);
        final pulse = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(t * math.pi * 2 + i));
        canvas.drawCircle(
          Offset(sx, sy),
          2.2,
          Paint()..color = Colors.white.withValues(alpha: pulse),
        );
      }
    }

    // Back hill
    final hill1 = Path()
      ..moveTo(0, h * 0.66)
      ..quadraticBezierTo(w * 0.28, h * 0.44, w * 0.56, h * 0.62)
      ..quadraticBezierTo(w * 0.82, h * 0.48, w, h * 0.64)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill1, Paint()..color = hillC);

    // Gentle drifting clouds
    final cloudShift = math.sin(t * math.pi * 2) * 14;
    for (final cx in [w * 0.22 + cloudShift, w * 0.52 - cloudShift * 0.7]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, h * 0.22), width: 64, height: 22),
          const Radius.circular(12),
        ),
        Paint()..color = Colors.white.withValues(alpha: nightStars ? 0.25 : 0.82),
      );
    }

    // Foreground meadow wave
    final hill2 = Path()
      ..moveTo(0, h * 0.76)
      ..quadraticBezierTo(w * 0.40, h * 0.64, w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill2, Paint()..color = frontHillC);
  }

  @override
  bool shouldRepaint(covariant _ScenicNatureTheaterPainter old) =>
      old.theme != theme || old.t != t;
}
