import 'package:flutter/material.dart';
import '../models/menu_item.dart';

class MenuListItem extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const MenuListItem({
    super.key,
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
  });

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Name and Price
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_formatCurrency(item.price)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            
            // Quantity Controls
            Row(
              children: [
                // Minus Button
                IconButton(
                  onPressed: item.qty > 0 ? onDecrement : null,
                  icon: const Icon(Icons.remove_circle_outline),
                  color: const Color(0xFFDC3626),
                  iconSize: 40,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                ),
                
                // Quantity
                Container(
                  width: 50,
                  alignment: Alignment.center,
                  child: Text(
                    '${item.qty}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                // Plus Button
                IconButton(
                  onPressed: onIncrement,
                  icon: const Icon(Icons.add_circle),
                  color: const Color(0xFF609640),
                  iconSize: 40,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
