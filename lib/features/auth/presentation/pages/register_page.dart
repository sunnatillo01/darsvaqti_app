import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../widgets/auth_widgets.dart';

/// Birinchi kirish: ism va parol. Keyingi safar faqat parol so'raladi.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const _minPassword = 4;

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    // Muvaffaqiyatli bo'lsa, app.dart dagi listener asosiy sahifaga o'tkazadi.
    await context.read<AuthCubit>().register(_name.text.trim(), _password.text);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Xush kelibsiz!',
      subtitle: 'Boshlash uchun ismingizni kiriting\nva ilovaga parol o\'rnating',
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const FieldLabel('Ismingiz'),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              hintText: 'Masalan, Dilnoza',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
            ),
            validator: (v) =>
                (v == null || v.trim().length < 2) ? 'Ismni kiriting (kamida 2 harf)' : null,
          ),
          const FieldLabel('Parol'),
          PasswordField(
            controller: _password,
            hint: 'Kamida $_minPassword ta belgi',
            textInputAction: TextInputAction.next,
            validator: (v) => (v == null || v.length < _minPassword)
                ? 'Parol kamida $_minPassword ta belgidan iborat bo\'lsin'
                : null,
          ),
          const FieldLabel('Parolni tasdiqlang'),
          PasswordField(
            controller: _confirm,
            hint: 'Parolni qayta kiriting',
            onSubmitted: (_) => _submit(),
            validator: (v) => v != _password.text ? 'Parollar mos kelmadi' : null,
          ),
          const SizedBox(height: 24),
          BusyButton(label: 'Boshlash', busy: _busy, onPressed: _submit),
        ]),
      ),
    );
  }
}
