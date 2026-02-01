import '../entities/motivation_item.dart';

abstract class MotivationRepository {
  /// Get all motivation items
  Future<List<MotivationItem>> getMotivationItems();

  /// Add a custom motivation item
  Future<void> addMotivationItem(MotivationItem item);

  /// Delete a motivation item
  Future<void> deleteMotivationItem(String id);

  /// Refresh motivation items (could fetch from API or reload)
  Future<List<MotivationItem>> refreshMotivationItems();
}
