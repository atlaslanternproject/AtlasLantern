// RIAVVIO DELL'APP senza chiuderla (prove del 09/12/2026): dopo l'uscita o l'eliminazione
// dell'account i dati del dispositivo sono cancellati (core/storage/device_wipe.dart) e
// l'app riparte da zero: rilegge i valori iniziali e ricrea tutto lo stato in memoria,
// così il prossimo account non vede niente del precedente.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'app.dart';
import 'startup_overrides.dart';

/// Riavvia l'app (in un test o fuori da RestartableApp non fa niente).
final appRestartProvider = Provider<Future<void> Function()>((ref) => () async {});

class RestartableApp extends StatefulWidget {
  const RestartableApp({super.key, required this.overrides, this.child = const AtlasLanternApp()});

  final List<Override> overrides;
  final Widget child;

  @override
  State<RestartableApp> createState() => _RestartableAppState();
}

class _RestartableAppState extends State<RestartableApp> {
  late List<Override> _overrides = widget.overrides;
  Key _key = UniqueKey();

  Future<void> _restart() async {
    final fresh = await loadStartupOverrides();
    if (!mounted) return;
    setState(() {
      _overrides = fresh;
      _key = UniqueKey(); // stato in memoria ricreato da zero
    });
  }

  @override
  Widget build(BuildContext context) => ProviderScope(
        key: _key,
        overrides: [..._overrides, appRestartProvider.overrideWithValue(_restart)],
        child: widget.child,
      );
}
