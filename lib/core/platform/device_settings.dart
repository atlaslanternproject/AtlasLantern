// "Apri impostazioni del dispositivo" (Permessi, 03/12/2026), senza plugin nuovi:
// - Android: canale nativo "atlas/device_settings" (MainActivity.kt) → pagina
//   dell'app nelle Impostazioni;
// - iPhone: indirizzo speciale app-settings: (url_launcher);
// - Windows: Impostazioni > Privacy (ms-settings:privacy);
// - macOS: Privacy e sicurezza;
// - sito: non si può aprire dal codice → false (la pagina spiega il lucchetto).
// Restituisce true se si è aperto qualcosa.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const MethodChannel _channel = MethodChannel('atlas/device_settings');

Future<bool> openDeviceSettings() async {
  if (kIsWeb) return false;
  try {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return await _channel.invokeMethod<bool>('open') ?? false;
      case TargetPlatform.iOS:
        return launchUrl(Uri.parse('app-settings:'));
      case TargetPlatform.windows:
        return launchUrl(Uri.parse('ms-settings:privacy'));
      case TargetPlatform.macOS:
        return launchUrl(Uri.parse(
            'x-apple.systempreferences:com.apple.preference.security?Privacy'));
      default:
        return false;
    }
  } on Exception {
    return false;
  }
}
