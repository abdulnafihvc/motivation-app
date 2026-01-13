import 'package:flutter/material.dart';
import '../../domain/entities/motivation_item.dart';

class MotivationProvider extends ChangeNotifier {
  final List<MotivationItem> _items = [
    MotivationItem(id: '1', content: "The only way to do great work is to love what you do.", author: "Steve Jobs"),
    MotivationItem(id: '2', content: "Success is not final, failure is not fatal: It is the courage to continue that counts.", author: "Winston Churchill"),
    MotivationItem(id: '3', content: "Don't watch the clock; do what it does. Keep going.", author: "Sam Levenson"),
    MotivationItem(id: '4', content: "https://images.unsplash.com/photo-1522202176988-66273c2fd55f?ixlib=rb-4.0.3&auto=format&fit=crop&w=1771&q=80", isImage: true),
    MotivationItem(id: '5', content: "Believe you can and you're halfway there.", author: "Theodore Roosevelt"),
    MotivationItem(id: '6', content: "https://images.unsplash.com/photo-1497215728101-856f4ea42174?ixlib=rb-4.0.3&auto=format&fit=crop&w=1770&q=80", isImage: true),
  ];

  List<MotivationItem> get items => _items;
}
