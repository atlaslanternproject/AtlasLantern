// Ritratto rotondo del giocatore (componente unico, come ProfileHeader di AmaterasuTrip):
// la foto se c'è; se manca O non si carica (errore di rete, file cancellato),
// l'immagine di riserva assets/images/profile/avatar_fallback.png.
import '../../l10n/l10n_extension.dart';
import 'package:flutter/material.dart';

const String avatarFallbackAsset = 'assets/images/profile/avatar_fallback.png';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.url, this.size = 96});

  /// Indirizzo della foto su Storage; null = nessuna foto.
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Nome per i lettori di schermo: "Ritratto" (08/12/2026, controllo accessibilità).
    final label = context.l10n.profilePhoto;
    Widget fallback() => Image.asset(
          semanticLabel: label,
          avatarFallbackAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
        );
    final photo = url;
    return ClipOval(
      child: photo == null || photo.isEmpty
          ? fallback()
          : Image.network(
              photo,
              semanticLabel: label,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback(),
            ),
    );
  }
}
