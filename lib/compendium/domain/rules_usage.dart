// COMPENDIO — regole che nessuna schermata usa ancora (29/12/2026, Parte 9): il file lo scrive
// tool/rules_usage.dart leggendo il codice; qui solo dove sta e come si legge (Dart puro).
// Lo mostra la pagina "Cosa manca". Le regole non si collegano ora: si fa con la scheda.
import 'dart:convert';

const String rulesUsageAsset = 'assets/compendium/checks/rules_usage.json';

/// Codice REG → usata da almeno una schermata.
Map<String, bool> parseRulesUsage(String json) => {
      for (final MapEntry(:key, :value) in (((jsonDecode(json) as Map)['rules'] as Map?) ?? const {}).entries)
        '$key': (value as Map)['used'] == true,
    };
