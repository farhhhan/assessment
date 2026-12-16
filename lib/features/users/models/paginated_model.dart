import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_model.dart';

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