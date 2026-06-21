package trackr.com

import android.os.Bundle
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Make content extend behind the system bars (edge-to-edge).
        // Must be called before super.onCreate() so Flutter's engine inherits it.
        // WindowCompat has no ComponentActivity constraint, unlike enableEdgeToEdge().
        WindowCompat.setDecorFitsSystemWindows(window, false)
        super.onCreate(savedInstanceState)
    }
}
