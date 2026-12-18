package com.example.my_flashlight_plugin

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.camera2.CameraAccessException
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Нативна частина плагіна: керування спалахом камери через CameraManager.
 *
 * Апаратні можливості перевіряються перед кожним викликом, тому пристрій
 * без спалаху (планшет, емулятор) отримує код помилки NO_FLASH, а не краш.
 */
class MyFlashlightPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {

    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private var isTorchOn = false

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "toggle" -> toggle(result)
            "isAvailable" -> result.success(flashCameraId() != null)
            else -> result.notImplemented()
        }
    }

    private fun cameraManager(): CameraManager =
        context.getSystemService(Context.CAMERA_SERVICE) as CameraManager

    /** Перша камера зі спалахом або null, якщо апарат не підтримує торець. */
    private fun flashCameraId(): String? {
        if (!context.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_FLASH)) {
            return null
        }
        return try {
            cameraManager().cameraIdList.firstOrNull { id ->
                cameraManager().getCameraCharacteristics(id)
                    .get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            }
        } catch (error: CameraAccessException) {
            null
        }
    }

    private fun toggle(result: MethodChannel.Result) {
        val cameraId = flashCameraId()
        if (cameraId == null) {
            result.error("NO_FLASH", "Пристрій не має спалаху камери.", null)
            return
        }
        try {
            isTorchOn = !isTorchOn
            cameraManager().setTorchMode(cameraId, isTorchOn)
            result.success(isTorchOn)
        } catch (error: CameraAccessException) {
            isTorchOn = false
            result.error("CAMERA_ERROR", error.message ?: "Камера недоступна.", null)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    private companion object {
        const val CHANNEL = "my_flashlight_plugin/torch"
    }
}
