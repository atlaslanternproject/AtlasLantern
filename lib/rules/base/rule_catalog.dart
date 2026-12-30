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
import '../azioni/reg072_scatto.dart';
import '../azioni/reg076_nascondersi.dart';
import '../azioni/reg077_influenza.dart';
import '../combattimento/reg083_iniziativa.dart';
import '../combattimento/reg085_attacchi_opportunita.dart';
import '../combattimento/reg086_copertura.dart';
import '../combattimento/reg087_colpo_senz_armi.dart';
import '../combattimento/reg088_afferrare.dart';
import '../combattimento/reg090_distanza_in_mischia.dart';
import '../combattimento/reg091_armi_improvvisate.dart';
import '../combattimento/reg092_combattere_in_sella.dart';
import '../combattimento/reg093_combattere_sott_acqua.dart';
import '../combattimento/reg094_rompere_oggetti.dart';
import '../combattimento/reg095_sanguinante.dart';
import '../combattimento/reg096_morte_stabile.dart';
import '../movimento/reg097_terreno_difficile.dart';
import '../movimento/reg098_strisciare.dart';
import '../movimento/reg099_scalare_nuotare.dart';
import '../movimento/reg100_salti.dart';
import '../movimento/reg101_volare.dart';
import '../movimento/reg103_taglia_spazio_portata.dart';
import '../movimento/reg105_passo_viaggio.dart';
import '../movimento/reg106_velocita_speciali.dart';
import '../sensi/reg107_luce_aree_oscurate.dart';
import '../sensi/reg108_scurovisione.dart';
import '../pericoli/reg113_caduta.dart';
import '../pericoli/reg114_in_fiamme.dart';
import '../pericoli/reg115_soffocamento.dart';
import '../pericoli/reg116_disidratazione.dart';
import '../pericoli/reg117_malnutrizione.dart';
import '../incantesimi/reg118_slot_componenti.dart';
import '../incantesimi/reg119_rituali.dart';
import '../incantesimi/reg120_slot_superiore.dart';
import '../incantesimi/reg121_aree_effetto.dart';
import '../incantesimi/reg123_simultanei_arrotondamento.dart';
import '../personaggio/reg125_pe_avanzamento.dart';
import '../personaggio/reg126_livelli_superiori.dart';
import '../personaggio/reg127_multiclasse.dart';
import '../personaggio/reg130_maestria.dart';
import '../mondo/reg134_veleni.dart';
import '../mondo/reg136_effetti_ambientali.dart';
import '../combattimento/reg137_interagire_oggetti.dart';
import '../combattimento/reg138_non_visti.dart';
import '../incantesimi/reg140_identificare_incantesimo.dart';
import '../equipaggiamento/reg141_creare_oggetti.dart';
import '../equipaggiamento/reg142_pergamene.dart';
import '../equipaggiamento/reg143_spese.dart';
import '../equipaggiamento/reg144_cavalcature_veicoli.dart';
import '../caratteristiche/reg145_serie_per_classe.dart';
import '../equipaggiamento/reg146_competenza_armi.dart';
import '../classi/reg147_prerequisiti_opzioni.dart';
import '../classi/reg148_arti_marziali.dart';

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
  reg072Info,
  reg076Info,
  reg077Info,
  reg083Info,
  reg085Info,
  reg086Info,
  reg087Info,
  reg088Info,
  reg090Info,
  reg091Info,
  reg092Info,
  reg093Info,
  reg094Info,
  reg095Info,
  reg096Info,
  reg097Info,
  reg098Info,
  reg099Info,
  reg100Info,
  reg101Info,
  reg103Info,
  reg105Info,
  reg106Info,
  reg107Info,
  reg108Info,
  reg113Info,
  reg114Info,
  reg115Info,
  reg116Info,
  reg117Info,
  reg118Info,
  reg119Info,
  reg120Info,
  reg121Info,
  reg123Info,
  reg125Info,
  reg126Info,
  reg127Info,
  reg130Info,
  reg134Info,
  reg136Info,
  reg137Info,
  reg138Info,
  reg140Info,
  reg141Info,
  reg142Info,
  reg143Info,
  reg144Info,
  reg145Info,
  reg146Info,
  reg147Info,
  reg148Info,
];
