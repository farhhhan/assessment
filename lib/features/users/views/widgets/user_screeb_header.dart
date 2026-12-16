import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/age_category.dart';
import '../../../../core/utils/responsive.dart';
import '../../bloc/users_bloc.dart';
import '../../bloc/users_event.dart';
import '../../bloc/users_state.dart';

/// Section heading showing "Users Lists" and an active age-sort chip if applied.
class UsersSectionHeader extends StatelessWidget {
  const UsersSectionHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UsersBloc, UsersState>(
      buildWhen: (prev, curr) => prev.selectedCategory != curr.selectedCategory,
      builder: (context, state) {
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              'Users Lists',
              style: TextStyle(
                fontSize: Responsive.sp(context, 15),
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            if (state.selectedCategory != AgeCategory.all)
              GestureDetector(
                onTap: () => context
                    .read<UsersBloc>()
                    .add(const UsersSortChanged(AgeCategory.all)),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          state.selectedCategory.label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: Responsive.sp(context, 11),
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.close,
                        size: 13,
                        color: AppColors.primaryBlue,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
