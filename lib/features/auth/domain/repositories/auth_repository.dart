abstract class AuthRepository {
  /// Saqlangan ism; `null` bo'lsa — hali ro'yxatdan o'tilmagan.
  String? get name;

  Future<void> register({required String name, required String password});

  /// Parol to'g'rimi?
  bool verify(String password);

  /// Ism va parolni o'chiradi (darslar saqlanib qoladi).
  Future<void> reset();
}
