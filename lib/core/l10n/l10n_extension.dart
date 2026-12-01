// Scorciatoia per i testi tradotti: context.l10n.nomeDelTesto.
// I testi stanno in lib/l10n/app_en.arb (riferimento) e app_it.arb.
import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
