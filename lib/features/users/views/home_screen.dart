import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../bloc/users_bloc.dart';
import '../bloc/users_event.dart';
import '../bloc/users_state.dart';
import 'widgets/add_user_dialog.dart';
import 'widgets/search_and_sort_row.dart';
import 'widgets/sort_bottom_sheet.dart';
import 'widgets/top_location_header.dart';
import 'widgets/user_card.dart';
import 'widgets/user_card_shimmer.dart';
import 'widgets/user_screeb_header.dart';

/// Home screen matching the Total-X Figma design.
/// Supports Firestore cursor-based lazy loading, search by name/phone,
/// age category sorting (< 60 Younger / >= 60 Older), and adding new users.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final usersBloc = context.read<UsersBloc>();
    if (usersBloc.state.status == UsersStatus.initial) {
      usersBloc.add(const UsersFetchInitial());
    }
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 150) {
      context.read<UsersBloc>().add(const UsersFetchMore());
    }
  }

  void _openAddUserDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => const AddUserDialog(),
    );
  }

  void _openSortSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const SortBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.darkStatusBarOverlay,
      child: Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddUserDialog,
        backgroundColor: AppColors.primaryBlack,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: Icon(Icons.add, size: Responsive.w(context, 28).clamp(24.0, 32.0)),
      ),
      body: BlocListener<UsersBloc, UsersState>(
        listenWhen: (prev, curr) =>
            curr.errorMessage != null && curr.errorMessage != prev.errorMessage,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.errorRed,
              ),
            );
        },
        child: Column(
          children: [
            TopLocationHeader(
              onSignOut: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: Responsive.maxContentWidth(context),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Responsive.w(context, 16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: Responsive.h(context, 14)),
                        SearchAndSortRow(
                          controller: _searchController,
                          onSearchChanged: (query) => context
                              .read<UsersBloc>()
                              .add(UsersSearchChanged(query)),
                          onSortTap: _openSortSheet,
                        ),
                        SizedBox(height: Responsive.h(context, 14)),
                        const UsersSectionHeader(),
                        SizedBox(height: Responsive.h(context, 10)),
                        Expanded(
                          child: BlocBuilder<UsersBloc, UsersState>(
                            builder: (context, state) {
                              if (state.status == UsersStatus.loading &&
                                  state.allUsers.isEmpty) {
                                return const UserListShimmer();
                              }

                              final users = state.filteredUsers;
                              if (users.isEmpty) {
                                return RefreshIndicator(
                                  onRefresh: () async => context
                                      .read<UsersBloc>()
                                      .add(const UsersFetchInitial()),
                                  child: ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: [
                                      SizedBox(
                                        height: Responsive.h(context, 120),
                                      ),
                                      Center(
                                        child: Text(
                                          state.allUsers.isEmpty
                                              ? 'No users yet.\nTap + to add a new user.'
                                              : 'No matching users found.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize:
                                                Responsive.sp(context, 14),
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return RefreshIndicator(
                                onRefresh: () async => context
                                    .read<UsersBloc>()
                                    .add(const UsersFetchInitial()),
                                child: ListView.separated(
                                  controller: _scrollController,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.only(
                                    bottom: Responsive.h(context, 84),
                                  ),
                                  itemCount: users.length +
                                      (state.isLoadingMore ? 1 : 0),
                                  separatorBuilder: (_, _) => SizedBox(
                                    height: Responsive.h(context, 10),
                                  ),
                                  itemBuilder: (context, index) {
                                    if (index >= users.length) {
                                      return const UserCardShimmer();
                                    }
                                    return UserCard(user: users[index]);
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

