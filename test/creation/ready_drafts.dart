// CREAZIONE — bozze complete per i test: i dodici personaggi pronti, letti dal file dell'app.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_ready.dart';

List<ReadyCharacter> readyCharacters() => readyFromJson(jsonDecode(File('assets/creation/ready.json').readAsStringSync()) as Map<String, Object?>);

/// La bozza pronta della classe [cls], con un nome.
CreationDraft readyDraft(String cls, {String name = 'Prova'}) => readyCharacters().firstWhere((c) => c.id == cls).draft.withName(name);
