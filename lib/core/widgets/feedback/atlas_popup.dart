// UNICO componente per i pop-up dell'app (decisione del 02/12/2026): una card al
// centro dello schermo, si chiude con il pulsante o toccando fuori. Niente barre dal basso.
// - showAtlasMessage: messaggio + "Ho capito" (o un testo adatto);
// - showAtlasConfirm: domanda + Annulla / conferma (anche rossa per le azioni distruttive);
// - showAtlasPopup + AtlasPopup: piccoli moduli (campi + pulsanti), stessa card.
// Se cambia l'aspetto dei pop-up: cambiarlo qui, vale per tutta l'app.
import 'package:flutter/material.dart';
import '../../theme/atlas_layout.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_radius.dart';
import '../../theme/atlas_spacing.dart';

class AtlasPopup extends StatelessWidget {
  const AtlasPopup({
    super.key,
    this.icon,
    this.title,
    this.message,
    this.content,
    required this.actions,
  });

  final IconData? icon;
  final String? title;
  final String? message;
  final Widget? content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: context.atlas.raisedSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadius.lg),
        side: BorderSide(color: context.atlas.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AtlasLayout.popupMaxWidth),
        child: Padding(
          padding: const EdgeInsets.all(AtlasSpacing.lg),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 40, color: context.atlas.primary),
                  const SizedBox(height: AtlasSpacing.md),
                ],
                if (title != null) ...[
                  Text(title!,
                      textAlign: TextAlign.center,
                      style: text.titleLarge?.copyWith(
                          color: context.atlas.textPrimary,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: AtlasSpacing.sm),
                ],
                if (message != null)
                  Text(message!,
                      textAlign: TextAlign.center,
                      style: text.bodyLarge
                          ?.copyWith(color: context.atlas.textSecondary)),
                ?content,
                const SizedBox(height: AtlasSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AtlasSpacing.sm,
                  runSpacing: AtlasSpacing.sm,
                  children: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pulsante principale dei pop-up (rosso se [destructive]).
class AtlasPopupButton extends StatelessWidget {
  const AtlasPopupButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.destructive = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:
            destructive ? context.atlas.errorStrong : context.atlas.primary,
        foregroundColor: destructive
            ? context.atlas.readableOn(context.atlas.errorStrong)
            : context.atlas.onPrimary,
      ),
      onPressed: onPressed,
      child: Text(text),
    );
  }
}

/// Mostra un pop-up qualsiasi (moduli). Si chiude toccando fuori.
Future<T?> showAtlasPopup<T>(BuildContext context, WidgetBuilder builder) {
  return showDialog<T>(context: context, builder: builder);
}

/// Messaggio con un solo pulsante ("Ho capito" se [buttonText] manca).
Future<void> showAtlasMessage(
  BuildContext context,
  String message, {
  String? title,
  String? buttonText,
  IconData? icon,
}) {
  return showAtlasPopup<void>(
    context,
    (popupContext) => AtlasPopup(
      icon: icon,
      title: title,
      message: message,
      actions: [
        AtlasPopupButton(
          text: buttonText ?? popupContext.l10n.commonUnderstood,
          onPressed: () => Navigator.pop(popupContext),
        ),
      ],
    ),
  );
}

/// Domanda di conferma: true solo se si preme [confirmText].
Future<bool> showAtlasConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
  String? cancelText,
  bool destructive = false,
  IconData? icon,
}) async {
  final ok = await showAtlasPopup<bool>(
    context,
    (popupContext) => AtlasPopup(
      icon: icon,
      title: title,
      message: message,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(popupContext, false),
          child: Text(cancelText ?? popupContext.l10n.commonCancel),
        ),
        AtlasPopupButton(
          text: confirmText,
          destructive: destructive,
          onPressed: () => Navigator.pop(popupContext, true),
        ),
      ],
    ),
  );
  return ok ?? false;
}
