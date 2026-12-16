import '../models/auth_user_model.dart';

/// Handles Firebase authentication and Google Sign-In operations.
class AuthRepository {
  /// Returns the currently authenticated user, if any.
  AuthUserModel? getCurrentUser() {
    // TODO: Return current Firebase user in Auth implementation step.
    return null;
  }

  /// Signs in with Google via Firebase Auth.
  Future<AuthUserModel?> signInWithGoogle() async {
    // TODO: Implement Google Sign-In with FirebaseAuth.
    return null;
  }

  /// Signs out of Firebase Auth and Google Sign-In.
  Future<void> signOut() async {
    // TODO: Implement signOut.
  }
}
