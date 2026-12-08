// Riga di scelta delle impostazioni (una tra più opzioni): lingua, dimensione del
// testo, tema, stile, unità... È la card di scelta comune (AtlasChoiceCard), la
// stessa della modalità dei dadi: bordo dell'accento, fondo tinto e spunta.
// Se cambia l'aspetto delle scelte: cambiarlo in core/widgets/cards/atlas_choice_card.dart.
import 'package:flutter/material.dart';
import '../../../../core/widgets/cards/atlas_choice_card.dart';

class SettingsOptionTile extends StatelessWidget {
  const SettingsOptionTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      AtlasChoiceCard(title: title, description: subtitle, selected: selected, onTap: onTap);
}
