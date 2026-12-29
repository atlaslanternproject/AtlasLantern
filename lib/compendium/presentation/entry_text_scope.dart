// COMPENDIO — voce di cui si sta mostrando il testo (29/12/2026, Parte 7). EntryView la mette
// sopra le sue parti: ogni EntryText dentro (scheda, classe, mostro, glossario) sa così quali
// nomi rendere toccabili (i `links` della voce) e quali misure non convertire.
import 'package:flutter/widgets.dart';
import '../domain/compendium_entry.dart';

class EntryTextScope extends InheritedWidget {
  const EntryTextScope({super.key, required this.entry, required super.child});

  final CompendiumEntry entry;

  static CompendiumEntry? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<EntryTextScope>()?.entry;

  @override
  bool updateShouldNotify(EntryTextScope old) => old.entry != entry;
}
