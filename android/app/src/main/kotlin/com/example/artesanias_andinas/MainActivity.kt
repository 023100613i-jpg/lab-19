package com.example.artesanias_andinas

// CAMBIO CRÍTICO: FlutterFragmentActivity en lugar de FlutterActivity
// FlutterActivity NO soporta FragmentManager, necesario para local_auth
import io.flutter.embedding.android.FlutterFragmentActivity

// Si en Lab 17 tenias Platform Channels manuales registrados aquí,
// cópialos dentro de configureFlutterEngine() de la misma forma.
class MainActivity : FlutterFragmentActivity() {
    // No se requiere código adicional.
    // Los Platform Channels de image_picker y local_auth
    // se registran automáticamente via el sistema de plugins de Flutter.
}