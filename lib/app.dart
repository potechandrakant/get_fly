import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/auth/presentation/screens/auth_screen.dart';
import 'features/tasks/presentation/screens/main_shell.dart';

class GetFlyApp extends ConsumerStatefulWidget {
  const GetFlyApp({super.key});

  @override
  ConsumerState<GetFlyApp> createState() => _GetFlyAppState();
}

class _GetFlyAppState extends ConsumerState<GetFlyApp> {
  bool checkingSession = true;

  @override
  void initState() {
    super.initState();
    ref.read(authProvider.notifier).restoreSession().whenComplete(() {
      if (mounted) setState(() => checkingSession = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    return MaterialApp(
      title: 'GetFly Tasks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: checkingSession
          ? const SplashScreen()
          : user == null
              ? const AuthScreen()
              : const MainShell(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(radius: 34, backgroundColor: AppTheme.indigo, child: Icon(Icons.check_rounded, color: Colors.white, size: 38)),
            SizedBox(height: 18),
            Text('GetFly Tasks', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            SizedBox(height: 18),
            CircularProgressIndicator(),
          ]),
        ),
      );
}
