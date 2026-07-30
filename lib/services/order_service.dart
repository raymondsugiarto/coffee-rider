import 'package:logging/logging.dart';
import 'dio_client.dart';

class OrderService {
  static final log = Logger('OrderService');

  static Future<bool> createOrder({
    required String paymentMethod,
    required List<Map<String, dynamic>> orderItems,
  }) async {
    try {
      final dio = DioClient.createDio();
      log.info('Creating order with payment method: $paymentMethod');
      log.info('Order items: $orderItems');
      
      final response = await dio.post('/api/orders', data: {
        'paymentMethod': paymentMethod,
        'orderItems': orderItems,
      });
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        log.info('Order created successfully: ${response.data}');
        return true;
      } else {
        log.warning('Failed to create order. Status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      log.severe('Error creating order: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchOrders({
    int page = 0,
    int size = 100,
  }) async {
    try {
      final dio = DioClient.createDio();
      log.info('Fetching orders from API (page: $page, size: $size)');
      
      final response = await dio.get('/api/orders', queryParameters: {
        'page': page,
        'size': size,
        'sortBy': 'created_at',
        'sortDir': 'desc',
      });
      
      if (response.statusCode == 200) {
        final data = response.data['data'];
        log.info('Orders fetched successfully. Page ${data['pageNumber']} of ${data['totalPages']}');
        final List<dynamic> contents = data['contents'];
        
        return contents.map((order) {
          // Get payment method from first item in orderPayments array
          String paymentMethod = 'Cash';
          if (order['orderPayments'] != null && 
              (order['orderPayments'] as List).isNotEmpty) {
            paymentMethod = order['orderPayments'][0]['paymentMethod'] ?? 'Cash';
          }
          
          return {
            'code': order['code'] ?? '',
            'date': order['orderAt'] ?? '',
            'items': order['totalQty'] ?? 0,
            'total': (order['totalAmount'] ?? 0).toDouble(),
            'paymentMethod': paymentMethod,
            'status': order['status'] ?? 'Completed',
          };
        }).toList();
      } else {
        log.warning('Failed to fetch orders. Status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      log.severe('Error fetching orders: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> fetchTodayStats() async {
    try {
      final dio = DioClient.createDio();
      final today = DateTime.now().toIso8601String().split('T')[0];
      log.info('Fetching today stats for date: $today');
      
      final response = await dio.get('/api/orders/count', queryParameters: {
        'orderDate': today,
      });
      
      if (response.statusCode == 200) {
        log.info('Today stats fetched successfully: ${response.data}');
        final data = response.data['data'];
        
        return {
          'totalQrAmount': data['totalQrAmount'] ?? 0,
          'totalCashAmount': data['totalCashAmount'] ?? 0,
          'todayCompletedOrder': data['totalOrders'] ?? 0,
          'todayCompletedItems': data['totalQuantity'] ?? 0,
          'totalEarnToday': (data['totalAmount'] ?? 0).toDouble(),
        };
      } else {
        log.warning('Failed to fetch today stats. Status: ${response.statusCode}');
        return {
          'todayCompletedOrder': 0,
          'todayCompletedItems': 0,
          'totalEarnToday': 0.0,
          'totalQrAmount': 0.0,
          'totalCashAmount': 0.0,
        };
      }
    } catch (e) {
      log.severe('Error fetching today stats: $e');
      return {
        'todayCompletedOrder': 0,
        'todayCompletedItems': 0,
        'totalEarnToday': 0.0,
        'totalQrAmount': 0.0,
        'totalCashAmount': 0.0,
      };
    }
  }

  static Future<List<Map<String, dynamic>>> fetchTodayOrderItems() async {
    try {
      final dio = DioClient.createDio();
      final today = DateTime.now().toIso8601String().split('T')[0];
      log.info('Fetching today order items for date: $today');
      
      final response = await dio.get('/api/order-items/count', queryParameters: {
        'orderDate': today,
      });
      
      if (response.statusCode == 200) {
        log.info('Today order items fetched successfully: ${response.data}');
        final List<dynamic> data = response.data['data'] ?? [];
        
        return data.map((item) => {
          'itemName': item['itemName'] ?? '',
          'totalQty': item['totalQty'] ?? 0,
          'totalPrice': (item['totalPrice'] ?? 0).toDouble(),
        }).toList();
      } else {
        log.warning('Failed to fetch today order items. Status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      log.severe('Error fetching today order items: $e');
      return [];
    }
  }
}
