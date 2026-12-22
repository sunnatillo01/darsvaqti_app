// Play Market skrinshotlarini yasaydi (1080x1920, 9:16):
//   flutter test tool/store_screenshots_test.dart
// Natija: build/store_screenshots/*.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:darsvaqti_app/core/theme/app_theme.dart';
import 'package:darsvaqti_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:darsvaqti_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:darsvaqti_app/features/auth/presentation/pages/lock_page.dart';
import 'package:darsvaqti_app/features/lessons/domain/entities/lesson.dart';
import 'package:darsvaqti_app/features/lessons/domain/repositories/lesson_repository.dart';
import 'package:darsvaqti_app/features/lessons/domain/services/lesson_reminder_scheduler.dart';
import 'package:darsvaqti_app/features/lessons/domain/usecases/lesson_usecases.dart';
import 'package:darsvaqti_app/features/lessons/presentation/cubit/lessons_cubit.dart';
import 'package:darsvaqti_app/features/lessons/presentation/pages/main_shell.dart';

class _Repo implements LessonRepository {
  _Repo(this.items);
  final List<Lesson> items;
  @override
  Future<List<Lesson>> getAll() async => List.of(items)..sort(Lesson.compareBySchedule);
  @override
  Future<void> save(Lesson lesson) async {}
  @override
  Future<void> delete(int id) async {}
  @override
  Future<void> clear() async {}
}

class _Scheduler implements LessonReminderScheduler {
  @override
  Future<bool> requestPermission({bool userInitiated = false}) async => true;
  @override
  Future<void> schedule(Lesson lesson) async {}
  @override
  Future<void> cancel(int lessonId) async {}
  @override
  Future<void> rescheduleAll(List<Lesson> lessons) async {}
  @override
  Future<void> showTest() async {}
}

class _Auth implements AuthRepository {
  @override
  String? get name => 'Dilnoza';
  @override
  Future<void> register({required String name, required String password}) async {}
  @override
  bool verify(String password) => true;
  @override
  Future<void> reset() async {}
}

/// Namunaviy hafta: bugungi kun va keyingi kunlarda darslar.
List<Lesson> _sampleLessons() {
  final today = DateTime.now().weekday;
  int day(int offset) => (today - 1 + offset) % 7 + 1;
  var id = 0;
  Lesson l(String subject, String cls, int d, int h, int m, String room, {int remind = 15}) =>
      Lesson(
        id: ++id,
        subject: subject,
        className: cls,
        weekday: day(d),
        hour: h,
        minute: m,
        room: room,
        remindBefore: remind,
      );
  return [
    l('Matematika', '9-A sinf', 0, 8, 30, '204-xona'),
    l('Algebra', '10-B sinf', 0, 10, 0, '204-xona', remind: 10),
    l('Geometriya', '8-V sinf', 0, 13, 30, '112-xona'),
    l('Informatika', '11-A sinf', 0, 15, 0, 'Kompyuter xonasi', remind: 30),
    l('Fizika', '9-B sinf', 0, 16, 30, '301-xona'),
    l('Matematika', '7-A sinf', 1, 9, 0, '204-xona'),
    l('Algebra', '9-A sinf', 1, 11, 15, '204-xona'),
    l('Geometriya', '10-B sinf', 2, 8, 30, '112-xona'),
    l('Informatika', '8-V sinf', 3, 14, 0, 'Kompyuter xonasi'),
    l('Matematika', '11-A sinf', 4, 10, 0, '204-xona'),
  ];
}

Future<void> _loadFont(String family, String path) async {
  final bytes = await File(path).readAsBytes();
  await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

void main() {
  const size = Size(1080, 1920); // Play: 9:16
  const dpr = 3.0;
  final outDir = Directory('build/store_screenshots')..createSync(recursive: true);
  final boundaryKey = GlobalKey();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
    debugDisableShadows = false; // haqiqiy soyalar (test rejimida qora chiziq bo'ladi)
    final sdk = Platform.environment['FLUTTER_ROOT'] ?? r'C:\src\flutter';
    final fonts = '$sdk/bin/cache/artifacts/material_fonts';
    await _loadFont('MaterialIcons', '$fonts/MaterialIcons-Regular.otf');
    await _loadFont('Roboto', '$fonts/Roboto-Regular.ttf');
  });

  Future<void> capture(WidgetTester tester, String name) async {
    await tester.runAsync(() async {
      await GoogleFonts.pendingFonts();
      // Yangi shriftlar bilan qayta chizilsin.
    });
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() async {
      final boundary =
          boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: dpr);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('${outDir.path}/$name.png').writeAsBytes(png!.buffer.asUint8List());
    });
  }

  Widget frame(Widget child, AuthCubit auth, LessonsCubit lessons) => RepaintBoundary(
        key: boundaryKey,
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: auth),
            BlocProvider.value(value: lessons),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: child,
          ),
        ),
      );

  testWidgets('store screenshots', (tester) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = dpr;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
    addTearDown(tester.view.reset);

    final repo = _Repo(_sampleLessons());
    final scheduler = _Scheduler();
    final lessons = LessonsCubit(
      getLessons: GetLessons(repo),
      saveLesson: SaveLesson(repo, scheduler),
      deleteLesson: DeleteLesson(repo, scheduler),
      deleteAll: DeleteAllLessons(repo, scheduler),
      rescheduleAll: RescheduleAllLessons(repo, scheduler),
      requestPermission: RequestNotificationPermission(scheduler),
      showTest: ShowTestNotification(scheduler),
      getNextLesson: GetNextLesson(),
    );
    final auth = AuthCubit(_Auth());
    await lessons.start();

    await tester.pumpWidget(frame(const MainShell(), auth, lessons));
    await capture(tester, '1_bosh_sahifa');

    await tester.tap(find.text('Jadval'));
    await capture(tester, '2_jadval');

    await tester.tap(find.text('Eslatma'));
    await capture(tester, '3_eslatmalar');

    await tester.pumpWidget(frame(const LockPage(), auth, lessons));
    await capture(tester, '4_qulf');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
    debugDisableShadows = true;
  });
}
