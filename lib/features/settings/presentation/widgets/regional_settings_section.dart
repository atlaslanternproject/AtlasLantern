// Card delle unità e della data (03/12/2026; spostate il 04/12/2026):
// Distanze e Pesi in Gameplay, Formato della data in Aspetto ([kinds] sceglie quali).
// Una sola card aperta alla volta; ogni scelta si salva subito (regional_provider.dart).
// Il sottotitolo mostra un esempio vero, fatto con il formattatore unico.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/format/atlas_formats.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/regional_settings.dart';
import '../../provider/regional_provider.dart';
import 'settings_option_tile.dart';

class RegionalSettingsSection extends ConsumerStatefulWidget {
  const RegionalSettingsSection({super.key, required this.kinds});

  /// Quali card mostrare: 'length', 'weight', 'date'.
  final List<String> kinds;

  static const unitKinds = ['length', 'weight'];
  static const dateKinds = ['date'];

  @override
  ConsumerState<RegionalSettingsSection> createState() => _RegionalSettingsSectionState();
}

class _RegionalSettingsSectionState extends ConsumerState<RegionalSettingsSection> {
  String? _open;

  // Esempi mostrati: 30 piedi (una mossa), 3 libbre, oggi.
  static const double _sampleFeet = 30;
  static const double _samplePounds = 3;

  Widget _card({
    required String id,
    required String icon,
    required String title,
    required String current,
    required List<String> options,
    required String Function(String) label,
    required RegionalSettings Function(String) apply,
    required String selected,
  }) {
    return AtlasSettingsCard(
      iconAsset: icon,
      title: title,
      subtitle: current,
      expanded: _open == id,
      onTap: () => setState(() => _open = _open == id ? null : id),
      children: [
        for (final option in options)
          Padding(
            padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
            child: SettingsOptionTile(
              title: label(option),
              selected: option == selected,
              onTap: () => ref.read(regionalProvider.notifier).update(apply(option)),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = ref.watch(regionalProvider);
    final f = ref.watch(atlasFormatsProvider);
    final locale = f.locale;
    final today = DateTime.now();
    final cards = <String, Widget>{
      'length': _card(
          id: 'length',
          icon: AtlasIcons.setDistance,
          title: l10n.regionalLength,
          current: l10n.regionalExample(f.length(_sampleFeet)),
          options: RegionalSettings.lengthUnits,
          label: (u) => '${u == lengthFeet ? l10n.regionalFeet : l10n.regionalMeters}'
              ' · ${formatLength(_sampleFeet, unit: u, locale: locale)}',
          apply: (u) => r.copyWith(lengthUnit: u),
          selected: r.lengthUnit,
        ),
      'weight': _card(
          id: 'weight',
          icon: AtlasIcons.setWeight,
          title: l10n.regionalWeight,
          current: l10n.regionalExample(f.weight(_samplePounds)),
          options: RegionalSettings.weightUnits,
          label: (u) => '${u == weightPounds ? l10n.regionalPounds : l10n.regionalKilograms}'
              ' · ${formatWeight(_samplePounds, unit: u, locale: locale)}',
          apply: (u) => r.copyWith(weightUnit: u),
          selected: r.weightUnit,
        ),
      'date': _card(
          id: 'date',
          icon: AtlasIcons.setDateFormat,
          title: l10n.regionalDate,
          current: l10n.regionalExample(f.date(today)),
          options: RegionalSettings.dateFormats,
          label: (d) => formatDate(today, format: d),
          apply: (d) => r.copyWith(dateFormat: d),
          selected: r.dateFormat,
        ),
    };
    final shown = [for (final k in widget.kinds) cards[k]!];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) const SizedBox(height: AtlasSpacing.sm),
          shown[i],
        ],
      ],
    );
  }
}
