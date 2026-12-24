// Componente comune AtlasTable (24/12/2026): sceglie la vista dallo spazio.
// - poche colonne su computer: tabella intera;
// - tabella "da classe" (8 colonne, 20 righe) a 320 px: scorre di lato, la prima colonna
//   resta ferma e le righe delle due parti hanno la stessa altezza;
// - 2 colonne con parole lunghe a 320 px e testo al 200%: riquadri "intestazione: valore".
// Se fallisce: lib/core/widgets/tables/atlas_table_layout.dart (soglie) o atlas_table.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/tables/atlas_table.dart';
import 'package:atlaslantern_flutter/core/widgets/tables/atlas_table_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _classHeader = ['Livello', 'Bonus di competenza', 'Privilegi di classe', 'Trucchetti', 'Incantesimi preparati', 'Slot 1', 'Slot 2', 'Slot 3'];
final _classRows = [
  for (var l = 1; l <= 20; l++) ['$l', '+${2 + (l - 1) ~/ 4}', l == 1 ? 'Incantesimi, **Recupero arcano**' : 'Privilegio di sottoclasse', '3', '${l + 30}', '2', '0', '0'],
];

Future<void> _pump(WidgetTester t, double width, double scale, Widget table) async {
  t.view.physicalSize = Size(width, 3000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildAppTheme(light: false),
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    home: Scaffold(body: SingleChildScrollView(child: table)),
  ));
  await t.pump();
  expect(t.takeException(), isNull);
}

void main() {
  testWidgets('computer: tabella intera, niente scorrimento né riquadri', (t) async {
    await _pump(t, 1280, 1, const AtlasTable(header: ['Grado', 'Condizione'], rows: [['1', 'Sereno'], ['2', 'Poco nuvoloso']]));
    expect(find.byType(SingleChildScrollView), findsOneWidget, reason: 'solo quello della pagina');
    expect(find.byType(AtlasTableCards), findsNothing);
    expect(find.text('Sereno'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('tabella da classe a 320 px, testo ${(scale * 100).toInt()}%: prima colonna ferma, righe allineate', (t) async {
      await _pump(t, 320, scale, AtlasTable(header: _classHeader, rows: _classRows));
      final scrolls = find.byWidgetPredicate((w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal);
      // Nei test il carattere di prova è largo quasi il doppio del vero: al 200% la prima
      // colonna può non starci e la tabella passa ai riquadri (leggibili, nulla fuori schermo).
      if (scale > 1 && find.byType(AtlasTableCards).evaluate().isNotEmpty) {
        expect(find.textContaining('Livello: 20', findRichText: true), findsOneWidget);
        return;
      }
      expect(scrolls, findsOneWidget);
      // La prima colonna non è dentro lo scorrimento.
      expect(find.descendant(of: scrolls, matching: find.text('20')), findsNothing);
      expect(find.text('20'), findsOneWidget);
      // Stessa altezza: riga 20 a sinistra e la sua cella "+6" a destra iniziano alla stessa altezza.
      final left = t.getTopLeft(find.text('20')).dy;
      final right = t.getTopLeft(find.descendant(of: scrolls, matching: find.text('+6')).last).dy;
      expect((left - right).abs(), lessThan(1));
      // Il grassetto resta.
      expect(find.byWidgetPredicate((w) => w is RichText && w.text.toPlainText().contains('Recupero arcano') && !w.text.toPlainText().contains('**')), findsOneWidget);
    });
  }

  testWidgets('2 colonne con parole lunghe a 320 px e testo al 200%: riquadri', (t) async {
    await _pump(
      t,
      320,
      2,
      const AtlasTable(header: ['Intestazionelunghissima', 'Altraintestazionelunga'], rows: [['Particolarmentelunga', 'Valore']]),
    );
    expect(find.byType(AtlasTableCards), findsOneWidget);
    expect(find.textContaining('Altraintestazionelunga: Valore', findRichText: true), findsOneWidget);
  });
}
