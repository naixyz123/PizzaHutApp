import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pizza_hut_app/app_state.dart';
import 'package:pizza_hut_app/food_detail_screen.dart';

class FoodListingScreen extends StatefulWidget {
  final String? userName;
  final String? userEmail;
  final List<Map<String, dynamic>> cart;
  final String category;

  const FoodListingScreen({super.key, this.userName, this.userEmail, required this.cart, required this.category});

  @override
  State<FoodListingScreen> createState() => _FoodListingScreenState();
}

class _FoodListingScreenState extends State<FoodListingScreen> {
  String _sortOption = 'Name';
  List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    _updateItems();
    AppState.instance.addListener(_onAppStateChanged);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onAppStateChanged);
    super.dispose();
  }

  void _onAppStateChanged() {
    _updateItems();
  }

  void _updateItems() {
    setState(() {
      _items = AppState.instance.foodCategories[widget.category] ?? [];
      _sortItems(_sortOption);
    });
  }

  void _sortItems(String option) {
    setState(() {
      _sortOption = option;
      if (option == 'Name') {
        _items.sort((a, b) => a['name']!.compareTo(b['name']!));
      } else if (option == 'Price') {
        _items.sort((a, b) => double.parse(a['price']!.substring(1))
            .compareTo(double.parse(b['price']!.substring(1))));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C1E),
        title: Text(widget.category, style: const TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(widget.cart),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Sort by:', style: TextStyle(color: Colors.white)),
                DropdownButton<String>(
                  value: _sortOption,
                  dropdownColor: Colors.grey[800],
                  style: const TextStyle(color: Colors.white),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      _sortItems(newValue);
                    }
                  },
                  items: <String>['Name', 'Price']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final imagePath = item['image'] as String? ?? 'default_food.jpg';
                final isFileImage = imagePath.startsWith('/');

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FoodDetailScreen(
                          name: item['name']!,
                          price: item['price']!,
                          image: item['image']!,
                          description: item['description']!,
                          userName: widget.userName ?? '',
                          userEmail: widget.userEmail ?? '',
                          cart: widget.cart,
                        ),
                      ),
                    ).then((value) {
                        if (value != null && value is List<Map<String, dynamic>>) {
                          setState(() {
                            widget.cart.clear();
                            widget.cart.addAll(value);
                          });
                        }
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: isFileImage
                              ? Image.file(
                                  File(imagePath),
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  'assets/$imagePath',
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['name']!, style: const TextStyle(color: Colors.white, fontSize: 16)),
                              Text(item['description']!, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                              Text('${item['price']!}', style: const TextStyle(color: Colors.amber, fontSize: 14)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
