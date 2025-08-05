// ================================
// lib/features/home/presentation/widgets/quick_access_menu.dart
// ================================
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../catalog/domain/entities/category.dart';

class QuickAccessMenu extends StatelessWidget {
  final List<Category> categories;

  const QuickAccessMenu({
    Key? key,
    required this.categories,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.categories,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (categories.length > 8)
                TextButton(
                  onPressed: () => context.go('/catalog'),
                  child: const Text(AppStrings.seeAll),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _buildCategoryGrid(context),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(BuildContext context) {
    final displayCategories = categories.take(8).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: displayCategories.length,
      itemBuilder: (context, index) {
        final category = displayCategories[index];
        return _buildCategoryItem(context, category);
      },
    );
  }

  Widget _buildCategoryItem(BuildContext context, Category category) {
    return GestureDetector(
      onTap: () {
        context.go('/catalog?category=${category.id}');
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.neutralWhite,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryGreenLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: _buildCategoryIcon(category),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryIcon(Category category) {
    // Check if we have a custom icons for this category
    final iconPath = AppConstants.categoryIcons[category.icon.toLowerCase()];

    if (iconPath != null) {
      return Image.asset(
        iconPath,
        width: 24,
        height: 24,
        errorBuilder: (context, error, stackTrace) {
          return _getDefaultIcon(category.name);
        },
      );
    }

    return _getDefaultIcon(category.name);
  }

  Widget _getDefaultIcon(String categoryName) {
    IconData iconData;

    switch (categoryName.toLowerCase()) {
      case 'makanan':
        iconData = Icons.restaurant;
        break;
      case 'minuman':
        iconData = Icons.local_drink;
        break;
      case 'snack':
        iconData = Icons.cookie;
        break;
      case 'alat tulis':
        iconData = Icons.edit;
        break;
      case 'rumah tangga':
        iconData = Icons.home;
        break;
      case 'kesehatan':
        iconData = Icons.health_and_safety;
        break;
      case 'kecantikan':
        iconData = Icons.face;
        break;
      case 'elektronik':
        iconData = Icons.electrical_services;
        break;
      default:
        iconData = Icons.category;
    }

    return Icon(
      iconData,
      size: 24,
      color: AppColors.primaryGreen,
    );
  }
}
