// CREAZIONE — il contenuto di ogni passo, UNICO per "Ti guido io" e la Scheda veloce (30/12/2026).
import 'package:flutter/material.dart';
import '../domain/creation_steps.dart';
import '../domain/creation_view.dart';
import 'creation_choice_section.dart';
import 'steps/abilities_step.dart';
import 'steps/background_step.dart';
import 'steps/class_step.dart';
import 'steps/equipment_step.dart';
import 'steps/languages_step.dart';
import 'steps/species_step.dart';
import 'steps/spells_step.dart';

Widget creationStepBody(CreationStep step, CreationView view, DraftChange change) => switch (step) {
      CreationStep.classe => ClassStep(view: view, onChange: change),
      CreationStep.background => BackgroundStep(view: view, onChange: change),
      CreationStep.specie => SpeciesStep(view: view, onChange: change),
      CreationStep.lingue => LanguagesStep(view: view, onChange: change),
      CreationStep.caratteristiche => AbilitiesStep(view: view, onChange: change),
      CreationStep.equipaggiamento => EquipmentStep(view: view, onChange: change),
      CreationStep.incantesimi => SpellsStep(view: view, onChange: change),
      _ => const SizedBox(),
    };
