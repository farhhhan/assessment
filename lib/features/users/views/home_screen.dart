import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';

/// Temporary authenticated landing screen confirming Firebase Google Sign-In.
/// Users list, lazy loading, search, sort & add user will be built next.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Total-X Home',
          style: TextStyle(fontSize: Responsive.sp(context, 18)),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthSignOutRequested()),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Responsive.w(context, 24)),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: Responsive.maxContentWidth(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: Responsive.w(context, 36),
                  backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
                  backgroundImage: user?.photoUrl != null
                      ? NetworkImage(user!.photoUrl!)
                      : null,
                  child: user?.photoUrl == null
                      ? Icon(
                          Icons.person,
                          size: Responsive.w(context, 36),
                          color: AppColors.primaryBlue,
                        )
                      : null,
                ),
                SizedBox(height: Responsive.h(context, 16)),
                Text(
                  'Signed in as ${user?.displayName ?? 'Google User'}',
                  style: TextStyle(
                    fontSize: Responsive.sp(context, 18),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (user?.email != null) ...[
                  SizedBox(height: Responsive.h(context, 6)),
                  Text(
                    user!.email!,
                    style: TextStyle(
                      fontSize: Responsive.sp(context, 14),
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
