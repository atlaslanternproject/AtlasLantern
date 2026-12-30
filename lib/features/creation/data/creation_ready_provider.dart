// CREAZIONE — i dodici personaggi pronti, letti una volta da assets/creation/ready.json
// (creation_ready.dart). Se il file manca o è rovinato la pagina mostra il riquadro degli errori.
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/creation_ready.dart';

final readyCharactersProvider = FutureProvider<List<ReadyCharacter>>(
  (ref) async => readyFromJson(jsonDecode(await rootBundle.loadString('assets/creation/ready.json')) as Map<String, Object?>),
);
