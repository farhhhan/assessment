import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../models/user_model.dart';
import 'user_card_shimmer.dart';

/// User list item card displaying profile avatar, name, and age.
class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final avatarSize = Responsive.w(context, 52).clamp(46.0, 62.0);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.w(context, 12),
        vertical: Responsive.h(context, 10),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: avatarSize,
            height: avatarSize,
            child: ClipOval(
              child: user.imageUrl != null && user.imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: user.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => UserAvatarShimmer(size: avatarSize),
                      errorWidget: (_, _, _) => Image.asset(
                        'assets/images/user_add_picture.png',
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      'assets/images/user_add_picture.png',
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          SizedBox(width: Responsive.w(context, 14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: Responsive.sp(context, 14.5),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: Responsive.h(context, 4)),
                Text(
                  'Age: ${user.age}',
                  style: TextStyle(
                    fontSize: Responsive.sp(context, 12.5),
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
