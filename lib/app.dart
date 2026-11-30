import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/main_shell.dart';
import 'widgets/app_scroll_behavior.dart';

class DukaApp extends StatelessWidget {
  const DukaApp({super.key, required this.providers});

  /// Providers created by `AppProviders.create` in `main()` (or by tests).
  final List<SingleChildWidget> providers;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: providers,
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          title: 'Duka',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          builder: (context, child) => ScrollConfiguration(
            behavior: const AppScrollBehavior(),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const MainShell(),
        ),
      ),
    );
  }
}
