import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../domain/entities/motivation_item.dart';
import '../../domain/repositories/motivation_repository.dart';

class MotivationRepositoryImpl implements MotivationRepository {
  final SharedPreferences prefs;
  static const String _motivationKey = 'motivation_items';

  // Default motivation items
  static final List<MotivationItem> _defaultItems = [
    MotivationItem(
      id: '1',
      content: "The only way to do great work is to love what you do.",
      author: "Steve Jobs",
    ),
    MotivationItem(
      id: '2',
      content:
          "Success is not final, failure is not fatal: It is the courage to continue that counts.",
      author: "Winston Churchill",
    ),
    MotivationItem(
      id: '3',
      content: "Don't watch the clock; do what it does. Keep going.",
      author: "Sam Levenson",
    ),
    MotivationItem(
      id: '4',
      content:
          "https://images.unsplash.com/photo-1522202176988-66273c2fd55f?ixlib=rb-4.0.3&auto=format&fit=crop&w=1771&q=80",
      isImage: true,
    ),
    MotivationItem(
      id: '5',
      content: "Believe you can and you're halfway there.",
      author: "Theodore Roosevelt",
    ),
    MotivationItem(
      id: '6',
      content:
          "https://images.unsplash.com/photo-1497215728101-856f4ea42174?ixlib=rb-4.0.3&auto=format&fit=crop&w=1770&q=80",
      isImage: true,
    ),
    MotivationItem(
      id: '7',
      content: "The future depends on what you do today.",
      author: "Mahatma Gandhi",
    ),
    MotivationItem(
      id: '8',
      content: "It always seems impossible until it's done.",
      author: "Nelson Mandela",
    ),
  ];

  MotivationRepositoryImpl({required this.prefs});

  @override
  Future<List<MotivationItem>> getMotivationItems() async {
    final String? jsonString = prefs.getString(_motivationKey);
    if (jsonString == null) {
      // Initialize with default items
      await _saveItems(_defaultItems);
      return _defaultItems;
    }

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList
        .map((json) => MotivationItem.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addMotivationItem(MotivationItem item) async {
    final items = await getMotivationItems();
    items.add(item);
    await _saveItems(items);
  }

  @override
  Future<void> deleteMotivationItem(String id) async {
    final items = await getMotivationItems();
    items.removeWhere((item) => item.id == id);
    await _saveItems(items);
  }

  @override
  Future<List<MotivationItem>> refreshMotivationItems() async {
    // In a real app, this could fetch from an API
    // For now, we'll just reload from storage
    return await getMotivationItems();
  }

  Future<void> _saveItems(List<MotivationItem> items) async {
    final jsonList = items.map((item) => item.toJson()).toList();
    await prefs.setString(_motivationKey, json.encode(jsonList));
  }
}
