import 'package:equatable/equatable.dart';
import '../../../core/utils/age_category.dart';
import '../models/user_model.dart';

enum UsersStatus { initial, loading, loaded, error }

class UsersState extends Equatable {
  const UsersState({
    this.status = UsersStatus.initial,
    this.allUsers = const [],
    this.searchQuery = '',
    this.selectedCategory = AgeCategory.all,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.isAddingUser = false,
    this.errorMessage,
  });

  final UsersStatus status;
  final List<UserModel> allUsers;
  final String searchQuery;
  final AgeCategory selectedCategory;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isAddingUser;
  final String? errorMessage;

  /// Filters loaded users by [searchQuery] (name or phone) and [selectedCategory].
  List<UserModel> get filteredUsers {
    final query = searchQuery.trim().toLowerCase();
    return allUsers.where((user) {
      final matchesCategory = selectedCategory.matches(user.age);
      final matchesQuery = query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          user.phoneNumber.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  UsersState copyWith({
    UsersStatus? status,
    List<UserModel>? allUsers,
    String? searchQuery,
    AgeCategory? selectedCategory,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isAddingUser,
    String? errorMessage,
  }) {
    return UsersState(
      status: status ?? this.status,
      allUsers: allUsers ?? this.allUsers,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isAddingUser: isAddingUser ?? this.isAddingUser,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allUsers,
        searchQuery,
        selectedCategory,
        hasMore,
        isLoadingMore,
        isAddingUser,
        errorMessage,
      ];
}
