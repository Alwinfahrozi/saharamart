// ================================
// lib/features/orders/presentation/widgets/order_card.dart
// ================================
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/enums/order_status.dart';
import '../../domain/entities/order.dart';
import 'package:intl/intl.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback? onTap;

  const OrderCard({
    Key? key,
    required this.order,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id.substring(0, 8)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildStatusBadge(context),
              ],
            ),
            const SizedBox(height: 8),

            // Order Date
            Text(
              DateFormat('dd MMM yyyy, HH:mm').format(order.createdAt),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.neutralGrey60,
              ),
            ),
            const SizedBox(height: 12),

            // Order Items Preview
            if (order.items.isNotEmpty) ...[
              Text(
                '${order.items.length} item${order.items.length > 1 ? 's' : ''}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                order.items.map((item) => item.productName).take(2).join(', ') +
                    (order.items.length > 2 ? '...' : ''),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.neutralGrey60,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 12),

            // Order Total and Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.totalFormatted,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
                _buildActionButtons(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (order.status) {
      case OrderStatus.pending:
        backgroundColor = AppColors.warning.withOpacity(0.1);
        textColor = AppColors.warning;
        break;
      case OrderStatus.confirmed:
      case OrderStatus.preparing:
        backgroundColor = AppColors.info.withOpacity(0.1);
        textColor = AppColors.info;
        break;
      case OrderStatus.onTheWay:
        backgroundColor = AppColors.primaryGreenLight;
        textColor = AppColors.primaryGreen;
        break;
      case OrderStatus.delivered:
        backgroundColor = AppColors.success.withOpacity(0.1);
        textColor = AppColors.success;
        break;
      case OrderStatus.cancelled:
        backgroundColor = AppColors.error.withOpacity(0.1);
        textColor = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        order.status.displayName,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    List<Widget> buttons = [];

    if (order.status == OrderStatus.onTheWay) {
      buttons.add(
        OutlinedButton(
          onPressed: () {
            // Track order
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(80, 32),
            side: const BorderSide(color: AppColors.primaryGreen),
          ),
          child: const Text('Lacak'),
        ),
      );
    }

    if (order.status == OrderStatus.pending) {
      buttons.add(
        OutlinedButton(
          onPressed: () {
            // Cancel order
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(80, 32),
            side: const BorderSide(color: AppColors.error),
            foregroundColor: AppColors.error,
          ),
          child: const Text('Batal'),
        ),
      );
    }

    if (order.status == OrderStatus.delivered) {
      buttons.add(
        OutlinedButton(
          onPressed: () {
            // Reorder
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(80, 32),
            side: const BorderSide(color: AppColors.primaryGreen),
          ),
          child: const Text('Pesan Lagi'),
        ),
      );
    }

    if (buttons.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: buttons
          .map((button) => Padding(
        padding: const EdgeInsets.only(left: 8),
        child: button,
      ))
          .toList(),
    );
  }
}
