// MOTORE — elenco di tutte le regole con codice REG (F2, 09/12/2026): solo le schede
// (RuleInfo), nessuna logica. Lo usano la revisione e test/rules/rule_catalog_test.dart
// (ogni regola ha il suo file, il suo test con lo stesso nome e la voce nel compendio).
// Regola nuova: un file regNNN_nome.dart nella sua cartella + una riga qui.
import 'rule_info.dart';
import '../caratteristiche/reg001_limiti_punteggio.dart';
import '../caratteristiche/reg002_modificatore.dart';
import '../caratteristiche/reg003_bonus_competenza.dart';
import '../tiri/reg004_vantaggio_svantaggio.dart';
import '../tiri/reg005_dado_tenuto.dart';
import '../tiri/reg006_ispirazione_eroica.dart';
import '../tiri/reg007_test_d20.dart';
import '../tiri/reg008_esito.dart';
import '../tiri/reg009_cd_tipiche.dart';
import '../tiri/reg010_bonus_tiro_salvezza.dart';
import '../tiri/reg011_bonus_attacco_arma.dart';
import '../tiri/reg012_prove_passive.dart';
import '../condizioni/reg013_effetti_condizioni.dart';
import '../condizioni/reg014_condizioni_tiri_d20.dart';
import '../condizioni/reg015_velocita_condizioni.dart';
import '../condizioni/reg016_indebolimento.dart';
import '../danni/reg017_dadi_danno.dart';
import '../danni/reg018_resistenze.dart';
import '../punti_ferita/reg019_punti_ferita.dart';
import '../punti_ferita/reg020_tiri_contro_morte.dart';
import '../riposo/reg021_riposo_breve.dart';
import '../riposo/reg022_riposo_lungo.dart';
import '../scheda/reg023_livelli_talenti.dart';
import '../scheda/reg024_livello_sottoclasse.dart';
import '../scheda/reg025_controlli_scheda.dart';
import '../caratteristiche/reg026_serie_standard.dart';
import '../caratteristiche/reg027_quattro_d6.dart';
import '../caratteristiche/reg028_acquisto_punti.dart';
import '../monete/reg029_cambio_monete.dart';
import '../monete/reg030_peso_monete.dart';
import '../carico/reg031_carico.dart';
import '../carico/reg032_contenitori.dart';
import '../oggetti/reg033_usi_cariche.dart';
import '../oggetti/reg034_consumabili.dart';
import '../oggetti/reg035_sintonia.dart';
import '../oggetti/reg036_non_identificati.dart';
import '../oggetti/reg037_luci.dart';
import '../equipaggiamento/reg038_prova_strumento.dart';
import '../equipaggiamento/reg039_caratteristica_arma.dart';
import '../equipaggiamento/reg040_danni_arma.dart';
import '../equipaggiamento/reg041_arma_pesante.dart';
import '../equipaggiamento/reg042_gittata.dart';
import '../equipaggiamento/reg043_munizioni.dart';
import '../equipaggiamento/reg044_ricarica.dart';
import '../equipaggiamento/reg045_padronanze.dart';
import '../equipaggiamento/reg046_classe_armatura.dart';
import '../equipaggiamento/reg047_forza_armatura.dart';
import '../equipaggiamento/reg048_furtivita_armatura.dart';
import '../equipaggiamento/reg049_addestramento_armature.dart';
import '../equipaggiamento/reg050_indossare_armature.dart';
import '../origini/reg051_prerequisiti_talento.dart';
import '../origini/reg052_talenti_ripetibili.dart';
import '../origini/reg053_aumento_caratteristica.dart';
import '../origini/reg054_aumenti_background.dart';
import '../origini/reg055_equipaggiamento_background.dart';
import '../incantesimi/reg056_attacco_incantesimo.dart';
import '../incantesimi/reg057_cd_tiro_salvezza.dart';
import '../incantesimi/reg058_concentrazione.dart';
import '../incantesimi/reg059_trucchetti.dart';
import '../specie/reg060_taglia_velocita.dart';
import '../specie/reg061_tratti_per_livello.dart';
import '../specie/reg062_usi_tratti.dart';
import '../specie/reg063_soffio.dart';
import '../specie/reg064_robustezza_nanica.dart';
import '../punti_ferita/reg065_punti_ferita_livello.dart';
import '../classi/reg066_privilegi_livello.dart';
import '../classi/reg067_incantesimi_classe.dart';
import '../classi/reg069_libro_incantesimi.dart';
import '../classi/reg070_equipaggiamento_classe.dart';
import '../origini/reg068_lingue_iniziali.dart';

const List<RuleInfo> allRules = [
  reg001Info,
  reg002Info,
  reg003Info,
  reg004Info,
  reg005Info,
  reg006Info,
  reg007Info,
  reg008Info,
  reg009Info,
  reg010Info,
  reg011Info,
  reg012Info,
  reg013Info,
  reg014Info,
  reg015Info,
  reg016Info,
  reg017Info,
  reg018Info,
  reg019Info,
  reg020Info,
  reg021Info,
  reg022Info,
  reg023Info,
  reg024Info,
  reg025Info,
  reg026Info,
  reg027Info,
  reg028Info,
  reg029Info,
  reg030Info,
  reg031Info,
  reg032Info,
  reg033Info,
  reg034Info,
  reg035Info,
  reg036Info,
  reg037Info,
  reg038Info,
  reg039Info,
  reg040Info,
  reg041Info,
  reg042Info,
  reg043Info,
  reg044Info,
  reg045Info,
  reg046Info,
  reg047Info,
  reg048Info,
  reg049Info,
  reg050Info,
  reg051Info,
  reg052Info,
  reg053Info,
  reg054Info,
  reg055Info,
  reg056Info,
  reg057Info,
  reg058Info,
  reg059Info,
  reg060Info,
  reg061Info,
  reg062Info,
  reg063Info,
  reg064Info,
  reg065Info,
  reg066Info,
  reg067Info,
  reg068Info,
  reg069Info,
  reg070Info,
];
