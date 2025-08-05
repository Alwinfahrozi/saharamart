// ================================
// lib/features/catalog/presentation/widgets/search_bar.dart - FIXED
// ================================
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';

class CustomSearchBar extends StatefulWidget {
  final Function(String) onSearchChanged;
  final String? hintText;

  const CustomSearchBar({
    Key? key,
    required this.onSearchChanged,
    this.hintText,
  }) : super(key: key);

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutralGrey10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _controller,
        onChanged: (value) {
          setState(() {});
          widget.onSearchChanged(value);
        },
        decoration: InputDecoration(
          hintText: widget.hintText ?? AppStrings.search,
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.neutralGrey60,
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
            icon: const Icon(
              Icons.clear,
              color: AppColors.neutralGrey60,
            ),
            onPressed: () {
              _controller.clear();
              setState(() {});
              widget.onSearchChanged('');
            },
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }
}