class MenuItem {
  final String id;
  final String name;
  final double price;
  final String icon;
  final String? code;
  int qty;

  MenuItem({
    required this.id,
    required this.name,
    required this.price,
    this.icon = '☕',
    this.code,
    this.qty = 0,
  });

  // Calculate total for this item
  double get total => price * qty;

  // Create MenuItem from JSON
  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      icon: json['icon'] as String? ?? '☕',
      code: json['code'] as String?,
      qty: 0,
    );
  }
}

// Coffee menu data (fallback/default data)
List<MenuItem> getCoffeeMenu() {
  return [
    MenuItem(id: '1', name: 'Espresso', price: 15000.0, icon: '☕'),
    MenuItem(id: '2', name: 'Aren Blend', price: 20000.0, icon: '☕'),
    MenuItem(id: '3', name: 'Latte', price: 22000.0, icon: '🥛'),
    MenuItem(id: '4', name: 'Americano', price: 18000.0, icon: '☕'),
    MenuItem(id: '5', name: 'Mocha', price: 25000.0, icon: '🍫'),
    MenuItem(id: '6', name: 'Macchiato', price: 23000.0, icon: '☕'),
    MenuItem(id: '7', name: 'Flat White', price: 24000.0, icon: '☕'),
    MenuItem(id: '8', name: 'Cold Brew', price: 20000.0, icon: '🧊'),
  ];
}
