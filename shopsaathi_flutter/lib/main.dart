// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client.dart';
import 'core/theme/app_theme.dart';
import 'screens/app_shell.dart';
import 'screens/sign_in_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(
    const ProviderScope(
      child: ShopSaathiApp(),
    ),
  );
}

class ShopSaathiApp extends StatelessWidget {
  const ShopSaathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopSaathi',
      debugShowCheckedModeBanner: false,
      theme: ShopTheme.light(),
      themeMode: ThemeMode.light,
      home: const SignInScreen(
        child: AppShell(),
      ),
    );
  }
}
