import 'package:flutter/material.dart';
import 'package:motivationapp/features/habits/presentation/widgets/add_habit_dialog.dart';
import '../../../../core/utils/animation_utils.dart'; // Import for GentleButtonFeedback
import '../../../habits/presentation/pages/habits_page.dart';
import '../../../habits/presentation/widgets/add_habit_dialog.dart'; // Import Dialog
import '../../../rewards/presentation/pages/rewards_page.dart';
import '../../../leaderboard/presentation/pages/leaderboard_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  // Placeholder pages for tabs
  // Indices: 0: Habits, 1: Rewards, 2: Leaderboard, 3: Profile
  final List<Widget> _pages = [
    const HabitsPage(),
    const RewardsPage(),
    const LeaderboardPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      floatingActionButton: GentleButtonFeedback(
        onTap: () => AddHabitDialog.show(context),
        child: const FloatingActionButton(
          onPressed: null, // Handled by GentleButtonFeedback
          shape: CircleBorder(), // Ensure circular for notch
          child: Icon(Icons.add),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTabItem(0, Icons.check_circle_outline, "Habits"),
              _buildTabItem(1, Icons.card_giftcard, "Rewards"),
              const SizedBox(width: 48), // Space for FAB
              _buildTabItem(2, Icons.leaderboard, "Rank"),
              _buildTabItem(3, Icons.person, "Profile"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).unselectedWidgetColor;

    return IconButton(
      icon: Icon(icon, color: color),
      tooltip: label,
      onPressed: () {
        setState(() {
          _currentIndex = index;
        });
      },
    );
  }
}
