package co.bubotech.app_device_integrity

import android.app.Activity
import android.content.Context
import androidx.annotation.NonNull

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** AppDeviceIntegrityPlugin */
class AppDeviceIntegrityPlugin: FlutterPlugin, MethodCallHandler, ActivityAware {

  private lateinit var channel: MethodChannel
  private lateinit var context: Context
  private lateinit var activity: Activity

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "app_attestation")
    channel.setMethodCallHandler(this)
    context = flutterPluginBinding.applicationContext
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    if (call.method == "getAttestationServiceSupport") {
      var challenge: String?
      if (call.argument<Long>("gcp") != null) {
        challenge = call.argument<String>("challengeString").toString()
        var attestation: AppDeviceIntegrity = AppDeviceIntegrity(context,call.argument<Long>("gcp")!!)
        attestation.integrityTokenResponse.addOnSuccessListener { response ->
          val integrityToken: String = response.token()
          result.success(integrityToken.toString())
        }.addOnFailureListener { e ->
          println("integrityToken Error:="+e)
//                    result.error()
        }

      }
    } else {
      result.notImplemented()
    }
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }

  // PATCH (lokal, lihat third_party/app_device_integrity/PATCH.md): upstream
  // 1.1.0 mengisi 3 callback ActivityAware ini dengan TODO("Not yet
  // implemented"), yang melempar kotlin.NotImplementedError tak tertangkap
  // setiap kali Activity di-detach (tombol back, rotasi layar, dsb) dan
  // mematikan seluruh app. Plugin ini tidak menyimpan state lain selain
  // referensi `activity`, jadi no-op di sini aman: `activity` hanya dipakai
  // saat method channel dipanggil selagi ter-attach, dan akan di-set ulang
  // oleh onAttachedToActivity/onReattachedToActivityForConfigChanges.
  override fun onDetachedFromActivity() {
    // no-op — lihat catatan patch di atas.
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
    activity = binding.activity
  }

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activity = binding.activity;
  }

  override fun onDetachedFromActivityForConfigChanges() {
    // no-op — lihat catatan patch di atas.
  }
}