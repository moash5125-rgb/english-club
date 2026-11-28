import 'package:web/web.dart' as web;

web.AudioContext? _sharedAudioContext;

web.AudioContext? _ensureContext() {
  try {
    _sharedAudioContext ??= web.AudioContext();
    if (_sharedAudioContext!.state == 'suspended') {
      _sharedAudioContext!.resume();
    }
    return _sharedAudioContext;
  } catch (_) {
    return null;
  }
}

void _playTone(
  web.AudioContext ctx, {
  required String wave,
  required double startOffset,
  required double duration,
  required double freqStart,
  double? freqEnd,
  required double volume,
}) {
  final now = ctx.currentTime + startOffset;
  final osc = ctx.createOscillator();
  final gain = ctx.createGain();
  osc.type = wave;
  osc.frequency.setValueAtTime(freqStart, now);
  if (freqEnd != null) {
    osc.frequency.exponentialRampToValueAtTime(freqEnd, now + duration);
  }
  final safeVol = volume.clamp(0.02, 0.45);
  gain.gain.setValueAtTime(safeVol, now);
  gain.gain.exponentialRampToValueAtTime(0.001, now + duration);

  osc.connect(gain);
  gain.connect(ctx.destination);
  osc.start(now);
  osc.stop(now + duration + 0.02);
}

Future<bool> playPlatformWebSfx(String key, double volume) async {
  final ctx = _ensureContext();
  if (ctx == null) return false;
  try {
    final v = (volume * 0.28).clamp(0.05, 0.35);
    switch (key) {
      case 'chime':
        _playTone(ctx, wave: 'sine', startOffset: 0.0, duration: 0.14, freqStart: 587.3, freqEnd: 880.0, volume: v);
        _playTone(ctx, wave: 'triangle', startOffset: 0.08, duration: 0.18, freqStart: 880.0, volume: v * 0.9);
      case 'star':
        _playTone(ctx, wave: 'triangle', startOffset: 0.0, duration: 0.12, freqStart: 784.0, freqEnd: 1174.7, volume: v);
        _playTone(ctx, wave: 'sine', startOffset: 0.07, duration: 0.18, freqStart: 1318.5, volume: v * 0.85);
      case 'streak':
        const notes = [523.25, 659.25, 783.99, 1046.5];
        for (int i = 0; i < notes.length; i++) {
          _playTone(ctx, wave: 'triangle', startOffset: i * 0.065, duration: 0.16, freqStart: notes[i], volume: v);
        }
      case 'chest':
        const chord = [440.0, 554.37, 659.25, 880.0, 1174.66];
        for (int i = 0; i < chord.length; i++) {
          _playTone(ctx, wave: 'sine', startOffset: i * 0.055, duration: 0.28, freqStart: chord[i], volume: v);
        }
      case 'tap':
        _playTone(ctx, wave: 'sine', startOffset: 0.0, duration: 0.055, freqStart: 920.0, freqEnd: 1180.0, volume: v * 0.65);
      case 'oops':
        _playTone(ctx, wave: 'triangle', startOffset: 0.0, duration: 0.14, freqStart: 360.0, freqEnd: 240.0, volume: v * 0.72);
      default:
        _playTone(ctx, wave: 'sine', startOffset: 0.0, duration: 0.12, freqStart: 660.0, volume: v);
    }
    return true;
  } catch (_) {
    return false;
  }
}
