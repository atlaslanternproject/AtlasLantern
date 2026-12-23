// Anteprima con "Conferma" e "Annulla" (richiesta del 04/12/2026), UNICO modulo per
// Aspetto e Accessibilità: le scelte cambiano una BOZZA; l'anteprima la mostra
// subito, ma l'app cambia solo con Conferma. Annulla (o uscire dalla pagina) la scarta.
// - AppearanceDraftMixin: la bozza nella pagina (draft, setDraft, confirm, cancel);
// - AppearanceDraftPreview: anteprima disegnata con la bozza (tema, carattere,
//   dimensione del testo, stile animato, riduci animazioni, daltonismo, alto contrasto);
// - AppearanceDraftActions: i due pulsanti, attivi solo se c'è una modifica.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/theme/dyslexia_font_loader.dart';
import '../../../../core/widgets/buttons/atlas_primary_button.dart';
import '../../../../core/widgets/layout/atlas_texture.dart';
import '../../domain/appearance_settings.dart';
import '../../provider/appearance_provider.dart';
import 'settings_preview_card.dart';

mixin AppearanceDraftMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Scelte non ancora confermate (partono da quelle in uso).
  late AppearanceSettings draft = ref.read(appearanceProvider);

  bool get changed => draft != ref.watch(appearanceProvider);

  void setDraft(AppearanceSettings value) => setState(() => draft = value);

  Future<void> confirm() => ref.read(appearanceProvider.notifier).update(draft);

  void cancel() => setState(() => draft = ref.read(appearanceProvider));
}

class AppearanceDraftPreview extends StatelessWidget {
  const AppearanceDraftPreview({super.key, required this.draft, this.below});

  final AppearanceSettings draft;

  /// Altro da disegnare con la bozza, sotto l'anteprima (es. prova del daltonismo).
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final device = MediaQuery.of(context);
    final light = switch (draft.themeMode) {
      'light' => true,
      'system' => device.platformBrightness == Brightness.light,
      _ => false,
    };
    // Anteprima con Lexend: si carica appena si accende l'interruttore (dyslexia_font_loader.dart).
    if (draft.dyslexiaFont) loadDyslexiaFont();
    return Theme(
      data: buildAppTheme(
        fontFamily: draft.dyslexiaFont ? atlasDyslexiaFont : null,
        light: light,
        colorVision: draft.colorVision,
        highContrast: draft.highContrast,
        style: draft.texture,
      ),
      child: MediaQuery(
        data: device.copyWith(
          textScaler: TextScaler.linear(draft.textScale / 100),
          // "Riduci animazioni" della bozza (o del dispositivo): lo stile animato
          // dell'anteprima resta fermo.
          disableAnimations:
              MediaQueryData.fromView(View.of(context)).disableAnimations || draft.reduceMotion,
        ),
        child: AtlasTextureScope(
          kind: draft.texture,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SettingsPreviewCard(),
              if (below != null) ...[const SizedBox(height: AtlasSpacing.sm), below!],
            ],
          ),
        ),
      ),
    );
  }
}

class AppearanceDraftActions extends StatelessWidget {
  const AppearanceDraftActions({
    super.key,
    required this.changed,
    required this.onConfirm,
    required this.onCancel,
  });

  final bool changed;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (changed)
          Text(l10n.previewPending,
              style: AtlasText.subtitle.copyWith(color: context.atlas.textMuted)),
        const SizedBox(height: AtlasSpacing.sm),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: AtlasPrimaryButton.height,
                child: OutlinedButton(
                  // Stessi angoli del pulsante principale accanto.
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md)),
                  ),
                  onPressed: changed ? onCancel : null,
                  child: Text(l10n.commonCancel),
                ),
              ),
            ),
            const SizedBox(width: AtlasSpacing.sm),
            Expanded(
              child: AtlasPrimaryButton(
                text: l10n.commonConfirm,
                onPressed: changed ? onConfirm : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
