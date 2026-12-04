// Scheda "Esporta i miei dati" (Dati e privacy, 03/12/2026): prepara il file JSON
// (data_export.dart) e lo salva (core/files/save_text_file.dart):
// sito → scaricato dal browser; computer → cartella Download; telefono → copiato
// negli appunti (finché non c'è il salvataggio su telefono: niente plugin nuovi).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/files/save_text_file.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/utils/app_info.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../../data/data_export.dart';

class DataExportCard extends StatefulWidget {
  const DataExportCard({super.key});

  @override
  State<DataExportCard> createState() => _DataExportCardState();
}

class _DataExportCardState extends State<DataExportCard> {
  bool _busy = false;

  Future<void> _export() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    String message;
    var ok = true;
    try {
      final json = await collectDataExport(
        auth: FirebaseAuth.instance,
        firestore: FirebaseFirestore.instance,
        appVersion: (await AppInfo.info).version,
      );
      final saved = await saveTextFile(dataExportFileName(DateTime.now()), json);
      if (saved != null) {
        message = l10n.dataExportSaved(saved);
      } else {
        await Clipboard.setData(ClipboardData(text: json));
        message = l10n.dataExportCopied;
      }
    } catch (_) {
      // Senza rete il profilo non si legge: si riprova più tardi.
      message = l10n.dataExportFailed;
      ok = false;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await showAtlasMessage(context, message, title: l10n.dataExport, icon: ok ? Icons.download_done : Icons.error_outline);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtlasSettingsCard(
      iconAsset: AtlasIcons.setExport,
      title: l10n.dataExport,
      subtitle: _busy ? l10n.dataExportBusy : l10n.dataExportSubtitle,
      onTap: _export,
    );
  }
}
