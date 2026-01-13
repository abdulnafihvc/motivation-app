import 'package:flutter/material.dart';
import 'package:motivationapp/features/motivation/presentation/widgets/motivation_carousel.dart';
import 'package:provider/provider.dart';
import '../../../points/presentation/providers/points_provider.dart';
import '../providers/habit_provider.dart';
import '../../../../core/utils/animation_utils.dart';
import '../widgets/habit_item.dart';
import '../../../points/presentation/widgets/points_widget.dart';
import '../widgets/add_habit_dialog.dart';
import '../../../statistics/presentation/widgets/statistics_summary_card.dart';
import '../../../statistics/presentation/pages/statistics_page.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("  My Habits"),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Consumer<PointsProvider>(
            builder: (context, pointsProvider, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: PointsWidget(points: pointsProvider.points),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.00),
              Theme.of(context).scaffoldBackgroundColor.withOpacity(0.5),
            ],
          ),
        ),
        child: SafeArea(
          child: Consumer<HabitProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              // Show carousel even on empty state?
              // Requirements imply replacing the "daily notification option" (Motivation tab) with carousel.
              // So it should probably be always visible.

              if (provider.habits.isEmpty) {
                return Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: MotivationCarousel(),
                    ),
                    // Statistics Summary
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: GentleButtonFeedback(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StatisticsPage(),
                            ),
                          );
                        },
                        child: const StatisticsSummaryCard(),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: GentleFadeTransition(
                          delay: const Duration(milliseconds: 200),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.list,
                                size: 80,
                                color: Colors.grey.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "No habits yet. Start small!",
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(color: Colors.grey),
                              ),
                              const SizedBox(height: 24),
                              GentleButtonFeedback(
                                onTap: () => AddHabitDialog.show(context),
                                child: ElevatedButton.icon(
                                  onPressed: null,
                                  icon: const Icon(Icons.add),
                                  label: const Text("Create First Habit"),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: MotivationCarousel(),
                  ),
                  // Statistics Summary
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: GentleButtonFeedback(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StatisticsPage(),
                          ),
                        );
                      },
                      child: const StatisticsSummaryCard(),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: provider.habits.length,
                      itemBuilder: (context, index) {
                        final habit = provider.habits[index];
                        return GentleSlideTransition(
                          delay: Duration(
                            milliseconds: index * 50,
                          ), // Staggered entry
                          child: HabitItem(habit: habit),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      // FAB removed as it is now in HomePage
    );
  }
}
