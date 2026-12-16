import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/age_category.dart';
import '../../../../core/utils/responsive.dart';
import '../../bloc/users_bloc.dart';
import '../../bloc/users_event.dart';

/// Bottom sheet matching Figma Frame 23366 ("Sort") for age category filtering.
class SortBottomSheet extends StatelessWidget {
  const SortBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedCategory = context.select<UsersBloc, AgeCategory>(
      (bloc) => bloc.state.selectedCategory,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Responsive.w(context, 22),
          Responsive.h(context, 20),
          Responsive.w(context, 22),
          Responsive.h(context, 24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort',
              style: TextStyle(
                fontSize: Responsive.sp(context, 16),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: Responsive.h(context, 14)),
            ...AgeCategory.values.map(
              (category) => InkWell(
                onTap: () {
                  context.read<UsersBloc>().add(UsersSortChanged(category));
                  Navigator.of(context).pop();
                },
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: Responsive.h(context, 10),
                  ),
                  child: Row(
                    children: [
                      _RadioCircle(isSelected: selectedCategory == category),
                      SizedBox(width: Responsive.w(context, 14)),
                      Expanded(
                        child: Text(
                          category.label,
                          style: TextStyle(
                            fontSize: Responsive.sp(context, 14),
                            fontWeight: FontWeight.w400,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioCircle extends StatelessWidget {
  const _RadioCircle({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final size = Responsive.w(context, 22).clamp(20.0, 26.0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppColors.primaryBlue : Colors.transparent,
        border: Border.all(
          color: isSelected ? AppColors.primaryBlue : AppColors.borderGrey,
          width: 1.6,
        ),
      ),
      child: isSelected
          ? Center(
              child: Container(
                width: size * 0.42,
                height: size * 0.42,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            )
          : null,
    );
  }
}
