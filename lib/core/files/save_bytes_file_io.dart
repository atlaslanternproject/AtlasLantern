// Telefono e computer (vedi save_bytes_file.dart).
import 'dart:io';
import 'dart:typed_data';

Future<String?> saveBytesFile(String name, Uint8List bytes, {required String mime}) async {
  if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) return null;
  final home = Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
  if (home == null) return null;
  final dir = Directory('$home${Platform.pathSeparator}Downloads');
  if (!dir.existsSync()) return null;
  final file = File('${dir.path}${Platform.pathSeparator}$name');
  await file.writeAsBytes(bytes);
  return file.path;
}

/// Aprire il file in un'altra scheda: solo sul sito.
const bool canOpenBytesFile = false;
void openBytesFile(Uint8List bytes, {required String mime}) {}
