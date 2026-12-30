// COMPENDIO — dati di CAVALCATURE e NAVI come righe "etichetta: valore" (29/12/2026, SRD 5.2.1
// pp. 100–101): capacità di trasporto (kg o lb), velocità (km/h o mph), equipaggio, passeggeri,
// carico in tonnellate, CA, PF, soglia di danno. Usato da item_facts.dart. Misure da AtlasFormats.
import '../../features/settings/provider/regional_provider.dart';
import '../../l10n/app_localizations.dart';

List<(String, String)> vehicleFacts(AppLocalizations l10n, Map<String, Object?> d, AtlasFormats f) {
  num? n(String k) => d[k] is num ? d[k]! as num : null;
  return [
    if (n('carryLb') case final c?) (l10n.compItemCarry, f.weight(c.toDouble())),
    if (n('speedMph') case final s?) (l10n.compShipSpeed, f.travelSpeed(s.toDouble())),
    if (n('crew') case final c?) (l10n.compShipCrew, '$c'),
    if (d['category'] == 'ship') (l10n.compShipPassengers, n('passengers') == null ? '—' : '${n('passengers')}'),
    if (d['category'] == 'ship') (l10n.compShipCargo, n('cargoTons') == null ? '—' : f.number(n('cargoTons')!.toDouble())),
    if (n('ac') case final a?) (l10n.compShipAc, '$a'),
    if (n('hp') case final h?) (l10n.compShipHp, '$h'),
    if (d['category'] == 'ship') (l10n.compShipThreshold, n('damageThreshold') == null ? '—' : '${n('damageThreshold')}'),
  ];
}
