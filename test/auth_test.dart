import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:darsvaqti_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:darsvaqti_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:darsvaqti_app/features/auth/presentation/pages/lock_page.dart';

void main() {
  late Directory dir;
  late Box<dynamic> box;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('darsvaqti_auth');
    Hive.init(dir.path);
    box = await Hive.openBox<dynamic>(AuthRepositoryImpl.boxName);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  group('AuthRepositoryImpl', () {
    test('parol ochiq holda saqlanmaydi va tekshiriladi', () async {
      final repo = AuthRepositoryImpl(box);
      expect(repo.name, isNull);
      await repo.register(name: 'Dilnoza', password: '1234');

      expect(repo.name, 'Dilnoza');
      expect(box.values, isNot(contains('1234')));
      expect(repo.verify('1234'), isTrue);
      expect(repo.verify('12345'), isFalse);
    });

    test('qayta ochilganda ham saqlanib qoladi', () async {
      await AuthRepositoryImpl(box).register(name: 'Ali', password: 'qwerty');
      await box.close();
      final reopened = AuthRepositoryImpl(await Hive.openBox<dynamic>(AuthRepositoryImpl.boxName));
      expect(reopened.name, 'Ali');
      expect(reopened.verify('qwerty'), isTrue);
    });

    test('reset hammasini o\'chiradi', () async {
      final repo = AuthRepositoryImpl(box);
      await repo.register(name: 'Ali', password: 'qwerty');
      await repo.reset();
      expect(repo.name, isNull);
      expect(repo.verify('qwerty'), isFalse);
    });
  });

  group('AuthCubit', () {
    test('birinchi kirish → ro\'yxatdan o\'tish, keyingisi → qulf', () async {
      final first = AuthCubit(AuthRepositoryImpl(box));
      expect(first.state.status, AuthStatus.needsRegistration);
      await first.register('Dilnoza', '1234');
      expect(first.state, const AuthState(status: AuthStatus.unlocked, name: 'Dilnoza'));

      final next = AuthCubit(AuthRepositoryImpl(box)); // ilova qayta ochildi
      expect(next.state, const AuthState(status: AuthStatus.locked, name: 'Dilnoza'));
      expect(next.unlock('0000'), isFalse);
      expect(next.state.status, AuthStatus.locked);
      expect(next.unlock('1234'), isTrue);
      expect(next.state.status, AuthStatus.unlocked);

      next.lock();
      expect(next.state.status, AuthStatus.locked);
      await first.close();
      await next.close();
    });
  });

  testWidgets('LockPage: noto\'g\'ri parolda xato, to\'g\'risida ochiladi', (tester) async {
    final repo = AuthRepositoryImpl(box);
    await tester.runAsync(() => repo.register(name: 'Dilnoza', password: '1234'));
    final cubit = AuthCubit(repo);

    await tester.pumpWidget(MaterialApp(
      home: BlocProvider.value(value: cubit, child: const LockPage()),
    ));
    expect(find.text('Salom, Dilnoza!'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '9999');
    await tester.tap(find.text('Kirish'));
    await tester.pumpAndSettle();
    expect(find.text('Parol noto\'g\'ri'), findsOneWidget);
    expect(cubit.state.status, AuthStatus.locked);

    await tester.enterText(find.byType(TextFormField), '1234');
    await tester.tap(find.text('Kirish'));
    await tester.pump();
    expect(cubit.state.status, AuthStatus.unlocked);
    await cubit.close();
  });
}
