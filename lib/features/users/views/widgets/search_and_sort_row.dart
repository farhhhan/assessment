import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';

/// Pill-shaped search input and sort button matching the Figma Home screen.
class SearchAndSortRow extends StatelessWidget {
  const SearchAndSortRow({
    super.key,
    required this.controller,
    required this.onSearchChanged,
    required this.onSortTap,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSortTap;

  @override
  Widget build(BuildContext context) {
    final sortButtonSize = Responsive.w(context, 44).clamp(40.0, 52.0);
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onSearchChanged,
            style: TextStyle(fontSize: Responsive.sp(context, 14)),
            decoration: InputDecoration(
              hintText: 'search by name',
              hintStyle: TextStyle(
                color: AppColors.textSecondary,
                fontSize: Responsive.sp(context, 14),
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.textPrimary,
              ),
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (_, value, _) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      controller.clear();
                      onSearchChanged('');
                    },
                  );
                },
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: Responsive.w(context, 14),
                vertical: Responsive.h(context, 10),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: Color(0xFF9CA3AF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(color: Color(0xFF9CA3AF)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: const BorderSide(
                  color: AppColors.primaryBlack,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: Responsive.w(context, 10)),
        InkWell(
          onTap: onSortTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: sortButtonSize,
            height: sortButtonSize,
            decoration: BoxDecoration(
              color: AppColors.primaryBlack,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.filter_list,
              color: Colors.white,
              size: Responsive.w(context, 22).clamp(20.0, 26.0),
            ),
          ),
        ),
      ],
    );
  }
}
