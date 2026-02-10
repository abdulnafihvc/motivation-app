import 'package:flutter/material.dart';
import '../../../../core/utils/animation_utils.dart'; // Import for GentleButtonFeedback
import '../../../habits/presentation/pages/habits_page.dart';
import '../../../habits/presentation/widgets/add_habit_dialog.dart'; // Import Dialog
import '../../../habits/presentation/widgets/missed_habits_popup.dart';
import '../../../habits/presentation/widgets/coin_calculation_popup.dart';
import '../../../habits/domain/services/morning_flow_helper.dart';
import '../../../habits/presentation/providers/habit_provider.dart';
import 'package:provider/provider.dart';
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
  bool _hasCheckedMorningFlow = false;

  @override
  void initState() {
    super.initState();
    // Check morning flow after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowMorningFlow();
    });
  }

  Future<void> _checkAndShowMorningFlow() async {
    if (_hasCheckedMorningFlow) return;
    _hasCheckedMorningFlow = true;

    final habitProvider = Provider.of<HabitProvider>(context, listen: false);

    // Check if we should show the morning popup
    if (!habitProvider.shouldShowMorningPopup()) {
      return;
    }

    // Prepare morning flow data
    final morningData =
        MorningFlowHelper.prepareMorningFlowData(habitProvider.habits);

    if (morningData == null) {
      // No habits yesterday, just mark as shown
      await habitProvider.markMorningPopupShown();
      return;
    }

    // Show popup sequence
    if (morningData.hasMissedHabits) {
      // Show missed habits popup first
      await MissedHabitsPopup.show(
        context,
        missedHabitTitles: morningData.missedHabits,
        onStartDay: () {
          // Then show coin calculation popup
          _showCoinCalculationPopup(morningData);
        },
      );
    } else {
      // No missed habits, show coin calculation directly
      await _showCoinCalculationPopup(morningData);
    }
  }

  Future<void> _showCoinCalculationPopup(dynamic morningData) async {
    final habitProvider = Provider.of<HabitProvider>(context, listen: false);

    await CoinCalculationPopup.show(
      context,
      coinsEarned: morningData.coinsEarned,
      coinsPunishment: morningData.coinsPunishment,
      finalCoins: morningData.finalCoins,
      motivationalQuote: morningData.motivationalQuote,
      onStartDay: () {
        // Mark popup as shown
        habitProvider.markMorningPopupShown();
      },
    );

    // Also mark as shown when popup closes
    await habitProvider.markMorningPopupShown();
  }

  void _navigateToPage(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  // Placeholder pages for tabs
  // Indices: 0: Habits, 1: Rewards, 2: Leaderboard, 3: Profile
  List<Widget> get _pages => [
        const HabitsPage(),
        RewardsPage(onNavigateToAddReward: () => _navigateToPage(1)),
        const LeaderboardPage(),
        const ProfilePage(),
      ];

  void _handleFABTap() {
    if (_currentIndex == 1) {
      // On Rewards page, show Add Reward dialog
      final rewardsPage = _pages[1] as RewardsPage;
      rewardsPage.showAddRewardDialogFromFAB(context);
    } else {
      // Default: show Add Habit dialog
      AddHabitDialog.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      floatingActionButton: GentleButtonFeedback(
        onTap: _handleFABTap,
        child: FloatingActionButton(
          onPressed: null, // Handled by GentleButtonFeedback
          shape: const CircleBorder(), // Ensure circular for notch
          child: Icon(_currentIndex == 1 ? Icons.card_giftcard : Icons.add),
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
    // Rewards icon (index 1) is always gold
    final color = index == 1
        ? const Color(0xFFFFD700)
        : (isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).unselectedWidgetColor);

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
