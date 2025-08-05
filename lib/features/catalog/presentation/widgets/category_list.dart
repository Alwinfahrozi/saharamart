// ================================
// lib/features/catalog/presentation/widgets/category_list.dart
// ================================
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/category.dart';

class CategoryList extends StatelessWidget {
  final List<Category> categories;
  final String? selectedCategory;
  final Function(String?) onCategorySelected;

  const CategoryList({
    Key? key,
    required this.categories,
    this.selectedCategory,
    required this.onCategorySelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1, // +1 for "All" category
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildCategoryChip(
              context,
              'Semua',
              null,
              selectedCategory == null,
            );
          }

          final category = categories[index - 1];
          return _buildCategoryChip(
            context,
            category.name,
            category.id,
            selectedCategory == category.id,
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip(
      BuildContext context,
      String name,
      String? categoryId,
      bool isSelected,
      ) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(name),
        selected: isSelected,
        onSelected: (selected) {
          onCategorySelected(selected ? categoryId : null);
        },
        backgroundColor: AppColors.neutralWhite,
        selectedColor: AppColors.primaryGreenLight,
        checkmarkColor: AppColors.primaryGreen,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primaryGreen : AppColors.neutralGrey90,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(
          color: isSelected ? AppColors.primaryGreen : AppColors.neutralGrey30,
        ),
      ),
    );
  }
}
