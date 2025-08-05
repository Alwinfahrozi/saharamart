// ================================
// lib/features/cart/presentation/widgets/cart_summary.dart
// ================================
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/cart.dart';

class CartSummary extends StatelessWidget {
  final Cart cart;

  const CartSummary({
    Key? key,
    required this.cart,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.neutralGrey10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            context,
            'Item (${cart.totalItems})',
            cart.subtotalFormatted,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            context,
            AppStrings.deliveryFee,
            cart.deliveryFeeFormatted,
            subtitle: cart.deliveryFee == 0 ? 'Gratis!' : null,
          ),
          const Divider(height: 20),
          _buildSummaryRow(
            context,
            AppStrings.total,
            cart.totalFormatted,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
      BuildContext context,
      String label,
      String value, {
        String? subtitle,
        bool isTotal = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: isTotal ? AppColors.neutralGrey90 : AppColors.neutralGrey60,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: isTotal ? AppColors.primaryGreen : AppColors.neutralGrey90,
          ),
        ),
      ],
    );
  }
}
