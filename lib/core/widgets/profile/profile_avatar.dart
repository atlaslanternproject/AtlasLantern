// Ritratto rotondo del giocatore (componente unico, come ProfileHeader di AmaterasuTrip):
// la foto se c'è; se manca O non si carica (errore di rete, file cancellato),
// l'immagine di riserva assets/images/profile/avatar_fallback.png.
import 'package:flutter/material.dart';

const String avatarFallbackAsset = 'assets/images/profile/avatar_fallback.png';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.url, this.size = 96});

  /// Indirizzo della foto su Storage; null = nessuna foto.
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Image.asset(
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
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback(),
            ),
    );
  }
}
