import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class OfflineSpeechService {
  static final OfflineSpeechService _instance = OfflineSpeechService._internal();
  factory OfflineSpeechService() => _instance;
  static OfflineSpeechService get instance => _instance;
  OfflineSpeechService._internal();

  FlutterTts? _flutterTts;
  SpeechToText? _speechToText;

  bool _isTtsInitialized = false;
  bool _isSttInitialized = false;
  bool _isListening = false;

  /// Monotonic token incremented on every stop/new speech to cancel stale sequences cleanly.
  int _speechEpoch = 0;

  bool get isListening => _isListening;
  bool get isSttAvailable => _isSttInitialized;

  // ===========================================================================
  // TEXT TO SPEECH (TTS)
  // ===========================================================================

  Future<void> initTts() async {
    if (_isTtsInitialized) return;
    try {
      _flutterTts = FlutterTts();

      // Configure default English voice settings (Standard US English - Natural, clear enunciation)
      await _flutterTts?.setLanguage('en-US');
      // Calm, articulate pacing for young children
      await _flutterTts?.setSpeechRate(0.42);
      await _flutterTts?.setVolume(1.0);
      await _flutterTts?.setPitch(1.0); // Natural, soothing, non-robotic acoustic pitch

      // Try setting a natural American voice if available
      try {
        final voices = await _flutterTts?.getVoices;
        if (voices is List) {
          for (final v in voices) {
            if (v is Map) {
              final locale = (v['locale'] ?? '').toString().toLowerCase();
              final name = (v['name'] ?? '').toString().toLowerCase();
              if (locale.contains('en-us') &&
                  (name.contains('natural') ||
                      name.contains('enhanced') ||
                      name.contains('sfg') ||
                      name.contains('iol'))) {
                await _flutterTts?.setVoice({'name': v['name'], 'locale': v['locale']});
                break;
              }
            }
          }
        }
      } catch (_) {}

      // On iOS/Android ensure audio session completes cleanly
      await _flutterTts?.awaitSpeakCompletion(true);

      _isTtsInitialized = true;
    } catch (e) {
      debugPrint('[OfflineSpeechService] TTS initialization fallback: $e');
    }
  }

  /// Cleans raw text containing symbols/phonetic notation for 100% natural, correct TTS speech
  String cleanForSpeech(String input) {
    String text = input;
    // Strip slashes and handle combinations like "ar / or" -> take first or clean
    text = text.replaceAll('/', ' ');
    // Handle CVC / phonics blending notation e.g. "j + am = jam" -> "j, am, jam"
    text = text.replaceAllMapped(
      RegExp(r'([a-zA-Z])\s*\+\s*([a-zA-Z]+)\s*=\s*([a-zA-Z]+)'),
      (m) => '${m[1]}, ${m[2]}, ${m[3]}',
    );
    // Handle arrow transformations e.g. "tap -> tape" -> "tap becomes tape"
    text = text.replaceAll('->', ' becomes ').replaceAll('→', ' becomes ');
    // Remove phonetic slashes like /æ/ or /b/ or /juː/
    text = text.replaceAll(RegExp(r'/[^/]+/'), '');
    // Remove blanks like ___
    text = text.replaceAll(RegExp(r'_+'), '');
    // Clean remaining plus signs, equals, quotes, and parens
    text = text.replaceAll('+', ', ').replaceAll('=', ' is ');
    text = text.replaceAll('"', '').replaceAll('(', '').replaceAll(')', '');
    text = text.replaceAll('-', ' ');
    // Clean excess spaces
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  /// Estimates natural playback time on Android/iOS TTS in case engine returns early.
  int estimateDurationMs(String spokenText, {bool slow = false}) {
    final words = spokenText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final basePerWord = slow ? 580 : 420;
    final perChar = slow ? 48 : 34;
    return (words * basePerWord + spokenText.length * perChar).clamp(520, 4800);
  }

  Future<void> speak(String text, {bool slow = false}) async {
    final int myEpoch = ++_speechEpoch;
    try {
      if (!_isTtsInitialized) {
        await initTts();
      }
      if (myEpoch != _speechEpoch) return;
      if (_flutterTts != null) {
        // ALWAYS stop any existing playback before speaking to prevent audio overlap
        await _flutterTts!.stop();
        if (myEpoch != _speechEpoch) return;
        // Calibrated pacing: 0.42 for normal child speed, 0.30 for phonics slow speed
        await _flutterTts!.setSpeechRate(slow ? 0.30 : 0.42);
        await _flutterTts!.setPitch(1.0); // Natural, clear American voice
        await _flutterTts!.setLanguage('en-US');

        final spokenText = cleanForSpeech(text);
        if (spokenText.isNotEmpty && myEpoch == _speechEpoch) {
          await _flutterTts!.speak(spokenText);
        }
      }
    } catch (e) {
      debugPrint('[OfflineSpeechService] speak error: $e');
    }
  }

  /// Speaks [segments] strictly in sequence (e.g. Target Word -> Pause -> Praise/Celebration).
  /// Cancels immediately if stopTts() or another speak() call happens in between!
  Future<void> speakSequence(
    List<String> segments, {
    bool slowFirst = false,
    int pauseBetweenMs = 220,
  }) async {
    final int myEpoch = ++_speechEpoch;
    try {
      if (!_isTtsInitialized) {
        await initTts();
      }
      if (_flutterTts == null || myEpoch != _speechEpoch) return;

      await _flutterTts!.stop();
      if (myEpoch != _speechEpoch) return;

      for (int i = 0; i < segments.length; i++) {
        if (myEpoch != _speechEpoch) return;
        final cleaned = cleanForSpeech(segments[i]);
        if (cleaned.isEmpty) continue;

        final isSlow = slowFirst && i == 0;
        await _flutterTts!.setSpeechRate(isSlow ? 0.30 : 0.42);
        await _flutterTts!.setPitch(1.0);
        await _flutterTts!.setLanguage('en-US');

        final sw = Stopwatch()..start();
        await _flutterTts!.speak(cleaned);
        sw.stop();

        if (myEpoch != _speechEpoch) return;

        // If Android TTS returned immediately before completion callback, enforce safe minimum gap
        final minExpectedMs = estimateDurationMs(cleaned, slow: isSlow);
        final elapsedMs = sw.elapsedMilliseconds;
        if (i < segments.length - 1) {
          final remainingToWait = (elapsedMs < (minExpectedMs * 0.6))
              ? (minExpectedMs - elapsedMs) + pauseBetweenMs
              : pauseBetweenMs;
          await Future.delayed(Duration(milliseconds: remainingToWait.clamp(120, 2600)));
        }
      }
    } catch (e) {
      debugPrint('[OfflineSpeechService] speakSequence error: $e');
    }
  }

  Future<void> speakTts(String text, {bool slow = false}) => speak(text, slow: slow);
  Future<void> speakSlow(String text) => speak(text, slow: true);

  Future<void> stopTts() async {
    _speechEpoch++;
    try {
      if (_flutterTts != null) {
        await _flutterTts!.stop();
      }
    } catch (_) {}
  }

  // ===========================================================================
  // SPEECH TO TEXT (STT) WITH SEAMLESS OFFLINE FALLBACK
  // ===========================================================================

  Future<bool> initStt() async {
    if (_isSttInitialized) return true;
    try {
      _speechToText = SpeechToText();
      _isSttInitialized = await _speechToText!.initialize(
        onError: (val) => debugPrint('[STT Error] $val'),
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') {
            _isListening = false;
          }
        },
      );
      return _isSttInitialized;
    } catch (e) {
      debugPrint('[OfflineSpeechService] STT init failed: $e');
      _isSttInitialized = false;
      return false;
    }
  }

  Future<void> startListening({
    required Function(String recognizedWords) onResult,
    Duration timeout = const Duration(seconds: 6),
  }) async {
    try {
      final available = await initStt();
      if (!available || _speechToText == null) {
        return;
      }

      _isListening = true;
      await _speechToText!.listen(
        onResult: (result) {
          onResult(result.recognizedWords);
        },
        listenFor: timeout,
        localeId: 'en_US',
        listenOptions: SpeechListenOptions(
          cancelOnError: false,
          partialResults: true,
        ),
      );
    } catch (e) {
      debugPrint('[OfflineSpeechService] startListening error: $e');
      _isListening = false;
    }
  }

  Future<void> stopListening() async {
    try {
      if (_speechToText != null && _isListening) {
        await _speechToText!.stop();
        _isListening = false;
      }
    } catch (_) {}
  }

  // ===========================================================================
  // SPEECH SIMILARITY COMPUTATION (PRONUNCIATION MATCHING)
  // ===========================================================================

  /// Calculates word & phonetic similarity percentage between target and spoken
  double computePronunciationScore(String target, String spoken) {
    final cleanTarget = target.trim().toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');
    final cleanSpoken = spoken.trim().toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');

    if (cleanTarget.isEmpty || cleanSpoken.isEmpty) return 0.0;
    if (cleanTarget == cleanSpoken) return 1.0;

    // Word token overlap
    final targetWords = cleanTarget.split(RegExp(r'\s+'));
    final spokenWords = cleanSpoken.split(RegExp(r'\s+'));

    int matches = 0;
    for (final tw in targetWords) {
      if (spokenWords.contains(tw)) {
        matches++;
      } else {
        // Partial string tolerance (Levenshtein distance)
        for (final sw in spokenWords) {
          if (_levenshteinDistance(tw, sw) <= 1 && tw.length > 2) {
            matches++;
            break;
          }
        }
      }
    }

    final score = matches / targetWords.length;
    return score.clamp(0.0, 1.0);
  }

  int _levenshteinDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    List<int> v0 = List<int>.generate(b.length + 1, (i) => i);
    List<int> v1 = List<int>.filled(b.length + 1, 0);

    for (int i = 0; i < a.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < b.length; j++) {
        int cost = (a[i] == b[j]) ? 0 : 1;
        v1[j + 1] = [v1[j] + 1, v0[j + 1] + 1, v0[j] + cost].reduce((curr, next) => curr < next ? curr : next);
      }
      for (int j = 0; j <= b.length; j++) {
        v0[j] = v1[j];
      }
    }

    return v1[b.length];
  }

  void dispose() {
    stopTts();
    stopListening();
  }
}
