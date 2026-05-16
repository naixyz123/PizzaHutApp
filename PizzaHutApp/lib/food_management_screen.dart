import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pizza_hut_app/app_state.dart';

class FoodManagementScreen extends StatefulWidget {
  const FoodManagementScreen({super.key});

  @override
  State<FoodManagementScreen> createState() => _FoodManagementScreenState();
}

class _FoodManagementScreenState extends State<FoodManagementScreen> {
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

  void _addFoodItem() {
    _showFoodDialog();
  }

  void _editFoodItem(String category, int index, Map<String, dynamic> item) {
    _showFoodDialog(category: category, index: index, item: item);
  }

  void _deleteFoodItem(String category, int index) {
    AppState.instance.deleteFoodItem(category, index);
  }

  Future<void> _pickImage(Function(File) onImagePicked) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      onImagePicked(File(pickedFile.path));
    }
  }

  void _showFoodDialog({String? category, int? index, Map<String, dynamic>? item}) {
    final nameController = TextEditingController(text: item?['name'] ?? '');
    String? selectedCategory = category;
    final priceController = TextEditingController(text: item?['price'] ?? '');
    final descriptionController = TextEditingController(text: item?['description'] ?? '');
    File? imageFile = item?['image'] != null && (item!['image'] as String).startsWith('/')
        ? File(item['image'] as String)
        : null;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(item == null ? 'Add Food' : 'Edit Food'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await _pickImage((file) {
                          setState(() {
                            imageFile = file;
                          });
                        });
                      },
                      child: CircleAvatar(
                        radius: 40,
                        backgroundImage: imageFile != null
                            ? FileImage(imageFile!)
                            : (item?['image'] != null
                                ? AssetImage('assets/${item!['image']}')
                                : const AssetImage('assets/default_food.jpg')) as ImageProvider,
                      ),
                    ),
                    TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      items: AppState.instance.foodCategories.keys.map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedCategory = newValue;
                        });
                      },
                      decoration: const InputDecoration(labelText: 'Category'),
                    ),
                    TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price')),
                    TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Description')),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                final newItem = {
                  'name': nameController.text,
                  'price': priceController.text,
                  'description': descriptionController.text,
                  'image': imageFile?.path ?? item?['image'] ?? 'default_food.jpg',
                };

                if (selectedCategory != null) {
                  if (index == null) {
                    // Add new item
                    AppState.instance.addFoodItem(selectedCategory!, newItem);
                  } else {
                    // Edit existing item
                    if (category != selectedCategory) {
                      // Category has changed: delete from old and add to new
                      AppState.instance.deleteFoodItem(category!, index);
                      AppState.instance.addFoodItem(selectedCategory!, newItem);
                    } else {
                      // Category is the same: update in place
                      AppState.instance.updateFoodItem(selectedCategory!, index, newItem);
                    }
                  }
                }

                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.instance;
    final foodCategories = appState.foodCategories;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF1C1C1E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1C1C1E),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/admin');
            },
          ),
          title: const Text('Food Management', style: TextStyle(color: Colors.white)),
          centerTitle: true,
        ),
        body: ListView.builder(
          itemCount: foodCategories.keys.length,
          itemBuilder: (context, index) {
            final category = foodCategories.keys.elementAt(index);
            final items = foodCategories[category]!;
            return ExpansionTile(
              title: Text(category, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              children: items.asMap().entries.map((entry) {
                final itemIndex = entry.key;
                final item = entry.value;
                final imagePath = item['image'] as String? ?? 'default_food.jpg';
                final isFileImage = imagePath.startsWith('/');

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: const EdgeInsets.all(16),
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
                            Text(item['name']!, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(category, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 8),
                            Text(item['price']!, style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _editFoodItem(category, itemIndex, item),
                            icon: const Icon(Icons.edit, size: 16),
                            label: const Text('Edit'),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50)),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _deleteFoodItem(category, itemIndex),
                            icon: const Icon(Icons.delete, size: 16),
                            label: const Text('Delete'),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF44336)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _addFoodItem,
          backgroundColor: const Color(0xFF4CAF50),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}
