// PERSONAGGI — collegamenti per i ritratti (30/12/2026).
// - portraitsEnabledProvider: l'interruttore (FeatureFlags), così le prove possono accenderlo;
// - characterPortraitProvider(id): l'immagine da mostrare; null = nessun ritratto (icona della
//   classe). Prima ciò che aspetta sul dispositivo, poi il file online;
// - portraitPickerProvider: scelta e ritaglio (lo stesso percorso del ritratto del profilo);
// - deleteMyPortraitsProvider: tutti i ritratti, quando si elimina l'account.
// Costo: una richiesta di elenco per apertura, un indirizzo per ogni ritratto mostrato.
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/media/pick_image_flow.dart';
import '../../../core/widgets/media/atlas_crop_shape.dart';
import '../data/portrait_outbox.dart';
import '../data/portrait_repository.dart';
import '../presentation/portrait/ornate_portrait.dart';
import 'character_providers.dart';

final portraitsEnabledProvider = Provider<bool>((ref) => FeatureFlags.characterPortraitsEnabled);

final portraitRepositoryProvider = Provider<PortraitRepository>((ref) => PortraitRepository(FirebaseStorage.instance));

/// Lato più lungo dell'immagine salvata, come il ritratto del profilo.
const int portraitMaxSide = 512;

final portraitPickerProvider = Provider<Future<Uint8List?> Function(BuildContext context)>((ref) =>
    (context) => pickAndCropImage(context, shape: const AtlasCropShape.ratio(ornateFrameAspect, maxSide: portraitMaxSide)));

/// Personaggi con un ritratto online.
final portraitListProvider = FutureProvider<Set<String>>((ref) async {
  final uid = ref.watch(currentUidProvider);
  if (uid == null || !ref.watch(portraitsEnabledProvider)) return const {};
  return ref.watch(portraitRepositoryProvider).list(uid);
}, retry: (_, _) => null);

final _portraitUrlProvider = FutureProvider.family<String?, String>((ref, id) async {
  final uid = ref.watch(currentUidProvider);
  if (uid == null || !(await ref.watch(portraitListProvider.future)).contains(id)) return null;
  return ref.read(portraitRepositoryProvider).url(uid, id);
}, retry: (_, _) => null);

final characterPortraitProvider = Provider.family<ImageProvider?, String>((ref, id) {
  if (!ref.watch(portraitsEnabledProvider)) return null;
  final waiting = ref.watch(portraitOutboxProvider).items;
  if (waiting.containsKey(id)) return waiting[id] == null ? null : MemoryImage(waiting[id]!);
  final url = ref.watch(_portraitUrlProvider(id)).value;
  return url == null ? null : NetworkImage(url);
});

/// Rilegge il ritratto di un personaggio dopo un cambio: il nome del file è sempre lo stesso,
/// quindi si toglie dalla memoria l'immagine vecchia.
final portraitRefreshProvider = Provider<Future<void> Function(String id)>((ref) => (id) async {
      final old = ref.exists(_portraitUrlProvider(id)) ? ref.read(_portraitUrlProvider(id)).value : null;
      if (old != null) await NetworkImage(old).evict();
      ref.invalidate(portraitListProvider);
      ref.invalidate(_portraitUrlProvider(id));
      // Prima si rilegge, poi l'immagine in attesa sparisce: niente lampo con l'icona.
      if (ref.exists(_portraitUrlProvider(id))) {
        try {
          await ref.read(_portraitUrlProvider(id).future);
        } catch (_) {
          // Senza risposta si vede l'icona della classe fino alla prossima apertura.
        }
      }
    });

final deleteMyPortraitsProvider = Provider<Future<void> Function()>((ref) => () async {
      final uid = ref.read(currentUidProvider);
      if (uid != null && ref.read(portraitsEnabledProvider)) await ref.read(portraitRepositoryProvider).deleteAll(uid);
    });
