import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/reward.dart';
import '../providers/reward_provider.dart';
import '../../../../core/utils/animation_utils.dart';

class RewardItem extends StatefulWidget {
  final Reward reward;
  final Function(String) onSuccess;

  const RewardItem({super.key, required this.reward, required this.onSuccess});

  @override
  State<RewardItem> createState() => _RewardItemState();
}

class _RewardItemState extends State<RewardItem> {
  bool _isLoading = false;

  void _handleClaim(BuildContext context) async {
    setState(() => _isLoading = true);

    // Artificial delay for "Weight" of the action (optional, but good for "earned" feel)
    await Future.delayed(const Duration(milliseconds: 600));

    if (!context.mounted) return;

    final provider = Provider.of<RewardProvider>(context, listen: false);
    final message = await provider.claimReward(widget.reward);

    if (context.mounted) {
      setState(() => _isLoading = false);
      if (message != null) {
        widget.onSuccess(message);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Not enough points!")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GentleScaleAnimation(
      child: Card(
        child: Container(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  borderRadius: BorderRadius.circular(100),
                  onTap: () {
                    Provider.of<RewardProvider>(
                      context,
                      listen: false,
                    ).deleteReward(widget.reward.id);
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(Icons.close),
                  ),
                ),
              ),
              const Icon(
                Icons.card_giftcard,
                size: 48,
                color: Colors.purpleAccent,
              ),
              const SizedBox(height: 6),
              Text(
                widget.reward.title,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                "${widget.reward.cost} PTS",
                style: const TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              // Smooth Button Transition
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _isLoading ? 50 : 100,
                height: 36,
                child: _isLoading
                    ? const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: () => _handleClaim(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                        child: const Text("Claim"),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
