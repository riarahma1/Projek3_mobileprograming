import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    // 1. Definisikan Channel dengan nama yang SAMA
    private val CHANNEL = "com.yourapp/device_info"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 2. Buat MethodChannel dan set MethodCallHandler
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            // Ini dipanggil ketika method channel dipanggil dari Dart
                call, result ->
            if (call.method == "getOsVersion") {
                // 3. Jalankan kode native
                val osVersion = android.os.Build.VERSION.RELEASE
                // 4. Kirim hasil kembali ke Dart
                result.success(osVersion)
            } else {
                result.notImplemented()
            }
        }
    }
}