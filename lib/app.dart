import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/navigation/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BetaCribApp extends ConsumerWidget {
  const BetaCribApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'BetaCrib',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system, // Dynamically toggle theme
      theme: BentoTheme.lightTheme,
      darkTheme: BentoTheme.darkTheme,
      routerConfig: goRouter,
    );
  }
}
