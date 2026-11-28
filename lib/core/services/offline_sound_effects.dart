import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'sfx_player.dart';

enum KidsSfx {
  chime,
  streak,
  chest,
  star,
  tap,
  oops,
}

/// Offline synthesized SoundPool sound-effect player backed by Android `res/raw/sfx_*`
/// with a lightweight Web Audio synthesizer on Web/PWA and safe no-ops in tests/desktop.
class OfflineSoundEffects {
  OfflineSoundEffects._();
  static final OfflineSoundEffects instance = OfflineSoundEffects._();

  static const MethodChannel _channel =
      MethodChannel('com.example.english_academy_app/sfx');

  Future<void> play(KidsSfx sfx, {double volume = 0.92}) async {
    if (kIsWeb) {
      await playPlatformWebSfx(sfx.name, volume);
      return;
    }
    try {
      await _channel.invokeMethod<void>('play', <String, dynamic>{
        'key': sfx.name,
        'volume': volume,
      });
    } on MissingPluginException {
      // Safe no-op in widget tests & desktop host builds.
    } catch (_) {
      // Never block learning flow on non-critical SFX playback errors.
    }
  }
}
