import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../../core/utils/age_category.dart';

abstract class UsersEvent extends Equatable {
  const UsersEvent();

  @override
  List<Object?> get props => [];
}

class UsersFetchInitial extends UsersEvent {
  const UsersFetchInitial();
}

class UsersFetchMore extends UsersEvent {
  const UsersFetchMore();
}

class UsersSearchChanged extends UsersEvent {
  const UsersSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class UsersSortChanged extends UsersEvent {
  const UsersSortChanged(this.category);

  final AgeCategory category;

  @override
  List<Object?> get props => [category];
}

class UserAdded extends UsersEvent {
  const UserAdded({
    required this.name,
    required this.age,
    required this.phoneNumber,
    this.imageFile,
  });

  final String name;
  final int age;
  final String phoneNumber;
  final File? imageFile;

  @override
  List<Object?> get props => [name, age, phoneNumber, imageFile?.path];
}
