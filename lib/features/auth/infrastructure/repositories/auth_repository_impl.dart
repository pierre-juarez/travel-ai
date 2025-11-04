import 'package:travel_ai/features/auth/domain/repositories/auth_repository.dart';
import 'package:travel_ai/features/auth/infrastructure/datasources/auth_datasource_firebase.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this.datasource);
  final AuthDatasourceFirebase datasource;

  @override
  Future<String?> signIn(String email, String password) => datasource.signIn(email, password);

  @override
  Future<String?> signUp(String email, String password, String name) => datasource.signUp(email, password, name);

  @override
  Future<void> signOut() => datasource.signOut();

  @override
  Future<String?> getCurrentUserId() => datasource.getCurrentUserId();

  @override
  Future<void> resetPassword(String email) => datasource.resetPassword(email);
}
