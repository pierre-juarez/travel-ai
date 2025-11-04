import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:shared_preferences/shared_preferences.dart';

class AuthDatasourceFirebase {
  AuthDatasourceFirebase({firebase_auth.FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance;

  final firebase_auth.FirebaseAuth _firebaseAuth;

  /// Sign In con Email y Password
  Future<String?> signIn(String email, String password) async {
    try {
      final firebase_auth.UserCredential credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final String? userId = credential.user?.uid;

      if (userId != null) {
        // Guardar userId en SharedPreferences para persistencia
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', userId);
      }

      return userId;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Error al iniciar sesión: $e');
    }
  }

  /// Sign Up con Email, Password y Nombre
  Future<String?> signUp(String email, String password, String name) async {
    try {
      final firebase_auth.UserCredential credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebase_auth.User? user = credential.user;

      if (user != null) {
        // Actualizar el displayName del usuario
        await user.updateDisplayName(name);
        await user.reload();

        // Guardar userId en SharedPreferences
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', user.uid);

        return user.uid;
      }

      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Error al crear cuenta: $e');
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();

      // Limpiar SharedPreferences
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('userId');
    } catch (e) {
      throw Exception('Error al cerrar sesión: $e');
    }
  }

  /// Obtener el ID del usuario actual
  Future<String?> getCurrentUserId() async {
    try {
      final firebase_auth.User? user = _firebaseAuth.currentUser;

      if (user != null) {
        // Actualizar SharedPreferences si está en memoria
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', user.uid);
        return user.uid;
      }

      // Si no hay usuario en Firebase, intentar obtener de SharedPreferences
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getString('userId');
    } catch (e) {
      return null;
    }
  }

  /// Obtener el email del usuario actual
  Future<String?> getCurrentUserEmail() async {
    try {
      return _firebaseAuth.currentUser?.email;
    } catch (e) {
      return null;
    }
  }

  /// Obtener el nombre del usuario actual
  Future<String?> getCurrentUserName() async {
    try {
      return _firebaseAuth.currentUser?.displayName;
    } catch (e) {
      return null;
    }
  }

  /// Verificar si el usuario está autenticado
  bool isAuthenticated() => _firebaseAuth.currentUser != null;

  /// Stream de cambios en el estado de autenticación
  Stream<String?> authStateChanges() => _firebaseAuth.authStateChanges().map((firebase_auth.User? user) => user?.uid);

  /// Resetear contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Error al enviar email de recuperación: $e');
    }
  }

  /// Reautenticar usuario (necesario para operaciones sensibles)
  Future<void> reauthenticate(String password) async {
    try {
      final firebase_auth.User? user = _firebaseAuth.currentUser;
      if (user == null || user.email == null) {
        throw Exception('No hay usuario autenticado');
      }

      final firebase_auth.AuthCredential credential = firebase_auth.EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Actualizar email
  Future<void> updateEmail(String newEmail, String password) async {
    try {
      await reauthenticate(password);
      await _firebaseAuth.currentUser?.verifyBeforeUpdateEmail(newEmail);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Actualizar contraseña
  Future<void> updatePassword(String currentPassword, String newPassword) async {
    try {
      await reauthenticate(currentPassword);
      await _firebaseAuth.currentUser?.updatePassword(newPassword);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Eliminar cuenta
  Future<void> deleteAccount(String password) async {
    try {
      await reauthenticate(password);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('userId');

      await _firebaseAuth.currentUser?.delete();
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// Manejador de excepciones de Firebase Auth
  Exception _handleAuthException(firebase_auth.FirebaseAuthException e) {
    String message;

    switch (e.code) {
      case 'user-not-found':
        message = 'No existe una cuenta con este correo electrónico';
        break;
      case 'wrong-password':
        message = 'Contraseña incorrecta';
        break;
      case 'email-already-in-use':
        message = 'Ya existe una cuenta con este correo electrónico';
        break;
      case 'weak-password':
        message = 'La contraseña debe tener al menos 6 caracteres';
        break;
      case 'invalid-email':
        message = 'Correo electrónico inválido';
        break;
      case 'user-disabled':
        message = 'Esta cuenta ha sido deshabilitada';
        break;
      case 'too-many-requests':
        message = 'Demasiados intentos. Intenta más tarde';
        break;
      case 'operation-not-allowed':
        message = 'Operación no permitida';
        break;
      case 'network-request-failed':
        message = 'Error de conexión. Verifica tu internet';
        break;
      case 'invalid-credential':
        message = 'Credenciales inválidas';
        break;
      case 'requires-recent-login':
        message = 'Esta operación requiere que inicies sesión nuevamente';
        break;
      default:
        message = 'Error de autenticación: ${e.message ?? e.code}';
    }

    return Exception(message);
  }
}
