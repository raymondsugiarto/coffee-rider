import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import '../models/menu_item.dart';
import '../services/order_service.dart';

class PaymentBottomSheet extends StatefulWidget {
  final double totalAmount;
  final List<MenuItem> orderItems;
  final Function(String paymentMethod) onPaymentComplete;

  const PaymentBottomSheet({
    super.key,
    required this.totalAmount,
    required this.orderItems,
    required this.onPaymentComplete,
  });

  @override
  State<PaymentBottomSheet> createState() => _PaymentBottomSheetState();

  static void show(
    BuildContext context,
    double totalAmount,
    List<MenuItem> orderItems,
    Function(String paymentMethod) onPaymentComplete,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return PaymentBottomSheet(
          totalAmount: totalAmount,
          orderItems: orderItems,
          onPaymentComplete: onPaymentComplete,
        );
      },
    );
  }
}

class _PaymentBottomSheetState extends State<PaymentBottomSheet> {
  final log = Logger('PaymentBottomSheet');
  String _selectedPaymentMethod = 'cash';
  bool _isProcessing = false;

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Future<void> _handlePayment() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Prepare order items data
      final orderItems = widget.orderItems
          .where((item) => item.qty > 0)
          .map((item) => {
                'qty': item.qty,
                'price': item.price,
                'itemId': item.id,
              })
          .toList();

      log.info('Submitting order with ${orderItems.length} items');

      // Call API to create order
      final success = await OrderService.createOrder(
        paymentMethod: _selectedPaymentMethod,
        orderItems: orderItems,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Payment successful via ${_selectedPaymentMethod.toUpperCase()}',
            ),
            backgroundColor: const Color(0xFF609640),
          ),
        );
        widget.onPaymentComplete(_selectedPaymentMethod);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to process payment. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      log.severe('Error processing payment: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error processing payment. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.5,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          // Title
          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFFDC3626),
            ),
          ),
          const SizedBox(height: 8),
          
          // Total amount
          Text(
            'Total: Rp ${_formatCurrency(widget.totalAmount)}',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          
          // Cash option
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedPaymentMethod = 'cash';
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _selectedPaymentMethod == 'cash'
                    ? const Color(0xFFDC3626).withOpacity(0.1)
                    : Colors.white,
                border: Border.all(
                  color: _selectedPaymentMethod == 'cash'
                      ? const Color(0xFFDC3626)
                      : Colors.grey[300]!,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.payments,
                    size: 32,
                    color: _selectedPaymentMethod == 'cash'
                        ? const Color(0xFFDC3626)
                        : Colors.grey[600],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Cash',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _selectedPaymentMethod == 'cash'
                            ? const Color(0xFFDC3626)
                            : Colors.grey[800],
                      ),
                    ),
                  ),
                  if (_selectedPaymentMethod == 'cash')
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFFDC3626),
                      size: 28,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          // QR option
          GestureDetector(
            onTap: () {
              setState(() {
                _selectedPaymentMethod = 'qr';
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _selectedPaymentMethod == 'qr'
                    ? const Color(0xFFDC3626).withOpacity(0.1)
                    : Colors.white,
                border: Border.all(
                  color: _selectedPaymentMethod == 'qr'
                      ? const Color(0xFFDC3626)
                      : Colors.grey[300]!,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.qr_code,
                    size: 32,
                    color: _selectedPaymentMethod == 'qr'
                        ? const Color(0xFFDC3626)
                        : Colors.grey[600],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'QR Code',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _selectedPaymentMethod == 'qr'
                            ? const Color(0xFFDC3626)
                            : Colors.grey[800],
                      ),
                    ),
                  ),
                  if (_selectedPaymentMethod == 'qr')
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFFDC3626),
                      size: 28,
                    ),
                ],
              ),
            ),
          ),
          
          const Spacer(),
          
          // Pay button
          ElevatedButton(
            onPressed: _isProcessing ? null : _handlePayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF609640),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey[400],
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isProcessing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Pay',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
