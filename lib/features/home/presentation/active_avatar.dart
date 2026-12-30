// MAPPA — il tondo in alto e nel profilo (31/12/2026): il ritratto del personaggio attivo; senza
// ritratto, o senza personaggi, la foto del profilo (o la sua immagine di riserva).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/profile/profile_avatar.dart';
import '../../characters/presentation/portrait/ornate_portrait.dart';
import '../../characters/providers/last_character_provider.dart';
import '../../characters/providers/portrait_providers.dart';

class ActiveAvatar extends ConsumerWidget {
  const ActiveAvatar({super.key, required this.url, required this.size});

  /// Foto del profilo; null = nessuna.
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ProfileAvatar(url: url, size: size);
    final c = ref.watch(activeCharacterProvider);
    final portrait = c == null ? null : ref.watch(characterPortraitProvider(c.id));
    return portrait == null ? profile : RoundPortrait(image: portrait, size: size, fallback: profile);
  }
}
