import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../cubit/auth_cubit.dart';

/// Native splash bilan bir xil rangdan boshlanadi, shuning uchun o'tish sezilmaydi.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  static const _minDuration = Duration(milliseconds: 1600);

  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
    ..forward();
  late final _logoScale = CurvedAnimation(parent: _c, curve: const Interval(0, .7, curve: Curves.easeOutBack));
  late final _logoFade = CurvedAnimation(parent: _c, curve: const Interval(0, .4, curve: Curves.easeOut));
  late final _text = CurvedAnimation(parent: _c, curve: const Interval(.35, 1, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(_minDuration, _go);
  }

  void _go() {
    if (!mounted) return;
    final status = context.read<AuthCubit>().state.status;
    Navigator.of(context).pushReplacement(AppRouter.fade(AppRouter.pageFor(status)));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gradientTop,
      body: BrandBackground(
        child: Stack(children: [
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: Tween(begin: .6, end: 1.0).animate(_logoScale),
                  child: const AppLogo(size: 104),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _text,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, .4), end: Offset.zero).animate(_text),
                  child: const Column(children: [
                    Text('DarsVaqti',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .5)),
                    SizedBox(height: 6),
                    Text('Dars jadvali va eslatmalar',
                        style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 13)),
                  ]),
                ),
              ),
            ]),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 32,
            child: FadeTransition(
              opacity: _text,
              child: const Center(
                child: SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: Color(0x99FFFFFF)),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
