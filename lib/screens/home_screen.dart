import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import '../services/auth_service.dart';
import '../services/menu_service.dart';
import '../services/order_service.dart';
import '../models/menu_item.dart';
import '../widgets/menu_list_item.dart';
import '../widgets/payment_bottom_sheet.dart';
import '../widgets/stat_card.dart';
import 'order_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const OrderScreen(),
    const ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFDC3626),
        onTap: _onItemTapped,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final log = Logger('HomePage');
  int _todayCompletedItems = 0;
  double _totalEarnToday = 0.0;
  double _totalQrAmount = 0.0;
  double _totalCashAmount = 0.0;
  List<MenuItem> _menuItems = [];
  int _activeOrderCount = 0;
  bool _isLoadingMenu = true;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
    _loadTodayStats();
  }

  Future<void> _loadTodayStats() async {
    setState(() {
      _isLoadingStats = true;
    });

    try {
      final stats = await OrderService.fetchTodayStats();
      if (mounted) {
        setState(() {
          _todayCompletedItems = stats['todayCompletedItems'] as int;
          _totalEarnToday = stats['totalEarnToday'] as double;
          _totalQrAmount = (stats['totalQrAmount'] ?? 0).toDouble();
          _totalCashAmount = (stats['totalCashAmount'] ?? 0).toDouble();
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      log.severe('Error loading today stats: $e');
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  Future<void> _loadMenuItems() async {
    setState(() {
      _isLoadingMenu = true;
    });

    try {
      final items = await MenuService.fetchMenuItems();
      if (mounted) {
        setState(() {
          _menuItems = items;
          _isLoadingMenu = false;
        });
      }
    } catch (e) {
      log.severe('Error loading menu items: $e');
      if (mounted) {
        setState(() {
          _menuItems = getCoffeeMenu(); // Fallback to default menu
          _isLoadingMenu = false;
        });
      }
    }
  }

  void _updateQuantity(int index, int change) {
    setState(() {
      int newQty = _menuItems[index].qty + change;
      if (newQty >= 0) {
        int oldQty = _menuItems[index].qty;
        _menuItems[index].qty = newQty;
        _activeOrderCount += (newQty - oldQty);
      }
    });
  }

  void _updateStatsAfterPayment(double amount, int totalQty, String paymentMethod) {
    setState(() {
      _todayCompletedItems += totalQty;
      _totalEarnToday += amount;
      if (paymentMethod.toLowerCase() == 'qr') {
        _totalQrAmount += amount;
      } else {
        _totalCashAmount += amount;
      }
    });
  }

  void _showEarningsBreakdown() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Earnings Breakdown',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFDC3626),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBreakdownRow('Cash', _totalCashAmount, Icons.payments),
              const SizedBox(height: 16),
              _buildBreakdownRow('QR Code', _totalQrAmount, Icons.qr_code),
              const Divider(height: 32),
              _buildBreakdownRow('Total', _totalEarnToday, Icons.account_balance_wallet, isTotal: true),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: Color(0xFFDC3626),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTodayItemsBreakdown() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Today Items Breakdown',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFDC3626),
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: OrderService.fetchTodayOrderItems(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 100,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFDC3626),
                      ),
                    ),
                  );
                }
                
                if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                  return const SizedBox(
                    height: 100,
                    child: Center(
                      child: Text(
                        'No items sold today',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  );
                }
                
                final items = snapshot.data!;
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: items.map((item) => _buildItemBreakdownRow(
                      item['itemName'],
                      item['totalQty'],
                      item['totalPrice'],
                    )).toList(),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: Color(0xFFDC3626),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBreakdownRow(String label, double amount, IconData icon, {bool isTotal = false}) {
    return Row(
      children: [
        Icon(
          icon,
          color: isTotal ? const Color(0xFF609640) : Colors.grey[700],
          size: isTotal ? 28 : 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
        Text(
          'Rp ${_formatCurrency(amount)}',
          style: TextStyle(
            fontSize: isTotal ? 18 : 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? const Color(0xFF609640) : const Color(0xFFDC3626),
          ),
        ),
      ],
    );
  }

  Widget _buildItemBreakdownRow(String itemName, int totalQty, double totalPrice) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF609640),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  'Qty: $totalQty',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Rp ${_formatCurrency(totalPrice)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFFDC3626),
            ),
          ),
        ],
      ),
    );
  }

  void _createNewOrder() {
    log.info('New Order button clicked!');
    log.info('Before reset - Active count: $_activeOrderCount');
    
    setState(() {
      _activeOrderCount = 0;
    });
    
    // Reload fresh menu items from API
    _loadMenuItems();
    
    log.info('New order creation completed');
  }

  void _handlePay() {
    if (_activeOrderCount > 0) {
      final totalAmount = _calculateTotal();
      final totalQty = _activeOrderCount;
      PaymentBottomSheet.show(
        context,
        totalAmount,
        _menuItems,
        (String paymentMethod) {
          _updateStatsAfterPayment(totalAmount, totalQty, paymentMethod);
          _createNewOrder();
        },
      );
    }
  }

  double _calculateTotal() {
    double total = 0;
    for (var item in _menuItems) {
      total += item.total;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFDC3626),
        elevation: 0,
        automaticallyImplyLeading: false, // Remove back button
        title: const Text(
          'Good Morning',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Banner
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFDC3626),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Text(
                'Ready to serve great coffee?',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Today's Stats - Completed Orders & Total Earn
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _isLoadingStats
                  ? Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFDC3626),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFDC3626),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: _showTodayItemsBreakdown,
                            child: StatCard(
                              title: 'Today Item',
                              value: '$_todayCompletedItems',
                              icon: Icons.check_circle,
                              color: Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: _showEarningsBreakdown,
                            child: StatCard(
                              title: 'Total Earn Today',
                              value: _formatCurrency(_totalEarnToday),
                              icon: Icons.payments,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            
            const SizedBox(height: 12),
            
            // Active Order Section
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.orange[200]!,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.shopping_cart,
                                color: Colors.orange[700],
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Active Order',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$_activeOrderCount',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFDC3626),
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                'Rp ${_formatCurrency(_calculateTotal())}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF609640),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _activeOrderCount > 0 ? _handlePay : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF609640),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[300],
                            disabledForegroundColor: Colors.grey[500],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.payment, size: 20),
                          label: const Text(
                            'Pay',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: ElevatedButton.icon(
                          onPressed: _createNewOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC3626),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.add_circle_outline, size: 20),
                          label: const Text(
                            'New',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Menu List Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Text(
                    'Coffee Menu',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFDC3626),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_menuItems.length} items',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            
            // Menu List
            _isLoadingMenu
                ? const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFDC3626),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) {
                      return MenuListItem(
                        item: _menuItems[index],
                        onIncrement: () => _updateQuantity(index, 1),
                        onDecrement: () => _updateQuantity(index, -1),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    // Format number with thousand separators
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    // Clear all shared preferences
    await AuthService.clearToken();
    
    if (!context.mounted) return;
    
    // Navigate to login screen
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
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
          'Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                // Profile Picture on the left
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0xFFDC3626),
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(width: 16),
                // Name on the right
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rider Profile',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFDC3626),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Coffee Rider',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Menu List
          Container(
            color: Colors.white,
            child: Column(
              children: [
                // Logout Menu Item
                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey,
                  ),
                  onTap: () => _handleLogout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
