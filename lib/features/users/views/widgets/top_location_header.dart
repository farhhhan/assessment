import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';

/// Top black header bar showing location and sign-out action.
class TopLocationHeader extends StatelessWidget {
  const TopLocationHeader({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primaryBlack,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.w(context, 14),
            vertical: Responsive.h(context, 14),
          ),
          child: Row(
            children: [
              Icon(
                Icons.location_on,
                color: Colors.white,
                size: Responsive.w(context, 18).clamp(16.0, 22.0),
              ),
              SizedBox(width: Responsive.w(context, 6)),
              Expanded(
                child: Text(
                  'Nilambur',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: Responsive.sp(context, 15.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                onPressed: onSignOut,
                tooltip: 'Sign Out',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.logout,
                  color: Colors.white,
                  size: Responsive.w(context, 20).clamp(18.0, 24.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
