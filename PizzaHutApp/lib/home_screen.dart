import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pizza_hut_app/app_state.dart';
import 'package:pizza_hut_app/food_detail_screen.dart';
import 'package:pizza_hut_app/food_listing_screen.dart';
import 'package:pizza_hut_app/order_history_screen.dart';
import 'package:pizza_hut_app/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;

  const HomeScreen({super.key, required this.name, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _searchQuery = '';
  String _selectedCategory = 'Pizza';

  List<Map<String, dynamic>> _cart = [];

  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_onAppStateChanged);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    setState(() {});
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => OrderHistoryScreen(userEmail: widget.email)),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProfileScreen(
            name: widget.name,
            email: widget.email,
          ),
        ),
      );
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;
    List<Map<String, dynamic>> itemsToDisplay;

    if (_searchQuery.isEmpty) {
      itemsToDisplay = (appState.foodCategories[_selectedCategory] ?? []);
    } else {
      itemsToDisplay = appState.foodCategories.values
          .expand((items) => items)
          .where((item) =>
              item['name']!.toString().toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1C1C1E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1C1C1E),
          leading: const Icon(Icons.apps, color: Colors.white),
          title: TextField(
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: const InputDecoration(
              hintText: 'Search for food...',
              hintStyle: TextStyle(color: Colors.white54),
              border: InputBorder.none,
            ),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Categories',
                  style: TextStyle(
                      color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCategoryItem(Icons.local_pizza, 'Pizza', _selectedCategory == 'Pizza', () {
                      setState(() {
                        _selectedCategory = 'Pizza';
                      });
                    }),
                    _buildCategoryItem(Icons.fastfood, 'Beef', _selectedCategory == 'Beef', () {
                      setState(() {
                        _selectedCategory = 'Beef';
                      });
                    }),
                    _buildCategoryItem(Icons.local_drink, 'Drinks', _selectedCategory == 'Drinks', () {
                      setState(() {
                        _selectedCategory = 'Drinks';
                      });
                    }),
                    _buildCategoryItem(Icons.restaurant, 'Pasta', _selectedCategory == 'Pasta', () {
                      setState(() {
                        _selectedCategory = 'Pasta';
                      });
                    }),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _searchQuery.isEmpty ? 'Featured $_selectedCategory' : 'Search Results',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    if (_searchQuery.isEmpty)
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => FoodListingScreen(userName: widget.name, userEmail: widget.email, cart: _cart, category: _selectedCategory,)),
                          ).then((value) {
                            if (value != null && value is List<Map<String, dynamic>>) {
                              setState(() {
                                _cart = value;
                              });
                            }
                          });
                        },
                        child: const Text('View All', style: TextStyle(color: Colors.amber)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  children: itemsToDisplay.map((item) => _buildFeaturedItem(item)).toList(),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: const Color(0xFF1C1C1E),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.white54,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(IconData icon, String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.amber : Colors.grey[800],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? Colors.black : Colors.white),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: isSelected ? Colors.black : Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedItem(Map<String, dynamic> item) {
    final imagePath = item['image'] as String? ?? 'default_food.jpg';
    final isFileImage = imagePath.startsWith('/');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodDetailScreen(
              name: item['name']! as String,
              price: item['price']! as String,
              image: item['image']! as String,
              description: item['description']! as String,
              userName: widget.name,
              userEmail: widget.email,
              cart: _cart,
            ),
          ),
        ).then((value) {
          if (value != null && value is List<Map<String, dynamic>>) {
            setState(() {
              _cart = value;
            });
          }
        });
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: isFileImage
                    ? Image.file(
                        File(imagePath),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        'assets/$imagePath',
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item['name']! as String, style: const TextStyle(color: Colors.white, fontSize: 16)),
                    const Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        Icon(Icons.star, color: Colors.amber, size: 16)
                      ],
                    ),
                    Text(item['price']! as String, style: const TextStyle(color: Colors.amber, fontSize: 16)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
