import 'package:logging/logging.dart';
import 'dio_client.dart';
import '../models/menu_item.dart';

class MenuService {
  static final log = Logger('MenuService');

  static Future<List<MenuItem>> fetchMenuItems() async {
    try {
      final dio = DioClient.createDio();
      log.info('Fetching menu items from API...');
      
      // Load 100 items with pagination
      final response = await dio.get('/api/items', queryParameters: {
        'page': 0,
        'size': 100,
        'myEmployeeItem': true,
      });
      
      if (response.statusCode == 200) {
        final responseData = response.data;
        log.info('API Response: $responseData');
        
        // Extract contents array from data object
        final List<dynamic> contents = responseData['data']['contents'] as List<dynamic>;
        final items = contents.map((json) => MenuItem.fromJson(json as Map<String, dynamic>)).toList();
        log.info('Successfully fetched ${items.length} menu items');
        return items;
      } else {
        log.warning('Failed to fetch menu items. Status: ${response.statusCode}');
        return getCoffeeMenu(); // Return default menu as fallback
      }
    } catch (e) {
      log.severe('Error fetching menu items: $e');
      return getCoffeeMenu(); // Return default menu as fallback
    }
  }
}
