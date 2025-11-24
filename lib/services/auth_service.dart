import 'package:pocketbase/pocketbase.dart';

class AuthService {
  final PocketBase pb;

  AuthService(this.pb);

  Future<RecordAuth> login(String email, String password) async {
    return await pb.collection('users').authWithPassword(email, password);
  }

  Future<RecordModel> register(Map<String, dynamic> data) async {
    return await pb.collection('users').create(body: data);
  }

  Future<void> logout() async {
    pb.authStore.clear(); // <-- Cierra la sesión REAL
  }

  bool get isLogged => pb.authStore.isValid;
  RecordModel? get user => pb.authStore.model;
}
