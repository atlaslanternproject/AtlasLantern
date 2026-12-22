// Telefono e computer (vedi save_text_file.dart).
import 'dart:io';

/// Salva [content] in Download/[name]; restituisce il percorso, o null se non si può
/// (telefono o cartella non trovata). Se il computer usa un'altra cartella: cambiare qui.
Future<String?> saveTextFile(String name, String content) async {
  if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) return null;
  final home = Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
  if (home == null) return null;
  final dir = Directory('$home${Platform.pathSeparator}Downloads');
  if (!dir.existsSync()) return null;
  final file = File('${dir.path}${Platform.pathSeparator}$name');
  await file.writeAsString(content);
  return file.path;
}

/// Fuori dal sito lo stato della rete non si legge senza un plugin: null.
bool? isOnline() => null;
