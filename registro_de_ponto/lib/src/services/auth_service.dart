import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 🔹 Login com e-mail e senha
  Future<User?> login(String email, String senha) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha.trim(),
      );
      return cred.user;
    } on FirebaseAuthException catch (e) {
      print('Erro no login: ${e.code} - ${e.message}');
      return null;
    }
  }

  /// 🔹 Registro de novo usuário
  Future<User?> register(String email, String senha) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha.trim(),
      );
      return cred.user;
    } on FirebaseAuthException catch (e) {
      print('Erro no registro: ${e.code} - ${e.message}');
      return null;
    }
  }

  /// 🔹 Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// 🔹 Usuário atualmente logado
  User? get currentUser => _auth.currentUser;
}
