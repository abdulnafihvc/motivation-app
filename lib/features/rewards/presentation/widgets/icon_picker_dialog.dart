import 'package:flutter/material.dart';

/// Dialog for selecting custom icons for rewards
/// Supports emojis and Material Icons
class IconPickerDialog extends StatefulWidget {
  final String? initialIcon;

  const IconPickerDialog({super.key, this.initialIcon});

  static Future<String?> show(BuildContext context, {String? initialIcon}) {
    return showDialog<String>(
      context: context,
      builder: (context) => IconPickerDialog(initialIcon: initialIcon),
    );
  }

  @override
  State<IconPickerDialog> createState() => _IconPickerDialogState();
}

class _IconPickerDialogState extends State<IconPickerDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? selectedIcon;

  // Common emoji categories
  static const List<String> emojis = [
    '🎁',
    '🎉',
    '🎊',
    '🏆',
    '⭐',
    '✨',
    '💎',
    '👑',
    '🎮',
    '🎯',
    '🎨',
    '🎭',
    '🎪',
    '🎬',
    '📚',
    '📖',
    '✏️',
    '🖊️',
    '🖍️',
    '🖌️',
    '📝',
    '📄',
    '📃',
    '📑',
    '🍕',
    '🍔',
    '🍟',
    '🌭',
    '🍿',
    '🧁',
    '🍰',
    '🎂',
    '🍦',
    '🍧',
    '🍨',
    '☕',
    '🍵',
    '🥤',
    '🧃',
    '🧋',
    '⚽',
    '🏀',
    '🏈',
    '⚾',
    '🥎',
    '🎾',
    '🏐',
    '🏉',
    '🎱',
    '🏓',
    '🏸',
    '🏒',
    '🏑',
    '🥍',
    '🏏',
    '⛳',
    '🎣',
    '🤿',
    '🥊',
    '🥋',
    '🎽',
    '🛹',
    '🛼',
    '🛷',
    '💰',
    '💵',
    '💴',
    '💶',
    '💷',
    '💳',
    '🪙',
    '💸',
  ];

  // Common Material Icon names
  static const List<Map<String, dynamic>> materialIcons = [
    {'name': 'card_giftcard', 'icon': Icons.card_giftcard},
    {'name': 'favorite', 'icon': Icons.favorite},
    {'name': 'star', 'icon': Icons.star},
    {'name': 'emoji_events', 'icon': Icons.emoji_events},
    {'name': 'cake', 'icon': Icons.cake},
    {'name': 'restaurant', 'icon': Icons.restaurant},
    {'name': 'local_cafe', 'icon': Icons.local_cafe},
    {'name': 'local_bar', 'icon': Icons.local_bar},
    {'name': 'fastfood', 'icon': Icons.fastfood},
    {'name': 'icecream', 'icon': Icons.icecream},
    {'name': 'sports_esports', 'icon': Icons.sports_esports},
    {'name': 'sports_soccer', 'icon': Icons.sports_soccer},
    {'name': 'sports_basketball', 'icon': Icons.sports_basketball},
    {'name': 'sports_tennis', 'icon': Icons.sports_tennis},
    {'name': 'movie', 'icon': Icons.movie},
    {'name': 'music_note', 'icon': Icons.music_note},
    {'name': 'book', 'icon': Icons.book},
    {'name': 'laptop', 'icon': Icons.laptop},
    {'name': 'phone_android', 'icon': Icons.phone_android},
    {'name': 'headphones', 'icon': Icons.headphones},
    {'name': 'shopping_cart', 'icon': Icons.shopping_cart},
    {'name': 'shopping_bag', 'icon': Icons.shopping_bag},
    {'name': 'attach_money', 'icon': Icons.attach_money},
    {'name': 'redeem', 'icon': Icons.redeem},
    {'name': 'celebration', 'icon': Icons.celebration},
    {'name': 'auto_awesome', 'icon': Icons.auto_awesome},
    {'name': 'workspace_premium', 'icon': Icons.workspace_premium},
    {'name': 'diamond', 'icon': Icons.diamond},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    selectedIcon = widget.initialIcon;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choose Icon'),
      contentPadding: const EdgeInsets.all(0),
      content: SizedBox(
        width: double.maxFinite,
        height: 400,
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Emojis', icon: Icon(Icons.emoji_emotions)),
                Tab(text: 'Icons', icon: Icon(Icons.category)),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEmojiGrid(),
                  _buildMaterialIconGrid(),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: selectedIcon != null
              ? () => Navigator.pop(context, selectedIcon)
              : null,
          child: const Text('Select'),
        ),
      ],
    );
  }

  Widget _buildEmojiGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: emojis.length,
      itemBuilder: (context, index) {
        final emoji = emojis[index];
        final isSelected = selectedIcon == emoji;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedIcon = emoji;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.withOpacity(0.3),
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
              color: isSelected
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : null,
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMaterialIconGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: materialIcons.length,
      itemBuilder: (context, index) {
        final iconData = materialIcons[index];
        final iconName = iconData['name'] as String;
        final icon = iconData['icon'] as IconData;
        final isSelected = selectedIcon == iconName;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedIcon = iconName;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.withOpacity(0.3),
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
              color: isSelected
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : null,
            ),
            child: Center(
              child: Icon(
                icon,
                size: 32,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).iconTheme.color,
              ),
            ),
          ),
        );
      },
    );
  }
}
