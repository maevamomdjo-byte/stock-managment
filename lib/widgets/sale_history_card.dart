import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:store_and_sales_system/utils.dart';


class SaleHistoryCard extends StatelessWidget {
  final Map<String, dynamic> saleData;
   const SaleHistoryCard({
    super.key,
    required this.saleData,
  });

  @override
  Widget build(BuildContext context) {
    final saleDate = DateTime.parse(saleData['sale_date']);
    final formatter = DateFormat('MMM d, y - h:mm a');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        saleData['product_name'] ?? 'Unknown Product',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatter.format(saleDate),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getPaymentMethodColor(saleData['payment_method']).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    (saleData['payment_method'] as String).toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: _getPaymentMethodColor(saleData['payment_method']),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildInfoChip(
                  'Qty',
                  '${saleData['quantity']} ${saleData['unit'] ?? 'pcs'}',
                  Icons.numbers_rounded,
                ),
                const SizedBox(width: 12),
                _buildInfoChip(
                  'Unit Price',
                  '${formatAmountFCFA(saleData['unit_price'])}',
                  Icons.local_offer_rounded,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (saleData['customer_name'] != null) ...[
                  Icon(
                    Icons.person_rounded,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    saleData['customer_name'],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const Spacer(),
                ],
                if (saleData['customer_name'] == null) const Spacer(),
                Text(
                  'Total: ${formatter.format(saleData['total_amount'])}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPaymentMethodColor(String paymentMethod) {
    switch (paymentMethod.toLowerCase()) {
      case 'cash':
        return Colors.green;
      case 'card':
        return Colors.blue;
      case 'mobile_money':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}