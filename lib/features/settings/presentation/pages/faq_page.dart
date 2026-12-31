// Impostazioni > Informazioni > Domande frequenti (03/12/2026): domande e risposte
// fisse, scritte a mano, nei file di traduzione (faqQ1/faqA1, ...). Dal 09/12/2026
// toccando una domanda la risposta la presenta Lucien (mascot/presentation/lucien_faq.dart). REGOLA (CLAUDE.md): a ogni tappa si aggiungono qui le domande
// nuove (nuova coppia di testi IT/EN + una riga in _faq).
import 'package:flutter/material.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../mascot/presentation/lucien_faq.dart';
import '../widgets/settings_subpage.dart';

/// Elenco delle domande, nell'ordine in cui si vedono.
List<(String, String)> _faq(AppLocalizations l) => [
      (l.faqQ1, l.faqA1),
      (l.faqQ2, l.faqA2),
      (l.faqQ3, l.faqA3),
      (l.faqQ4, l.faqA4),
      (l.faqQ5, l.faqA5),
      (l.faqQ6, l.faqA6),
      (l.faqQ7, l.faqA7),
      (l.faqQ8, l.faqA8),
      (l.faqQ9, l.faqA9),
      (l.faqQ10, l.faqA10),
      (l.faqQ11, l.faqA11),
      (l.faqQ12, l.faqA12),
      (l.faqQ13, l.faqA13),
      (l.faqQ14, l.faqA14),
      (l.faqQ15, l.faqA15),
      (l.faqQ16, l.faqA16),
      (l.faqQ17, l.faqA17),
      (l.faqQ18, l.faqA18),
      (l.faqQ19, l.faqA19),
      (l.faqQ20, l.faqA20),
      (l.faqQ21, l.faqA21),
      (l.faqQ22, l.faqA22),
      (l.faqQ23, l.faqA23),
      (l.faqQ24, l.faqA24),
      (l.faqQ25, l.faqA25),
      (l.faqQ26, l.faqA26),
      (l.faqQ27, l.faqA27),
      (l.faqQ28, l.faqA28),
      (l.faqQ29, l.faqA29),
      (l.faqQ30, l.faqA30),
      (l.faqQ31, l.faqA31),
      (l.faqQ32, l.faqA32),
      (l.faqQ33, l.faqA33),
      (l.faqQ34, l.faqA34),
      (l.faqQ35, l.faqA35),
      (l.faqQ36, l.faqA36),
      (l.faqQ37, l.faqA37),
      (l.faqQ38, l.faqA38),
      (l.faqQ39, l.faqA39),
      (l.faqQ40, l.faqA40),
      (l.faqQ41, l.faqA41),
      (l.faqQ42, l.faqA42),
      (l.faqQ43, l.faqA43),
      (l.faqQ44, l.faqA44),
      (l.faqQ45, l.faqA45),
      (l.faqQ46, l.faqA46),
      (l.faqQ47, l.faqA47),
      (l.faqQ48, l.faqA48),
      (l.faqQ49, l.faqA49),
      (l.faqQ50, l.faqA50),
      (l.faqQ51, l.faqA51),
      (l.faqQ52, l.faqA52),
      (l.faqQ53, l.faqA53),
      (l.faqQ54, l.faqA54),
      (l.faqQ55, l.faqA55),
      (l.faqQ56, l.faqA56),
      (l.faqQ57, l.faqA57),
      (l.faqQ58, l.faqA58),
      (l.faqQ59, l.faqA59),
      (l.faqQ60, l.faqA60),
      (l.faqQ61, l.faqA61),
      (l.faqQ62, l.faqA62),
      (l.faqQ63, l.faqA63),
      (l.faqQ64, l.faqA64),
      (l.faqQ65, l.faqA65),
      (l.faqQ66, l.faqA66),
      (l.faqQ67, l.faqA67),
      (l.faqQ68, l.faqA68),
      (l.faqQ69, l.faqA69),
      (l.faqQ70, l.faqA70),
      (l.faqQ71, l.faqA71),
      (l.faqQ72, l.faqA72),
      (l.faqQ73, l.faqA73),
      (l.faqQ74, l.faqA74),
      (l.faqQ75, l.faqA75),
      (l.faqQ76, l.faqA76),
      (l.faqQ77, l.faqA77),
      (l.faqQ78, l.faqA78),
      (l.faqQ79, l.faqA79),
      (l.faqQ80, l.faqA80),
      (l.faqQ81, l.faqA81),
      (l.faqQ82, l.faqA82),
      (l.faqQ83, l.faqA83),
      (l.faqQ84, l.faqA84),
      (l.faqQ85, l.faqA85),
      (l.faqQ86, l.faqA86),
      (l.faqQ87, l.faqA87),
      (l.faqQ88, l.faqA88),
      (l.faqQ89, l.faqA89),
      (l.faqQ90, l.faqA90),
      (l.faqQ91, l.faqA91),
      (l.faqQ92, l.faqA92),
      (l.faqQ93, l.faqA93),
      (l.faqQ94, l.faqA94),
    ];

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = _faq(l10n);
    return SettingsSubpage(
      title: l10n.infoFaq,
      subtitle: l10n.infoFaqSubtitle,
      children: [
        for (var i = 0; i < items.length; i++)
          AtlasSettingsCard(
            key: Key('faq-$i'),
            iconAsset: AtlasIcons.setFaq,
            title: items[i].$1,
            subtitle: l10n.faqTapToRead,
            onTap: () => showLucienAnswer(context, question: items[i].$1, answer: items[i].$2, index: i),
          ),
      ],
    );
  }
}
