import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../repositories/user_repository.dart';
import 'users_event.dart';
import 'users_state.dart';

/// Manages user list state including lazy loading, search, sorting, and adding users.
class UsersBloc extends Bloc<UsersEvent, UsersState> {
  UsersBloc(this._userRepository) : super(const UsersState()) {
    on<UsersFetchInitial>(_onFetchInitial);
    on<UsersFetchMore>(_onFetchMore);
    on<UsersSearchChanged>(_onSearchChanged);
    on<UsersSortChanged>(_onSortChanged);
    on<UserAdded>(_onUserAdded);
  }

  final UserRepository _userRepository;
  DocumentSnapshot<Map<String, dynamic>>? _lastDocument;

  Future<void> _onFetchInitial(
    UsersFetchInitial event,
    Emitter<UsersState> emit,
  ) async {
    _lastDocument = null;
    emit(state.copyWith(status: UsersStatus.loading));
    try {
      final result = await _userRepository.fetchUsers();
      _lastDocument = result.lastDocument;
      emit(
        state.copyWith(
          status: UsersStatus.loaded,
          allUsers: result.users,
          hasMore: result.hasMore,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: UsersStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onFetchMore(
    UsersFetchMore event,
    Emitter<UsersState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final result = await _userRepository.fetchUsers(startAfter: _lastDocument);
      _lastDocument = result.lastDocument;
      emit(
        state.copyWith(
          allUsers: [...state.allUsers, ...result.users],
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoadingMore: false, errorMessage: e.toString()));
    }
  }

  void _onSearchChanged(
    UsersSearchChanged event,
    Emitter<UsersState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onSortChanged(
    UsersSortChanged event,
    Emitter<UsersState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  Future<void> _onUserAdded(
    UserAdded event,
    Emitter<UsersState> emit,
  ) async {
    emit(state.copyWith(isAddingUser: true));
    try {
      final created = await _userRepository.addUser(
        name: event.name,
        age: event.age,
        phoneNumber: event.phoneNumber,
        imageFile: event.imageFile,
      );
      emit(
        state.copyWith(
          allUsers: [created, ...state.allUsers],
          isAddingUser: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isAddingUser: false, errorMessage: e.toString()));
    }
  }
}
