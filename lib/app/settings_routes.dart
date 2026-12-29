// Rotte delle sottopagine delle impostazioni (menu a card come AmaterasuTrip).
// Le usa router.dart; il controllo di accesso resta quello unico di access_rules.dart.
// Per aggiungere una sottopagina: percorso in app_routes.dart + una riga qui.
import 'package:go_router/go_router.dart';
import '../compendium/presentation/group/group_list_page.dart';
import '../compendium/presentation/review/compendium_review_page.dart';
import '../compendium/presentation/review/review_entry_page.dart';
import '../features/achievements/presentation/achievements_page.dart';
import '../features/settings/presentation/pages/accessibility_settings_page.dart';
import '../features/settings/presentation/pages/account_settings_page.dart';
import '../features/settings/presentation/pages/appearance_settings_page.dart';
import '../features/settings/presentation/pages/data_privacy_settings_page.dart';
import '../features/settings/presentation/pages/dev_contrast_page.dart';
import '../features/settings/presentation/pages/dev_mascot_page.dart';
import '../features/settings/presentation/pages/developer_page.dart';
import '../compendium/presentation/review/missing_page.dart';
import '../features/settings/presentation/pages/faq_page.dart';
import '../features/settings/presentation/pages/gameplay_settings_page.dart';
import '../features/settings/presentation/pages/information_settings_page.dart';
import '../features/settings/presentation/pages/language_settings_page.dart';
import '../features/settings/presentation/pages/legal_text_page.dart';
import '../features/settings/presentation/pages/news_settings_page.dart';
import '../features/settings/presentation/pages/feedback_settings_page.dart';
import '../features/settings/presentation/pages/notification_settings_page.dart';
import '../features/settings/presentation/pages/permissions_settings_page.dart';
import '../features/settings/presentation/pages/privacy_policy_page.dart';
import '../features/settings/presentation/pages/profile_settings_page.dart';
import 'app_routes.dart';

final List<GoRoute> settingsRoutes = [
  GoRoute(
    path: AppRoutes.accountSettings,
    builder: (context, state) => const AccountSettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.profileSettings,
    builder: (context, state) => const ProfileSettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.achievements,
    builder: (context, state) => const AchievementsPage(),
  ),
  GoRoute(
    path: AppRoutes.languageSettings,
    builder: (context, state) => const LanguageSettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.appearanceSettings,
    builder: (context, state) => const AppearanceSettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.accessibilitySettings,
    builder: (context, state) => const AccessibilitySettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.gameplaySettings,
    builder: (context, state) => const GameplaySettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.notificationSettings,
    builder: (context, state) => const NotificationSettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.vibrationSettings,
    builder: (context, state) => const FeedbackSettingsPage(sound: false),
  ),
  GoRoute(
    path: AppRoutes.soundSettings,
    builder: (context, state) => const FeedbackSettingsPage(sound: true),
  ),
  GoRoute(
    path: AppRoutes.dataPrivacySettings,
    builder: (context, state) => const DataPrivacySettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.informationSettings,
    builder: (context, state) => const InformationSettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.newsSettings,
    builder: (context, state) => const NewsSettingsPage(),
  ),
  GoRoute(
    path: AppRoutes.privacyPolicy,
    builder: (context, state) => const PrivacyPolicyPage(),
  ),
  GoRoute(
    path: AppRoutes.developer,
    builder: (context, state) => const DeveloperPage(),
  ),
  GoRoute(
    path: AppRoutes.devContrast,
    builder: (context, state) => const DevContrastPage(),
  ),
  GoRoute(
    path: AppRoutes.devMascot,
    builder: (context, state) => const DevMascotPage(),
  ),
  GoRoute(
    path: AppRoutes.devMissing,
    builder: (context, state) => const MissingPage(),
  ),
  GoRoute(
    path: AppRoutes.groupList,
    builder: (context, state) => const GroupListPage(),
  ),
  GoRoute(
    path: AppRoutes.compendiumReview,
    builder: (context, state) => const CompendiumReviewPage(),
  ),
  GoRoute(
    path: '${AppRoutes.compendiumReview}/:id',
    builder: (context, state) => ReviewEntryPage(id: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.faq,
    builder: (context, state) => const FaqPage(),
  ),
  GoRoute(
    path: AppRoutes.terms,
    builder: (context, state) => const TermsPage(),
  ),
  GoRoute(
    path: AppRoutes.permissionsSettings,
    builder: (context, state) => const PermissionsSettingsPage(),
  ),
];
