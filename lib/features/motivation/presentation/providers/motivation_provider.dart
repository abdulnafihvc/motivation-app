import 'package:flutter/material.dart';
import '../../domain/entities/motivation_item.dart';
import '../../domain/repositories/motivation_repository.dart';

class MotivationProvider extends ChangeNotifier {
  final MotivationRepository repository;
  List<MotivationItem> _items = [];
  bool _isLoading = false;
  String? _error;

  MotivationProvider({required this.repository}) {
    loadMotivation();
  }

  List<MotivationItem> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMotivation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await repository.getMotivationItems();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshMotivation() async {
    try {
      _items = await repository.refreshMotivationItems();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addMotivation(String content,
      {String author = '', bool isImage = false}) async {
    final newItem = MotivationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      author: author,
      isImage: isImage,
    );

    try {
      await repository.addMotivationItem(newItem);
      _items.add(newItem);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteMotivation(String id) async {
    try {
      await repository.deleteMotivationItem(id);
      _items.removeWhere((item) => item.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
