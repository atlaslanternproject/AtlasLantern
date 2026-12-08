// Pagine del compendio dentro la cornice con la navigazione (Q11-3, 08/12/2026):
// /compendium/<categoria> = elenco di una categoria (spells, conditions…).
// Un nome di categoria sconosciuto (indirizzo sbagliato sul sito) apre gli incantesimi.
import 'package:go_router/go_router.dart';
import '../compendium/domain/compendium_category.dart';
import '../compendium/presentation/browse/category_page.dart';
import 'app_routes.dart';

final List<RouteBase> compendiumRoutes = [
  GoRoute(
    path: '${AppRoutes.compendium}/:category',
    builder: (context, state) => CategoryPage(
      category:
          CompendiumCategory.values.where((c) => c.name == state.pathParameters['category']).firstOrNull ??
          CompendiumCategory.spells,
    ),
  ),
];
