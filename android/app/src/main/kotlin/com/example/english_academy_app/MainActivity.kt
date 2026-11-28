package com.example.english_academy_app

import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val sfxChannel = "com.example.english_academy_app/sfx"
    private var soundPool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val pool = SoundPool.Builder()
            .setMaxStreams(4)
            .setAudioAttributes(attrs)
            .build()
        soundPool = pool

        soundIds["chime"] = pool.load(this, R.raw.sfx_celebrate_chime, 1)
        soundIds["streak"] = pool.load(this, R.raw.sfx_streak_fanfare, 1)
        soundIds["chest"] = pool.load(this, R.raw.sfx_chest_open, 1)
        soundIds["star"] = pool.load(this, R.raw.sfx_star_collect, 1)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sfxChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "play") {
                    val key = call.argument<String>("key")
                    val vol = (call.argument<Double>("volume") ?: 0.92).toFloat().coerceIn(0f, 1f)
                    when (key) {
                        "tap" -> {
                            val id = soundIds["chime"] ?: 0
                            if (id != 0) soundPool?.play(id, vol * 0.32f, vol * 0.32f, 1, 0, 1.55f)
                        }
                        "oops" -> {
                            val id = soundIds["chime"] ?: 0
                            if (id != 0) soundPool?.play(id, vol * 0.45f, vol * 0.45f, 1, 0, 0.65f)
                        }
                        else -> {
                            val id = if (key != null) soundIds[key] else null
                            if (id != null && id != 0) {
                                soundPool?.play(id, vol, vol, 1, 0, 1f)
                            }
                        }
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        soundPool?.release()
        soundPool = null
        soundIds.clear()
        super.onDestroy()
    }
}
