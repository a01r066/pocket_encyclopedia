import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/locale/content_language.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/appearance.dart';
import '../core/web/route_titles.dart';
import '../flavors.dart';
import '../l10n/l10n.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(appearanceProvider.select((a) => a.theme));
    final language = ref.watch(appLanguageProvider);
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: F.title,
      debugShowCheckedModeBanner: F.isDev,
      theme: theme == AppearanceTheme.sepia ? AppTheme.sepia() : AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: theme.mode,
      routerConfig: router,
      builder: (context, child) => RouteTitles(router: router, child: child ?? const SizedBox.shrink()),
      // Null follows the device; Settings → Language can pin one.
      locale: language == null ? null : Locale(language),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateTitle: (context) => context.l10n.appTitle,
    );
  }
}
