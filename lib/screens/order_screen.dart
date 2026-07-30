import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import '../services/order_service.dart';
import '../widgets/order_card_item.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final log = Logger('OrderScreen');
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  int _currentPage = 0;
  final int _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadOrders();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMoreData || _isLoadingMore) return;

    // Calculate remaining items to scroll
    final double maxScroll = _scrollController.position.maxScrollExtent;
    final double currentScroll = _scrollController.position.pixels;
    final double delta = maxScroll - currentScroll;
    
    // Estimate item height (assuming ~90px per item)
    const double itemHeight = 90.0;
    final double remainingItems = delta / itemHeight;
    
    // Load more when 5 items or less are left to scroll
    if (remainingItems <= 5) {
      _loadMoreOrders();
    }
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _currentPage = 0;
      _hasMoreData = true;
    });

    try {
      final orders = await OrderService.fetchOrders(page: 0, size: _pageSize);
      if (mounted) {
        setState(() {
          _orders = orders;
          _isLoading = false;
          _hasMoreData = orders.length >= _pageSize;
        });
      }
    } catch (e) {
      log.severe('Error loading orders: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadMoreOrders() async {
    if (_isLoadingMore || !_hasMoreData) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final nextPage = _currentPage + 1;
      final newOrders = await OrderService.fetchOrders(page: nextPage, size: _pageSize);
      
      if (mounted) {
        setState(() {
          _orders.addAll(newOrders);
          _currentPage = nextPage;
          _isLoadingMore = false;
          _hasMoreData = newOrders.length >= _pageSize;
        });
      }
    } catch (e) {
      log.severe('Error loading more orders: $e');
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }



  String _formatDateOnly(String dateString) {
    try {
      final DateTime dateTime = DateTime.parse(dateString);
      final String day = dateTime.day.toString().padLeft(2, '0');
      final String month = dateTime.month.toString().padLeft(2, '0');
      final String year = dateTime.year.toString();
      return '$day-$month-$year';
    } catch (e) {
      return dateString.split(' ')[0]; // Fallback to first part if parsing fails
    }
  }

  Widget _buildDateDivider(String dateString) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today,
            size: 16,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            _formatDateOnly(dateString),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFDC3626),
        automaticallyImplyLeading: false,
        title: const Text(
          'Order History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
            color: Colors.white,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFDC3626),
              ),
            )
          : _orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No order history yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: _orders.length + (_isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _orders.length) {
                      // Loading indicator at the bottom
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFDC3626),
                          ),
                        ),
                      );
                    }

                    final order = _orders[index];
                    final currentOrderDate = _formatDateOnly(order['date']);
                    
                    // Check if we need to show a date divider
                    bool showDateDivider = false;
                    if (index == 0) {
                      // Always show divider for first item
                      showDateDivider = true;
                    } else {
                      // Show divider if date is different from previous order
                      final previousOrderDate = _formatDateOnly(_orders[index - 1]['date']);
                      showDateDivider = currentOrderDate != previousOrderDate;
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showDateDivider) 
                          Center(child: _buildDateDivider(order['date'])),
                        OrderCardItem(order: order),
                      ],
                    );
                  },
                ),
    );
  }
}
