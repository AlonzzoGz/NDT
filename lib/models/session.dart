// Maneja el usuario logueado en memoria durante la sesión
class Session {
  static Session? _instance;
  static Session get instance => _instance ??= Session._();
  Session._();

  int? userId;
  String? userName;
  String? userEmail;

  bool get isLoggedIn => userId != null;

  void login({required int id, required String name, required String email}) {
    userId = id;
    userName = name;
    userEmail = email;
  }

  void logout() {
    userId = null;
    userName = null;
    userEmail = null;
  }
}
