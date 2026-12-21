import 'package:flutter/material.dart';

import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/lock_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/lessons/presentation/pages/main_shell.dart';

class AppRouter {
  /// Auth holatiga mos ildiz sahifa.
  static Widget pageFor(AuthStatus status) => switch (status) {
        AuthStatus.needsRegistration => const RegisterPage(),
        AuthStatus.locked => const LockPage(),
        AuthStatus.unlocked => const MainShell(),
      };

  /// Ildiz sahifalar almashganda yumshoq fade.
  static Route<T> fade<T>(Widget page) => PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      );
}
