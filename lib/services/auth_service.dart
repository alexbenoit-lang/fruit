import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static SupabaseClient get _client => Supabase.instance.client;

  static User? get currentUser => _client.auth.currentUser;

  static Stream<bool> authStateHasUser() =>
      _client.auth.onAuthStateChange.map((state) => state.session?.user != null);

  static Future<AuthResponse> signIn(String email, String password) =>
      _client.auth.signInWithPassword(email: email, password: password);

  static Future<AuthResponse> signUp(
    String email,
    String password, {
    required String displayName,
  }) =>
      _client.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName},
      );

  static Future<void> signOut() => _client.auth.signOut();
}
