import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// Data model representing a user record stored in Firestore.
class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.name,
    required this.age,
    required this.phoneNumber,
    this.imageUrl,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int age;
  final String phoneNumber;
  final String? imageUrl;
  final DateTime createdAt;

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final timestamp = data['createdAt'];
    return UserModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      phoneNumber: (data['phoneNumber'] as String?) ?? '',
      imageUrl: data['imageUrl'] as String?,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'nameLower': name.toLowerCase(),
      'age': age,
      'phoneNumber': phoneNumber,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  List<Object?> get props => [id, name, age, phoneNumber, imageUrl, createdAt];
}
