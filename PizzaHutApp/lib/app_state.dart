import 'package:flutter/foundation.dart';

class AppState with ChangeNotifier {
  // Singleton pattern
  AppState._privateConstructor();
  static final AppState _instance = AppState._privateConstructor();
  static AppState get instance => _instance;

  final Map<String, List<Map<String, dynamic>>> _userOrders = {};
  Map<String, List<Map<String, dynamic>>> get userOrders => _userOrders;

  final List<Map<String, dynamic>> _activities = [];
  List<Map<String, dynamic>> get activities => _activities;

  final List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> get users => _users;

  final Map<String, List<Map<String, dynamic>>> _foodCategories = {
    'Pizza': [
      {
        'name': 'Margherita Delight',
        'price': '₱150.00',
        'image': 'margherita_delight.jpg',
        'description': 'A timeless Italian classic, featuring a thin, crispy crust topped with rich tomato sauce, fresh mozzarella cheese, and fragrant basil leaves. Simple, yet exquisitely flavorful.',
      },
      {
        'name': 'Spicy Delight',
        'price': '₱180.00',
        'image': 'spicy_delight.jpg',
        'description': 'A fiery pizza with a spicy tomato sauce, pepperoni, and a blend of hot peppers. Perfect for those who like a little heat.',
      },
       {
        'name': 'Pepperoni Classic',
        'price': '₱110.00',
        'image': 'pepperoni_classic.jpg',
        'description': 'A classic favorite with generous pepperoni slices and rich tomato sauce.',
      },
      {
        'name': 'Veggie Supreme',
        'price': '₱150.00',
        'image': 'veggie_supreme.jpg',
        'description': 'A garden-inspired pizza topped with fresh vegetables and melted cheese.',
      },
      {
        'name': 'Meat Lovers Pizza',
        'price': '₱200.00',
        'image': 'meat_lovers.jpg',
        'description': 'Packed with pepperoni, sausage, ham, and ground beef for the ultimate meat craving.',
      },
      {
        'name': 'Seafood Special',
        'price': '₱200.00',
        'image': 'seafood_special.jpg',
        'description': 'A premium blend of shrimp, squid, and crabmeat on a creamy garlic base.',
      },
    ],
    'Beef': [
      {
        'name': 'Beef Nachos',
        'price': '₱150.00',
        'image': 'beef_nachos.jpg',
        'description': 'Crispy nachos topped with melted cheese and seasoned beef.',
      },
      {
        'name': 'Beef Shawarma Wrap',
        'price': '₱120.00',
        'image': 'beef_shawarma.jpg',
        'description': 'Middle Eastern-style wrap with marinated beef and garlic sauce.',
      },
    ],
    'Drinks': [
      {
        'name': 'Coca-Cola (Can)',
        'price': '₱30.00',
        'image': 'coca_cola_can.jpg',
        'description': 'A refreshing can of Coca-Cola.',
      },
      {
        'name': 'Sprite (Can)',
        'price': '₱30.00',
        'image': 'sprite_can.jpg',
        'description': 'A crisp lemon-lime flavored soft drink.',
      },
      {
        'name': 'Royal Orange (Can)',
        'price': '₱30.00',
        'image': 'fanta_orange_can.jpg',
        'description': 'A sweet and fruity orange soda.',
      },
      {
        'name': 'Bottled Water',
        'price': '₱20.00',
        'image': 'bottled_water.jpg',
        'description': 'Pure and refreshing bottled drinking water.',
      },
      {
        'name': 'Iced Tea Lemon',
        'price': '₱25.00',
        'image': 'iced_tea_lemon.jpg',
        'description': 'A chilled lemon-flavored iced tea drink.',
      },
      {
        'name': 'Mango Shake',
        'price': '₱70.00',
        'image': 'mango_shake.jpg',
        'description': 'A creamy and sweet fresh mango shake.',
      },
      {
        'name': 'Chocolate Milkshake',
        'price': '₱50.00',
        'image': 'choco_milkshake.jpg',
        'description': 'A rich and creamy chocolate-flavored milkshake.',
      },
      {
        'name': 'Strawberry Smoothie',
        'price': '₱70.00',
        'image': 'strawberry_smoothie.jpg',
        'description': 'A refreshing smoothie made with ripe strawberries.',
      },
      {
        'name': 'Iced Coffee',
        'price': '₱50.00',
        'image': 'iced_coffee.jpg',
        'description': 'Cold coffee served over ice with milk.',
      },
      {
        'name': 'Blue Lemonade',
        'price': '₱30.00',
        'image': 'blue_lemonade.jpg',
        'description': 'A vibrant blue lemonade with a citrus twist.',
      },
    ],
    'Pasta': [
      {
        'name': 'Spaghetti',
        'price': '₱100.00',
        'image': 'spaghetti.jpg',
        'description': 'Classic spaghetti with a rich, meaty tomato sauce.',
      },
      {
        'name': 'Carbonara',
        'price': '₱120.00',
        'image': 'carbonara.jpg',
        'description': 'A creamy pasta dish made with eggs, cheese, crispy bacon, and black pepper.',
      },
      {
        'name': 'Lasagna',
        'price': '₱150.00',
        'image': 'lasagna.jpg',
        'description': 'Layered pasta with rich meat sauce, creamy béchamel, and melted cheese.'
      },
    ],
  };
  Map<String, List<Map<String, dynamic>>> get foodCategories => _foodCategories;

  double get totalSales {
    double total = 0;
    _userOrders.values.forEach((orders) {
      for (var order in orders) {
        final priceString = order['price'] as String;
        final quantity = order['quantity'] as int;
        if (priceString.isNotEmpty && priceString.startsWith('₱')) {
          final price = double.parse(priceString.substring(1));
          total += price * quantity;
        }
      }
    });
    return total;
  }

  int get totalOrders {
    int total = 0;
    _userOrders.values.forEach((orders) {
      total += orders.length;
    });
    return total;
  }

  int get totalCustomers => _users.length;

  void addOrder(String userEmail, Map<String, dynamic> order) {
    if (!_userOrders.containsKey(userEmail)) {
      _userOrders[userEmail] = [];
    }
    _userOrders[userEmail]!.add(order);
    addActivity({
      'user': order['userName'] as String? ?? 'Unknown User',
      'activity': 'Placed an order for ${order['name']}.',
      'time': DateTime.now(),
    });
    notifyListeners();
  }

  void addActivity(Map<String, dynamic> activity) {
    _activities.insert(0, activity);
    notifyListeners();
  }

  void addUser(Map<String, dynamic> user) {
    if (!_users.any((u) => u['email'] == user['email'])) {
      _users.add(user);
      addActivity({
        'user': user['name'] as String? ?? 'Unknown User',
        'activity': 'Has logged in.',
        'time': DateTime.now(),
      });
      notifyListeners();
    }
  }

  void toggleUserActivation(int index) {
    if (index >= 0 && index < _users.length) {
      _users[index]['isActive'] = !_users[index]['isActive']!;
      notifyListeners();
    }
  }

  void addFoodItem(String category, Map<String, dynamic> item) {
    if (_foodCategories.containsKey(category)) {
      _foodCategories[category]!.add(item);
    } else {
      _foodCategories[category] = [item];
    }
    notifyListeners();
  }

  void updateFoodItem(String category, int index, Map<String, dynamic> item) {
    if (_foodCategories.containsKey(category) && _foodCategories[category]!.length > index) {
      _foodCategories[category]![index] = item;
      notifyListeners();
    }
  }

  void deleteFoodItem(String category, int index) {
    if (_foodCategories.containsKey(category) && _foodCategories[category]!.length > index) {
      _foodCategories[category]!.removeAt(index);
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> getOrdersForUser(String email) {
    return _userOrders[email] ?? [];
  }
}
