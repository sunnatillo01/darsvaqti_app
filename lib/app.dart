import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_router.dart';
import 'core/di/injection.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/lessons/presentation/cubit/lessons_cubit.dart';
import 'features/lessons/presentation/pages/lesson_form_page.dart';

class DarsVaqtiApp extends StatefulWidget {
  const DarsVaqtiApp({super.key});

  @override
  State<DarsVaqtiApp> createState() => _DarsVaqtiAppState();
}

class _DarsVaqtiAppState extends State<DarsVaqtiApp> with WidgetsBindingObserver {
  /// Fonda shundan uzoq tursa, qaytganda yana parol so'raladi.
  static const _autoLockAfter = Duration(minutes: 2);

  final _navKey = GlobalKey<NavigatorState>();
  late final LessonsCubit _lessons = sl<LessonsCubit>();
  late final AuthCubit _auth = sl<AuthCubit>();
  StreamSubscription<String>? _tapSub;
  Future<void>? _started; // darslar faqat birinchi ochilishda yuklanadi
  String? _pendingPayload; // qulf ochilguncha kutib turgan bildirishnoma
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final notifications = sl<NotificationService>();
    _tapSub = notifications.onTap.listen(_onNotificationTap);
    notifications.getLaunchPayload().then((p) {
      if (p != null) _onNotificationTap(p); // ilova yopiq paytda bosilgan
    });
  }

  void _onNotificationTap(String payload) {
    _pendingPayload = payload;
    _openPending();
  }

  Future<void> _openPending() async {
    if (_auth.state.status != AuthStatus.unlocked || _pendingPayload == null) return;
    await _started;
    final id = int.tryParse(_pendingPayload ?? '');
    _pendingPayload = null;
    final lesson = id == null ? null : _lessons.byId(id);
    if (lesson != null) {
      _navKey.currentState
          ?.push(MaterialPageRoute(builder: (_) => LessonFormPage(lesson: lesson)));
    }
  }

  void _onAuthChanged(BuildContext context, AuthState state) {
    _navKey.currentState
        ?.pushAndRemoveUntil(AppRouter.fade(AppRouter.pageFor(state.status)), (_) => false);
    if (state.status == AuthStatus.unlocked) {
      _started ??= _lessons.start();
      _openPending();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final at = _pausedAt;
      _pausedAt = null;
      if (at != null && DateTime.now().difference(at) > _autoLockAfter) _auth.lock();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tapSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _auth),
        BlocProvider.value(value: _lessons),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (p, c) => p.status != c.status,
        listener: _onAuthChanged,
        child: MaterialApp(
          navigatorKey: _navKey,
          title: 'DarsVaqti',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const SplashPage(),
        ),
      ),
    );
  }
}
