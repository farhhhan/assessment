import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Paginated response wrapper used for lazy loading user records.
class PaginatedUsers {
  const PaginatedUsers({
    required this.users,
    required this.lastDocument,
    required this.hasMore,
  });

  final List<UserModel> users;
  final DocumentSnapshot<Map<String, dynamic>>? lastDocument;
  final bool hasMore;
}

/// Handles Firestore CRUD and paginated lazy loading for users.
class UserRepository {
  /// Fetches a page of users for lazy loading.
  Future<PaginatedUsers> fetchUsers({
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    int limit = 10,
  }) async {
    // TODO: Implement Firestore paginated query in Users step.
    return const PaginatedUsers(users: [], lastDocument: null, hasMore: false);
  }

  /// Adds a new user (with optional profile image) to Firestore.
  Future<UserModel> addUser({
    required String name,
    required int age,
    required String phoneNumber,
    File? imageFile,
  }) async {
    // TODO: Implement image upload + Firestore document creation in Add User step.
    throw UnimplementedError();
  }
}
