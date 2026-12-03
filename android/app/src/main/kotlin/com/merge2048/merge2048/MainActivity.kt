package com.merge2048.merge2048

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the Flutter UI and answers the "merge2048/haptics" MethodChannel.
 *
 * Dart calls `invokeMethod("merge")` or `invokeMethod("gameOver")`
 * (see lib/services/haptics_service.dart) and we play a vibration here.
 */
class MainActivity : FlutterActivity() {

    private val vibrator: Vibrator? by lazy { findVibrator() }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "merge" -> {
                        // A short, light tick.
                        vibrateOnce(durationMs = 25, amplitude = 90)
                        result.success(null)
                    }
                    "gameOver" -> {
                        // Two strong pulses: buzz, pause, longer buzz.
                        vibratePattern(
                            timings = longArrayOf(0, 120, 80, 250),
                            amplitudes = intArrayOf(0, 255, 0, 255),
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Android 12 (API 31) moved the vibrator behind VibratorManager. */
    private fun findVibrator(): Vibrator? {
        val v = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager?
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as Vibrator?
        }
        // Tablets and some emulators have no vibration motor.
        return v?.takeIf { it.hasVibrator() }
    }

    private fun vibrateOnce(durationMs: Long, amplitude: Int) {
        val v = vibrator ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // API 26+: VibrationEffect lets us control strength (1..255).
            v.vibrate(VibrationEffect.createOneShot(durationMs, amplitudeFor(v, amplitude)))
        } else {
            // API < 26: only duration is supported.
            @Suppress("DEPRECATION")
            v.vibrate(durationMs)
        }
    }

    private fun vibratePattern(timings: LongArray, amplitudes: IntArray) {
        val v = vibrator ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val levels = amplitudes.map { if (it == 0) 0 else amplitudeFor(v, it) }.toIntArray()
            // -1 = play once, don't repeat.
            v.vibrate(VibrationEffect.createWaveform(timings, levels, -1))
        } else {
            @Suppress("DEPRECATION")
            v.vibrate(timings, -1)
        }
    }

    /** Devices without amplitude control only accept DEFAULT_AMPLITUDE. */
    private fun amplitudeFor(v: Vibrator, amplitude: Int): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && v.hasAmplitudeControl()) {
            amplitude
        } else {
            VibrationEffect.DEFAULT_AMPLITUDE
        }

    companion object {
        private const val CHANNEL = "merge2048/haptics"
    }
}
