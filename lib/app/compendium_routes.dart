// Pagine del compendio dentro la cornice con la navigazione (Q11-3, 08/12/2026):
// /compendium = la Biblioteca (22/12/2026: serve agli ospiti, che non hanno la Home);
// /compendium/<categoria> = elenco di una categoria (spells, conditions…).
// Un nome di categoria sconosciuto (indirizzo sbagliato sul sito) apre gli incantesimi.
// /search = ricerca ovunque (28/12/2026, dalla Mappa: solo dopo l'accesso).
import 'package:go_router/go_router.dart';
import '../compendium/domain/compendium_category.dart';
import '../compendium/presentation/browse/category_page.dart';
import '../compendium/presentation/browse/compendium_home_page.dart';
import '../features/search/presentation/global_search_page.dart';
import 'app_routes.dart';

final List<RouteBase> compendiumRoutes = [
  GoRoute(path: AppRoutes.search, builder: (context, state) => const GlobalSearchPage()),
  GoRoute(path: AppRoutes.compendium, builder: (context, state) => const CompendiumHomePage()),
  GoRoute(
    path: '${AppRoutes.compendium}/:category',
    builder: (context, state) => CategoryPage(
      category:
          CompendiumCategory.values.where((c) => c.name == state.pathParameters['category']).firstOrNull ??
          CompendiumCategory.spells,
    ),
  ),
];
