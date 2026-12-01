// Pagina Impostazioni > Lingua (come in AmaterasuTrip): elenco delle lingue
// (Italiano, English), si sceglie e si conferma. La scelta si salva sul
// dispositivo e vale subito per tutta l'app (language_provider.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_colors.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/layout/atlas_background.dart';
import '../../../../core/widgets/navigation/atlas_settings_header.dart';
import '../../provider/language_provider.dart';
import '../widgets/settings_option_tile.dart';

class LanguageSettingsPage extends ConsumerStatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  ConsumerState<LanguageSettingsPage> createState() =>
      _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends ConsumerState<LanguageSettingsPage> {
  // Scelta non ancora confermata (parte da quella attuale).
  late String _selected = ref.read(languageProvider).languageCode;

  Future<void> _confirm() async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(languageProvider.notifier).setLanguage(_selected);
    if (!mounted) return;
    // Il messaggio esce già nella lingua nuova.
    messenger.showSnackBar(SnackBar(content: Text(context.l10n.languageSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = ref.watch(languageProvider).languageCode;
    return Scaffold(
      body: AtlasBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AtlasSpacing.md),
            children: [
              AtlasSettingsHeader(
                title: l10n.settingsLanguage,
                subtitle: l10n.settingsLanguageSubtitle,
                onBack: () => context.pop(),
              ),
              Text(
                l10n.languageIntro,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AtlasColors.white54),
              ),
              const SizedBox(height: AtlasSpacing.md),
              for (final code in supportedLanguageCodes) ...[
                SettingsOptionTile(
                  title: l10n.languageName(code),
                  selected: code == _selected,
                  onTap: () => setState(() => _selected = code),
                ),
                const SizedBox(height: AtlasSpacing.sm),
              ],
              const SizedBox(height: AtlasSpacing.md),
              AtlasPrimaryButton(
                text: l10n.commonConfirm,
                // Disattivato se la scelta è già quella in uso.
                onPressed: _selected == current ? null : _confirm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
