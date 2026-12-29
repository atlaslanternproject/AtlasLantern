// Pagine dei personaggi dentro la cornice con la navigazione (F5.3, 22/12/2026):
// /characters/<id> = scheda di un personaggio. L'elenco è la scheda "Taverna" della Home.
// /create = i quattro modi di creare, /create/guided = "Ti guido io" (29/12/2026).
import 'package:go_router/go_router.dart';
import '../features/characters/presentation/character_sheet_page.dart';
import '../features/creation/presentation/creation_method_page.dart';
import '../features/creation/presentation/creation_page.dart';
import 'app_routes.dart';

final List<RouteBase> characterRoutes = [
  GoRoute(path: AppRoutes.creation, builder: (context, state) => const CreationMethodPage()),
  GoRoute(path: AppRoutes.creationGuided, builder: (context, state) => const CreationPage()),
  GoRoute(
    path: '${AppRoutes.characters}/:id',
    builder: (context, state) => CharacterSheetPage(characterId: state.pathParameters['id'] ?? ''),
  ),
];
