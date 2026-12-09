import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'env.dart';
import 'router.dart';
import 'theme.dart';

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        title: 'Pocket Encyclopedia Admin${AdminEnv.current == AdminEnv.prod ? '' : ' (${AdminEnv.current.badge})'}',
        debugShowCheckedModeBanner: false,
        routerConfig: ref.watch(routerProvider),
        theme: buildAdminTheme(),
      );
}
