import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Represents the currently signed-in user.
class AuthUserModel extends Equatable {
  const AuthUserModel({
    required this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
  });

  final String uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;

  factory AuthUserModel.fromFirebaseUser(User user) {
    return AuthUserModel(
      uid: user.uid,
      displayName: user.displayName,
      email: user.email,
      photoUrl: user.photoURL,
    );
  }

  @override
  List<Object?> get props => [uid, displayName, email, photoUrl];
}
