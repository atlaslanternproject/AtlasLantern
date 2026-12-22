// Pagina Impostazioni > Lingua (come in AmaterasuTrip): elenco delle lingue
// (Italiano, English), si sceglie e si conferma. La scelta si salva sul
// dispositivo e vale subito per tutta l'app (language_provider.dart).
// Usa la base comune SettingsSubpage, come le altre sottopagine.
// 04/12/2026: solo le lingue, con "Cerca" sopra l'elenco. Distanze e pesi sono in
// Gameplay, il formato della data in Aspetto (regional_settings_section.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../auth/data/auth_language.dart';
import '../../provider/language_provider.dart';
import '../widgets/settings_search_field.dart';
import '../widgets/settings_option_tile.dart';
import '../widgets/settings_subpage.dart';

class LanguageSettingsPage extends ConsumerStatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  ConsumerState<LanguageSettingsPage> createState() =>
      _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends ConsumerState<LanguageSettingsPage> {
  // Scelta non ancora confermata (parte da quella attuale).
  late String _selected = ref.read(languageProvider).languageCode;
  String _query = '';

  Future<void> _confirm() async {
    await ref.read(languageProvider.notifier).setLanguage(_selected);
    await syncAuthLanguage(_selected);
    if (!mounted) return;
    // Il messaggio esce già nella lingua nuova (aspetta il disegno con la lingua nuova).
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) await showAtlasMessage(context, context.l10n.languageSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = ref.watch(languageProvider).languageCode;
    // Ricerca per nome (nella lingua attuale) o per codice ("en").
    final q = _query.trim().toLowerCase();
    final codes = [
      for (final c in supportedLanguageCodes)
        if (q.isEmpty || c.contains(q) || l10n.languageName(c).toLowerCase().contains(q)) c,
    ];
    return SettingsSubpage(
      title: l10n.settingsLanguage,
      subtitle: l10n.settingsLanguageSubtitle,
      children: [
        Text(
          l10n.languageIntro,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: context.atlas.textMuted),
        ),
        SettingsSearchField(
          padded: false,
          hintText: l10n.languageSearchHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        if (codes.isEmpty)
          Text(l10n.languageNoResults, style: TextStyle(color: context.atlas.textMuted)),
        for (final code in codes)
          SettingsOptionTile(
            title: l10n.languageName(code),
            selected: code == _selected,
            onTap: () => setState(() => _selected = code),
          ),
        const SizedBox(height: AtlasSpacing.sm),
        AtlasPrimaryButton(
          text: l10n.commonConfirm,
          // Disattivato se la scelta è già quella in uso.
          onPressed: _selected == current ? null : _confirm,
        ),
      ],
    );
  }
}
