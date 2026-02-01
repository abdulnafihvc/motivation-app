import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../points/presentation/providers/points_provider.dart';
import '../providers/reward_provider.dart';
import '../../../../core/utils/animation_utils.dart';
import '../widgets/reward_item.dart';
import '../../../points/presentation/widgets/points_widget.dart';

class RewardsPage extends StatelessWidget {
  final VoidCallback? onNavigateToAddReward;

  const RewardsPage({super.key, this.onNavigateToAddReward});

  void showAddRewardDialogFromFAB(BuildContext context) {
    _showAddRewardDialog(context);
  }

  void _showAddRewardDialog(BuildContext context) {
    final titleController = TextEditingController();
    final costController = TextEditingController();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dismiss",
      transitionDuration: AnimationConstants.durationMedium,
      pageBuilder: (ctx, anim1, anim2) => Container(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        final curvedValue = Curves.easeOut.transform(anim1.value);
        return Transform.scale(
          scale: 0.95 + (0.05 * curvedValue),
          child: Opacity(
            opacity: curvedValue,
            child: AlertDialog(
              title: const Text("New Reward"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: "Reward Title",
                    ),
                  ),
                  TextField(
                    controller: costController,
                    decoration: const InputDecoration(
                      labelText: "Cost (Points)",
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty &&
                        costController.text.isNotEmpty) {
                      final cost = int.tryParse(costController.text) ?? 10;
                      Provider.of<RewardProvider>(
                        context,
                        listen: false,
                      ).addReward(titleController.text, cost);
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text("Create"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dismiss",
      transitionDuration: AnimationConstants.durationMedium,
      pageBuilder: (ctx, anim1, anim2) => Container(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        final curvedValue = Curves.easeOutBack.transform(anim1.value);
        return Transform.scale(
          scale: curvedValue,
          child: Opacity(
            opacity: anim1.value, // Simple linear fade relative to time
            child: AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Center(child: Text("🎉 Enjoy!")),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GentleScaleAnimation(
                    scaleBegin: 0.0,
                    scaleEnd: 1.0,
                    curve: Curves.elasticOut,
                    duration: Duration(milliseconds: 600),
                    child: Icon(Icons.star, size: 60, color: Colors.amber),
                  ),
                  const SizedBox(height: 16),
                  Text(message, textAlign: TextAlign.center),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Awesome"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("  Rewards Store"),
        centerTitle: false,
        actions: [
          Consumer<PointsProvider>(
            builder: (context, pointsProvider, child) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: PointsWidget(points: pointsProvider.points),
                ),
              );
            },
          ),
          GentleButtonFeedback(
            onTap: () => _showAddRewardDialog(context),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(Icons.add, size: 20),
            ),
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
        child: Consumer<RewardProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.rewards.isEmpty) {
              return const Center(
                child: GentleFadeTransition(
                  child: Text("Create rewards to motivate yourself!"),
                ),
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: .9,
              ),
              itemCount: provider.rewards.length,
              itemBuilder: (context, index) {
                final reward = provider.rewards[index];
                return GentleSlideTransition(
                  delay: Duration(milliseconds: index * 50),
                  child: RewardItem(
                    reward: reward,
                    onSuccess: (msg) => _showSuccessDialog(context, msg),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
