// Card di UNA modalità di tiro (Manuale / Automatico) in Impostazioni → Gameplay:
// è la card di scelta comune (AtlasChoiceCard) con l'icona e l'alone.
// [glow] = intensità dell'alone (0–1) che arriva dall'animazione di dice_mode_selector.dart.
// Se cambia l'aspetto: core/widgets/cards/atlas_choice_card.dart.
import 'package:flutter/material.dart';
import '../../../../../core/widgets/cards/atlas_choice_card.dart';

class DiceModeTile extends StatelessWidget {
  const DiceModeTile({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.glow,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final double glow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AtlasChoiceCard(
        title: title,
        description: description,
        icon: icon,
        selected: selected,
        glow: glow,
        onTap: onTap,
      );
}
