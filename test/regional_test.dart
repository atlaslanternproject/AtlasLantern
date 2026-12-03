// Impostazioni > Lingua: unità e formato della data (03/12/2026).
// Convenzione dei manuali italiani: 5 piedi = 1,5 m, 1 libbra = 0,5 kg.
import 'package:atlaslantern_flutter/core/format/atlas_formats.dart';
import 'package:atlaslantern_flutter/features/settings/data/local_settings_storage.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('predefiniti: metri, kg, gg/mm/aaaa', () {
    const r = RegionalSettings();
    expect(r.lengthUnit, lengthMeters);
    expect(r.weightUnit, weightKilograms);
    expect(r.dateFormat, dateFormatDmy);
  });

  test('distanze e pesi con la convenzione dei manuali', () {
    expect(formatLength(30), '9 m');
    expect(formatLength(5), '1,5 m');
    expect(formatLength(30, unit: lengthFeet), '30 ft');
    expect(formatLength(5, locale: 'en'), '1.5 m');
    expect(formatWeight(3), '1,5 kg');
    expect(formatWeight(3, unit: weightPounds), '3 lb');
  });

  test('valori non validi → predefiniti', () {
    expect(RegionalSettings.fromMap({'lengthUnit': 'yard', 'dateFormat': 'boh'}),
        const RegionalSettings());
    const custom = RegionalSettings(
        lengthUnit: lengthFeet, weightUnit: weightPounds, dateFormat: dateFormatIso);
    expect(RegionalSettings.fromMap(custom.toMap()), custom);
  });

  test('si salva e si rilegge all\'avvio; i formati seguono la scelta', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(regionalProvider.notifier)
        .update(const RegionalSettings(dateFormat: dateFormatIso, lengthUnit: lengthFeet));
    final saved = await loadSavedRegional(LocalSettingsStorage());
    expect(saved.dateFormat, dateFormatIso);
    final f = container.read(atlasFormatsProvider);
    expect(f.date(DateTime(2026, 12, 3)), '2026-12-03');
    expect(f.length(30), '30 ft');
  });
}
