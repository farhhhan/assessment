import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/cloudinary_service.dart';
import '../models/paginated_model.dart';
import '../models/user_model.dart';


/// Handles Firestore CRUD, Cloudinary image upload, and cursor-based lazy loading.
class UserRepository {
  UserRepository({
    FirebaseFirestore? firestore,
    CloudinaryService? cloudinaryService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _cloudinaryService = cloudinaryService ?? CloudinaryService();

  final FirebaseFirestore _firestore;
  final CloudinaryService _cloudinaryService;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  /// Fetches a page of users ordered by newest first for lazy loading.
  Future<PaginatedUsers> fetchUsers({
    DocumentSnapshot<Map<String, dynamic>>? startAfter,
    int limit = 10,
  }) async {
    Query<Map<String, dynamic>> query = _usersCollection
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();
    final users = snapshot.docs.map(UserModel.fromFirestore).toList();

    return PaginatedUsers(
      users: users,
      lastDocument: snapshot.docs.isNotEmpty ? snapshot.docs.last : startAfter,
      hasMore: snapshot.docs.length == limit,
    );
  }

  /// Uploads optional image to Cloudinary and saves the user to Firestore `users`.
  Future<UserModel> addUser({
    required String name,
    required int age,
    required String phoneNumber,
    File? imageFile,
  }) async {
    final docRef = _usersCollection.doc();
    String? imageUrl;

    if (imageFile != null) {
      imageUrl = await _cloudinaryService.uploadImage(imageFile);
    }

    final user = UserModel(
      id: docRef.id,
      name: name.trim(),
      age: age,
      phoneNumber: phoneNumber.trim(),
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );

    await docRef.set(user.toMap());
    return user;
  }
}
