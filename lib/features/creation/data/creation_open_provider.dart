// CREAZIONE — "Nuovo personaggio" apre la creazione guidata per tutti? L'interruttore è UNO solo:
// FeatureFlags.guidedCreationForAll. Qui passa da un provider perché le prove possano accenderlo.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/feature_flags.dart';

final guidedCreationProvider = Provider<bool>((ref) => FeatureFlags.guidedCreationForAll);
