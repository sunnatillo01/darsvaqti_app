import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';

enum AuthStatus { needsRegistration, locked, unlocked }

class AuthState extends Equatable {
  const AuthState({required this.status, this.name = ''});

  final AuthStatus status;
  final String name;

  @override
  List<Object?> get props => [status, name];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo)
      : super(_repo.name == null
            ? const AuthState(status: AuthStatus.needsRegistration)
            : AuthState(status: AuthStatus.locked, name: _repo.name!));

  final AuthRepository _repo;

  Future<void> register(String name, String password) async {
    await _repo.register(name: name, password: password);
    emit(AuthState(status: AuthStatus.unlocked, name: name));
  }

  /// Parol to'g'ri bo'lsa ochadi va `true` qaytaradi.
  bool unlock(String password) {
    if (!_repo.verify(password)) return false;
    emit(AuthState(status: AuthStatus.unlocked, name: state.name));
    return true;
  }

  void lock() {
    if (state.status == AuthStatus.unlocked) {
      emit(AuthState(status: AuthStatus.locked, name: state.name));
    }
  }

  Future<void> reset() async {
    await _repo.reset();
    emit(const AuthState(status: AuthStatus.needsRegistration));
  }
}
