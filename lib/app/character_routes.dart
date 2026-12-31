// Pagine dei personaggi dentro la cornice con la navigazione (F5.3, 22/12/2026):
// /characters/<id> = scheda di un personaggio. L'elenco è la scheda "Taverna" della Home.
// /characters/<id>/level-up = "Sali di livello" (30/12/2026); /pdf = scheda in PDF (31/12/2026).
// /create = i quattro modi di creare, /create/guided = "Ti guido io" (29/12/2026);
// /create/quick, /create/random, /create/ready = le altre tre strade (30/12/2026).
import 'package:go_router/go_router.dart';
import '../features/characters/presentation/character_sheet_page.dart';
import '../features/characters/presentation/level_up/level_up_page.dart';
import '../features/characters/presentation/sheet/pdf/sheet_pdf_page.dart';
import '../features/characters/presentation/sheet/state/rest_page.dart';
import '../features/creation/presentation/creation_method_page.dart';
import '../features/creation/presentation/creation_page.dart';
import '../features/creation/presentation/ways/quick_sheet_page.dart';
import '../features/creation/presentation/ways/random_character_page.dart';
import '../features/creation/presentation/ways/ready_character_page.dart';
import '../features/creation/presentation/ways/ready_list_page.dart';
import 'app_routes.dart';

final List<RouteBase> characterRoutes = [
  GoRoute(path: AppRoutes.creation, builder: (context, state) => const CreationMethodPage()),
  GoRoute(path: AppRoutes.creationGuided, builder: (context, state) => const CreationPage()),
  GoRoute(path: AppRoutes.creationQuick, builder: (context, state) => const QuickSheetPage()),
  GoRoute(path: AppRoutes.creationRandom, builder: (context, state) => const RandomCharacterPage()),
  GoRoute(path: AppRoutes.creationReady, builder: (context, state) => const ReadyListPage()),
  GoRoute(path: '${AppRoutes.creationReady}/:id', builder: (context, state) => ReadyCharacterPage(classId: state.pathParameters['id'] ?? '')),
  GoRoute(
    path: '${AppRoutes.characters}/:id',
    builder: (context, state) => CharacterSheetPage(characterId: state.pathParameters['id'] ?? ''),
    routes: [
      GoRoute(path: 'level-up', builder: (context, state) => LevelUpPage(characterId: state.pathParameters['id'] ?? '')),
      GoRoute(path: 'pdf', builder: (context, state) => SheetPdfPage(characterId: state.pathParameters['id'] ?? '')),
      GoRoute(path: 'rest', builder: (context, state) => RestPage(characterId: state.pathParameters['id'] ?? '', long: state.uri.queryParameters['kind'] == 'long')),
    ],
  ),
];
