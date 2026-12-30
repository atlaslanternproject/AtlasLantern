// Icone del proprietario (assets/icons/ui/, 03/12/2026): ogni costante di
// AtlasIcons punta a un file che esiste e la cartella è registrata nel pubspec.
// Se fallisce: manca il file PNG o la riga "- assets/icons/ui/" nel pubspec.
import 'dart:io';
import 'package:atlaslantern_flutter/core/widgets/icons/atlas_icon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ogni icona esiste', () {
    for (final asset in AtlasIcons.all) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });

  // 23/12/2026: le 10 icone di ICONE.md sezioni F e G, usate al posto dei simboli di sistema.
  test('personaggi, inventario e ospiti usano le icone del proprietario (ICONE.md F e G)', () {
    const uses = {
      'lib/features/characters/presentation/characters_page.dart': ['setNewCharacter'],
      'lib/features/characters/presentation/sheet/sheet_menu.dart': ['setEdit', 'setGuide', 'setTrash'],
      'lib/features/characters/presentation/inventory/inventory_section.dart': ['setInventory', 'setAddItem', 'navCompendium'],
      'lib/features/characters/presentation/inventory/inventory_row.dart': ['setPersonalItem'],
      'lib/features/characters/presentation/inventory/item_actions_popup.dart': ['setMove', 'setEdit', 'navCompendium'],
      'lib/features/characters/presentation/sheet/purse_section.dart': ['setCoinExchange'],
      'lib/features/characters/presentation/save_issue_message.dart': ['setOffline'],
      'lib/features/characters/presentation/save_issue_watcher.dart': ['setOffline'],
      'lib/core/widgets/inputs/atlas_number_stepper.dart': ['setMinus', 'setPlus'],
      'lib/features/auth/presentation/pages/auth_page.dart': ['navCompendium'],
      'lib/features/auth/presentation/widgets/sign_in_prompt.dart': ['setSignIn'],
    };
    final old = RegExp(r'Icons\.(person_add_alt|edit_outlined|backpack_outlined|inventory_2_outlined|edit_note|'
        r'local_library_outlined|drive_file_move_outline|currency_exchange|cloud_off_outlined|remove|add|'
        r'menu_book_outlined|lock_open_outlined)\b');
    for (final MapEntry(key: file, value: icons) in uses.entries) {
      final src = File(file).readAsStringSync();
      for (final i in icons) {
        expect(src, contains('AtlasIcons.$i'), reason: '$file: manca $i');
      }
      expect(old.hasMatch(src), isFalse, reason: '$file: simbolo di sistema rimasto');
    }
    for (final a in [AtlasIcons.setNewCharacter, AtlasIcons.setSignIn, AtlasIcons.setPlus, AtlasIcons.setMinus]) {
      expect(AtlasIcons.all, contains(a));
    }
  });

  test('cartella delle icone registrata', () {
    expect(File('pubspec.yaml').readAsStringSync(), contains('- assets/icons/ui/'));
  });
}
