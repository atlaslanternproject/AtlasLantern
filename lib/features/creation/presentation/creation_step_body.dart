// CREAZIONE — il contenuto di ogni passo, UNICO per "Ti guido io" e la Scheda veloce (30/12/2026).
import 'package:flutter/material.dart';
import '../domain/creation_steps.dart';
import '../domain/creation_view.dart';
import 'creation_choice_section.dart';
import 'steps/abilities_step.dart';
import 'steps/appearance_step.dart';
import 'steps/background_step.dart';
import 'steps/class_step.dart';
import 'steps/details_step.dart';
import 'steps/equipment_step.dart';
import 'steps/languages_step.dart';
import 'steps/species_step.dart';
import 'steps/spells_step.dart';
import 'steps/summary_step.dart';

/// [change] = una scelta (si salva subito); [write] = un testo mentre si scrive (si salva dopo una
/// pausa); [open] = va a un altro passo (Riepilogo).
Widget creationStepBody(CreationStep step, CreationView view, {required DraftChange change, required DraftChange write, required ValueChanged<CreationStep> open}) => switch (step) {
      CreationStep.classe => ClassStep(view: view, onChange: change),
      CreationStep.background => BackgroundStep(view: view, onChange: change),
      CreationStep.specie => SpeciesStep(view: view, onChange: change),
      CreationStep.lingue => LanguagesStep(view: view, onChange: change),
      CreationStep.caratteristiche => AbilitiesStep(view: view, onChange: change),
      CreationStep.equipaggiamento => EquipmentStep(view: view, onChange: change),
      CreationStep.incantesimi => SpellsStep(view: view, onChange: change),
      CreationStep.aspetto => AppearanceStep(view: view, onWrite: write),
      CreationStep.dettagli => DetailsStep(view: view, onChange: change, onWrite: write),
      CreationStep.riepilogo => SummaryStep(view: view, onOpen: open),
    };
