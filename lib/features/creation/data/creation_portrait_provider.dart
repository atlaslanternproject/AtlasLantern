// CREAZIONE — il ritratto della BOZZA (30/12/2026): resta solo su questo dispositivo, accanto alla
// bozza (creation_draft_provider.dart), e va online dopo che il server ha accettato il personaggio
// (creation_save.dart → portrait_outbox.dart). Se la bozza si svuota o si sostituisce, sparisce.
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../characters/providers/portrait_providers.dart';

/// Chiave nella memoria del dispositivo.
const String creationPortraitKey = 'creation.portrait.v1';

class CreationPortraitNotifier extends Notifier<Uint8List?> {
  late Future<void> loaded;
  bool _touched = false;

  @override
  Uint8List? build() {
    loaded = _load();
    return null;
  }

  Future<void> _load() async {
    if (!ref.read(portraitsEnabledProvider)) return;
    final raw = (await SharedPreferences.getInstance()).getString(creationPortraitKey);
    if (raw == null || !ref.mounted || _touched) return;
    try {
      state = base64Decode(raw);
    } catch (_) {
      // Immagine rovinata: si riparte senza ritratto.
    }
  }

  /// Mette [jpeg] (null = togli). false = il dispositivo non ha spazio: resta quello di prima.
  Future<bool> set(Uint8List? jpeg) async {
    _touched = true;
    final prefs = await SharedPreferences.getInstance();
    try {
      if (jpeg == null) {
        await prefs.remove(creationPortraitKey);
      } else if (!await prefs.setString(creationPortraitKey, base64Encode(jpeg))) {
        return false;
      }
    } catch (_) {
      return false;
    }
    if (ref.mounted) state = jpeg;
    return true;
  }
}

final creationPortraitProvider = NotifierProvider<CreationPortraitNotifier, Uint8List?>(CreationPortraitNotifier.new);
